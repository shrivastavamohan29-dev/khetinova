import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';

/// Pulsing AI Action Button — used as the primary AI CTA.
/// Has a breathing glow animation to feel alive.
class AIActionButton extends StatefulWidget {
  final String label;
  final String? sublabel;
  final VoidCallback? onPressed;
  final IconData icon;

  const AIActionButton({
    super.key,
    required this.label,
    this.sublabel,
    this.onPressed,
    this.icon = Icons.auto_awesome_rounded,
  });

  @override
  State<AIActionButton> createState() => _AIActionButtonState();
}

class _AIActionButtonState extends State<AIActionButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _pulseAnim;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.04).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onPressed?.call();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: AnimatedBuilder(
          animation: _pulseAnim,
          builder: (context, child) {
            return Transform.scale(
              scale: _pressed ? 1.0 : _pulseAnim.value,
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.base),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
                  ),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF6366F1).withValues(
                        alpha: 0.3 + _pulseAnim.value * 0.1,
                      ),
                      blurRadius: 20 + _pulseAnim.value * 8,
                      offset: const Offset(0, 8),
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: child,
              ),
            );
          },
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Icon(
                  widget.icon,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.label,
                      style: AppTextStyles.onDarkHeading,
                    ),
                    if (widget.sublabel != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        widget.sublabel!,
                        style: AppTextStyles.onDarkBody,
                      ),
                    ],
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Ask AI',
                      style: AppTextStyles.buttonMd.copyWith(color: Colors.white),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.arrow_forward_rounded,
                        color: Colors.white, size: 14),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Animated scan ring — used in crop scanner screen.
class ScanAnimationWidget extends StatefulWidget {
  final bool active;
  final Color color;
  final double size;

  const ScanAnimationWidget({
    super.key,
    this.active = true,
    this.color = AppColors.primaryGreen,
    this.size = 240,
  });

  @override
  State<ScanAnimationWidget> createState() => _ScanAnimationWidgetState();
}

class _ScanAnimationWidgetState extends State<ScanAnimationWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scanLineAnim;
  late final Animation<double> _ringPulseAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _scanLineAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _ringPulseAnim = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    if (widget.active) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(ScanAnimationWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!widget.active) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: CustomPaint(
            painter: _ScanPainter(
              scanProgress: _scanLineAnim.value,
              ringPulse: _ringPulseAnim.value,
              color: widget.color,
              active: widget.active,
            ),
          ),
        );
      },
    );
  }
}

class _ScanPainter extends CustomPainter {
  final double scanProgress;
  final double ringPulse;
  final Color color;
  final bool active;

  _ScanPainter({
    required this.scanProgress,
    required this.ringPulse,
    required this.color,
    required this.active,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Outer ring
    final ringPaint = Paint()
      ..color = color.withValues(alpha: 0.3 * ringPulse)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawCircle(center, radius - 2, ringPaint);

    // Corner brackets
    final bracketPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    final bracketSize = size.width * 0.12;
    final inset = 8.0;

    // Top-left
    canvas.drawLine(Offset(inset, inset + bracketSize), Offset(inset, inset), bracketPaint);
    canvas.drawLine(Offset(inset, inset), Offset(inset + bracketSize, inset), bracketPaint);

    // Top-right
    canvas.drawLine(Offset(size.width - inset - bracketSize, inset),
        Offset(size.width - inset, inset), bracketPaint);
    canvas.drawLine(Offset(size.width - inset, inset),
        Offset(size.width - inset, inset + bracketSize), bracketPaint);

    // Bottom-left
    canvas.drawLine(Offset(inset, size.height - inset - bracketSize),
        Offset(inset, size.height - inset), bracketPaint);
    canvas.drawLine(Offset(inset, size.height - inset),
        Offset(inset + bracketSize, size.height - inset), bracketPaint);

    // Bottom-right
    canvas.drawLine(Offset(size.width - inset - bracketSize, size.height - inset),
        Offset(size.width - inset, size.height - inset), bracketPaint);
    canvas.drawLine(Offset(size.width - inset, size.height - inset - bracketSize),
        Offset(size.width - inset, size.height - inset), bracketPaint);

    // Scan line
    if (active) {
      final scanY = inset + (size.height - inset * 2) * scanProgress;

      final scanGradient = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Colors.transparent,
          color.withValues(alpha: 0.8),
          color,
          color.withValues(alpha: 0.8),
          Colors.transparent,
        ],
      );

      final scanPaint = Paint()
        ..shader = scanGradient.createShader(
          Rect.fromLTWH(0, scanY - 1, size.width, 2),
        )
        ..strokeWidth = 2.5;

      canvas.drawLine(Offset(inset, scanY), Offset(size.width - inset, scanY), scanPaint);

      // Glow below scan line
      final glowPaint = Paint()
        ..color = color.withValues(alpha: 0.06)
        ..style = PaintingStyle.fill;

      canvas.drawRect(
        Rect.fromLTWH(inset, scanY, size.width - inset * 2, 20),
        glowPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_ScanPainter old) =>
      old.scanProgress != scanProgress ||
      old.ringPulse != ringPulse ||
      old.active != active;
}

/// Info banner — contextual alert/info strip.
class InfoBanner extends StatelessWidget {
  final String message;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? textColor;
  final Color? iconColor;
  final VoidCallback? onDismiss;
  final VoidCallback? onAction;
  final String? actionLabel;

