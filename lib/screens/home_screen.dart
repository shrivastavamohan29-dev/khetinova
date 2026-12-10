import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';
import '../widgets/action_card.dart';
import '../widgets/app_card.dart';
import '../widgets/section_header.dart';
import '../widgets/status_badge.dart';
import 'crop_scanner_screen.dart';
import 'disease_guide_screen.dart';
import 'livestock_screen.dart';
import 'schemes_screen.dart';
import 'sell_crop_screen.dart';
import 'weather_services_screen.dart';

// ─── Home Screen ─────────────────────────────────────────────────────────────

class HomeScreen extends StatefulWidget {
  final ValueChanged<int>? onNavigation;

  const HomeScreen({super.key, this.onNavigation});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.03),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    ));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  // ─── Navigation helpers (all original routes preserved) ──────────────────
  void _navigateToTab(int tab) => widget.onNavigation?.call(tab);

  void _openCropScanner() => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const CropScannerScreen()),
      );

  void _openDiseaseGuide() => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const DiseaseGuideScreen()),
      );

  void _openWeatherServices() => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const WeatherServicesScreen()),
      );

  void _openSellCrop() => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const SellCropScreen()),
      );

  void _openLivestock() => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const LivestockScreen()),
      );

  void _openSchemes() => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const SchemesScreen()),
      );


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundAlt,
      body: SafeArea(
        top: false,
        bottom: false,
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: _HomeAmbientBackground(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 768;
                  return SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1100),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 1. HEADER
                            _HomeHeader(
                              onNotification: _showNotificationSnack,
                              onProfile: () => _navigateToTab(4),
                            ),

                            const SizedBox(height: 20),

                            // 2. HERO SCAN BANNER
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 18),
                              child: _HeroScanBanner(
                                onScan: _openCropScanner,
                                onAskAi: () => _navigateToTab(3),
                              ),
                            ),

                            const SizedBox(height: 24),

                            // 3. QUICK ACTIONS
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 18),
                              child: _QuickActionsSection(
                                isWide: isWide,
                                onScanCrop: _openCropScanner,
                                onAskAi: () => _navigateToTab(3),
                                onMarket: () => _navigateToTab(2),
                                onSchemes: _openSchemes,
                                onLivestock: _openLivestock,
                                onMarketplace: () => _navigateToTab(2),
                              ),
                            ),

                            const SizedBox(height: 26),

                            // 4. MANDI PRICES STRIP
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 18),
                              child: _MandiPricesSection(
                                onViewAll: () => _navigateToTab(2),
                              ),
                            ),

                            const SizedBox(height: 26),

                            // 5. AI CROP DOCTOR BANNER
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 18),
                              child: _AiCropDoctorBanner(onTap: _openCropScanner),
                            ),

                            const SizedBox(height: 26),

                            // 6. FARM SNAPSHOT CARDS
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 18),
                              child: _FarmSnapshotSection(
                                isWide: isWide,
                                onWeather: _openWeatherServices,
                                onDisease: _openDiseaseGuide,
                                onSell: _openSellCrop,
                              ),
                            ),

                            const SizedBox(height: 26),

                            // 7. GOVERNMENT SCHEMES PREVIEW
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 18),
                              child: _SchemesPreviewSection(
                                onViewAll: _openSchemes,
                              ),
                            ),

                            const SizedBox(height: 26),

                            // 8. ASK AI CTA
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 18),
                              child: _AskAiBanner(
                                onTap: () => _navigateToTab(3),
                              ),
                            ),

                            const SizedBox(height: 32),

                            // FOOTER
                            const _HomeFooter(),
                            const SizedBox(height: 32),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showNotificationSnack() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.notifications_active_rounded,
                color: Colors.white, size: 18),
            SizedBox(width: 8),
            Expanded(
              child: Text('Mandi alert: Wheat prices +2.4% today'),
            ),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        backgroundColor: AppColors.darkGreen,
      ),
    );
  }
}

// ─── Ambient Background ───────────────────────────────────────────────────────

