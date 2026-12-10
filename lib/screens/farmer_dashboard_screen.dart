import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../data/mock_data.dart';
import '../widgets/app_card.dart';
import '../widgets/section_header.dart';
import '../widgets/status_badge.dart';
import 'ai_assistant_screen.dart';
import 'crop_scanner_screen.dart';
import 'disease_guide_screen.dart';
import 'education_screen.dart';
import 'government_services_screen.dart';
import 'livestock_screen.dart';
import 'marketplace_screen.dart';
import 'pest_guide_screen.dart';
import 'schemes_screen.dart';
import 'sell_crop_screen.dart';
import 'weather_services_screen.dart';

class FarmerDashboardScreen extends StatefulWidget {
  final String farmerName;
  final VoidCallback? onNavigateToAI;
  final VoidCallback? onNavigateToMarket;
  final VoidCallback? onNavigateToProfile;

  const FarmerDashboardScreen({
    super.key,
    this.farmerName = 'Farmer',
    this.onNavigateToAI,
    this.onNavigateToMarket,
    this.onNavigateToProfile,
  });

  @override
  State<FarmerDashboardScreen> createState() => _FarmerDashboardScreenState();
}

class _FarmerDashboardScreenState extends State<FarmerDashboardScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.03), end: Offset.zero)
        .animate(CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good Morning';
    if (h < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  void _go(Widget screen) => Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundAlt,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SlideTransition(
          position: _slideAnim,
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── A. HEADER ────────────────────────────────────────────
                  _DashHeader(
                    greeting: _greeting,
                    name: widget.farmerName,
                    onNotification: () => _showSnack('No new alerts right now.'),
                    onProfile: widget.onNavigateToProfile ?? () {},
                  ),

                  const SizedBox(height: 18),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── B. FARM OVERVIEW ─────────────────────────────
                        _FarmOverviewRow(),

                        const SizedBox(height: 24),

                        // ── C. TODAY'S PRIORITIES ────────────────────────
                        const SectionHeader(
                          title: "Today's Priorities",
                          subtitle: 'Actionable farm tasks for the day',
                        ),
                        const SizedBox(height: 12),
                        _TodayPriorities(onScan: () => _go(const CropScannerScreen())),

                        const SizedBox(height: 24),

                        // ── D. AGRINOVA AI ───────────────────────────────
                        _AiCTACard(
                          onAskAI: widget.onNavigateToAI ??
                              () => _go(const AiAssistantScreen()),
                        ),

                        const SizedBox(height: 24),

                        // ── E. FARM TOOLS ────────────────────────────────
                        const SectionHeader(title: 'Farm Tools', subtitle: 'Quick access to all field tools'),
                        const SizedBox(height: 12),
                        _FarmToolsGrid(
                          onScan: () => _go(const CropScannerScreen()),
                          onDisease: () => _go(const DiseaseGuideScreen()),
                          onPest: () => _go(const PestGuideScreen()),
                          onLivestock: () => _go(const LivestockScreen()),
                          onSell: () => _go(const SellCropScreen()),
                          onWeather: () => _go(const WeatherServicesScreen()),
                        ),

                        const SizedBox(height: 24),

                        // ── F. AGRICULTURE STORE ─────────────────────────
                        const SectionHeader(
                          title: 'Agri Store',
                          subtitle: 'Seeds, fertilizers, tools & more',
                        ),
                        const SizedBox(height: 12),
                        _AgriStoreSection(
                          onViewStore: widget.onNavigateToMarket ??
                              () => _go(const MarketplaceScreen()),
                        ),

                        const SizedBox(height: 24),

                        // ── G. MARKET INTELLIGENCE ───────────────────────
                        SectionHeader(
                          title: 'Market Prices',
                          subtitle: 'Live APMC mandi rates',
                          actionLabel: 'View All',
                          onAction: widget.onNavigateToMarket ??
                              () => _go(const MarketplaceScreen()),
                        ),
                        const SizedBox(height: 12),
                        _MandiPricesStrip(
                          onTap: widget.onNavigateToMarket ?? () => _go(const MarketplaceScreen()),
                        ),

                        const SizedBox(height: 24),

                        // ── H. WEATHER ───────────────────────────────────
                        _WeatherCard(onTap: () => _go(const WeatherServicesScreen())),

                        const SizedBox(height: 24),

                        // ── I. EDUCATION ─────────────────────────────────
                        SectionHeader(
                          title: 'Learn for Your Crop',
                          subtitle: 'Guides, videos & courses',
                          actionLabel: 'Explore',
                          onAction: () => _go(const EducationScreen()),
                        ),
                        const SizedBox(height: 12),
                        _EducationQuickRow(onTap: () => _go(const EducationScreen())),

                        const SizedBox(height: 24),

                        // ── J. GOVERNMENT SUPPORT ─────────────────────────
                        SectionHeader(
                          title: 'Government Support',
                          subtitle: 'Schemes, subsidies & officer assistance',
                          actionLabel: 'View',
                          onAction: () => _go(const GovernmentServicesScreen()),
                        ),
                        const SizedBox(height: 12),
                        _GovtSupportRow(
                          onSchemes: () => _go(const SchemesScreen()),
                          onGovtServices: () => _go(const GovernmentServicesScreen()),
                        ),

                        const SizedBox(height: 24),

                        // ── K. EXPERT SUPPORT ────────────────────────────
                        _ExpertSupportCard(
                          onConnect: () =>
                              _showSnack('Expert connect coming soon.'),
                        ),

                        const SizedBox(height: 80),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),

      // ── L. QUICK ACTION FAB ──────────────────────────────────────────────
      floatingActionButton: _QuickActionFab(
        onAddFarm: () => _showSnack('Add Farm — coming soon'),
        onAddCrop: () => _showSnack('Add Crop — coming soon'),
        onAddTask: () => _showSnack('Add Task — coming soon'),
        onScan: () => _go(const CropScannerScreen()),
        onAskAI: widget.onNavigateToAI ?? () => _go(const AiAssistantScreen()),
      ),
    );
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.darkGreen,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

// ============================================================================
// A. HEADER
// ============================================================================
class _DashHeader extends StatelessWidget {
  final String greeting;
  final String name;
  final VoidCallback onNotification;
  final VoidCallback onProfile;

  const _DashHeader({
    required this.greeting,
    required this.name,
    required this.onNotification,
    required this.onProfile,
  });

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGreen.withValues(alpha: 0.18),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/farm_sunrise.jpg',
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  Container(color: AppColors.darkGreen),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.35),
                    AppColors.darkGreen.withValues(alpha: 0.90),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20, top + 16, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.location_on_rounded, size: 14, color: Colors.white70),
                    const SizedBox(width: 4),
                    const Text('Punjab, India',
                        style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500)),
                    const Spacer(),
                    _HeaderIcon(icon: Icons.notifications_outlined, onTap: onNotification, badge: true),
                    const SizedBox(width: 10),
                    _HeaderIcon(icon: Icons.person_rounded, onTap: onProfile),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  '$greeting 🌾',
                  style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 4),
                Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.wb_sunny_rounded, size: 12, color: Color(0xFFFDE68A)),
                      SizedBox(width: 5),
                      Text(
                        '32°C · Partly Cloudy · Good for irrigation',
                        style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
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

class _HeaderIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool badge;

  const _HeaderIcon({required this.icon, required this.onTap, this.badge = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          if (badge)
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                height: 8,
                width: 8,
                decoration: const BoxDecoration(color: Color(0xFFF59E0B), shape: BoxShape.circle),
              ),
            ),
        ],
      ),
    );
  }
}

