import 'package:flutter/material.dart';
import '../models/ai_model.dart';
import '../theme/app_colors.dart';

class ModelPillSelector extends StatelessWidget {
  final AIModel activeModel;
  final Function(AIModel selectedModel) onSelectModel;

  const ModelPillSelector({
    super.key,
    required this.activeModel,
    required this.onSelectModel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: AIModel.availableModels.length,
        itemBuilder: (context, index) {
          final model = AIModel.availableModels[index];
          final isSelected = model.id == activeModel.id;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              avatar: Icon(
                model.icon,
                size: 15,
                color: isSelected ? Colors.white : model.color,
              ),
              label: Text(model.name),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  onSelectModel(model);
                }
              },
              backgroundColor: AppColors.glassBg,
              selectedColor: model.color,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : AppColors.textPrimary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                fontSize: 12,
              ),
              elevation: isSelected ? 4 : 0,
              shadowColor: isSelected ? model.color.withOpacity(0.4) : Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
                side: BorderSide(
                  color: isSelected ? model.color : AppColors.glassBorder,
                  width: isSelected ? 1.5 : 1,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
