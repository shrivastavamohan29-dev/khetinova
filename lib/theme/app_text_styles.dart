import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// AgriNova Design System — Typography
/// Uses Inter font for a premium, modern feel.
/// All styles consistent with a professional product.
class AppTextStyles {
  AppTextStyles._();

  // ─── Display ─────────────────────────────────────────────────────────────
  static TextStyle get displayLarge => GoogleFonts.inter(
        fontSize: 36,
        fontWeight: FontWeight.w800,
        color: AppColors.textDark,
        letterSpacing: -0.8,
        height: 1.1,
      );

  static TextStyle get displayMedium => GoogleFonts.inter(
        fontSize: 30,
        fontWeight: FontWeight.w800,
        color: AppColors.textDark,
        letterSpacing: -0.5,
        height: 1.15,
      );

  // ─── Heading ─────────────────────────────────────────────────────────────
  static TextStyle get headingXl => GoogleFonts.inter(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        color: AppColors.textDark,
        letterSpacing: -0.4,
        height: 1.2,
      );

  static TextStyle get headingLg => GoogleFonts.inter(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: AppColors.textDark,
        letterSpacing: -0.3,
        height: 1.25,
      );

  static TextStyle get headingMd => GoogleFonts.inter(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: AppColors.textDark,
        letterSpacing: -0.2,
        height: 1.3,
      );

  static TextStyle get headingSm => GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: AppColors.textDark,
        letterSpacing: -0.1,
        height: 1.35,
      );

  // ─── Body ────────────────────────────────────────────────────────────────
  static TextStyle get bodyLg => GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: AppColors.textDark,
        height: 1.6,
      );

  static TextStyle get bodyMd => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: AppColors.textGrey,
        height: 1.6,
      );

  static TextStyle get bodySm => GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: AppColors.textGrey,
        height: 1.5,
      );

  // ─── Labels & Caps ───────────────────────────────────────────────────────
  static TextStyle get labelLg => GoogleFonts.inter(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: AppColors.textDark,
        height: 1.4,
      );

  static TextStyle get labelMd => GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.textDark,
        height: 1.4,
      );

  static TextStyle get labelSm => GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: AppColors.textGrey,
        height: 1.4,
        letterSpacing: 0.2,
      );

  static TextStyle get capsMd => GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: AppColors.textGrey,
        letterSpacing: 0.9,
        height: 1.3,
      );

  // ─── On-Dark (for cards with dark/green backgrounds) ─────────────────────
  static TextStyle get onDarkDisplay => GoogleFonts.inter(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        color: Colors.white,
        letterSpacing: -0.5,
        height: 1.1,
      );

  static TextStyle get onDarkTitle => GoogleFonts.inter(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        color: Colors.white,
        height: 1.2,
      );

  static TextStyle get onDarkHeading => GoogleFonts.inter(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: Colors.white,
        height: 1.2,
      );

  static TextStyle get onDarkBody => GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: Colors.white70,
        height: 1.5,
      );

  static TextStyle get onDarkLabel => GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: Colors.white70,
        height: 1.4,
      );

  static TextStyle get onDarkCaption => GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: Colors.white60,
        height: 1.4,
      );

  // ─── Price & Numbers ─────────────────────────────────────────────────────
  static TextStyle get priceLg => GoogleFonts.inter(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        color: AppColors.primaryGreen,
        height: 1.1,
        letterSpacing: -0.5,
      );

  static TextStyle get priceMd => GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: AppColors.textDark,
        height: 1.2,
        letterSpacing: -0.2,
      );

  static TextStyle get priceSm => GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: AppColors.textDark,
        height: 1.2,
      );

  // ─── Buttons ─────────────────────────────────────────────────────────────
  static TextStyle get buttonLg => GoogleFonts.inter(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.1,
        height: 1.0,
      );

  static TextStyle get buttonMd => GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.1,
        height: 1.0,
      );

  // ─── Stat / Metric numbers ─────────────────────────────────────────────
  static TextStyle get statXl => GoogleFonts.inter(
        fontSize: 32,
        fontWeight: FontWeight.w800,
        color: AppColors.textDark,
        letterSpacing: -1.0,
        height: 1.0,
      );

  static TextStyle get statLg => GoogleFonts.inter(
        fontSize: 24,
        fontWeight: FontWeight.w800,
        color: AppColors.textDark,
        letterSpacing: -0.5,
        height: 1.0,
      );

  // ─── Splash / Onboarding ─────────────────────────────────────────────────
  static TextStyle get splashTitle => GoogleFonts.inter(
        fontSize: 38,
        fontWeight: FontWeight.w900,
        color: Colors.white,
        letterSpacing: -1.0,
        height: 1.05,
      );

  static TextStyle get splashSubtitle => GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: Colors.white,
        height: 1.5,
        letterSpacing: 0.1,
      );

  static TextStyle get onboardingTitle => GoogleFonts.inter(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        color: AppColors.textDark,
        letterSpacing: -0.5,
        height: 1.2,
      );

  static TextStyle get onboardingBody => GoogleFonts.inter(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: AppColors.textGrey,
        height: 1.65,
      );
}
