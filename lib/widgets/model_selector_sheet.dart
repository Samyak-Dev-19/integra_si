import 'package:flutter/material.dart';
import '../models/ai_model.dart';
import '../theme/app_colors.dart';
import 'glass_card.dart';

class ModelSelectorSheet extends StatelessWidget {
  final AIModel currentModel;
  final Function(AIModel selectedModel) onSelectModel;

  const ModelSelectorSheet({
    super.key,
    required this.currentModel,
    required this.onSelectModel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(top: BorderSide(color: AppColors.glassBorder, width: 1)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag Indicator Bar
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Sheet Title
          const Row(
            children: [
              Icon(Icons.hub_rounded, color: AppColors.accentCyan, size: 22),
              SizedBox(width: 10),
              Text(
                'Select AI Engine',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Switch instantly between models. All models optimized for low token consumption.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
          const SizedBox(height: 16),

          // Model Items List
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: AIModel.availableModels.length,
              itemBuilder: (context, index) {
                final model = AIModel.availableModels[index];
                final isSelected = model.id == currentModel.id;

                return GlassCard(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  borderColor: isSelected ? model.color : AppColors.glassBorder,
                  backgroundColor: isSelected ? model.color.withOpacity(0.1) : AppColors.glassBg,
                  onTap: () {
                    onSelectModel(model);
                    Navigator.pop(context);
                  },
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: model.color.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(model.icon, color: model.color, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  model.name,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: isSelected ? model.color : AppColors.textPrimary,
                                  ),
                                ),
                                if (model.isFreeTier) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                    decoration: BoxDecoration(
                                      color: AppColors.accentEmerald.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Text(
                                      'FREE',
                                      style: TextStyle(
                                        fontSize: 8,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.accentEmerald,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              model.description,
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 11,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      if (isSelected)
                        Icon(Icons.check_circle_rounded, color: model.color, size: 20),
                    ],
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