class _HomeAmbientBackground extends StatelessWidget {
  final Widget child;
  const _HomeAmbientBackground({required this.child});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFEAF5EC),
            Color(0xFFF3F8F4),
            Color(0xFFE5F2E8),
            Color(0xFFF6FAF7),
          ],
          stops: [0.0, 0.25, 0.55, 1.0],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 280,
            right: -60,
            child: IgnorePointer(
              child: Container(
                width: 380,
                height: 380,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFFFDF9E).withValues(alpha: 0.30),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 900,
            left: -80,
            child: IgnorePointer(
              child: Container(
                width: 400,
                height: 400,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.lightGreen.withValues(alpha: 0.50),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

// ─── Header ──────────────────────────────────────────────────────────────────

class _HomeHeader extends StatelessWidget {
  final VoidCallback onNotification;
  final VoidCallback onProfile;

  const _HomeHeader({
    required this.onNotification,
    required this.onProfile,
  });

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGreen.withValues(alpha: 0.15),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Background image
          Positioned.fill(
            child: Image.asset(
              'assets/images/home_background.jpg',
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.darkGreen, AppColors.primaryGreen],
                  ),
                ),
              ),
            ),
          ),
          // Overlay
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.32),
                    AppColors.darkGreen.withValues(alpha: 0.88),
                  ],
                ),
              ),
            ),
          ),
          // Content
          Padding(
            padding: EdgeInsets.fromLTRB(20, topPadding + 16, 20, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row: location + actions
                Row(
                  children: [
                    const Icon(Icons.location_on_rounded,
                        size: 14, color: Colors.white70),
                    const SizedBox(width: 4),
                    const Text(
                      'Punjab, India',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    // Notification
                    GestureDetector(
                      onTap: onNotification,
                      child: Container(
                        height: 40,
                        width: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: Colors.white.withValues(alpha: 0.2)),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            const Icon(Icons.notifications_outlined,
                                color: Colors.white, size: 20),
                            Positioned(
                              top: 8,
                              right: 8,
                              child: Container(
                                height: 8,
                                width: 8,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFF59E0B),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Profile avatar
                    GestureDetector(
                      onTap: onProfile,
                      child: Container(
                        height: 40,
                        width: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: Colors.white.withValues(alpha: 0.4),
                              width: 1.5),
                        ),
                        child: const Icon(Icons.person_rounded,
                            color: Colors.white, size: 22),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Greeting
                const Text(
                  'Good morning, 🌾',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Rajesh Kumar',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.25)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.wb_sunny_rounded,
                          size: 12, color: Color(0xFFFDE68A)),
                      const SizedBox(width: 5),
                      Text(
                        '32°C · Sunny · Ideal for spray',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Hero Scan Banner ─────────────────────────────────────────────────────────

class _HeroScanBanner extends StatelessWidget {
  final VoidCallback onScan;
  final VoidCallback onAskAi;

  const _HeroScanBanner({required this.onScan, required this.onAskAi});

  @override
  Widget build(BuildContext context) {
    return AppFeatureCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.eco_rounded,
                    color: Colors.white, size: 26),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AI Crop Doctor',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Detect diseases & get instant treatment advice',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: GestureDetector(
                  onTap: onScan,
                  child: Container(
                    height: 46,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.document_scanner_rounded,
                            color: AppColors.primaryGreen, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Scan Crop',
                          style: TextStyle(
                            color: AppColors.primaryGreen,
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: GestureDetector(
                  onTap: onAskAi,
                  child: Container(
                    height: 46,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.3)),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.auto_awesome_rounded,
                            color: Colors.white, size: 18),
                        SizedBox(width: 6),
                        Text(
                          'Ask AI',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Quick Actions ────────────────────────────────────────────────────────────

class _QuickActionsSection extends StatelessWidget {
  final bool isWide;
  final VoidCallback onScanCrop;
  final VoidCallback onAskAi;
  final VoidCallback onMarket;
  final VoidCallback onSchemes;
  final VoidCallback onLivestock;
  final VoidCallback onMarketplace;

  const _QuickActionsSection({
    required this.isWide,
    required this.onScanCrop,
    required this.onAskAi,
    required this.onMarket,
    required this.onSchemes,
    required this.onLivestock,
    required this.onMarketplace,
  });

  @override
  Widget build(BuildContext context) {
    final actions = [
      _ActionItem(
        icon: Icons.document_scanner_rounded,
        label: 'Scan Crop',
        iconBg: const Color(0xFFE6F4F1),
        iconColor: const Color(0xFF0F766E),
        onTap: onScanCrop,
      ),
      _ActionItem(
        icon: Icons.auto_awesome_rounded,
        label: 'Ask AI',
        iconBg: const Color(0xFFF0F4FF),
        iconColor: const Color(0xFF4338CA),
        onTap: onAskAi,
      ),
      _ActionItem(
        icon: Icons.trending_up_rounded,
        label: 'Prices',
        iconBg: const Color(0xFFFFF7ED),
        iconColor: const Color(0xFFEA580C),
        onTap: onMarket,
      ),
      _ActionItem(
        icon: Icons.account_balance_rounded,
        label: 'Schemes',
        iconBg: const Color(0xFFEFF6FF),
        iconColor: const Color(0xFF1D4ED8),
        onTap: onSchemes,
      ),
      _ActionItem(
        icon: Icons.pets_rounded,
        label: 'Livestock',
        iconBg: const Color(0xFFFDF4FF),
        iconColor: const Color(0xFF7C3AED),
        onTap: onLivestock,
      ),
      _ActionItem(
        icon: Icons.storefront_rounded,
        label: 'Shop',
        iconBg: AppColors.lightGreen,
        iconColor: AppColors.primaryGreen,
        onTap: onMarketplace,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Quick Actions'),
        const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: isWide ? 6 : 3,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.0,
          ),
          itemCount: actions.length,
          itemBuilder: (context, i) {
            final a = actions[i];
            return ActionCard(
              icon: a.icon,
              label: a.label,
              iconColor: a.iconColor,
              iconBg: a.iconBg,
              onTap: a.onTap,
            );
          },
        ),
      ],
    );
  }
}

class _ActionItem {
  final IconData icon;
  final String label;
  final Color iconColor;
  final Color iconBg;
  final VoidCallback onTap;

  const _ActionItem({
    required this.icon,
    required this.label,
    required this.iconColor,
    required this.iconBg,
    required this.onTap,
  });
}

// ─── Mandi Prices ────────────────────────────────────────────────────────────

class _MandiPricesSection extends StatelessWidget {
  final VoidCallback onViewAll;

  const _MandiPricesSection({required this.onViewAll});

  @override
  Widget build(BuildContext context) {
    final prices = MockData.marketPrices;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Mandi Prices',
          subtitle: 'Live market rates today',
          actionLabel: 'See All',
          onAction: onViewAll,
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 110,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: prices.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final p = prices[i];
              final isUp = p.trend.startsWith('+');
              return AppCard(
                padding: const EdgeInsets.all(14),
                onTap: onViewAll,
                child: SizedBox(
                  width: 130,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Text(
                            p.crop,
                            style: AppTextStyles.headingSm.copyWith(
                              color: AppColors.textDark,
                              fontSize: 14,
                            ),
                          ),
                          const Spacer(),
                          StatusBadge(
                            label: p.trend,
                            style: isUp
                                ? BadgeStyle.success
                                : BadgeStyle.error,
                            icon: isUp
                                ? Icons.trending_up_rounded
                                : Icons.trending_down_rounded,
                          ),
                        ],
                      ),
                      Text(
                        p.price,
                        style: AppTextStyles.priceLg.copyWith(fontSize: 18),
                      ),
                      Text(
                        p.market,
                        style: AppTextStyles.bodySm,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ─── AI Crop Doctor Banner ────────────────────────────────────────────────────

class _AiCropDoctorBanner extends StatelessWidget {
  final VoidCallback onTap;
  const _AiCropDoctorBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        child: Stack(
          children: [
            SizedBox(
              height: 140,
              width: double.infinity,
              child: Image.asset(
                'assets/images/crop_ai.jpg',
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  color: AppColors.darkGreen,
                ),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      AppColors.darkGreen.withValues(alpha: 0.92),
                      AppColors.darkGreen.withValues(alpha: 0.55),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 18,
              top: 0,
              bottom: 0,
              right: 80,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.warningIcon.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                          color: AppColors.warningIcon.withValues(alpha: 0.4)),
                    ),
                    child: const Text(
                      'AI POWERED',
                      style: TextStyle(
                        color: Color(0xFFFDE68A),
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Detect crop diseases\nin seconds',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'Scan Now →',
                      style: TextStyle(
                        color: AppColors.primaryGreen,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Farm Snapshot Cards ──────────────────────────────────────────────────────

class _FarmSnapshotSection extends StatelessWidget {
  final bool isWide;
  final VoidCallback onWeather;
  final VoidCallback onDisease;
  final VoidCallback onSell;

  const _FarmSnapshotSection({
    required this.isWide,
    required this.onWeather,
    required this.onDisease,
    required this.onSell,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Farm Dashboard',
          subtitle: 'Today\'s snapshot for your farm',
        ),
        const SizedBox(height: 14),
        if (isWide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _WeatherCard(onTap: onWeather)),
              const SizedBox(width: 12),
              Expanded(child: _CropHealthCard(onTap: onDisease)),
              const SizedBox(width: 12),
              Expanded(child: _SellCard(onTap: onSell)),
            ],
          )
        else
          Column(
            children: [
              _WeatherCard(onTap: onWeather),
              const SizedBox(height: 12),
              _CropHealthCard(onTap: onDisease),
              const SizedBox(height: 12),
              _SellCard(onTap: onSell),
            ],
          ),
      ],
    );
  }
}

class _WeatherCard extends StatelessWidget {
  final VoidCallback onTap;
  const _WeatherCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.wb_sunny_rounded,
                    color: Color(0xFFEA580C), size: 22),
              ),
              const SizedBox(width: 10),
              Text('Weather', style: AppTextStyles.headingSm),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            '32°C',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
              height: 1.0,
            ),
          ),
          const SizedBox(height: 4),
          Text('Sunny · Punjab',
              style: AppTextStyles.bodySm),
          const SizedBox(height: 10),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.warningBg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.warningBorder),
            ),
            child: const Text(
              '🌬️ Ideal spray conditions',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.warningText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CropHealthCard extends StatelessWidget {
  final VoidCallback onTap;
  const _CropHealthCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  color: AppColors.lightGreen,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.eco_rounded,
                    color: AppColors.primaryGreen, size: 22),
              ),
              const SizedBox(width: 10),
              Text('Crop Health', style: AppTextStyles.headingSm),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Healthy',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryGreen,
              height: 1.0,
            ),
          ),
          const SizedBox(height: 4),
          Text('No issues detected',
              style: AppTextStyles.bodySm),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: 0.85,
              minHeight: 7,
              backgroundColor: AppColors.lightGreen,
              valueColor: const AlwaysStoppedAnimation(AppColors.primaryGreen),
            ),
          ),
          const SizedBox(height: 4),
          const Text('85% health score',
              style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryGreen)),
        ],
      ),
    );
  }
}

