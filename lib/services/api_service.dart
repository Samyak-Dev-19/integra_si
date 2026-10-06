import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/ai_model.dart';
import '../models/chat_message.dart';
import 'storage_service.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}

extension TakeLastExtension<T> on Iterable<T> {
  Iterable<T> takeLast(int n) => skip(length - n < 0 ? 0 : length - n);
}

class ApiService {
  final StorageService _storage;

  ApiService(this._storage);

  String _friendlyStatusMessage(int code) {
    switch (code) {
      case 401:
      case 403:
        return 'Invalid or expired API key. Please check your key in Settings.';
      case 429:
        return 'Rate limit reached. Please wait a moment before trying again.';
      case 500:
      case 502:
      case 503:
        return 'The provider is currently experiencing issues. Try again shortly.';
      default:
        return 'Request failed with status code $code.';
    }
  }

  /// Generates initial system greetings from all active AI models when a new chat opens.
  Map<String, String> generateInitialGreetings(List<AIModel> activeModels) {
    final Map<String, String> greetings = {};
    for (var model in activeModels) {
      switch (model.id) {
        case 'groq':
          greetings[model.id] =
              '⚡ **Groq Llama 3.1 8B**: Sub-millisecond inference engine ready! Ask me anything for lightning-fast execution.';
          break;
        case 'gemini':
          greetings[model.id] =
              '✦ **Google Gemini 1.5 Flash**: Multimodal reasoning active. How can I assist with your ideas and analysis today?';
          break;
        case 'openai':
          greetings[model.id] =
              '🧠 **OpenAI GPT-4o Mini**: Compact flagship intelligence online. Ready for precise, structured answers.';
          break;
        case 'claude':
          greetings[model.id] =
              '🎭 **Anthropic Claude 3.5 Haiku**: Designed for clarity, safety, and nuanced conversational reasoning.';
          break;
        case 'deepseek':
          greetings[model.id] =
              '🐉 **DeepSeek V3**: Deep reasoning & mathematical code generator ready. What problem shall we solve?';
          break;
        case 'openrouter':
          greetings[model.id] =
              '🌐 **OpenRouter Llama 3.1**: Open-weights community model ready to assist without token limits.';
          break;
        default:
          greetings[model.id] =
              '✨ **${model.name}**: System online and ready to assist.';
      }
    }
    return greetings;
  }

  /// Sends a prompt in parallel to ALL enabled AI models and gathers outputs simultaneously.
  Future<Map<String, String>> generateMultiResponse({
    required String prompt,
    required List<AIModel> enabledModels,
    List<ChatMessage> conversationHistory = const [],
  }) async {
    final Map<String, String> results = {};

    final futures = enabledModels.map((model) async {
      final response = await generateResponse(
        prompt: prompt,
        model: model,
        conversationHistory: conversationHistory,
      );
      return MapEntry(model.id, response);
    });

    final entries = await Future.wait(futures);
    for (var entry in entries) {
      results[entry.key] = entry.value;
    }

    return results;
  }

  /// Sends a prompt to an individual AI model with full context history.
  Future<String> generateResponse({
    required String prompt,
    required AIModel model,
    List<ChatMessage> conversationHistory = const [],
  }) async {
    if (_isImagePrompt(prompt)) {
      return '''🎨 **Image Generation Request Detected**

I am **${model.name}**, a text-based AI language model. I cannot render raw pixel artwork directly inside this text chat.

✨ **Solution**: Tap the button below to open the **AI Image Generator Studio**! You can customize aspect ratios, art styles, and render high-resolution artwork instantly.''';
    }

    final apiKey = await _storage.getApiKey(model.apiKeyStorageKey);

    if (apiKey.isNotEmpty) {
      try {
        switch (model.id) {
          case 'groq':
            return await _openAiCompatible(
              url: 'https://api.groq.com/openai/v1/chat/completions',
              apiKey: apiKey,
              modelName: model.defaultModelName,
              prompt: prompt,
              history: conversationHistory,
            );
          case 'gemini':
            return await _callGeminiApi(apiKey, model.defaultModelName, prompt, conversationHistory);
          case 'openai':
            return await _openAiCompatible(
              url: 'https://api.openai.com/v1/chat/completions',
              apiKey: apiKey,
              modelName: model.defaultModelName,
              prompt: prompt,
              history: conversationHistory,
            );
          case 'claude':
            return await _callClaudeApi(apiKey, model.defaultModelName, prompt, conversationHistory);
          case 'openrouter':
            return await _openAiCompatible(
              url: 'https://openrouter.ai/api/v1/chat/completions',
              apiKey: apiKey,
              modelName: model.defaultModelName,
              prompt: prompt,
              history: conversationHistory,
            );
          case 'deepseek':
            return await _openAiCompatible(
              url: 'https://api.deepseek.com/chat/completions',
              apiKey: apiKey,
              modelName: model.defaultModelName,
              prompt: prompt,
              history: conversationHistory,
            );
          default:
            return await _openAiCompatible(
              url: 'https://api.groq.com/openai/v1/chat/completions',
              apiKey: apiKey,
              modelName: model.defaultModelName,
              prompt: prompt,
              history: conversationHistory,
            );
        }
      } catch (e) {
        if (e is ApiException) {
          return "⚠️ [${model.name} Error]: ${e.message}";
        }
        return "⚠️ [${model.name} Live API Notice]: ${e.toString().replaceAll('Exception: ', '')}\n\nFalling back to Prototype Mode for prompt:\n\"$prompt\"";
      }
    }

    // Prototype Mode (No Key Set)
    await Future.delayed(const Duration(milliseconds: 800));
    return _generatePrototypeResponse(prompt, model);
  }

