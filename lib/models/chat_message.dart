class ChatMessage {
  final String id;
  final String sessionId;
  final String sender; // 'user' or 'ai'
  final String text; // For user message or single model
  final DateTime timestamp;
  final String modelId;
  final String modelName;
  final bool isError;
  final Map<String, String>? aiResponses; // Multi-AI outputs: {modelId: responseText}
  final Map<String, bool>? aiLoadingStates; // {modelId: isLoading}

  ChatMessage({
    required this.id,
    required this.sessionId,
    required this.sender,
    required this.text,
    required this.timestamp,
    this.modelId = 'multi',
    this.modelName = 'Multi-AI',
    this.isError = false,
    this.aiResponses,
    this.aiLoadingStates,
  });

  bool get isUser => sender == 'user';
  bool get isMultiAi => aiResponses != null && aiResponses!.isNotEmpty;

  Map<String, dynamic> toJson() => {
        'id': id,
        'sessionId': sessionId,
        'sender': sender,
        'text': text,
        'timestamp': timestamp.toIso8601String(),
        'modelId': modelId,
        'modelName': modelName,
        'isError': isError,
        'aiResponses': aiResponses,
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        id: json['id'] ?? '',
        sessionId: json['sessionId'] ?? '',
        sender: json['sender'] ?? 'user',
        text: json['text'] ?? '',
        timestamp: json['timestamp'] != null
            ? DateTime.parse(json['timestamp'])
            : DateTime.now(),
        modelId: json['modelId'] ?? 'multi',
        modelName: json['modelName'] ?? 'Multi-AI',
        isError: json['isError'] ?? false,
        aiResponses: (json['aiResponses'] as Map<String, dynamic>?)
            ?.map((k, v) => MapEntry(k, v.toString())),
      );
}
