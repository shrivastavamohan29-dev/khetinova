class Crop {
  final String id;
  final String name;
  final String category;
  final String emoji;
  final String shortDescription;
  final String overview;
  final String importance;
  final String climate;
  final String soil;
  final List<String> varieties;
  final String landPreparation;
  final String seedSelection;
  final String sowing;
  final String spacing;
  final String irrigation;
  final String nutrition;
  final String weedManagement;
  final List<String> diseases;
  final List<String> pests;
  final String prevention;
  final String harvesting;
  final String postHarvest;
  final String storage;
  final String expectedYield;
  final List<CropCalendarStage> cropCalendar;
  final List<String> farmingTips;
  final List<String> videos;
  final String marketInfo;
  final String expertTips;

  const Crop({
    required this.id,
    required this.name,
    required this.category,
    required this.emoji,
    required this.shortDescription,
    required this.overview,
    required this.importance,
    required this.climate,
    required this.soil,
    required this.varieties,
    required this.landPreparation,
    required this.seedSelection,
    required this.sowing,
    required this.spacing,
    required this.irrigation,
    required this.nutrition,
    required this.weedManagement,
    required this.diseases,
    required this.pests,
    required this.prevention,
    required this.harvesting,
    required this.postHarvest,
    required this.storage,
    required this.expectedYield,
    required this.cropCalendar,
    required this.farmingTips,
    required this.videos,
    required this.marketInfo,
    required this.expertTips,
  });
}

class CropCalendarStage {
  final String name;
  final String period;
  final String description;

  const CropCalendarStage({
    required this.name,
    required this.period,
    required this.description,
  });
}
