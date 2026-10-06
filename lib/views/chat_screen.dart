import 'package:flutter/material.dart';
import '../models/ai_model.dart';
import '../models/chat_message.dart';
import '../models/chat_session.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../theme/app_colors.dart';
import '../widgets/compare_view.dart';
import '../widgets/custom_drawer.dart';
import '../widgets/glass_card.dart';
import '../widgets/message_bubble.dart';
import '../widgets/model_pill_selector.dart';
import '../widgets/model_selector_sheet.dart';
import '../widgets/typing_indicator.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _promptController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  StorageService? _storage;
  ApiService? _apiService;
  bool _isLoading = true;
  bool _isGeneratingResponse = false;

  AIModel _activeModel = AIModel.defaultModel; // Active individual model
  List<ChatSession> _sessions = [];
  ChatSession? _currentSession;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    _storage = await StorageService.getInstance();
    _apiService = ApiService(_storage!);

    final modelId = _storage!.getActiveModelId();
    _activeModel = AIModel.findById(modelId);

    _sessions = _storage!.getSessions();

    if (_sessions.isNotEmpty) {
      _currentSession = _sessions.firstWhere(
        (s) => s.modelId == _activeModel.id,
        orElse: () => _sessions.first,
      );
      _activeModel = AIModel.findById(_currentSession!.modelId);
    } else {
      _createNewSessionForModel(_activeModel, switchImmediate: false);
    }

    setState(() => _isLoading = false);
  }

  void _selectModel(AIModel model) {
    setState(() {
      _activeModel = model;
      _storage?.saveActiveModelId(model.id);

      final existingSession = _sessions.firstWhere(
        (s) => s.modelId == model.id,
        orElse: () => ChatSession(
          id: '',
          title: '',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          modelId: '',
        ),
      );

      if (existingSession.id.isNotEmpty) {
        _currentSession = existingSession;
      } else {
        _createNewSessionForModel(model, switchImmediate: true);
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(model.icon, color: model.color, size: 18),
            const SizedBox(width: 8),
            Text('Switched to ${model.name} Chat', style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        duration: const Duration(seconds: 1),
        backgroundColor: AppColors.bgSurfaceLight,
      ),
    );
  }

  void _createNewSessionForModel(AIModel model, {bool switchImmediate = true}) {
    final newSession = ChatSession(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: '${model.name} Chat',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      modelId: model.id,
      messages: [],
    );

    setState(() {
      _sessions.insert(0, newSession);
      if (switchImmediate) {
        _currentSession = newSession;
      } else {
        _currentSession ??= newSession;
      }
    });

    _storage?.saveSessions(_sessions);
  }

  void _selectSession(ChatSession session) {
    setState(() {
      _currentSession = session;
      _activeModel = AIModel.findById(session.modelId);
      _storage?.saveActiveModelId(_activeModel.id);
    });
    _scrollToBottom();
  }

  void _deleteSession(String sessionId) {
    setState(() {
      _sessions.removeWhere((s) => s.id == sessionId);
      if (_currentSession?.id == sessionId) {
        _currentSession = _sessions.isNotEmpty ? _sessions.first : null;
        if (_currentSession == null) {
          _createNewSessionForModel(_activeModel, switchImmediate: true);
        } else {
          _activeModel = AIModel.findById(_currentSession!.modelId);
        }
      }
    });
    _storage?.saveSessions(_sessions);
  }

  Future<void> _sendMessage([String? customPrompt]) async {
    final text = customPrompt ?? _promptController.text.trim();
    if (text.isEmpty || _isGeneratingResponse || _currentSession == null) return;

    _promptController.clear();

    final userMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      sessionId: _currentSession!.id,
      sender: 'user',
      text: text,
      timestamp: DateTime.now(),
      modelId: _activeModel.id,
      modelName: _activeModel.name,
    );

    setState(() {
      _currentSession!.messages.add(userMessage);
      if (_currentSession!.title.contains('Chat') || _currentSession!.title == 'New Chat') {
        _currentSession!.title = text.length > 26 ? '${text.substring(0, 26)}...' : text;
      }
      _currentSession!.updatedAt = DateTime.now();
      _isGeneratingResponse = true;
    });

    _storage?.saveSessions(_sessions);
    _scrollToBottom();

    try {
      final responseText = await _apiService!.generateResponse(
        prompt: text,
        model: _activeModel,
        conversationHistory: _currentSession!.messages,
      );

      final aiMessage = ChatMessage(
        id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
        sessionId: _currentSession!.id,
        sender: 'ai',
        text: responseText,
        timestamp: DateTime.now(),
        modelId: _activeModel.id,
        modelName: _activeModel.name,
      );

      if (mounted) {
        setState(() {
          _currentSession!.messages.add(aiMessage);
          _isGeneratingResponse = false;
        });
        _storage?.saveSessions(_sessions);
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _currentSession!.messages.add(
            ChatMessage(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              sessionId: _currentSession!.id,
              sender: 'ai',
              text: '⚠️ Response error: ${e.toString()}',
              timestamp: DateTime.now(),
              modelId: _activeModel.id,
              modelName: _activeModel.name,
              isError: true,
            ),
          );
          _isGeneratingResponse = false;
        });
      }
    }
  }

  void _openCompareMode() {
    final prompt = _promptController.text.trim();
    if (prompt.isEmpty && (_currentSession?.messages.isEmpty ?? true)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Type a message first to run Multi-Model Compare!')),
      );
      return;
    }

    final queryPrompt = prompt.isNotEmpty
        ? prompt
        : (_currentSession?.messages.lastWhere((m) => m.isUser).text ?? 'Comparison test');

    Map<String, String> responses = {};
    bool isLoading = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) {
          if (isLoading && responses.isEmpty) {
            _apiService?.generateMultiResponse(
              prompt: queryPrompt,
              enabledModels: AIModel.availableModels,
              conversationHistory: _currentSession?.messages ?? [],
            ).then((res) {
              if (mounted) {
                setSheetState(() {
                  responses = res;
                  isLoading = false;
                });
              }
            });
          }

          return CompareView(
            prompt: queryPrompt,
            responses: responses,
            isLoading: isLoading,
          );
        },
      ),
    );
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _openModelSelectorSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => ModelSelectorSheet(
        currentModel: _activeModel,
        onSelectModel: _selectModel,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.bgDark,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.accentCyan),
        ),
      );
    }

    final messages = _currentSession?.messages ?? [];

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      drawer: CustomDrawer(
        sessions: _sessions,
        activeSessionId: _currentSession?.id ?? '',
        onSelectSession: _selectSession,
        onNewChat: () => _createNewSessionForModel(_activeModel, switchImmediate: true),
        onDeleteSession: _deleteSession,
        onRefresh: () => setState(() {}),
      ),
      appBar: AppBar(
        title: GestureDetector(
          onTap: _openModelSelectorSheet,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _activeModel.color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _activeModel.color.withValues(alpha: 0.4)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(_activeModel.icon, size: 16, color: _activeModel.color),
                const SizedBox(width: 6),
                Text(
                  _activeModel.name,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: _activeModel.color,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.arrow_drop_down_rounded, color: AppColors.textMuted, size: 20),
              ],
            ),
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.compare_arrows_rounded, color: AppColors.accentCyan),
            tooltip: 'Compare Models',
            onPressed: _openCompareMode,
          ),
          IconButton(
            icon: const Icon(Icons.add_comment_rounded, color: AppColors.accentCyan),
            tooltip: 'New Chat',
            onPressed: () => _createNewSessionForModel(_activeModel, switchImmediate: true),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Top Section Model Selector Pill Bar
            ModelPillSelector(
              activeModel: _activeModel,
              onSelectModel: _selectModel,
            ),
            const Divider(color: AppColors.glassBorder, height: 1),

            // ChatGPT / Gemini Style Main Chat Area
            Expanded(
              child: messages.isEmpty
                  ? _buildEmptyStateGreeting()
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      itemCount: messages.length + (_isGeneratingResponse ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == messages.length && _isGeneratingResponse) {
                          return TypingIndicator(modelName: _activeModel.name);
                        }
                        return MessageBubble(message: messages[index]);
                      },
                    ),
            ),

            // Bottom Glass Prompt Input Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: GlassCard(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                borderRadius: 28,
                borderColor: AppColors.glassBorder,
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _promptController,
                        style: const TextStyle(fontSize: 14.5, color: AppColors.textPrimary),
                        decoration: InputDecoration(
                          hintText: 'Message ${_activeModel.name}...',
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          fillColor: Colors.transparent,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                        ),
                        minLines: 1,
                        maxLines: 4,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () => _sendMessage(),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.accentCyan.withValues(alpha: 0.4),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: Icon(
                          _isGeneratingResponse ? Icons.stop_rounded : Icons.send_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- ChatGPT / Google Gemini Style Empty State Greeting ---
  Widget _buildEmptyStateGreeting() {
    final suggestions = [
      {'icon': Icons.code_rounded, 'title': 'Write a Flutter Widget', 'prompt': 'Write a clean Flutter widget for a dark glassmorphic card.'},
      {'icon': Icons.lightbulb_outline_rounded, 'title': 'Explain a Concept', 'prompt': 'Explain how REST APIs and JSON data exchange work in simple terms.'},
      {'icon': Icons.edit_note_rounded, 'title': 'Draft an Email', 'prompt': 'Draft a polite and professional project update email to my team.'},
      {'icon': Icons.palette_outlined, 'title': 'Image Prompt Idea', 'prompt': 'Generate a creative prompt for a futuristic AI cyberpunk city artwork.'},
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 20),
          // Large Model Icon
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: _activeModel.color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
              border: Border.all(color: _activeModel.color.withValues(alpha: 0.4), width: 1.5),
            ),
            child: Icon(_activeModel.icon, size: 48, color: _activeModel.color),
          ),
          const SizedBox(height: 16),

          // Greeting Headline
          const Text(
            'What can I help with today?',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'You are chatting with ${_activeModel.name} (${_activeModel.provider})',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
          const SizedBox(height: 32),

          // Suggestion Cards Grid (ChatGPT/Gemini Style)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: suggestions.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.35,
            ),
            itemBuilder: (context, index) {
              final sug = suggestions[index];
              return GlassCard(
                padding: const EdgeInsets.all(12),
                borderRadius: 16,
                onTap: () => _sendMessage(sug['prompt'] as String),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(sug['icon'] as IconData, size: 20, color: _activeModel.color),
                    Text(
                      sug['title'] as String,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