// ============================================================================
// B. FARM OVERVIEW
// ============================================================================
class _FarmOverviewRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _OverviewTile(icon: Icons.crop_square_rounded, iconColor: AppColors.primaryGreen, label: 'Farm Area', value: '4.5 ac')),
        const SizedBox(width: 10),
        Expanded(child: _OverviewTile(icon: Icons.grass_rounded, iconColor: const Color(0xFF0D9488), label: 'Active Crops', value: '3')),
        const SizedBox(width: 10),
        Expanded(child: _OverviewTile(icon: Icons.health_and_safety_rounded, iconColor: const Color(0xFF7C3AED), label: 'Crop Health', value: 'Good')),
        const SizedBox(width: 10),
        Expanded(child: _OverviewTile(icon: Icons.water_drop_outlined, iconColor: const Color(0xFF1D4ED8), label: 'Soil', value: 'Optimal')),
      ],
    );
  }
}

class _OverviewTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  const _OverviewTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [AppColors.shadowSm],
      ),
      child: Column(
        children: [
          Container(
            height: 36,
            width: 36,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(height: 6),
          Text(value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.textDark)),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(fontSize: 9, color: AppColors.textGrey, fontWeight: FontWeight.w600),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

// ============================================================================
// C. TODAY'S PRIORITIES
// ============================================================================
class _TodayPriorities extends StatelessWidget {
  final VoidCallback onScan;

  const _TodayPriorities({required this.onScan});

  @override
  Widget build(BuildContext context) {
    final items = [
      _PriorityItem(
        icon: Icons.water_drop_rounded,
        iconColor: const Color(0xFF0369A1),
        bg: const Color(0xFFEFF6FF),
        title: 'Irrigation Due',
        desc: 'Field 2 (Wheat) — soil moisture low',
        status: 'Today',
        statusStyle: BadgeStyle.warning,
      ),
      _PriorityItem(
        icon: Icons.bug_report_rounded,
        iconColor: const Color(0xFFDC2626),
        bg: const Color(0xFFFEF2F2),
        title: 'Disease Alert',
        desc: 'Brown rust spotted — Scan your wheat',
        status: 'Action',
        statusStyle: BadgeStyle.error,
        onAction: onScan,
        actionLabel: 'Scan Now',
      ),
      _PriorityItem(
        icon: Icons.thermostat_rounded,
        iconColor: const Color(0xFFD97706),
        bg: const Color(0xFFFFFBEB),
        title: 'Heat Stress Warning',
        desc: 'Temp 34°C+ expected — mulch & water early',
        status: 'Watch',
        statusStyle: BadgeStyle.warning,
      ),
      _PriorityItem(
        icon: Icons.task_alt_rounded,
        iconColor: AppColors.primaryGreen,
        bg: AppColors.lightGreen,
        title: 'Fertilizer Application',
        desc: 'NPK top dressing due for paddy',
        status: 'Pending',
        statusStyle: BadgeStyle.info,
      ),
    ];

    return Column(
      children: items
          .map((item) => _PriorityCard(item: item))
          .toList(),
    );
  }
}

class _PriorityItem {
  final IconData icon;
  final Color iconColor;
  final Color bg;
  final String title;
  final String desc;
  final String status;
  final BadgeStyle statusStyle;
  final VoidCallback? onAction;
  final String? actionLabel;

  const _PriorityItem({
    required this.icon,
    required this.iconColor,
    required this.bg,
    required this.title,
    required this.desc,
    required this.status,
    required this.statusStyle,
    this.onAction,
    this.actionLabel,
  });
}

class _PriorityCard extends StatelessWidget {
  final _PriorityItem item;

  const _PriorityCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [AppColors.shadowSm],
      ),
      child: Row(
        children: [
          Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(color: item.bg, borderRadius: BorderRadius.circular(12)),
            child: Icon(item.icon, color: item.iconColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textDark)),
                const SizedBox(height: 2),
                Text(item.desc,
                    style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (item.onAction != null)
            GestureDetector(
              onTap: item.onAction,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(item.actionLabel ?? 'Go',
                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
              ),
            )
          else
            StatusBadge(label: item.status, style: item.statusStyle),
        ],
      ),
    );
  }
}