class _SellCard extends StatelessWidget {
  final VoidCallback onTap;
  const _SellCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFFDF4FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.sell_rounded,
                    color: Color(0xFF7C3AED), size: 22),
              ),
              const SizedBox(width: 10),
              Text('Sell Crop', style: AppTextStyles.headingSm),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            '₹2,450/qtl',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
              height: 1.0,
            ),
          ),
          const SizedBox(height: 4),
          Text('Wheat · Ludhiana Mandi',
              style: AppTextStyles.bodySm),
          const SizedBox(height: 10),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.successBg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.successBorder),
            ),
            child: const Text(
              '↑ +2.5% from yesterday',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.trendUp,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Government Schemes Preview ───────────────────────────────────────────────

class _SchemesPreviewSection extends StatelessWidget {
  final VoidCallback onViewAll;
  const _SchemesPreviewSection({required this.onViewAll});

  @override
  Widget build(BuildContext context) {
    final schemes = MockData.schemes.take(2).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Government Schemes',
          subtitle: 'Benefits available for you',
          actionLabel: 'See All',
          onAction: onViewAll,
          leading: const Icon(Icons.account_balance_rounded,
              color: AppColors.primaryGreen, size: 20),
        ),
        const SizedBox(height: 14),
        ...schemes.map((scheme) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                onTap: onViewAll,
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      height: 44,
                      width: 44,
                      decoration: BoxDecoration(
                        color: AppColors.lightGreen,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.account_balance_rounded,
                        color: AppColors.primaryGreen,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            scheme.name,
                            style: AppTextStyles.headingSm,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            scheme.department,
                            style: AppTextStyles.bodySm,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    _schemeStatusBadge(scheme.status),
                  ],
                ),
              ),
            )),
      ],
    );
  }

  Widget _schemeStatusBadge(String status) {
    return switch (status.toLowerCase()) {
      'open' => StatusBadge.open(),
      'active' => StatusBadge.active(),
      'review' => StatusBadge.review(label: 'Review'),
      _ => StatusBadge.closed(label: status),
    };
  }
}