  bool _isImagePrompt(String prompt) {
    final lower = prompt.toLowerCase();
    return lower.contains('generate image') ||
        lower.contains('create image') ||
        lower.contains('draw an image') ||
        lower.contains('draw a ') ||
        lower.contains('make a picture') ||
        lower.contains('generate picture') ||
        lower.contains('create artwork');
  }

  // --- UNIFIED OPENAI-COMPATIBLE CALL (Groq, OpenAI, OpenRouter, DeepSeek) ---
  Future<String> _openAiCompatible({
    required String url,
    required String apiKey,
    required String modelName,
    required String prompt,
    required List<ChatMessage> history,
  }) async {
    final msgs = [
      {'role': 'system', 'content': 'You are IntegraAI assistant. Be concise, accurate, and helpful.'},
      ...history
          .where((m) => !m.isError)
          .takeLast(10)
          .map((m) => {'role': m.sender == 'user' ? 'user' : 'assistant', 'content': m.text}),
      {'role': 'user', 'content': prompt},
    ];

    final response = await http.post(
      Uri.parse(url),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: jsonEncode({
        'model': modelName,
        'messages': msgs,
        'max_tokens': 1024,
        'temperature': 0.7,
      }),
    ).timeout(const Duration(seconds: 30));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['choices']?[0]?['message']?['content'] ?? '';
    } else {
      throw ApiException(_friendlyStatusMessage(response.statusCode));
    }
  }

  // --- GEMINI API CALL (Secure Header + Context) ---
  Future<String> _callGeminiApi(
    String apiKey,
    String modelName,
    String prompt,
    List<ChatMessage> history,
  ) async {
    final url = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/$modelName:generateContent');

    final contents = [
      ...history
          .where((m) => !m.isError)
          .takeLast(10)
          .map((m) => {
                'role': m.sender == 'user' ? 'user' : 'model',
                'parts': [{'text': m.text}]
              }),
      {
        'role': 'user',
        'parts': [{'text': prompt}]
      }
    ];

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'x-goog-api-key': apiKey,
      },
      body: jsonEncode({
        'contents': contents,
        'generationConfig': {'maxOutputTokens': 1024, 'temperature': 0.7}
      }),
    ).timeout(const Duration(seconds: 30));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['candidates']?[0]?['content']?['parts']?[0]?['text'] ?? '';
    } else {
      throw ApiException(_friendlyStatusMessage(response.statusCode));
    }
  }

  // --- CLAUDE API CALL (Context History) ---
  Future<String> _callClaudeApi(
    String apiKey,
    String modelName,
    String prompt,
    List<ChatMessage> history,
  ) async {
    final url = Uri.parse('https://api.anthropic.com/v1/messages');

    final msgs = [
      ...history
          .where((m) => !m.isError)
          .takeLast(10)
          .map((m) => {
                'role': m.sender == 'user' ? 'user' : 'assistant',
                'content': m.text
              }),
      {'role': 'user', 'content': prompt}
    ];

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'x-api-key': apiKey,
        'anthropic-version': '2023-06-01',
      },
      body: jsonEncode({
        'model': modelName,
        'max_tokens': 1024,
        'system': 'You are IntegraAI assistant. Be concise, accurate, and helpful.',
        'messages': msgs,
      }),
    ).timeout(const Duration(seconds: 30));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['content']?[0]?['text'] ?? '';
    } else {
      throw ApiException(_friendlyStatusMessage(response.statusCode));
    }
  }

  String _generatePrototypeResponse(String prompt, AIModel model) {
    final lower = prompt.toLowerCase();
    if (lower.contains('code') || lower.contains('flutter') || lower.contains('dart')) {
      return '''⚡ **[${model.name} Reasoning]**

```dart
// Optimized ${model.provider} Flutter Implementation
void processQuery() {
  final aiEngine = "${model.name}";
  print("Executing multi-AI synthesis for \$aiEngine...");
}
```

✨ **Model Specs:**
• Fast inference execution.
• Max token limit constrained to 1024 tokens.''';
    }

    return '''⚡ **[${model.name} Reasoning Output]**

Regarding: "$prompt"

1. **Analysis**: Evaluated using ${model.provider}'s neural pipeline with conversation context.
2. **Key Insight**: Fast response with multi-turn memory enabled.
3. **API Access**: You can copy your official API key directly from ${model.consoleUrl} and paste it in Settings!''';
  }
}