// ============================================================================
// D. AI CTA CARD
// ============================================================================
class _AiCTACard extends StatelessWidget {
  final VoidCallback onAskAI;

  const _AiCTACard({required this.onAskAI});

  @override
  Widget build(BuildContext context) {
    return AppFeatureCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('AI POWERED',
                      style: TextStyle(color: Colors.white70, fontSize: 9, fontWeight: FontWeight.w800)),
                ),
                const SizedBox(height: 8),
                const Text('Ask AgriNova AI',
                    style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                const Text(
                  'Get help with crops, disease, weather, markets and farming.',
                  style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.4),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: onAskAI,
                        child: Container(
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.auto_awesome_rounded, color: AppColors.primaryGreen, size: 16),
                              SizedBox(width: 6),
                              Text('Ask AI',
                                  style: TextStyle(color: AppColors.primaryGreen, fontSize: 13, fontWeight: FontWeight.w800)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: onAskAI,
                      child: Container(
                        height: 40,
                        width: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                        ),
                        child: const Icon(Icons.mic_rounded, color: Colors.white, size: 20),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          const Icon(Icons.psychology_rounded, size: 64, color: Colors.white30),
        ],
      ),
    );
  }
}

// ============================================================================
// E. FARM TOOLS GRID
// ============================================================================
class _FarmToolsGrid extends StatelessWidget {
  final VoidCallback onScan, onDisease, onPest, onLivestock, onSell, onWeather;

