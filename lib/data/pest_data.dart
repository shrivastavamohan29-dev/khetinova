import '../models/pest.dart';

class PestData {
  static const List<Pest> pests = [
    Pest(
      id: 'fall-armyworm',
      name: 'Fall Armyworm',
      affectedCrop: 'Maize',
      symptoms: 'Larvae chew leaves and growing points, causing severe crop damage.',
      prevention: 'Use resistant seed where available and monitor fields closely for early infestations.',
      management: 'Apply locally approved controls based on label guidance and field scouting results.',
      severity: 'High',
      icon: '🐛',
    ),
    Pest(
      id: 'fruit-borer',
      name: 'Fruit Borer',
      affectedCrop: 'Tomato',
      symptoms: 'Bored holes in fruit with internal feeding damage and fruit drop.',
      prevention: 'Use pheromone traps, healthy seedlings and removal of infested fruits.',
      management: 'Follow local integrated pest management guidance and approved crop protection products.',
      severity: 'High',
      icon: '🐞',
    ),
    Pest(
      id: 'brown-planthopper',
      name: 'Brown Planthopper',
      affectedCrop: 'Rice',
      symptoms: 'Yellowing, stunting and hopper burn in rice fields.',
      prevention: 'Use balanced nutrient management and maintain healthy field hygiene.',
      management: 'Scout early and apply recommended control measures before infestations build up.',
      severity: 'Moderate',
      icon: '🪲',
    ),
    Pest(
      id: 'thrips',
      name: 'Thrips',
      affectedCrop: 'Chilli',
      symptoms: 'Silvering, curling and distortion of leaves and fruit.',
      prevention: 'Maintain field hygiene and monitor susceptible growth stages regularly.',
      management: 'Use approved integrated pest management tactics based on local recommendations.',
      severity: 'Moderate',
      icon: '🪲',
    ),
    Pest(
      id: 'fruit-fly',
      name: 'Fruit Fly',
      affectedCrop: 'Mango',
      symptoms: 'Rotting fruit, exit holes and internal feeding damage.',
      prevention: 'Remove infested fruit and use sanitation traps where appropriate.',
      management: 'Follow crop-specific and approved management recommendations before outbreaks spread.',
      severity: 'High',
      icon: '🪲',
    ),
    Pest(
      id: 'aphids',
      name: 'Aphids',
      affectedCrop: 'Rose',
      symptoms: 'Curling leaves, honeydew residue and weakened plant growth.',
      prevention: 'Keep plant vigor high and monitor heads of new growth regularly.',
      management: 'Use approved integrated methods and monitor before populations explode.',
      severity: 'Medium',
      icon: '🪲',
    ),
  ];

  static Pest? findById(String id) {
    for (final pest in pests) {
      if (pest.id == id) return pest;
    }
    return null;
  }

  static List<Pest> forCrop(String cropName) {
    if (cropName.isEmpty) return pests;
    return pests.where((pest) => pest.affectedCrop == cropName).toList();
  }
}
