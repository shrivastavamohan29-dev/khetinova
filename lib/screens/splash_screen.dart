import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // Main orchestration controller
  late final AnimationController _masterController;

  // Individual animation controllers
  late final AnimationController _particleController;
  late final AnimationController _progressController;

  // Animations
  late final Animation<double> _bgScale;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _logoGlow;
  late final Animation<double> _textOpacity;
  late final Animation<Offset> _textSlide;
  late final Animation<double> _taglineOpacity;
  late final Animation<double> _bottomOpacity;

  @override
  void initState() {
    super.initState();

    // Set system UI for immersive splash
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));

    // Master timeline: 3.5 seconds total
    _masterController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3500),
    );

    // Particle/background floating animation
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();

    // Progress bar animation
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    );

    // Background subtle zoom (Ken Burns effect)
    _bgScale = Tween<double>(begin: 1.0, end: 1.12).animate(
      CurvedAnimation(
        parent: _masterController,
        curve: const Interval(0.0, 1.0, curve: Curves.easeInOut),
      ),
    );

    // Logo animations
    _logoScale = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _masterController,
        curve: const Interval(0.0, 0.35, curve: Curves.elasticOut),
      ),
    );

    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _masterController,
        curve: const Interval(0.0, 0.25, curve: Curves.easeOutCubic),
      ),
    );

    _logoGlow = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _masterController,
        curve: const Interval(0.2, 0.5, curve: Curves.easeOutCubic),
      ),
    );

    // Text animations
    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _masterController,
        curve: const Interval(0.28, 0.55, curve: Curves.easeOutCubic),
      ),
    );

    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _masterController,
        curve: const Interval(0.28, 0.55, curve: Curves.easeOutCubic),
      ),
    );

    _taglineOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _masterController,
        curve: const Interval(0.42, 0.65, curve: Curves.easeOutCubic),
      ),
    );

    _bottomOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _masterController,
        curve: const Interval(0.55, 0.80, curve: Curves.easeOutCubic),
      ),
    );

    // Start animations
    _masterController.forward();
    _progressController.forward();

    // Navigate after 3.6s
    Timer(const Duration(milliseconds: 3600), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const OnboardingScreen(),
          transitionsBuilder: (_, animation, __, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 500),
        ),
      );
    });
  }

  @override
  void dispose() {
    _masterController.dispose();
    _particleController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.darkGreen,
      body: AnimatedBuilder(
        animation: _masterController,
        builder: (context, child) {
          return Stack(
            children: [
              // ── Background Image with Ken Burns ────────────────────────
              Positioned.fill(
                child: Transform.scale(
                  scale: _bgScale.value,
                  child: Image.asset(
                    'assets/images/splash_background.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        Container(color: AppColors.darkGreen),
                  ),
                ),
              ),

              // ── Dark gradient overlay ───────────────────────────────────
              Positioned.fill(
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x80061810),
                        Color(0xB0061810),
                        Color(0xD5061810),
                      ],
                    ),
                  ),
                ),
              ),

              // ── Radial glow behind logo ─────────────────────────────────
              Positioned(
                top: size.height * 0.25,
                left: 0,
                right: 0,
                child: Opacity(
                  opacity: _logoGlow.value * 0.7,
                  child: Center(
                    child: Container(
                      width: 280,
                      height: 280,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AppColors.primaryGreen.withValues(alpha: 0.35),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // ── Floating particles ──────────────────────────────────────
              AnimatedBuilder(
                animation: _particleController,
                builder: (context, _) {
                  return Stack(
                    children: _buildParticles(size),
                  );
                },
              ),

              // ── Main Content ────────────────────────────────────────────
              SafeArea(
                child: Column(
                  children: [
                    const Spacer(flex: 3),

                    // Logo
                    Opacity(
                      opacity: _logoOpacity.value,
                      child: Transform.scale(
                        scale: _logoScale.value,
                        child: _buildLogo(),
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Brand Name
                    FadeTransition(
                      opacity: _textOpacity,
                      child: SlideTransition(
                        position: _textSlide,
                        child: Column(
                          children: [
                            Text(
                              'AgriNova',
                              style: AppTextStyles.splashTitle,
                            ),
                            const SizedBox(height: 10),
                            Opacity(
                              opacity: _taglineOpacity.value,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.25),
                                  ),
                                  borderRadius: BorderRadius.circular(100),
                                  color: Colors.white.withValues(alpha: 0.08),
                                ),
                                child: Text(
                                  'One Farmer. One App. Complete Farming Support.',
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.onDarkLabel,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const Spacer(flex: 4),

                    // Bottom section: feature pills + progress
                    Opacity(
                      opacity: _bottomOpacity.value,
                      child: _buildBottomSection(),
                    ),

                    const SizedBox(height: 48),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      height: 110,
      width: 110,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0D9E60), AppColors.primaryGreen],
        ),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.25),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryGreen.withValues(alpha: 0.4),
            blurRadius: 40,
            spreadRadius: 4,
            offset: const Offset(0, 16),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Subtle inner highlight
          Positioned(
            top: 12,
            left: 12,
            child: Container(
              width: 40,
              height: 20,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withValues(alpha: 0.25),
                    Colors.transparent,
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          const Icon(
            Icons.eco_rounded,
            size: 56,
            color: Colors.white,
          ),
        ],
      ),
    );
  }

  Widget _buildBottomSection() {
    return Column(
      children: [
        // Feature pills
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _FeaturePill(icon: Icons.agriculture_rounded, label: 'Crop AI'),
            const SizedBox(width: 10),
            _FeaturePill(icon: Icons.storefront_rounded, label: 'Marketplace'),
            const SizedBox(width: 10),
            _FeaturePill(icon: Icons.cloud_rounded, label: 'Weather'),
          ],
        ),

        const SizedBox(height: 28),

        // Loading indicator
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 48),
          child: AnimatedBuilder(
            animation: _progressController,
            builder: (context, _) {
              return Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: _progressController.value,
                      backgroundColor: Colors.white.withValues(alpha: 0.15),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.accentGreen,
                      ),
                      minHeight: 3,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Loading your farm...',
                    style: AppTextStyles.onDarkCaption,
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  List<Widget> _buildParticles(Size size) {
    final particles = <_ParticleData>[
      _ParticleData(x: 0.12, y: 0.15, size: 4, speed: 1.0, phase: 0.0),
      _ParticleData(x: 0.85, y: 0.20, size: 3, speed: 0.8, phase: 0.3),
      _ParticleData(x: 0.25, y: 0.70, size: 6, speed: 1.2, phase: 0.6),
      _ParticleData(x: 0.75, y: 0.60, size: 3, speed: 0.9, phase: 0.9),
      _ParticleData(x: 0.50, y: 0.85, size: 5, speed: 1.1, phase: 1.2),
      _ParticleData(x: 0.90, y: 0.45, size: 4, speed: 0.7, phase: 1.5),
      _ParticleData(x: 0.08, y: 0.55, size: 3, speed: 1.3, phase: 1.8),
      _ParticleData(x: 0.60, y: 0.10, size: 5, speed: 0.6, phase: 2.1),
    ];

    return particles.map((p) {
      final t = _particleController.value;
      final dy = math.sin((t * 2 * math.pi + p.phase) * p.speed) * 18;
      final dx = math.cos((t * 2 * math.pi + p.phase) * p.speed * 0.7) * 10;
      final opacity = (0.15 + math.sin(t * 2 * math.pi + p.phase) * 0.08)
          .clamp(0.05, 0.30);

      return Positioned(
        left: size.width * p.x + dx,
        top: size.height * p.y + dy,
        child: Opacity(
          opacity: opacity,
          child: Container(
            width: p.size,
            height: p.size,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
        ),
      );
    }).toList();
  }
}

class _ParticleData {
  final double x;
  final double y;
  final double size;
  final double speed;
  final double phase;

  const _ParticleData({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.phase,
  });
}

class _FeaturePill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _FeaturePill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.accentGreen, size: 14),
          const SizedBox(width: 5),
          Text(label, style: AppTextStyles.labelSm.copyWith(color: Colors.white)),
        ],
      ),
    );
  }
}