  const _FarmToolsGrid({
    required this.onScan,
    required this.onDisease,
    required this.onPest,
    required this.onLivestock,
    required this.onSell,
    required this.onWeather,
  });

  @override
  Widget build(BuildContext context) {
    final tools = [
      _ToolItem(Icons.document_scanner_rounded, 'Crop Scanner', const Color(0xFF0F766E), const Color(0xFFE6F4F1), onScan),
      _ToolItem(Icons.coronavirus_rounded, 'Disease Detection', const Color(0xFFDC2626), const Color(0xFFFEF2F2), onDisease),
      _ToolItem(Icons.pest_control_rounded, 'Pest Guide', const Color(0xFF7C3AED), const Color(0xFFF5F3FF), onPest),
      _ToolItem(Icons.grass_rounded, 'Crop Mgmt', AppColors.primaryGreen, AppColors.lightGreen, () {}),
      _ToolItem(Icons.water_rounded, 'Irrigation', const Color(0xFF1D4ED8), const Color(0xFFEFF6FF), onWeather),
      _ToolItem(Icons.pets_rounded, 'Livestock', const Color(0xFF92400E), const Color(0xFFFFFBEB), onLivestock),
    ];

    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 1.0,
      children: tools.map((t) => _ToolCard(item: t)).toList(),
    );
  }
}

class _ToolItem {
  final IconData icon;
  final String label;
  final Color color;
  final Color bg;
  final VoidCallback onTap;

  const _ToolItem(this.icon, this.label, this.color, this.bg, this.onTap);
}

class _ToolCard extends StatelessWidget {
  final _ToolItem item;

  const _ToolCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: item.onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
          boxShadow: [AppColors.shadowSm],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 44,
              width: 44,
              decoration: BoxDecoration(color: item.bg, borderRadius: BorderRadius.circular(12)),
              child: Icon(item.icon, color: item.color, size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              item.label,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textDark),
              textAlign: TextAlign.center,
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// F. AGRI STORE SECTION
// ============================================================================
class _AgriStoreSection extends StatelessWidget {
  final VoidCallback onViewStore;

  const _AgriStoreSection({required this.onViewStore});

