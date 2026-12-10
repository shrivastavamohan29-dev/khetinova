import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';
import '../widgets/agrinova_button.dart';
import 'portal_select_screen.dart';

/// Premium 3-page onboarding with unique visuals per page.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  late final AnimationController _decorController;
  int _currentPage = 0;

  static const _pages = [
    _PageData(
      image: 'assets/images/smart_farming.jpg',
      badge: 'SMART FARMING',
      badgeIcon: Icons.agriculture_rounded,
      title: 'Know Your Crop,\nInside Out',
      description:
          'Use AI-powered plant analysis to understand your crop health, identify diseases early, and take action before yield is lost.',
      featureChips: ['AI Disease Scan', 'Crop Health Monitor', 'Field Reports'],
      primaryColor: Color(0xFF087443),
      accentColor: Color(0xFF12C26A),
      imageAsset: 'assets/images/smart_farming.jpg',
    ),
    _PageData(
      image: 'assets/images/ai_farmer.jpg',
      badge: 'AI INTELLIGENCE',
      badgeIcon: Icons.auto_awesome_rounded,
      title: 'Your Personal\nAgriculture Expert',
      description:
          'Ask anything — from crop disease remedies to mandi prices to weather advice. AgriNova AI is available 24/7 in your language.',
      featureChips: ['24/7 AI Chat', 'Mandi Insights', 'Expert Guidance'],
      primaryColor: Color(0xFF4F46E5),
      accentColor: Color(0xFF818CF8),
      imageAsset: 'assets/images/ai_farmer.jpg',
    ),
    _PageData(
      image: 'assets/images/grain_market.jpg',
      badge: 'COMPLETE ECOSYSTEM',
      badgeIcon: Icons.dashboard_rounded,
      title: 'One App for\nEvery Need',
      description:
          'Buy seeds & tools, sell crops directly, track government schemes, connect with experts, and grow your farming business.',
      featureChips: ['Buy & Sell', 'Govt Schemes', 'Expert Connect'],
      primaryColor: Color(0xFF0D9488),
      accentColor: Color(0xFF2DD4BF),
      imageAsset: 'assets/images/grain_market.jpg',
    ),
  ];

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ));

    _decorController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _decorController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _goToPortal();
    }
  }

  void _goToPortal() {
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const PortalSelectScreen(),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.05, 0),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Page view
          PageView.builder(
            controller: _pageController,
            itemCount: _pages.length,
            onPageChanged: (i) => setState(() => _currentPage = i),
            itemBuilder: (context, index) =>
                _OnboardingPage(page: _pages[index], decorController: _decorController),
          ),

          // Fixed header
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: Row(
                children: [
                  // Logo
                  Container(
                    height: 38,
                    width: 38,
                    decoration: BoxDecoration(
                      color: AppColors.lightGreen,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.eco_rounded,
                        color: AppColors.primaryGreen, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'AgriNova',
                    style: AppTextStyles.headingMd
                        .copyWith(color: AppColors.darkGreen),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: _goToPortal,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      backgroundColor: AppColors.lightGreen,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                      ),
                    ),
                    child: Text(
                      'Skip',
                      style: AppTextStyles.labelMd
                          .copyWith(color: AppColors.primaryGreen),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Fixed bottom controls
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Page indicator
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _pages.length,
                        (index) {
                          final isActive = _currentPage == index;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOutCubic,
                            width: isActive ? 32 : 8,
                            height: 8,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(
                              color: isActive
                                  ? _pages[_currentPage].primaryColor
                                  : const Color(0xFFCCD8CC),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 22),

                    // CTA Button
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: GradientButton(
                        key: ValueKey(_currentPage),
                        label: _currentPage == _pages.length - 1
                            ? 'Get Started'
                            : 'Continue',
                        icon: _currentPage == _pages.length - 1
                            ? Icons.rocket_launch_rounded
                            : Icons.arrow_forward_rounded,
                        colors: [
                          _pages[_currentPage].primaryColor,
                          _pages[_currentPage].accentColor,
                        ],
                        onPressed: _nextPage,
                        height: 54,
                        borderRadius: AppSpacing.radiusLg,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Single onboarding page widget.
class _OnboardingPage extends StatefulWidget {
  final _PageData page;
  final AnimationController decorController;

  const _OnboardingPage({
    required this.page,
    required this.decorController,
  });

  @override
  State<_OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<_OnboardingPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final Animation<double> _cardScale;
  late final Animation<double> _textOpacity;
  late final Animation<Offset> _textSlide;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _cardScale = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(parent: _entranceController, curve: Curves.easeOutCubic),
    );

    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.3, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.3, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    _entranceController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Image section ──────────────────────────────────────────────────
        Expanded(
          flex: 55,
          child: ScaleTransition(
            scale: _cardScale,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 80, 20, 0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(32),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Background image
                    Image.asset(
                      widget.page.imageAsset,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              widget.page.primaryColor.withValues(alpha: 0.8),
                              widget.page.accentColor,
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Gradient overlay
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.05),
                            widget.page.primaryColor.withValues(alpha: 0.40),
                          ],
                        ),
                      ),
                    ),

                    // Animated decorative element
                    Positioned(
                      top: 20,
                      right: 20,
                      child: AnimatedBuilder(
                        animation: widget.decorController,
                        builder: (context, _) {
                          final rotation = widget.decorController.value * 2 * math.pi;
                          return Transform.rotate(
                            angle: rotation * 0.3,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 7),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.92),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: widget.page.primaryColor
                                        .withValues(alpha: 0.2),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    widget.page.badgeIcon,
                                    size: 14,
                                    color: widget.page.primaryColor,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    widget.page.badge,
                                    style: AppTextStyles.capsMd.copyWith(
                                      color: widget.page.primaryColor,
                                      fontSize: 9,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    // Feature chips row (bottom of image card)
                    Positioned(
                      bottom: 16,
                      left: 16,
                      right: 16,
                      child: Row(
                        children: widget.page.featureChips.map((chip) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.85),
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(
                                chip,
                                style: AppTextStyles.labelSm.copyWith(
                                  color: widget.page.primaryColor,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        const SizedBox(height: 28),

        // ── Text section ────────────────────────────────────────────────────
        Expanded(
          flex: 30,
          child: FadeTransition(
            opacity: _textOpacity,
            child: SlideTransition(
              position: _textSlide,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.page.title,
                      style: AppTextStyles.onboardingTitle,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.page.description,
                      style: AppTextStyles.onboardingBody,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // Space for bottom controls (gradient buttons)
        const SizedBox(height: 120),
      ],
    );
  }
}

class _PageData {
  final String image;
  final String badge;
  final IconData badgeIcon;
  final String title;
  final String description;
  final List<String> featureChips;
  final Color primaryColor;
  final Color accentColor;
  final String imageAsset;

  const _PageData({
    required this.image,
    required this.badge,
    required this.badgeIcon,
    required this.title,
    required this.description,
    required this.featureChips,
    required this.primaryColor,
    required this.accentColor,
    required this.imageAsset,
  });
}