import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary Colors - Warm orange theme
  static const Color primary = Color(0xFFFF6B35);
  static const Color primaryDark = Color(0xFFE85A2A);
  static const Color primaryLight = Color(0xFFFF8C5A);

  // Secondary Colors
  static const Color secondary = Color(0xFFFFF1E6);
  static const Color secondaryLight = Color(0xFFFFF8F1);
  static const Color secondaryDark = Color(0xFFFFD9C2);

  // Accent Colors - Yellow/Gold
  static const Color accent = Color(0xFFFFB627);
  static const Color accentLight = Color(0xFFFFD166);
  static const Color accentDark = Color(0xFFE89E10);

  // Background Colors - Warm cream
  static const Color background = Color(0xFFFFFBF7);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFFFF3E8);

  // Status Colors
  static const Color success = Color(0xFF2DB870);
  static const Color error = Color(0xFFE63946);
  static const Color warning = Color(0xFFFFB627);
  static const Color info = Color(0xFF4FB8E5);

  // Text Colors
  static const Color textPrimary = Color(0xFF2D2A26);
  static const Color textSecondary = Color(0xFF6B6259);
  static const Color textHint = Color(0xFFB5A99C);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Border Colors
  static const Color divider = Color(0xFFF5EDE4);
  static const Color border = Color(0xFFEEDFCF);

  // Order Status Colors
  static const Color statusPending = Color(0xFFFFB627);
  static const Color statusConfirmed = Color(0xFF4FB8E5);
  static const Color statusPreparing = Color(0xFFFF6B35);
  static const Color statusReady = Color(0xFF2DB870);
  static const Color statusCompleted = Color(0xFFE85A2A);
  static const Color statusCancelled = Color(0xFFE63946);

  // Gradient
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryDark],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient warmGradient = LinearGradient(
    colors: [primary, accent],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [accent, accentDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient pageGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFF1E6), Color(0xFFFFFBF7)],
  );

  // Shared shadow (warm tone)
  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.05),
          blurRadius: 16,
          offset: const Offset(0, 4),
        ),
      ];

  static List<BoxShadow> get elevatedShadow => [
        BoxShadow(
          color: primary.withValues(alpha: 0.15),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ];
}
