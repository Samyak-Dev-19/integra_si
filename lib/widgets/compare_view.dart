import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../models/ai_model.dart';
import '../theme/app_colors.dart';
import 'glass_card.dart';

class CompareView extends StatelessWidget {
  final String prompt;
  final Map<String, String> responses;
  final bool isLoading;

  const CompareView({
    super.key,
    required this.prompt,
    required this.responses,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    final activeModels = AIModel.availableModels
        .where((m) => responses.containsKey(m.id))
        .toList();

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: const BoxDecoration(
        color: AppColors.bgDark,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              const Icon(Icons.compare_arrows_rounded, color: AppColors.accentCyan),
              const SizedBox(width: 8),
              const Text(
                'Multi-Model AI Comparison',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.close_rounded, color: AppColors.textMuted),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // User Prompt summary
          Text(
            'Prompt: "$prompt"',
            style: const TextStyle(fontSize: 12, color: AppColors.textMuted, fontStyle: FontStyle.italic),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 16),

          if (isLoading && responses.isEmpty)
            const Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: AppColors.accentCyan),
                    SizedBox(height: 16),
                    Text(
                      'Synthesizing multi-model answers...',
                      style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                    ),
                  ],
                ),
              ),
            )
          else
            Expanded(
              child: PageView.builder(
                itemCount: activeModels.length,
                itemBuilder: (context, index) {
                  final model = activeModels[index];
                  final responseText = responses[model.id] ?? 'Generating response...';

                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    child: GlassCard(
                      padding: const EdgeInsets.all(16),
                      borderColor: model.color.withValues(alpha: 0.4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: model.color.withValues(alpha: 0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(model.icon, color: model.color, size: 16),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                model.name,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: model.color,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '${index + 1}/${activeModels.length}',
                                style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                              ),
                            ],
                          ),
                          const Divider(color: Colors.white10, height: 24),
                          Expanded(
                            child: SingleChildScrollView(
                              child: MarkdownBody(
                                data: responseText,
                                styleSheet: MarkdownStyleSheet(
                                  p: const TextStyle(color: AppColors.textPrimary, fontSize: 13.5, height: 1.45),
                                  code: TextStyle(
                                    backgroundColor: Colors.black.withValues(alpha: 0.3),
                                    color: AppColors.accentCyan,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
