import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class AIModel {
  final String id;
  final String name;
  final String provider;
  final String description;
  final IconData icon;
  final Color color;
  final String apiKeyStorageKey;
  final String defaultModelName;
  final bool isFreeTier;
  final String tokenInfo;
  final String consoleUrl;

  const AIModel({
    required this.id,
    required this.name,
    required this.provider,
    required this.description,
    required this.icon,
    required this.color,
    required this.apiKeyStorageKey,
    required this.defaultModelName,
    this.isFreeTier = true,
    required this.tokenInfo,
    required this.consoleUrl,
  });

  static const List<AIModel> availableModels = [
    AIModel(
      id: 'groq',
      name: 'Groq Llama 3.1 8B',
      provider: 'Groq Cloud',
      description: 'Ultra-fast inference engine with low latency & 100% free API tier',
      icon: Icons.bolt_rounded,
      color: AppColors.groqOrange,
      apiKeyStorageKey: 'key_groq',
      defaultModelName: 'llama-3.1-8b-instant',
      isFreeTier: true,
      tokenInfo: 'Free Tier • ~500 tokens/sec • Fast & Low Cost',
      consoleUrl: 'https://console.groq.com/keys',
    ),
    AIModel(
      id: 'gemini',
      name: 'Google Gemini 1.5 Flash',
      provider: 'Google AI',
      description: 'Lightweight multimodal AI model with fast responses & free tier',
      icon: Icons.auto_awesome_rounded,
      color: AppColors.geminiBlue,
      apiKeyStorageKey: 'key_gemini',
      defaultModelName: 'gemini-1.5-flash',
      isFreeTier: true,
      tokenInfo: 'Free 15 RPM • Low Token Usage • Smart Reasoning',
      consoleUrl: 'https://aistudio.google.com/app/apikey',
    ),
    AIModel(
      id: 'openai',
      name: 'OpenAI GPT-4o Mini',
      provider: 'OpenAI',
      description: 'Compact & affordable flagship model for efficient general tasks',
      icon: Icons.psychology_rounded,
      color: AppColors.openAITeal,
      apiKeyStorageKey: 'key_openai',
      defaultModelName: 'gpt-4o-mini',
      isFreeTier: false,
      tokenInfo: 'Ultra Low Token Cost (\$0.15/1M) • High Accuracy',
      consoleUrl: 'https://platform.openai.com/api-keys',
    ),
    AIModel(
      id: 'claude',
      name: 'Claude 3.5 Haiku',
      provider: 'Anthropic',
      description: 'Anthropic\'s fastest & most economical conversational model',
      icon: Icons.smart_toy_rounded,
      color: AppColors.claudeAmber,
      apiKeyStorageKey: 'key_claude',
      defaultModelName: 'claude-3-5-haiku-20241022',
      isFreeTier: false,
      tokenInfo: 'Compact & Fast • Low Token Consumption',
      consoleUrl: 'https://console.anthropic.com/settings/keys',
    ),
    AIModel(
      id: 'openrouter',
      name: 'OpenRouter Llama 3.1 Free',
      provider: 'OpenRouter',
      description: 'Unified gateway providing free access to open-weights models',
      icon: Icons.hub_rounded,
      color: AppColors.openRouterPurple,
      apiKeyStorageKey: 'key_openrouter',
      defaultModelName: 'meta-llama/llama-3.1-8b-instruct:free',
      isFreeTier: true,
      tokenInfo: '100% Free Endpoint • Community API',
      consoleUrl: 'https://openrouter.ai/keys',
    ),
    AIModel(
      id: 'deepseek',
      name: 'DeepSeek Chat V3',
      provider: 'DeepSeek AI',
      description: 'High performance open-weights reasoning AI with cheap tokens',
      icon: Icons.memory_rounded,
      color: AppColors.deepseekBlue,
      apiKeyStorageKey: 'key_deepseek',
      defaultModelName: 'deepseek-chat',
      isFreeTier: false,
      tokenInfo: 'Low Token Rate (\$0.14/1M) • Excellent Code Generator',
      consoleUrl: 'https://platform.deepseek.com/api_keys',
    ),
  ];

  static AIModel get defaultModel => availableModels.first; // Groq by default

  static AIModel findById(String id) {
    return availableModels.firstWhere(
      (m) => m.id == id,
      orElse: () => defaultModel,
    );
  }
}