  @override
  Widget build(BuildContext context) {
    final categories = [
      ('🌱', 'Seeds'),
      ('🧪', 'Fertilizers'),
      ('🛡️', 'Crop Protection'),
      ('🌿', 'Bio Products'),
      ('🔧', 'Farm Tools'),
      ('💧', 'Irrigation'),
      ('🚜', 'Equipment'),
      ('🐄', 'Livestock'),
    ];

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 36,
                width: 36,
                decoration: BoxDecoration(color: AppColors.lightGreen, borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.storefront_rounded, color: AppColors.primaryGreen, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Agri Store', style: AppTextStyles.headingSm),
                    Text('Certified farm inputs, direct from retailers', style: AppTextStyles.bodySm),
                  ],
                ),
              ),
              GestureDetector(
                onTap: onViewStore,
                child: const Text('Browse All',
                    style: TextStyle(color: AppColors.primaryGreen, fontSize: 12, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: categories
                .map((c) => GestureDetector(
                      onTap: onViewStore,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.lightGreen,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(c.$1, style: const TextStyle(fontSize: 14)),
                            const SizedBox(width: 6),
                            Text(c.$2,
                                style: const TextStyle(
                                    fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textDark)),
                          ],
                        ),
                      ),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// G. MANDI PRICES STRIP
// ============================================================================
class _MandiPricesStrip extends StatelessWidget {
  final VoidCallback onTap;

  const _MandiPricesStrip({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final prices = MockData.marketPrices;
    return SizedBox(
      height: 108,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: prices.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final p = prices[i];
          final isUp = p.trend.startsWith('+');
          return GestureDetector(
            onTap: onTap,
            child: Container(
              width: 130,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
                boxShadow: [AppColors.shadowSm],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(p.crop, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.textDark)),
                      Icon(
                        isUp ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                        size: 16,
                        color: isUp ? AppColors.primaryGreen : AppColors.errorIcon,
                      ),
                    ],
                  ),
                  Text(p.price,
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: AppColors.primaryGreen)),
                  Text(p.market,
                      style: const TextStyle(fontSize: 10, color: AppColors.textGrey),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ============================================================================
// H. WEATHER CARD
// ============================================================================
class _WeatherCard extends StatelessWidget {
  final VoidCallback onTap;

  const _WeatherCard({required this.onTap});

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
            colors: [Color(0xFF0369A1), Color(0xFF0EA5E9)],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: const Color(0xFF0369A1).withValues(alpha: 0.3), blurRadius: 16, offset: const Offset(0, 6)),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Current Weather',
                      style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  const Text('32°C — Partly Cloudy',
                      style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      _WeatherChip(Icons.water_drop_outlined, '68% Humidity'),
                      _WeatherChip(Icons.umbrella_rounded, '30% Rain Risk'),
                      _WeatherChip(Icons.air_rounded, '18 km/h Wind'),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.cloud_outlined, size: 64, color: Colors.white30),
          ],
        ),
      ),
    );
  }
}

class _WeatherChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _WeatherChip(this.icon, this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: Colors.white),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

// ============================================================================
// I. EDUCATION QUICK ROW
// ============================================================================
class _EducationQuickRow extends StatelessWidget {
  final VoidCallback onTap;

