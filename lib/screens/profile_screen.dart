import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'livestock_screen.dart';
import 'officer_support_screen.dart';
import 'schemes_screen.dart';
import 'weather_government_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic);
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.035),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic));

    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEAF5ED),
      body: SafeArea(
        top: false,
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: _ProfileAmbientBackground(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. HERO FARMER PROFILE HEADER
                    _ProfileHeroHeader(),

                    const SizedBox(height: 20),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 2. FARM METRIC STATS ROW
                          _FarmerStatsRow(),

                          const SizedBox(height: 20),

                          // 3. LEARNING PROGRESS CARD
                          _LearningProgressCard(),

                          const SizedBox(height: 24),

                          // 4. FARM MANAGEMENT GROUP
                          const _ProfileSectionLabel(
                            title: 'Farm Management',
                            subtitle: 'Your active crops, mandi listings and diagnoses',
                          ),
                          const SizedBox(height: 10),
                          _ProfileCardGroup(
                            children: [
                              _ProfileRowItem(
                                title: 'My Crops',
                                subtitle: 'Wheat, Rice, Tomato',
                                icon: Icons.agriculture_rounded,
                                iconColor: AppTheme.primaryGreen,
                                onTap: () {},
                              ),
                              const Divider(height: 1, indent: 56, color: Color(0xFFEAF2EB)),
                              _ProfileRowItem(
                                title: 'My Mandi Listings',
                                subtitle: '3 active and sold lot entries',
                                icon: Icons.sell_rounded,
                                iconColor: const Color(0xFFE65100),
                                onTap: () {},
                              ),
                              const Divider(height: 1, indent: 56, color: Color(0xFFEAF2EB)),
                              _ProfileRowItem(
                                title: 'Crop Scan History',
                                subtitle: '12 leaf health checks this month',
                                icon: Icons.history_rounded,
                                iconColor: const Color(0xFF0288D1),
                                onTap: () {},
                              ),
                            ],
                          ),

                          const SizedBox(height: 24),

                          // 5. ADVISORY & SUPPORT SERVICES
                          const _ProfileSectionLabel(
                            title: 'Advisory & Government Welfare',
                            subtitle: 'Official veterinary, weather and subsidy tools',
                          ),
                          const SizedBox(height: 10),
                          _ProfileCardGroup(
                            children: [
                              _ProfileRowItem(
                                title: 'Livestock Care',
                                subtitle: 'Cattle & poultry health guidance',
                                icon: Icons.pets_rounded,
                                iconColor: const Color(0xFF5D4037),
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const LivestockScreen()),
                                ),
                              ),
                              const Divider(height: 1, indent: 56, color: Color(0xFFEAF2EB)),
                              _ProfileRowItem(
                                title: 'Weather & Govt Services',
                                subtitle: 'Foliar spray alerts & regional advisories',
                                icon: Icons.cloud_rounded,
                                iconColor: const Color(0xFF1976D2),
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const WeatherGovernmentScreen()),
                                ),
                              ),
                              const Divider(height: 1, indent: 56, color: Color(0xFFEAF2EB)),
                              _ProfileRowItem(
                                title: 'Schemes & Subsidies',
                                subtitle: 'PM-Kisan, Solar Pump & PMFBY insurance',
                                icon: Icons.account_balance_rounded,
                                iconColor: const Color(0xFF7B1FA2),
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const SchemesScreen()),
                                ),
                              ),
                              const Divider(height: 1, indent: 56, color: Color(0xFFEAF2EB)),
                              _ProfileRowItem(
                                title: 'Agri Officer Support',
                                subtitle: 'Field report tickets & agronomist consult',
                                icon: Icons.support_agent_rounded,
                                iconColor: const Color(0xFF00796B),
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const OfficerSupportScreen()),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 24),

                          // 6. PREFERENCES
                          const _ProfileSectionLabel(
                            title: 'Preferences & Settings',
                            subtitle: 'Language, notifications and account security',
                          ),
                          const SizedBox(height: 10),
                          _ProfileCardGroup(
                            children: [
                              _ProfileRowItem(
                                title: 'App Language',
                                subtitle: 'Hindi (हिंदी) • English • Punjabi',
                                icon: Icons.language_rounded,
                                iconColor: AppTheme.primaryGreen,
                                onTap: () {},
                              ),
                              const Divider(height: 1, indent: 56, color: Color(0xFFEAF2EB)),
                              _ProfileRowItem(
                                title: 'Mandi & Crop Alerts',
                                subtitle: 'Daily price change notifications',
                                icon: Icons.notifications_active_rounded,
                                iconColor: Colors.amber.shade800,
                                onTap: () {},
                              ),
                              const Divider(height: 1, indent: 56, color: Color(0xFFEAF2EB)),
                              _ProfileRowItem(
                                title: 'Privacy & Terms',
                                subtitle: 'Data protection and farmer rights',
                                icon: Icons.security_rounded,
                                iconColor: AppTheme.textGrey,
                                onTap: () {},
                              ),
                            ],
                          ),

                          const SizedBox(height: 32),

                          // Logout / Sign Out Button
                          Center(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Profile settings up-to-date.')),
                                );
                              },
                              icon: const Icon(Icons.logout_rounded, size: 18),
                              label: const Text('Log Out Account'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.redAccent,
                                side: const BorderSide(color: Color(0xFFFFCDD2)),
                                backgroundColor: Colors.white,
                                minimumSize: const Size(200, 44),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                            ),
                          ),

                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// PROFILE HERO HEADER
