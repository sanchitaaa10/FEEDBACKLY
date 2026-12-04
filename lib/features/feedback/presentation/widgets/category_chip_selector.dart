import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../models/feedback_model.dart';

/// Selectable category chips for classifying feedback submissions.
class CategoryChipSelector extends StatelessWidget {
  const CategoryChipSelector({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final FeedbackCategory selected;
  final ValueChanged<FeedbackCategory> onSelected;

  IconData _iconFor(FeedbackCategory category) {
    return switch (category) {
      FeedbackCategory.bugReport => LucideIcons.bug,
      FeedbackCategory.featureRequest => LucideIcons.sparkles,
      FeedbackCategory.uiUxIssue => LucideIcons.palette,
      FeedbackCategory.performanceIssue => LucideIcons.gauge,
      FeedbackCategory.generalFeedback => LucideIcons.messageSquare,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: FeedbackCategory.values.map((category) {
        final isSelected = category == selected;
        return InkWell(
          onTap: () => onSelected(category),
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.secondary : AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelected ? AppColors.primary : AppColors.border,
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _iconFor(category),
                  size: 16,
                  color: isSelected
                      ? AppColors.primaryDark
                      : AppColors.secondaryText,
                ),
                const SizedBox(width: 8),
                Text(
                  category.label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: isSelected
                        ? AppColors.primaryDark
                        : AppColors.primaryText,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
