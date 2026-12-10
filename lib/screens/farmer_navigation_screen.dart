import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';
import 'farmer_dashboard_screen.dart';
import 'crop_scanner_screen.dart';
import 'marketplace_screen.dart';
import 'ai_assistant_screen.dart';
import 'profile_screen.dart';

/// Bottom navigation shell for the Farmer experience.
/// Custom animated bottom nav with scale + indicator animations.
class FarmerNavigationScreen extends StatefulWidget {
  final String farmerName;

  const FarmerNavigationScreen({super.key, this.farmerName = 'Farmer'});

  @override
  State<FarmerNavigationScreen> createState() => _FarmerNavigationScreenState();
}

class _FarmerNavigationScreenState extends State<FarmerNavigationScreen>
    with TickerProviderStateMixin {
  int _index = 0;
  late final List<AnimationController> _iconControllers;
  late final List<Animation<double>> _iconScales;

  static const _navItems = [
    _NavItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      label: 'Home',
    ),
    _NavItem(
      icon: Icons.document_scanner_outlined,
      activeIcon: Icons.document_scanner_rounded,
      label: 'Scan',
    ),
    _NavItem(
      icon: Icons.storefront_outlined,
      activeIcon: Icons.storefront_rounded,
      label: 'Market',
    ),
    _NavItem(
      icon: Icons.auto_awesome_outlined,
      activeIcon: Icons.auto_awesome_rounded,
      label: 'AI',
      isSpecial: true,
    ),
    _NavItem(
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
      label: 'Profile',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _iconControllers = List.generate(
      _navItems.length,
      (i) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 200),
      ),
    );
    _iconScales = _iconControllers
        .map((c) =>
            Tween<double>(begin: 1.0, end: 1.18)
                .animate(CurvedAnimation(parent: c, curve: Curves.elasticOut)))
        .toList();

    // Animate initial selection
    _iconControllers[0].forward();
  }

  @override
  void dispose() {
    for (final c in _iconControllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _goTo(int index) {
    if (index == _index) return;
    if (index < 0 || index >= _navItems.length) return;

    HapticFeedback.selectionClick();

    _iconControllers[_index].reverse();
    _iconControllers[index].forward();

    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      FarmerDashboardScreen(
        farmerName: widget.farmerName,
        onNavigateToAI: () => _goTo(3),
        onNavigateToMarket: () => _goTo(2),
        onNavigateToProfile: () => _goTo(4),
      ),
      const CropScannerScreen(),
      const MarketplaceScreen(),
      const AiAssistantScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: _PremiumBottomNav(
        currentIndex: _index,
        onTap: _goTo,
        items: _navItems,
        iconScales: _iconScales,
      ),
    );
  }
}

class _PremiumBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<_NavItem> items;
  final List<Animation<double>> iconScales;

  const _PremiumBottomNav({
    required this.currentIndex,
    required this.onTap,
    required this.items,
    required this.iconScales,
  });

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGreen.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.only(
          bottom: bottomPadding > 0 ? bottomPadding : 8,
          top: 8,
        ),
        child: Row(
          children: List.generate(items.length, (i) {
            final item = items[i];
            final isActive = currentIndex == i;
            final isSpecial = item.isSpecial;

            return Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onTap(i),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Icon container
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOutCubic,
                      width: isActive ? 52 : (isSpecial ? 48 : 40),
                      height: isActive ? 36 : (isSpecial ? 48 : 36),
                      decoration: BoxDecoration(
                        // Special AI button gets gradient
                        gradient: isSpecial
                            ? (isActive
                                ? const LinearGradient(
                                    colors: [
                                      Color(0xFF4F46E5),
                                      Color(0xFF7C3AED)
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  )
                                : const LinearGradient(
                                    colors: [
                                      Color(0xFFEEF2FF),
                                      Color(0xFFEEF2FF)
                                    ],
                                  ))
                            : null,
                        color: !isSpecial
                            ? (isActive ? AppColors.lightGreen : Colors.transparent)
                            : null,
                        borderRadius: BorderRadius.circular(
                          isSpecial
                              ? AppSpacing.radiusMd
                              : AppSpacing.radiusFull,
                        ),
                      ),
                      child: ScaleTransition(
                        scale: iconScales[i],
                        child: Icon(
                          isActive ? item.activeIcon : item.icon,
                          size: isSpecial ? 22 : 22,
                          color: isSpecial
                              ? (isActive ? Colors.white : const Color(0xFF6366F1))
                              : (isActive
                                  ? AppColors.primaryGreen
                                  : AppColors.textLight),
                        ),
                      ),
                    ),

                    const SizedBox(height: 4),

                    // Label
                    AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      style: AppTextStyles.labelSm.copyWith(
                        color: isSpecial
                            ? (isActive
                                ? const Color(0xFF6366F1)
                                : AppColors.textLight)
                            : (isActive
                                ? AppColors.primaryGreen
                                : AppColors.textLight),
                        fontWeight:
                            isActive ? FontWeight.w700 : FontWeight.w500,
                      ),
                      child: Text(item.label),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isSpecial;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    this.isSpecial = false,
  });
}