// ─── Ask AI Banner ────────────────────────────────────────────────────────────

class _AskAiBanner extends StatelessWidget {
  final VoidCallback onTap;
  const _AskAiBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1E1B4B), Color(0xFF3730A3)],
          ),
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF3730A3).withValues(alpha: 0.25),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              height: 50,
              width: 50,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.auto_awesome_rounded,
                  color: Color(0xFFC4B5FD), size: 26),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ask AgriNova AI',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'Get instant crop, weather & market advice',
                    style: TextStyle(color: Colors.white60, fontSize: 12),
                  ),
                ],
              ),
            ),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                    color: Colors.white.withValues(alpha: 0.25)),
              ),
              child: const Text(
                'Chat →',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Footer ───────────────────────────────────────────────────────────────────

class _HomeFooter extends StatelessWidget {
  const _HomeFooter();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        children: [
          const Divider(color: AppColors.divider),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.eco_rounded,
                  color: AppColors.primaryGreen, size: 16),
              const SizedBox(width: 6),
              Text(
                'AgriNova · Smart Farming. Smarter Future.',
                style: AppTextStyles.bodySm.copyWith(
                  color: AppColors.textGrey,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'v1.0.0 · For Demo Use Only',
            style: AppTextStyles.bodySm
                .copyWith(color: AppColors.textLight, fontSize: 10),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}