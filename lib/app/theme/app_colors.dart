import 'package:flutter/material.dart';

/// Design tokens for FEEDBACKLY's light-mode visual identity.
abstract final class AppColors {
  static const Color primary = Color(0xFF635BFF);
  static const Color primaryDark = Color(0xFF4941D8);
  static const Color background = Color(0xFFF7F8FC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color secondary = Color(0xFFE9EAFE);
  static const Color accent = Color(0xFFA78BFA);

  static const Color success = Color(0xFF16A37A);
  static const Color successSoft = Color(0xFFE8F7F2);
  static const Color warning = Color(0xFFF5A623);
  static const Color warningSoft = Color(0xFFFEF5E7);
  static const Color error = Color(0xFFE45D6A);
  static const Color errorSoft = Color(0xFFFCEEEF);

  static const Color primaryText = Color(0xFF171923);
  static const Color secondaryText = Color(0xFF777C8A);
  static const Color border = Color(0xFFEAECF2);
  static const Color surfaceMuted = Color(0xFFF2F4FA);

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, accent],
  );

  static const LinearGradient heroGlowGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFEEEDFF), background],
  );
}
