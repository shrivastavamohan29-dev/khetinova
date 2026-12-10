import 'package:flutter/material.dart';

import '../data/crop_data.dart';
import '../data/disease_data.dart';
import '../data/pest_data.dart';
import '../data/video_data.dart';
import '../models/crop.dart';
import '../theme/app_theme.dart';
import 'disease_guide_screen.dart';
import 'pest_guide_screen.dart';
import 'video_library_screen.dart';

class EducationScreen extends StatefulWidget {
  const EducationScreen({super.key});

  @override
  State<EducationScreen> createState() => _EducationScreenState();
}

class _EducationScreenState extends State<EducationScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;
  final TextEditingController _searchController = TextEditingController();
  String selectedCategory = 'All';

  List<String> get categories => ['All', ...CropData.crops.map((crop) => crop.category).toSet()];

  List<Crop> get filteredCrops {
    final query = _searchController.text.trim().toLowerCase();
    return CropData.crops.where((crop) {
      final matchesCategory = selectedCategory == 'All' || crop.category == selectedCategory;
      final matchesQuery = query.isEmpty ||
          crop.name.toLowerCase().contains(query) ||
          crop.shortDescription.toLowerCase().contains(query) ||
          crop.category.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  }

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
    _searchController.dispose();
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
            child: _EducationAmbientBackground(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. HERO HEADER WITH PHOTOGRAPHY
                    _EducationHeroHeader(
                      searchController: _searchController,
                      onSearchChanged: () => setState(() {}),
                    ),

                    const SizedBox(height: 20),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 2. VAULT STATS CARD
                          _VaultBanner(),

                          const SizedBox(height: 22),

                          // 3. QUICK ACCESS TILES (ZERO OVERFLOW)
                          const _SectionTitle(
                            title: 'Quick Access Academy',
                            subtitle: 'Explore crop guides, diseases, pests and demos',
                            icon: Icons.auto_stories_rounded,
                          ),
                          const SizedBox(height: 12),
                          _QuickAccessGrid(),

                          const SizedBox(height: 24),

                          // 4. CATEGORY SELECTOR CHIPS
                          const _SectionTitle(
                            title: 'Crop Library',
                            subtitle: 'Select category to filter comprehensive guides',
                            icon: Icons.category_rounded,
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 44,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              physics: const BouncingScrollPhysics(),
                              itemCount: categories.length,
                              separatorBuilder: (_, _) => const SizedBox(width: 8),
                              itemBuilder: (context, index) {
                                final category = categories[index];
                                final isSelected = selectedCategory == category;
                                return ChoiceChip(
                                  label: Text(category),
                                  selected: isSelected,
                                  onSelected: (_) => setState(() => selectedCategory = category),
                                  selectedColor: AppTheme.primaryGreen,
                                  backgroundColor: Colors.white,
                                  side: BorderSide(
                                    color: isSelected ? AppTheme.primaryGreen : Colors.white,
                                    width: 1.2,
                                  ),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                  labelStyle: TextStyle(
                                    color: isSelected ? Colors.white : AppTheme.textDark,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12,
                                  ),
                                );
                              },
                            ),
                          ),

                          const SizedBox(height: 18),

                          // 5. CROP CARDS LIST
                          if (filteredCrops.isEmpty)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(32),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.8),
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(color: Colors.white),
                              ),
                              child: const Column(
                                children: [
                                  Icon(Icons.search_off_rounded, size: 48, color: AppTheme.textGrey),
                                  SizedBox(height: 10),
                                  Text(
                                    'No crops match your current search.',
                                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textDark),
                                  ),
                                ],
                              ),
                            )
                          else
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: filteredCrops.length,
                              separatorBuilder: (_, _) => const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final crop = filteredCrops[index];
                                return _CropCard(
                                  crop: crop,
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => CropEducationDetailScreen(crop: crop),
                                    ),
                                  ),
                                );
                              },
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
// EDUCATION HERO HEADER
// ============================================================================
class _EducationHeroHeader extends StatelessWidget {
  final TextEditingController searchController;
  final VoidCallback onSearchChanged;

