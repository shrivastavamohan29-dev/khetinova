import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import 'login_screen.dart';

/// Premium portal selection screen.
/// Each portal card has a unique gradient, icon, and entrance animation.
class PortalSelectScreen extends StatefulWidget {
  const PortalSelectScreen({super.key});

  @override
  State<PortalSelectScreen> createState() => _PortalSelectScreenState();
}

class _PortalSelectScreenState extends State<PortalSelectScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _headerController;
  late final Animation<double> _headerOpacity;
  late final Animation<Offset> _headerSlide;
  int? _selectedIndex;

  static const _portals = [
    _Portal(
      role: 'farmer',
      label: 'Farmer',
      subtitle: 'Crop AI, mandi prices & market tools',
      description: 'For crop growers, horticulturists & livestock farmers',
      icon: Icons.agriculture_rounded,
      gradientColors: [Color(0xFF054A2B), Color(0xFF087443)],
      accentColor: Color(0xFF12C26A),
      iconBg: Color(0xFFEAF7EF),
    ),
    _Portal(
      role: 'retailer',
      label: 'Retailer / Shopkeeper',
      subtitle: 'Products, orders & business analytics',
      description: 'For agri-input stores & farm supply businesses',
      icon: Icons.storefront_rounded,
      gradientColors: [Color(0xFF78340B), Color(0xFFD97706)],
      accentColor: Color(0xFFFBBF24),
      iconBg: Color(0xFFFFFBEB),
    ),
    _Portal(
      role: 'student',
      label: 'Student',
      subtitle: 'Courses, field practice & research',
      description: 'For agriculture students & young professionals',
      icon: Icons.school_rounded,
      gradientColors: [Color(0xFF1E3FA8), Color(0xFF3B82F6)],
      accentColor: Color(0xFF60A5FA),
      iconBg: Color(0xFFEFF6FF),
    ),
    _Portal(
      role: 'teacher',
      label: 'Teacher / Expert',
      subtitle: 'Students, assignments & expert reviews',
      description: 'For agriculture faculty & extension workers',
      icon: Icons.person_rounded,
      gradientColors: [Color(0xFF05503A), Color(0xFF10B981)],
      accentColor: Color(0xFF34D399),
      iconBg: Color(0xFFECFDF5),
    ),
    _Portal(
      role: 'institution',
      label: 'University / Institution',
      subtitle: 'Departments, labs & internship programs',
      description: 'For agricultural colleges & research institutes',
      icon: Icons.account_balance_rounded,
      gradientColors: [Color(0xFF3B0764), Color(0xFF7C3AED)],
      accentColor: Color(0xFFA78BFA),
      iconBg: Color(0xFFF5F3FF),
    ),
    _Portal(
      role: 'officer',
      label: 'Agriculture Officer',
      subtitle: 'Farmer support, schemes & field visits',
      description: 'For government agriculture department officials',
      icon: Icons.gavel_rounded,
      gradientColors: [Color(0xFF1A2F50), Color(0xFF2563EB)],
      accentColor: Color(0xFF60A5FA),
      iconBg: Color(0xFFEFF6FF),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _headerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _headerOpacity = CurvedAnimation(
        parent: _headerController, curve: Curves.easeOutCubic);
    _headerSlide = Tween<Offset>(
      begin: const Offset(0, -0.1),
      end: Offset.zero,
    ).animate(
        CurvedAnimation(parent: _headerController, curve: Curves.easeOutCubic));

    _headerController.forward();
  }

  @override
  void dispose() {
    _headerController.dispose();
    super.dispose();
  }

  void _selectPortal(int index) {
    setState(() => _selectedIndex = index);

    Future.delayed(const Duration(milliseconds: 180), () {
      if (!mounted) return;
      setState(() => _selectedIndex = null);
      Navigator.push(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) =>
              LoginScreen(portalRole: _portals[index].role),
          transitionsBuilder: (_, animation, __, child) {
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.04, 0),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            );
          },
          transitionDuration: const Duration(milliseconds: 350),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ────────────────────────────────────────────────────
            FadeTransition(
              opacity: _headerOpacity,
              child: SlideTransition(
                position: _headerSlide,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            height: 42,
                            width: 42,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  AppColors.darkGreen,
                                  AppColors.primaryGreen
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(Icons.eco_rounded,
                                color: Colors.white, size: 22),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'AgriNova',
                                style: AppTextStyles.headingMd
                                    .copyWith(color: AppColors.darkGreen),
                              ),
                              Text(
                                'One Platform for Every Farming Need',
                                style: AppTextStyles.bodySm,
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      Text(
                        'Choose Your Portal',
                        style: AppTextStyles.headingXl,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Select the portal that best describes your role.',
                        style: AppTextStyles.bodyMd,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ── Portal List ───────────────────────────────────────────────
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                itemCount: _portals.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, i) {
                  return StaggeredListItem(
                    index: i,
                    itemDelay: const Duration(milliseconds: 55),
                    duration: const Duration(milliseconds: 400),
                    child: _PortalCard(
                      portal: _portals[i],
                      isSelected: _selectedIndex == i,
                      onTap: () => _selectPortal(i),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Individual portal card with animation on selection.
class _PortalCard extends StatelessWidget {
  final _Portal portal;
  final bool isSelected;
  final VoidCallback onTap;

  const _PortalCard({
    required this.portal,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      transform: isSelected
          ? (Matrix4.identity()..scale(0.97))
          : Matrix4.identity(),
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            border: Border.all(
              color: isSelected
                  ? portal.gradientColors.last
                  : AppColors.borderCard,
              width: isSelected ? 1.5 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: isSelected
                    ? portal.gradientColors.last.withValues(alpha: 0.15)
                    : Colors.black.withValues(alpha: 0.04),
                blurRadius: isSelected ? 16 : 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            splashColor: portal.gradientColors.last.withValues(alpha: 0.08),
            highlightColor: portal.gradientColors.last.withValues(alpha: 0.04),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.base),
              child: Row(
                children: [
                  // ── Gradient Icon Box ──────────────────────────────────
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: portal.gradientColors,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: portal.gradientColors.last
                              .withValues(alpha: 0.30),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(portal.icon, color: Colors.white, size: 26),
                  ),

                  const SizedBox(width: 14),

                  // ── Text ───────────────────────────────────────────────
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(portal.label, style: AppTextStyles.labelLg),
                        const SizedBox(height: 2),
                        Text(portal.subtitle, style: AppTextStyles.bodySm),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: portal.gradientColors.last
                                .withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(
                                AppSpacing.radiusFull),
                          ),
                          child: Text(
                            portal.description,
                            style: AppTextStyles.labelSm.copyWith(
                              color: portal.gradientColors.last,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 10),

                  // ── Arrow ──────────────────────────────────────────────
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      gradient: isSelected
                          ? LinearGradient(colors: portal.gradientColors)
                          : const LinearGradient(
                              colors: [
                                AppColors.lightGreen,
                                AppColors.lightGreen
                              ],
                            ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: isSelected
                          ? Colors.white
                          : AppColors.primaryGreen,
                      size: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Portal {
  final String role;
  final String label;
  final String subtitle;
  final String description;
  final IconData icon;
  final List<Color> gradientColors;
  final Color accentColor;
  final Color iconBg;

  const _Portal({
    required this.role,
    required this.label,
    required this.subtitle,
    required this.description,
    required this.icon,
    required this.gradientColors,
    required this.accentColor,
    required this.iconBg,
  });
}