  const InfoBanner({
    super.key,
    required this.message,
    this.icon,
    this.backgroundColor,
    this.textColor,
    this.iconColor,
    this.onDismiss,
    this.onAction,
    this.actionLabel,
  });

  factory InfoBanner.warning({
    required String message,
    VoidCallback? onAction,
    String? actionLabel,
    VoidCallback? onDismiss,
  }) =>
      InfoBanner(
        message: message,
        icon: Icons.warning_rounded,
        backgroundColor: AppColors.warningBg,
        textColor: AppColors.warningText,
        iconColor: AppColors.warningIcon,
        onAction: onAction,
        actionLabel: actionLabel,
        onDismiss: onDismiss,
      );

  factory InfoBanner.info({
    required String message,
    VoidCallback? onAction,
    String? actionLabel,
    VoidCallback? onDismiss,
  }) =>
      InfoBanner(
        message: message,
        icon: Icons.info_rounded,
        backgroundColor: AppColors.infoBg,
        textColor: AppColors.infoText,
        iconColor: AppColors.infoIcon,
        onAction: onAction,
        actionLabel: actionLabel,
        onDismiss: onDismiss,
      );

  factory InfoBanner.success({
    required String message,
    VoidCallback? onAction,
    String? actionLabel,
    VoidCallback? onDismiss,
  }) =>
      InfoBanner(
        message: message,
        icon: Icons.check_circle_rounded,
        backgroundColor: AppColors.successBg,
        textColor: AppColors.successText,
        iconColor: AppColors.trendUp,
        onAction: onAction,
        actionLabel: actionLabel,
        onDismiss: onDismiss,
      );

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? AppColors.lightGreen;
    final tc = textColor ?? AppColors.textDark;
    final ic = iconColor ?? AppColors.primaryGreen;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.base,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(
          color: tc.withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, color: ic, size: 18),
            const SizedBox(width: AppSpacing.sm),
          ],
          Expanded(
            child: Text(message,
                style: AppTextStyles.labelMd.copyWith(color: tc)),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(width: AppSpacing.sm),
            GestureDetector(
              onTap: onAction,
              child: Text(
                actionLabel!,
                style: AppTextStyles.labelMd.copyWith(
                  color: tc,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
          if (onDismiss != null) ...[
            const SizedBox(width: AppSpacing.sm),
            GestureDetector(
              onTap: onDismiss,
              child: Icon(Icons.close_rounded, color: tc, size: 16),
            ),
          ],
        ],
      ),
    );
  }
}