  const _EducationHeroHeader({
    required this.searchController,
    required this.onSearchChanged,
  });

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
              'assets/images/learn.jpg',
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
                    Colors.black.withValues(alpha: 0.45),
                    AppTheme.darkGreen.withValues(alpha: 0.80),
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      height: 40,
                      width: 40,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
                      ),
                      child: const Icon(Icons.school_rounded, color: Colors.white, size: 22),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'AgriNova Academy',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.3,
                            ),
                          ),
                          Text(
                            'Field-tested practical agricultural training',
                            style: TextStyle(color: Colors.white70, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text(
                  'Learn Agriculture 🌱',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Master crop stages, organic pest defense & modern cultivation techniques.',
                  style: TextStyle(fontSize: 13, color: Colors.white70, height: 1.35),
                ),
                const SizedBox(height: 18),
                // Search Field
                Container(
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.98),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.14),
                        blurRadius: 16,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(left: 14, right: 10),
                        child: Icon(Icons.search_rounded, color: AppTheme.primaryGreen, size: 22),
                      ),
                      Expanded(
                        child: TextField(
                          controller: searchController,
                          onChanged: (_) => onSearchChanged(),
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textDark),
                          decoration: const InputDecoration(
                            hintText: 'Search crop, category or topic...',
                            hintStyle: TextStyle(color: AppTheme.textGrey, fontSize: 13),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                      if (searchController.text.isNotEmpty)
                        IconButton(
                          icon: const Icon(Icons.close_rounded, size: 18, color: AppTheme.textGrey),
                          onPressed: () {
                            searchController.clear();
                            onSearchChanged();
                          },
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

// ============================================================================
// VAULT STATS BANNER
// ============================================================================
class _VaultBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: AppTheme.darkGreen.withValues(alpha: 0.16),
            blurRadius: 20,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/modern_farming.jpg',
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(color: AppTheme.darkGreen),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    const Color(0xFF032617).withValues(alpha: 0.94),
                    AppTheme.darkGreen.withValues(alpha: 0.88),
                    const Color(0xFF095A39).withValues(alpha: 0.65),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.amberAccent.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.amberAccent.withValues(alpha: 0.4)),
                  ),
                  child: const Text(
                    'FARMER TRAINING VAULT',
                    style: TextStyle(color: Colors.amberAccent, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Master Precision Agriculture',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.white),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Expert-reviewed courses on irrigation, bio-fertilizers & greenhouse management.',
                  style: TextStyle(fontSize: 12, color: Colors.white70, height: 1.35),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _VaultPill(label: '12+ Field Crops', icon: Icons.grass_rounded),
                    const SizedBox(width: 10),
                    _VaultPill(label: 'Video Masterclasses', icon: Icons.play_circle_fill_rounded),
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

class _VaultPill extends StatelessWidget {
  final String label;
  final IconData icon;

  const _VaultPill({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 14),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// QUICK ACCESS GRID (FIXED ZERO OVERFLOW)
// ============================================================================
class _QuickAccessGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth > 600;

        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: wide ? 4 : 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: wide ? 1.4 : 1.3,
          children: [
            _AcademyTile(
              icon: Icons.eco_rounded,
              title: 'Crops Guide',
              subtitle: '12+ crop modules',
              color: const Color(0xFFE8F8EE),
              iconColor: AppTheme.primaryGreen,
              onTap: () {},
            ),
            _AcademyTile(
              icon: Icons.healing_rounded,
              title: 'Diseases',
              subtitle: 'Symptoms & cure',
              color: const Color(0xFFFFECEC),
              iconColor: const Color(0xFFD32F2F),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DiseaseGuideScreen()),
              ),
            ),
            _AcademyTile(
              icon: Icons.pest_control_rounded,
              title: 'Pests Care',
              subtitle: 'Protection plans',
              color: const Color(0xFFFFF8E6),
              iconColor: const Color(0xFFE65100),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PestGuideScreen()),
              ),
            ),
            _AcademyTile(
              icon: Icons.play_circle_fill_rounded,
              title: 'Video Lessons',
              subtitle: 'Farmer demos',
              color: const Color(0xFFE6F3FA),
              iconColor: const Color(0xFF0288D1),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const VideoLibraryScreen()),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _AcademyTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final Color iconColor;
  final VoidCallback onTap;

  const _AcademyTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF074526).withValues(alpha: 0.04),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                height: 38,
                width: 38,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: AppTheme.textDark),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, color: AppTheme.textGrey, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// CROP CARD LIST ITEM
// ============================================================================
class _CropCard extends StatelessWidget {
  final Crop crop;
  final VoidCallback onTap;

