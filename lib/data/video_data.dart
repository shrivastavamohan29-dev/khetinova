import '../models/crop_video.dart';

class VideoData {
  static const List<CropVideo> videos = [
    CropVideo(
      title: 'Wheat Farming Basics',
      crop: 'Wheat',
      category: 'Field Crops',
      channel: 'AgriLearn Channel',
      duration: '9:42',
      thumbnailUrl: 'https://images.unsplash.com/photo-1501004318641-b39e6451bec6?auto=format&fit=crop&w=900&q=80',
      youtubeUrl: 'https://www.youtube.com/results?search_query=Wheat+farming+training',
    ),
    CropVideo(
      title: 'Rice Irrigation & Water Management',
      crop: 'Rice',
      category: 'Field Crops',
      channel: 'FarmWise Academy',
      duration: '11:05',
      thumbnailUrl: 'https://images.unsplash.com/photo-1464226184884-fa52acb6f7f1?auto=format&fit=crop&w=900&q=80',
      youtubeUrl: 'https://www.youtube.com/results?search_query=Rice+irrigation+management',
    ),
    CropVideo(
      title: 'Tomato Farming Techniques',
      crop: 'Tomato',
      category: 'Vegetables',
      channel: 'Green Field Academy',
      duration: '7:18',
      thumbnailUrl: 'https://images.unsplash.com/photo-1542838132-92c53300491e?auto=format&fit=crop&w=900&q=80',
      youtubeUrl: 'https://www.youtube.com/results?search_query=Tomato+farming+techniques',
    ),
    CropVideo(
      title: 'Rose Cultivation Practices',
      crop: 'Rose',
      category: 'Flowers',
      channel: 'Floriculture India',
      duration: '8:51',
      thumbnailUrl: 'https://images.unsplash.com/photo-1525310072745-f49212b5ac6d?auto=format&fit=crop&w=900&q=80',
      youtubeUrl: 'https://www.youtube.com/results?search_query=Rose+cultivation',
    ),
    CropVideo(
      title: 'Mango Orchard Management',
      crop: 'Mango',
      category: 'Fruits',
      channel: 'Fruitgrowers Hub',
      duration: '12:23',
      thumbnailUrl: 'https://images.unsplash.com/photo-1553279768-865429fa0078?auto=format&fit=crop&w=900&q=80',
      youtubeUrl: 'https://www.youtube.com/results?search_query=Mango+orchard+management',
    ),
    CropVideo(
      title: 'Chilli Crop Protection',
      crop: 'Chilli',
      category: 'Spices',
      channel: 'Spice Farming Lab',
      duration: '5:54',
      thumbnailUrl: 'https://images.unsplash.com/photo-1590502593747-42a3da0d2d9d?auto=format&fit=crop&w=900&q=80',
      youtubeUrl: 'https://www.youtube.com/results?search_query=Chilli+crop+protection',
    ),
  ];

  static List<CropVideo> forCrop(String cropName) {
    return videos.where((video) => video.crop == cropName).toList();
  }

  static List<CropVideo> byCategory(String category) {
    if (category == 'All') return videos;
    return videos.where((video) => video.category == category).toList();
  }
}