  const _EducationQuickRow({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final items = [
      ('📚', 'Crop Guides', AppColors.lightGreen),
      ('🎬', 'Video Library', const Color(0xFFF0F4FF)),
      ('🌱', 'Farming 101', const Color(0xFFFFFBEB)),
      ('🏅', 'Courses', const Color(0xFFF5F3FF)),
    ];

    return Row(
      children: items.asMap().entries.map((e) {
        final i = e.key;
        final item = e.value;
        return Expanded(
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              margin: EdgeInsets.only(right: i < items.length - 1 ? 10 : 0),
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: item.$3,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  Text(item.$1, style: const TextStyle(fontSize: 22)),
                  const SizedBox(height: 4),
                  Text(item.$2,
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.textDark),
                      textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ============================================================================
// J. GOVT SUPPORT ROW
// ============================================================================
class _GovtSupportRow extends StatelessWidget {
  final VoidCallback onSchemes;
  final VoidCallback onGovtServices;

  const _GovtSupportRow({required this.onSchemes, required this.onGovtServices});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _GovtCard(
            icon: Icons.account_balance_rounded,
            color: const Color(0xFF1D4ED8),
            bg: const Color(0xFFEFF6FF),
            title: 'Schemes',
            subtitle: 'PM-Kisan, PMFBY & more',
            onTap: onSchemes,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _GovtCard(
            icon: Icons.support_agent_rounded,
            color: const Color(0xFF047857),
            bg: const Color(0xFFECFDF5),
            title: 'Officer Support',
            subtitle: 'File a case or get guidance',
            onTap: onGovtServices,
          ),
        ),
      ],
    );
  }
}

class _GovtCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color bg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _GovtCard({
    required this.icon,
    required this.color,
    required this.bg,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
          boxShadow: [AppColors.shadowSm],
        ),
        child: Row(
          children: [
            Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.textDark)),
                  Text(subtitle, style: const TextStyle(fontSize: 10, color: AppColors.textGrey)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// K. EXPERT SUPPORT CARD
// ============================================================================
class _ExpertSupportCard extends StatelessWidget {
  final VoidCallback onConnect;

  const _ExpertSupportCard({required this.onConnect});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: [AppColors.shadowSm],
      ),
      child: Row(
        children: [
          Container(
            height: 52,
            width: 52,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7ED),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.people_alt_rounded, color: Color(0xFFEA580C), size: 26),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Need expert help?',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textDark)),
                SizedBox(height: 3),
                Text('Connect with certified agronomists & veterinary experts.',
                    style: TextStyle(fontSize: 11, color: AppColors.textGrey, height: 1.4)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: onConnect,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: AppColors.primaryGreen,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text('Connect',
                  style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800)),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// L. QUICK ACTION FAB
// ============================================================================
class _QuickActionFab extends StatefulWidget {
  final VoidCallback onAddFarm, onAddCrop, onAddTask, onScan, onAskAI;

  const _QuickActionFab({
    required this.onAddFarm,
    required this.onAddCrop,
    required this.onAddTask,
    required this.onScan,
    required this.onAskAI,
  });

  @override
  State<_QuickActionFab> createState() => _QuickActionFabState();
}

class _QuickActionFabState extends State<_QuickActionFab>
    with SingleTickerProviderStateMixin {
  bool _open = false;
  late final AnimationController _ctrl;
  late final Animation<double> _rot;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 280));
    _rot = Tween<double>(begin: 0, end: 0.375).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      _open = !_open;
      _open ? _ctrl.forward() : _ctrl.reverse();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (_open) ...[
          _MiniAction(Icons.document_scanner_rounded, 'Scan Crop', widget.onScan, _toggle),
          const SizedBox(height: 8),
          _MiniAction(Icons.auto_awesome_rounded, 'Ask AI', widget.onAskAI, _toggle),
          const SizedBox(height: 8),
          _MiniAction(Icons.task_alt_rounded, 'Add Task', widget.onAddTask, _toggle),
          const SizedBox(height: 8),
          _MiniAction(Icons.grass_rounded, 'Add Crop', widget.onAddCrop, _toggle),
          const SizedBox(height: 8),
          _MiniAction(Icons.add_location_alt_rounded, 'Add Farm', widget.onAddFarm, _toggle),
          const SizedBox(height: 12),
        ],
        FloatingActionButton(
          onPressed: _toggle,
          backgroundColor: AppColors.primaryGreen,
          elevation: 4,
          child: RotationTransition(
            turns: _rot,
            child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
          ),
        ),
      ],
    );
  }
}

class _MiniAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final VoidCallback onClose;

  const _MiniAction(this.icon, this.label, this.onTap, this.onClose);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        onClose();
        onTap();
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [AppColors.shadowSm],
            ),
            child: Text(label,
                style: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textDark)),
          ),
          const SizedBox(width: 8),
          Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
              color: AppColors.lightGreen,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border),
            ),
            child: Icon(icon, color: AppColors.primaryGreen, size: 18),
          ),
        ],
      ),
    );
  }
}