/// Farm stat card — compact metric display.
class FarmStatCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color? iconColor;
  final Color? iconBg;
  final String? trend;
  final bool isPositiveTrend;

  const FarmStatCard({
    super.key,
    required this.value,
    required this.label,
    required this.icon,
    this.iconColor,
    this.iconBg,
    this.trend,
    this.isPositiveTrend = true,
  });

  @override
  Widget build(BuildContext context) {
    final ic = iconColor ?? AppColors.primaryGreen;
    final ib = iconBg ?? AppColors.lightGreen;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.base),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.borderCard),
        boxShadow: [AppColors.shadowSm],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: ib,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
            child: Icon(icon, color: ic, size: 20),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(value, style: AppTextStyles.statLg),
          const SizedBox(height: 2),
          Text(label, style: AppTextStyles.bodySm),
          if (trend != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isPositiveTrend
                      ? Icons.trending_up_rounded
                      : Icons.trending_down_rounded,
                  size: 12,
                  color: isPositiveTrend
                      ? AppColors.trendUp
                      : AppColors.trendDown,
                ),
                const SizedBox(width: 3),
                Text(
                  trend!,
                  style: AppTextStyles.labelSm.copyWith(
                    color: isPositiveTrend
                        ? AppColors.trendUp
                        : AppColors.trendDown,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Market price card — horizontal strip card for mandi prices.
class MarketPriceCard extends StatelessWidget {
  final String crop;
  final String price;
  final String trend;
  final String market;
  final bool isPositive;
  final VoidCallback? onTap;

  const MarketPriceCard({
    super.key,
    required this.crop,
    required this.price,
    required this.trend,
    required this.market,
    this.isPositive = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final trendColor = isPositive ? AppColors.trendUp : AppColors.trendDown;
    final trendBg = isPositive ? AppColors.trendUpBg : AppColors.trendDownBg;
    final trendIcon =
        isPositive ? Icons.trending_up_rounded : Icons.trending_down_rounded;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 150,
        padding: const EdgeInsets.all(AppSpacing.base),
        decoration: BoxDecoration(
          color: AppColors.cardWhite,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(color: AppColors.borderCard),
          boxShadow: [AppColors.shadowSm],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    crop,
                    style: AppTextStyles.labelLg,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    color: trendBg,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(trendIcon, size: 10, color: trendColor),
                      const SizedBox(width: 2),
                      Text(
                        trend,
                        style: AppTextStyles.labelSm.copyWith(color: trendColor),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(price, style: AppTextStyles.priceMd),
            const SizedBox(height: 2),
            Text(
              market,
              style: AppTextStyles.bodySm,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

/// Mini weather card for dashboard.
class WeatherMiniCard extends StatelessWidget {
  final String temperature;
  final String condition;
  final String humidity;
  final String wind;
  final VoidCallback? onTap;

  const WeatherMiniCard({
    super.key,
    required this.temperature,
    required this.condition,
    required this.humidity,
    required this.wind,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.base),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1E3A5F), Color(0xFF2563EB)],
          ),
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF2563EB).withValues(alpha: 0.25),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(temperature,
                        style: AppTextStyles.statLg
                            .copyWith(color: Colors.white, letterSpacing: -1)),
                    const SizedBox(height: 2),
                    Text(condition, style: AppTextStyles.onDarkBody),
                  ],
                ),
                const Icon(Icons.wb_sunny_rounded,
                    color: Color(0xFFFDE68A), size: 40),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                _WeatherStat(
                  icon: Icons.water_drop_rounded,
                  label: humidity,
                ),
                const SizedBox(width: AppSpacing.base),
                _WeatherStat(
                  icon: Icons.air_rounded,
                  label: wind,
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Details',
                        style:
                            AppTextStyles.labelSm.copyWith(color: Colors.white),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.arrow_forward_ios_rounded,
                          color: Colors.white, size: 10),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _WeatherStat extends StatelessWidget {
  final IconData icon;
  final String label;

  const _WeatherStat({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white70, size: 14),
        const SizedBox(width: 4),
        Text(label, style: AppTextStyles.onDarkCaption),
      ],
    );
  }
}

/// Success animation widget — shows a checkmark animation on success.
class SuccessAnimationWidget extends StatefulWidget {
  final Color color;
  final double size;

  const SuccessAnimationWidget({
    super.key,
    this.color = AppColors.primaryGreen,
    this.size = 80,
  });

  @override
  State<SuccessAnimationWidget> createState() => _SuccessAnimationWidgetState();
}

class _SuccessAnimationWidgetState extends State<SuccessAnimationWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _circleAnim;
  late final Animation<double> _checkAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _circleAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOutBack),
      ),
    );

    _checkAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.4, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: CustomPaint(
            painter: _SuccessPainter(
              circleProgress: _circleAnim.value,
              checkProgress: _checkAnim.value,
              color: widget.color,
            ),
          ),
        );
      },
    );
  }
}

class _SuccessPainter extends CustomPainter {
  final double circleProgress;
  final double checkProgress;
  final Color color;

  _SuccessPainter({
    required this.circleProgress,
    required this.checkProgress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 * circleProgress;

    // Background circle
    final bgPaint = Paint()..color = color.withValues(alpha: 0.1);
    canvas.drawCircle(center, size.width / 2, bgPaint);

    // Animated circle stroke
    final circlePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;
    canvas.drawCircle(center, radius.clamp(0, size.width / 2 - 2), circlePaint);

    // Checkmark
    if (checkProgress > 0 && circleProgress > 0.5) {
      final checkPaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      final path = Path();
      final s = size.width;
      final p1 = Offset(s * 0.28, s * 0.50);
      final p2 = Offset(s * 0.44, s * 0.66);
      final p3 = Offset(s * 0.72, s * 0.36);

      // Animate the path drawing
      if (checkProgress < 0.5) {
        final t = checkProgress / 0.5;
        path.moveTo(p1.dx, p1.dy);
        path.lineTo(
          p1.dx + (p2.dx - p1.dx) * t,
          p1.dy + (p2.dy - p1.dy) * t,
        );
      } else {
        final t = (checkProgress - 0.5) / 0.5;
        path.moveTo(p1.dx, p1.dy);
        path.lineTo(p2.dx, p2.dy);
        path.lineTo(
          p2.dx + (p3.dx - p2.dx) * t,
          p2.dy + (p3.dy - p2.dy) * t,
        );
      }

      canvas.drawPath(path, checkPaint);
    }
  }

  @override
  bool shouldRepaint(_SuccessPainter old) =>
      old.circleProgress != circleProgress || old.checkProgress != checkProgress;
}
