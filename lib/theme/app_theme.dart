import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';
import 'app_text_styles.dart';

/// AgriNova Design System — Spacing constants
class AppSpacing {
  AppSpacing._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double base = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xl2 = 32;
  static const double xl3 = 48;
  static const double xl4 = 64;

  // Standard screen padding
  static const double screenH = 20; // horizontal screen padding
  static const double screenV = 16; // vertical top/bottom

  static const double radiusSm = 10;
  static const double radiusMd = 14;
  static const double radiusLg = 20;
  static const double radiusXl = 24;
  static const double radiusXxl = 32;
  static const double radiusFull = 999;
}

class AppTheme {
  AppTheme._();

  // ─── Brand colors (kept for backward-compat imports) ─────────────────────
  static const Color primaryGreen = AppColors.primaryGreen;
  static const Color darkGreen = AppColors.darkGreen;
  static const Color lightGreen = AppColors.lightGreen;
  static const Color background = AppColors.background;
  static const Color cardWhite = AppColors.cardWhite;
  static const Color textDark = AppColors.textDark;
  static const Color textGrey = AppColors.textGrey;
  static const Color border = AppColors.border;
  static const Color sunriseGlow = Color(0xFFFFD58A);
  static const Color hazyFog = Color(0xFFB8E3BF);

  // ─── Material Theme ───────────────────────────────────────────────────────
  static ThemeData get theme {
    final base = ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryGreen,
        primary: AppColors.primaryGreen,
        secondary: AppColors.darkGreen,
        surface: AppColors.cardWhite,
        brightness: Brightness.light,
      ),
    );

    return base.copyWith(
      textTheme: GoogleFonts.interTextTheme(base.textTheme).copyWith(
        displayLarge: AppTextStyles.displayLarge,
        displayMedium: AppTextStyles.displayMedium,
        headlineLarge: AppTextStyles.headingXl,
        headlineMedium: AppTextStyles.headingLg,
        titleLarge: AppTextStyles.headingMd,
        titleMedium: AppTextStyles.headingSm,
        bodyLarge: AppTextStyles.bodyLg,
        bodyMedium: AppTextStyles.bodyMd,
        bodySmall: AppTextStyles.bodySm,
        labelLarge: AppTextStyles.labelLg,
        labelMedium: AppTextStyles.labelMd,
        labelSmall: AppTextStyles.labelSm,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.darkGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
        ),
        titleTextStyle: AppTextStyles.headingMd.copyWith(color: Colors.white),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryGreen,
          foregroundColor: Colors.white,
          elevation: 0,
          shadowColor: Colors.transparent,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          textStyle: AppTextStyles.buttonLg,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primaryGreen,
          minimumSize: const Size(double.infinity, 52),
          side: const BorderSide(color: AppColors.primaryGreen, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          textStyle: AppTextStyles.buttonLg,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primaryGreen,
          textStyle: AppTextStyles.labelMd,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: const BorderSide(color: AppColors.primaryGreen, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: const BorderSide(color: AppColors.errorIcon),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: const BorderSide(color: AppColors.errorIcon, width: 1.5),
        ),
        hintStyle: AppTextStyles.bodyMd,
        labelStyle: AppTextStyles.labelMd,
      ),
      cardTheme: CardThemeData(
        color: AppColors.cardWhite,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surfaceGrey,
        selectedColor: AppColors.lightGreen,
        labelStyle: AppTextStyles.labelMd,
        side: BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.divider,
        space: 1,
        thickness: 1,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: AppColors.lightGreen,
        labelTextStyle: WidgetStatePropertyAll(
          AppTextStyles.labelSm.copyWith(
            color: AppColors.primaryGreen,
          ),
        ),
        iconTheme: const WidgetStatePropertyAll(
          IconThemeData(color: AppColors.primaryGreen),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.darkGreen,
        contentTextStyle: AppTextStyles.bodyMd.copyWith(color: Colors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
      ),
    );
  }
}

// ─── Premium Agriculture Splash/Onboarding Background (kept for reuse) ──────

class PremiumAgricultureBackground extends StatefulWidget {
  final Widget child;
  final bool includeGlow;

  const PremiumAgricultureBackground({
    super.key,
    required this.child,
    this.includeGlow = true,
  });

  @override
  State<PremiumAgricultureBackground> createState() =>
      _PremiumAgricultureBackgroundState();
}

class _PremiumAgricultureBackgroundState
    extends State<PremiumAgricultureBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF0A2D1B),
            AppColors.darkGreen,
            Color(0xFF0F6C4D),
            Color(0xFF7CC98A),
          ],
        ),
      ),
      child: Stack(
        children: [
          if (widget.includeGlow)
            Positioned(
              top: -80,
              left: 0,
              right: 0,
              child: Align(
                alignment: Alignment.topCenter,
                child: Container(
                  width: 420,
                  height: 420,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppTheme.sunriseGlow.withValues(alpha: 0.95),
                        AppTheme.sunriseGlow.withValues(alpha: 0.25),
                        Colors.transparent,
                      ],
                      radius: 0.7,
                    ),
                  ),
                ),
              ),
            ),
          // Subtle floating geometric elements (replacing emoji particles)
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Stack(
                children: [
                  Positioned(
                    top: size.height * 0.20 +
                        math.sin(_controller.value * 2 * math.pi) * 30,
                    left: size.width * 0.08 +
                        math.cos(_controller.value * 2 * math.pi) * 15,
                    child: _FloatingDot(
                      size: 8,
                      opacity: 0.25 +
                          math.sin(_controller.value * 2 * math.pi) * 0.1,
                    ),
                  ),
                  Positioned(
                    top: size.height * 0.35 -
                        math.cos(_controller.value * 2 * math.pi) * 20,
                    right: size.width * 0.12 +
                        math.sin(_controller.value * 2 * math.pi) * 12,
                    child: _FloatingDot(
                      size: 5,
                      opacity: 0.18 +
                          math.cos(_controller.value * 2 * math.pi) * 0.08,
                    ),
                  ),
                  Positioned(
                    bottom: size.height * 0.30 +
                        math.sin(_controller.value * 2 * math.pi + 1) * 25,
                    left: size.width * 0.25 +
                        math.cos(_controller.value * 2 * math.pi + 1) * 18,
                    child: _FloatingDot(
                      size: 12,
                      opacity: 0.15 +
                          math.sin(_controller.value * 2 * math.pi + 1) *
                              0.07,
                    ),
                  ),
                  Positioned(
                    bottom: size.height * 0.15 -
                        math.cos(_controller.value * 2 * math.pi) * 15,
                    right: size.width * 0.20 +
                        math.sin(_controller.value * 2 * math.pi) * 10,
                    child: _FloatingDot(
                      size: 6,
                      opacity: 0.20,
                    ),
                  ),
                ],
              );
            },
          ),
          Positioned.fill(child: widget.child),
        ],
      ),
    );
  }
}

class _FloatingDot extends StatelessWidget {
  final double size;
  final double opacity;

  const _FloatingDot({required this.size, required this.opacity});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity.clamp(0.0, 1.0),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
        ),
      ),
    );
  }
}