  const _CropCard({required this.crop, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF074526).withValues(alpha: 0.04),
                blurRadius: 16,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: AppTheme.lightGreen,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFCBEAD2)),
                ),
                alignment: Alignment.center,
                child: Text(crop.emoji, style: const TextStyle(fontSize: 28)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          crop.name,
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: AppTheme.textDark),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.lightGreen,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            crop.category,
                            style: const TextStyle(fontSize: 10, color: AppTheme.primaryGreen, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      crop.shortDescription,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: AppTheme.textGrey, height: 1.35),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                height: 32,
                width: 32,
                decoration: BoxDecoration(
                  color: AppTheme.lightGreen,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.chevron_right_rounded, color: AppTheme.primaryGreen, size: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// DETAIL SCREEN POLISH
// ============================================================================
class CropEducationDetailScreen extends StatelessWidget {
  final Crop crop;

  const CropEducationDetailScreen({super.key, required this.crop});

  @override
  Widget build(BuildContext context) {
    final diseases = DiseaseData.forCrop(crop.name);
    final pests = PestData.forCrop(crop.name);
    final videos = VideoData.forCrop(crop.name);

    return Scaffold(
      backgroundColor: const Color(0xFFEAF5ED),
      appBar: AppBar(
        title: Text('${crop.name} Field Guide'),
        backgroundColor: AppTheme.darkGreen,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero Crop Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.darkGreen, Color(0xFF0C5A37)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.darkGreen.withValues(alpha: 0.2),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(crop.emoji, style: const TextStyle(fontSize: 64)),
                    const SizedBox(height: 10),
                    Text(
                      crop.name,
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.white),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        crop.category.toUpperCase(),
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      crop.overview,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 13, color: Colors.white70, height: 1.5),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Detail Blocks
              _DetailBlock(title: 'Economic Importance', text: crop.importance, icon: Icons.monetization_on_outlined),
              _DetailBlock(title: 'Soil & Climate Requirements', text: '${crop.soil}\n${crop.climate}', icon: Icons.landscape_outlined),
              _DetailBlock(title: 'Land Preparation', text: crop.landPreparation, icon: Icons.agriculture_outlined),
              _DetailBlock(title: 'Seed Selection & Sowing', text: '${crop.seedSelection}\n${crop.sowing}', icon: Icons.grain_outlined),
              _DetailBlock(title: 'Irrigation & Nutrition', text: '${crop.irrigation}\n${crop.nutrition}', icon: Icons.water_drop_outlined),
              _DetailBlock(title: 'Weed Management', text: crop.weedManagement, icon: Icons.grass_outlined),
              _DetailBlock(title: 'Harvesting & Storage', text: '${crop.harvesting}\n${crop.storage}', icon: Icons.inventory_2_outlined),

              const SizedBox(height: 14),
              const _SectionTitle(title: 'Crop Growth Calendar', subtitle: 'Standard stage timeline & key actions', icon: Icons.calendar_month_rounded),
              const SizedBox(height: 10),
              ...crop.cropCalendar.map(
                (stage) => Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.white),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(stage.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppTheme.textDark)),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppTheme.lightGreen,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(stage.period, style: const TextStyle(fontSize: 11, color: AppTheme.primaryGreen, fontWeight: FontWeight.w800)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(stage.description, style: const TextStyle(fontSize: 12, color: AppTheme.textGrey, height: 1.4)),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 14),
              const _SectionTitle(title: 'Common Diseases & Pests', subtitle: 'Identify threats early', icon: Icons.healing_rounded),
              const SizedBox(height: 10),
              if (diseases.isNotEmpty || pests.isNotEmpty) ...[
                ...diseases.map(
                  (disease) => Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white),
                    ),
                    child: Row(
                      children: [
                        Text(disease.icon, style: const TextStyle(fontSize: 22)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(disease.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppTheme.textDark)),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFECEC),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(disease.severity, style: const TextStyle(fontSize: 11, color: Colors.redAccent, fontWeight: FontWeight.w800)),
                        ),
                      ],
                    ),
                  ),
                ),
                ...pests.map(
                  (pest) => Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white),
                    ),
                    child: Row(
                      children: [
                        Text(pest.icon, style: const TextStyle(fontSize: 22)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(pest.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppTheme.textDark)),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF3E0),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(pest.severity, style: const TextStyle(fontSize: 11, color: Colors.orange, fontWeight: FontWeight.w800)),
                        ),
                      ],
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const VideoLibraryScreen()),
                  ),
                  icon: const Icon(Icons.play_circle_fill_rounded),
                  label: Text(videos.isNotEmpty ? 'Watch Video Lessons (${videos.length})' : 'Watch Video Lessons'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryGreen,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailBlock extends StatelessWidget {
  final String title;
  final String text;
  final IconData icon;

  const _DetailBlock({required this.title, required this.text, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF074526).withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppTheme.primaryGreen, size: 18),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppTheme.textDark)),
            ],
          ),
          const SizedBox(height: 8),
          Text(text, style: const TextStyle(fontSize: 13, color: AppTheme.textGrey, height: 1.5)),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _SectionTitle({required this.title, required this.subtitle, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              height: 30,
              width: 30,
              decoration: BoxDecoration(
                color: AppTheme.lightGreen,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, color: AppTheme.primaryGreen, size: 16),
            ),
            const SizedBox(width: 9),
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppTheme.textDark, letterSpacing: -0.3),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Padding(
          padding: const EdgeInsets.only(left: 39),
          child: Text(subtitle, style: const TextStyle(fontSize: 11, color: AppTheme.textGrey)),
        ),
      ],
    );
  }
}

class _EducationAmbientBackground extends StatelessWidget {
  final Widget child;

  const _EducationAmbientBackground({required this.child});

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
            top: 200,
            right: -80,
            child: IgnorePointer(
              child: Container(
                width: 350,
                height: 350,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFFFDF9E).withValues(alpha: 0.3),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 700,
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