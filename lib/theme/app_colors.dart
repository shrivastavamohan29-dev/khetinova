import 'package:flutter/material.dart';

/// AgriNova Design System — Color Tokens
/// Single source of truth for all colors used in the app.
class AppColors {
  AppColors._();

  // ─── Brand ───────────────────────────────────────────────────────────────
  static const Color primaryGreen = Color(0xFF087443);
  static const Color darkGreen = Color(0xFF06452D);
  static const Color lightGreen = Color(0xFFEAF7EF);
  static const Color midGreen = Color(0xFF0A9557);
  static const Color accentGreen = Color(0xFF12C26A);
  static const Color paleGreen = Color(0xFFF0FBF4);

  // ─── Background ──────────────────────────────────────────────────────────
  static const Color background = Color(0xFFF6FAF7);
  static const Color backgroundAlt = Color(0xFFEAF5ED);
  static const Color cardWhite = Colors.white;
  static const Color surfaceGrey = Color(0xFFF3F4F6);
  static const Color surfaceLight = Color(0xFFFAFDFB);

  // ─── Text ────────────────────────────────────────────────────────────────
  static const Color textDark = Color(0xFF18351B);
  static const Color textMedium = Color(0xFF3A5C3D);
  static const Color textGrey = Color(0xFF68756B);
  static const Color textLight = Color(0xFF9EB5A0);
  static const Color textOnDark = Colors.white;
  static const Color textOnDark70 = Colors.white70;

  // ─── Borders ─────────────────────────────────────────────────────────────
  static const Color border = Color(0xFFDCE8DF);
  static const Color borderLight = Color(0xFFEEF5EF);
  static const Color borderFocus = primaryGreen;
  static const Color borderCard = Color(0xFFE8F2EA);

  // ─── Semantic ────────────────────────────────────────────────────────────
  // Success
  static const Color successBg = Color(0xFFECFDF5);
  static const Color successText = Color(0xFF065F46);
  static const Color successBorder = Color(0xFFBBF7D0);

  // Warning
  static const Color warningBg = Color(0xFFFFFBEB);
  static const Color warningText = Color(0xFF92400E);
  static const Color warningBorder = Color(0xFFFDE68A);
  static const Color warningIcon = Color(0xFFF59E0B);

  // Error
  static const Color errorBg = Color(0xFFFEF2F2);
  static const Color errorText = Color(0xFF991B1B);
  static const Color errorBorder = Color(0xFFFECACA);
  static const Color errorIcon = Color(0xFFEF4444);

  // Info
  static const Color infoBg = Color(0xFFEFF6FF);
  static const Color infoText = Color(0xFF1E40AF);
  static const Color infoBorder = Color(0xFFBFDBFE);
  static const Color infoIcon = Color(0xFF3B82F6);

  // ─── Status Badges ───────────────────────────────────────────────────────
  static const Color statusOpenBg = Color(0xFFECFDF5);
  static const Color statusOpenText = Color(0xFF065F46);
  static const Color statusActiveBg = Color(0xFFEFF6FF);
  static const Color statusActiveText = Color(0xFF1E40AF);
  static const Color statusReviewBg = Color(0xFFFFFBEB);
  static const Color statusReviewText = Color(0xFF92400E);
  static const Color statusClosedBg = Color(0xFFF9FAFB);
  static const Color statusClosedText = Color(0xFF6B7280);

  // ─── Market Trends ───────────────────────────────────────────────────────
  static const Color trendUp = Color(0xFF059669);
  static const Color trendUpBg = Color(0xFFECFDF5);
  static const Color trendDown = Color(0xFFDC2626);
  static const Color trendDownBg = Color(0xFFFEF2F2);

  // ─── Accent / Portal Colors ──────────────────────────────────────────────
  static const Color amber = Color(0xFFF59E0B);
  static const Color amberDark = Color(0xFF92400E);
  static const Color amberLight = Color(0xFFFFFBEB);
  static const Color blue = Color(0xFF3B82F6);
  static const Color blueDark = Color(0xFF1E40AF);
  static const Color blueLight = Color(0xFFEFF6FF);
  static const Color purple = Color(0xFF7C3AED);
  static const Color purpleDark = Color(0xFF4C1D95);
  static const Color purpleLight = Color(0xFFF5F3FF);
  static const Color teal = Color(0xFF0D9488);
  static const Color tealLight = Color(0xFFF0FDFA);

