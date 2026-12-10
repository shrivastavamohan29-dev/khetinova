import 'package:flutter/material.dart';

import '../data/video_data.dart';
import '../models/crop_video.dart';
import '../theme/app_theme.dart';

class VideoLibraryScreen extends StatefulWidget {
  const VideoLibraryScreen({super.key});

  @override
  State<VideoLibraryScreen> createState() => _VideoLibraryScreenState();
}

class _VideoLibraryScreenState extends State<VideoLibraryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String selectedCategory = 'All';
  String selectedCrop = 'All';

  List<String> get categories => ['All', ...VideoData.videos.map((video) => video.category).toSet()];
  List<String> get crops => ['All', ...VideoData.videos.map((video) => video.crop).toSet()];

  List<CropVideo> get filteredVideos {
    final query = _searchController.text.trim().toLowerCase();
    return VideoData.videos.where((video) {
      final matchesCategory = selectedCategory == 'All' || video.category == selectedCategory;
      final matchesCrop = selectedCrop == 'All' || video.crop == selectedCrop;
      final matchesQuery = query.isEmpty ||
          video.title.toLowerCase().contains(query) ||
          video.crop.toLowerCase().contains(query) ||
          video.channel.toLowerCase().contains(query) ||
          video.category.toLowerCase().contains(query);
      return matchesCategory && matchesCrop && matchesQuery;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('Video Library')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Video Learning Hub', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppTheme.textDark)),
              const SizedBox(height: 8),
              const Text('Learn from trusted farming video resources and practical demos.', style: TextStyle(fontSize: 14, color: AppTheme.textGrey)),
              const SizedBox(height: 18),
              TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  hintText: 'Search videos...',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    final selected = selectedCategory == category;
                    return ChoiceChip(
                      label: Text(category),
                      selected: selected,
                      onSelected: (_) => setState(() => selectedCategory = category),
                      selectedColor: AppTheme.primaryGreen,
                      labelStyle: TextStyle(color: selected ? Colors.white : AppTheme.textDark, fontWeight: FontWeight.w700),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: crops.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final crop = crops[index];
                    final selected = selectedCrop == crop;
                    return ChoiceChip(
                      label: Text(crop),
                      selected: selected,
                      onSelected: (_) => setState(() => selectedCrop = crop),
                      selectedColor: AppTheme.primaryGreen,
                      labelStyle: TextStyle(color: selected ? Colors.white : AppTheme.textDark, fontWeight: FontWeight.w700),
                    );
                  },
                ),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: filteredVideos.isEmpty
                    ? const Center(child: Text('No videos match your filters.'))
                    : ListView.builder(
                        itemCount: filteredVideos.length,
                        itemBuilder: (context, index) {
                          final video = filteredVideos[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 14),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppTheme.border),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.network(
                                    video.thumbnailUrl,
                                    width: 110,
                                    height: 82,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => Container(
                                      width: 110,
                                      height: 82,
                                      color: AppTheme.lightGreen,
                                      child: const Icon(Icons.play_circle_fill_rounded, color: AppTheme.primaryGreen),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(video.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.textDark)),
                                      const SizedBox(height: 6),
                                      Text('${video.channel} • ${video.crop}', style: const TextStyle(fontSize: 12, color: AppTheme.textGrey)),
                                      const SizedBox(height: 6),
                                      Text(video.duration, style: const TextStyle(fontSize: 12, color: AppTheme.primaryGreen, fontWeight: FontWeight.w700)),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                TextButton(
                                  onPressed: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Selected video: ${video.title}'),
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  },
                                  child: const Text('Watch Video'),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
