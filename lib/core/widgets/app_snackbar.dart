import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/theme/app_colors.dart';

enum AppSnackBarType { info, success, warning, error }

/// Displays styled floating snackbars consistent with FEEDBACKLY's theme.
abstract final class AppSnackBar {
  static void show(
    BuildContext context, {
    required String message,
    AppSnackBarType type = AppSnackBarType.info,
  }) {
    final (Color bg, IconData icon) = switch (type) {
      AppSnackBarType.success => (AppColors.success, LucideIcons.circleCheck),
      AppSnackBarType.warning => (AppColors.warning, LucideIcons.triangleAlert),
      AppSnackBarType.error => (AppColors.error, LucideIcons.circleX),
      AppSnackBarType.info => (AppColors.primaryText, LucideIcons.info),
    };

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: bg,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          content: Row(
            children: [
              Icon(icon, color: Colors.white, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }
}