// ============================================================================
class _ProfileHeroHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.darkGreen.withValues(alpha: 0.18),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/farm_sunrise.jpg',
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(color: AppTheme.darkGreen),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.40),
                    AppTheme.darkGreen.withValues(alpha: 0.78),
                    AppTheme.darkGreen.withValues(alpha: 0.96),
                  ],
                  stops: const [0.0, 0.48, 1.0],
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20, topPadding + 16, 20, 24),
            child: Column(
              children: [
                Row(
                  children: [
                    // Avatar with edit badge
                    Stack(
                      children: [
                        Container(
                          height: 72,
                          width: 72,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2.5),
                          ),
                          child: const Center(
                            child: Icon(Icons.person_rounded, size: 44, color: Colors.white),
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            height: 24,
                            width: 24,
                            decoration: const BoxDecoration(
                              color: Colors.amberAccent,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.edit_rounded, size: 14, color: Color(0xFF1B3D1B)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Text(
                                'Aman Verma',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.amber.shade400,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'KISAN+',
                                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Color(0xFF1B3D1B)),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Ludhiana, Punjab, India',
                            style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text(
                              'Verified Farmer ID #AGR-4029',
                              style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// FARM STATS STRIP
// ============================================================================
class _FarmerStatsRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white, width: 1.6),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF074526).withValues(alpha: 0.05),
            blurRadius: 18,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _StatMetric(value: '3', label: 'Active Crops'),
          _StatDivider(),
          _StatMetric(value: '12', label: 'AI Health Scans'),
          _StatDivider(),
          _StatMetric(value: '₹2,450', label: 'Avg Mandi / Qtl'),
        ],
      ),
    );
  }
}

class _StatMetric extends StatelessWidget {
  final String value;
  final String label;

  const _StatMetric({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: AppTheme.textDark),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: AppTheme.textGrey, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) {
    return Container(height: 28, width: 1, color: const Color(0xFFE0EFE3));
  }
}

// ============================================================================
// LEARNING PROGRESS CARD
// ============================================================================
class _LearningProgressCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white, width: 1.6),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF074526).withValues(alpha: 0.05),
            blurRadius: 18,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.school_rounded, color: AppTheme.primaryGreen, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Active Learning Masterclass',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AppTheme.textDark),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppTheme.lightGreen,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  '70% DONE',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: AppTheme.primaryGreen),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Wheat Farming: Sowing to Mandi Harvest',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textDark),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: const LinearProgressIndicator(
              value: 0.7,
              minHeight: 8,
              backgroundColor: Color(0xFFE4EFE6),
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryGreen),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Module 7 of 10 • Pest Management & Fungicide Timing',
            style: TextStyle(fontSize: 11, color: AppTheme.textGrey),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// PROFILE GROUPED CARDS
// ============================================================================
class _ProfileCardGroup extends StatelessWidget {
  final List<Widget> children;

  const _ProfileCardGroup({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF074526).withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }
}

class _ProfileRowItem extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;

  const _ProfileRowItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                height: 38,
                width: 38,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppTheme.textDark),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(fontSize: 11, color: AppTheme.textGrey),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppTheme.primaryGreen, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileSectionLabel extends StatelessWidget {
  final String title;
  final String subtitle;

  const _ProfileSectionLabel({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppTheme.textDark, letterSpacing: -0.2),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: const TextStyle(fontSize: 11, color: AppTheme.textGrey),
        ),
      ],
    );
  }
}

class _ProfileAmbientBackground extends StatelessWidget {
  final Widget child;

  const _ProfileAmbientBackground({required this.child});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFEAF5EC),
            Color(0xFFF4F9F5),
            Color(0xFFE6F3EA),
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 250,
            right: -80,
            child: IgnorePointer(
              child: Container(
                width: 350,
                height: 350,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFFFDF9E).withValues(alpha: 0.28),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 200,
            left: -100,
            child: IgnorePointer(
              child: Container(
                width: 400,
                height: 400,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFF65DC97).withValues(alpha: 0.18),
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