  // ─── AI / Special ────────────────────────────────────────────────────────
  static const Color aiPrimary = Color(0xFF6366F1);
  static const Color aiSecondary = Color(0xFF8B5CF6);
  static const Color aiLight = Color(0xFFEEF2FF);
  static const Color aiGlow = Color(0x266366F1);

  // ─── Utility ─────────────────────────────────────────────────────────────
  static const Color overlay = Color(0x0A000000);
  static const Color overlayDark = Color(0x66000000);
  static const Color divider = Color(0xFFE5EDE7);
  static const Color disabled = Color(0xFFD1D5DB);
  static const Color disabledText = Color(0xFF9CA3AF);

  // ─── Shadows ─────────────────────────────────────────────────────────────
  static BoxShadow get shadowSm => BoxShadow(
        color: Colors.black.withValues(alpha: 0.05),
        blurRadius: 8,
        offset: const Offset(0, 2),
      );

  static BoxShadow get shadowMd => BoxShadow(
        color: Colors.black.withValues(alpha: 0.08),
        blurRadius: 16,
        offset: const Offset(0, 4),
      );

  static BoxShadow get shadowLg => BoxShadow(
        color: Colors.black.withValues(alpha: 0.10),
        blurRadius: 24,
        offset: const Offset(0, 8),
      );

  static BoxShadow get shadowGreen => BoxShadow(
        color: primaryGreen.withValues(alpha: 0.20),
        blurRadius: 20,
        offset: const Offset(0, 8),
      );

  static BoxShadow get shadowGreenSm => BoxShadow(
        color: primaryGreen.withValues(alpha: 0.15),
        blurRadius: 12,
        offset: const Offset(0, 4),
      );

  static BoxShadow get shadowAi => BoxShadow(
        color: aiPrimary.withValues(alpha: 0.22),
        blurRadius: 20,
        offset: const Offset(0, 8),
      );
}

/// AgriNova Design System — Gradient Tokens
class AppGradients {
  AppGradients._();

  // Brand gradients
  static const LinearGradient brandPrimary = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.darkGreen, AppColors.primaryGreen],
  );

  static const LinearGradient brandLight = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.primaryGreen, AppColors.midGreen],
  );

  static const LinearGradient brandSoft = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.lightGreen, AppColors.paleGreen],
  );

  // Header gradient (dark overlay for readability on images)
  static const LinearGradient headerOverlay = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x5A000000), Color(0xE606452D)],
  );

  static const LinearGradient darkOverlay = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x00000000), Color(0xCC000000)],
  );

  // AI gradient
  static const LinearGradient aiGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
  );

  // Warning / Alert
  static const LinearGradient alertGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFD97706), Color(0xFFF59E0B)],
  );

  // Splash background
  static const LinearGradient splashBg = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF0A2D1B),
      Color(0xFF06452D),
      Color(0xFF0F6C4D),
      Color(0xFF25A163),
    ],
  );

  // Card gradients for portals
  static LinearGradient portalFarmer = const LinearGradient(
    colors: [Color(0xFF06452D), Color(0xFF087443)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static LinearGradient portalRetailer = const LinearGradient(
    colors: [Color(0xFF92400E), Color(0xFFD97706)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static LinearGradient portalStudent = const LinearGradient(
    colors: [Color(0xFF1E40AF), Color(0xFF3B82F6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static LinearGradient portalTeacher = const LinearGradient(
    colors: [Color(0xFF065F46), Color(0xFF10B981)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static LinearGradient portalInstitution = const LinearGradient(
    colors: [Color(0xFF4C1D95), Color(0xFF7C3AED)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static LinearGradient portalOfficer = const LinearGradient(
    colors: [Color(0xFF1E3A5F), Color(0xFF2563EB)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

/// AgriNova Design System — Animation Constants
class AppAnimations {
  AppAnimations._();

  // Durations
  static const Duration micro = Duration(milliseconds: 120);
  static const Duration fast = Duration(milliseconds: 220);
  static const Duration normal = Duration(milliseconds: 350);
  static const Duration medium = Duration(milliseconds: 500);
  static const Duration slow = Duration(milliseconds: 700);
  static const Duration xSlow = Duration(milliseconds: 1000);

  // Curves
  static const Curve enter = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;
  static const Curve spring = Curves.elasticOut;
  static const Curve smooth = Curves.easeInOutCubic;
  static const Curve decelerate = Curves.decelerate;
}
