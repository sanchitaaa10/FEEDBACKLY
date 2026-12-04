import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../models/feedback_model.dart';

/// Four-tile severity selector with semantic accent colors.
class SeveritySelectorCards extends StatelessWidget {
  const SeveritySelectorCards({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final FeedbackSeverity selected;
  final ValueChanged<FeedbackSeverity> onSelected;

  static (Color, Color, IconData) styleFor(FeedbackSeverity severity) {
    return switch (severity) {
      FeedbackSeverity.low => (
          AppColors.success,
          AppColors.successSoft,
          LucideIcons.circleDot,
        ),
      FeedbackSeverity.medium => (
          AppColors.primary,
          AppColors.secondary,
          LucideIcons.circleAlert,
        ),
      FeedbackSeverity.high => (
          AppColors.warning,
          AppColors.warningSoft,
          LucideIcons.triangleAlert,
        ),
      FeedbackSeverity.critical => (
          AppColors.error,
          AppColors.errorSoft,
          LucideIcons.flame,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 2.55,
      children: FeedbackSeverity.values.map((severity) {
        final isSelected = severity == selected;
        final (fg, softBg, icon) = styleFor(severity);
        return InkWell(
          onTap: () => onSelected(severity),
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected ? softBg : AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected ? fg : AppColors.border,
                width: isSelected ? 1.6 : 1,
              ),
            ),
            child: Row(
              children: [
                Icon(icon, size: 18, color: fg),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    severity.label,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: isSelected ? fg : AppColors.primaryText,
                    ),
                  ),
                ),
                if (isSelected)
                  Icon(LucideIcons.check, size: 16, color: fg),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
