import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

enum BadgeStyle { success, warning, error, info, neutral, primary }

/// Colored status badge / chip.
class StatusBadge extends StatelessWidget {
  final String label;
  final BadgeStyle style;
  final IconData? icon;

  const StatusBadge({
    super.key,
    required this.label,
    this.style = BadgeStyle.neutral,
    this.icon,
  });

  factory StatusBadge.open({String label = 'Open'}) =>
      StatusBadge(label: label, style: BadgeStyle.success, icon: Icons.lock_open_rounded);

  factory StatusBadge.active({String label = 'Active'}) =>
      StatusBadge(label: label, style: BadgeStyle.info, icon: Icons.check_circle_rounded);

  factory StatusBadge.review({String label = 'Under Review'}) =>
      StatusBadge(label: label, style: BadgeStyle.warning, icon: Icons.hourglass_top_rounded);

  factory StatusBadge.closed({String label = 'Closed'}) =>
      StatusBadge(label: label, style: BadgeStyle.neutral);

  factory StatusBadge.eligible() =>
      const StatusBadge(label: 'Eligible', style: BadgeStyle.success);

  factory StatusBadge.trendUp(String text) =>
      StatusBadge(label: text, style: BadgeStyle.success, icon: Icons.trending_up_rounded);

  factory StatusBadge.trendDown(String text) =>
      StatusBadge(label: text, style: BadgeStyle.error, icon: Icons.trending_down_rounded);

  (Color bg, Color text, Color border) get _colors => switch (style) {
        BadgeStyle.success => (
            AppColors.statusOpenBg,
            AppColors.statusOpenText,
            AppColors.successBorder,
          ),
        BadgeStyle.info => (
            AppColors.statusActiveBg,
            AppColors.statusActiveText,
            AppColors.infoBorder,
          ),
        BadgeStyle.warning => (
            AppColors.statusReviewBg,
            AppColors.statusReviewText,
            AppColors.warningBorder,
          ),
        BadgeStyle.error => (
            AppColors.errorBg,
            AppColors.errorText,
            AppColors.errorBorder,
          ),
        BadgeStyle.primary => (
            AppColors.lightGreen,
            AppColors.primaryGreen,
            AppColors.border,
          ),
        BadgeStyle.neutral => (
            AppColors.statusClosedBg,
            AppColors.statusClosedText,
            AppColors.border,
          ),
      };

  @override
  Widget build(BuildContext context) {
    final (bg, textColor, borderColor) = _colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: textColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: AppTextStyles.labelSm.copyWith(
              color: textColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
