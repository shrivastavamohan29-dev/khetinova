import '../models/disease.dart';

class DiseaseData {
  static const List<Disease> diseases = [
    Disease(
      id: 'leaf-rust',
      name: 'Leaf Rust',
      affectedCrop: 'Wheat',
      symptoms: 'Orange-brown pustules on leaves, yellowing and reduced vigor.',
      causes: 'High humidity, susceptible varieties, and dense crop canopy.',
      riskFactors: 'Cool weather, excess moisture, and poor airflow in fields.',
      prevention: 'Use resistant varieties, maintain spacing and avoid excessive nitrogen late in the season.',
      management: 'Scout early and use approved fungicide programs as recommended by local expert guidance.',
      severity: 'Moderate',
      icon: '🌾',
      whenToSeekExpertHelp: 'Seek support when rust spreads quickly or symptoms cover a large share of the field.',
    ),
    Disease(
      id: 'yellow-rust',
      name: 'Yellow Rust',
      affectedCrop: 'Wheat',
      symptoms: 'Yellow stripes or patches on leaves and reduced grain filling.',
      causes: 'Cool temperatures and windy conditions that favor fungal spread.',
      riskFactors: 'Late sowing, susceptible varieties and dense stands.',
      prevention: 'Choose resistant varieties and maintain proper field hygiene.',
      management: 'Apply approved crop protection measures after consulting crop-specific guidance.',
      severity: 'High',
      icon: '🌾',
      whenToSeekExpertHelp: 'Consult an agronomist if yellow rust symptoms reappear despite early protection.',
    ),
    Disease(
      id: 'early-blight',
      name: 'Early Blight',
      affectedCrop: 'Tomato',
      symptoms: 'Target-like leaf spots, yellowing and eventual defoliation.',
      causes: 'Warm, wet weather and poor air circulation around plants.',
      riskFactors: 'Overlapping canopy, overhead irrigation and poor field hygiene.',
      prevention: 'Prune lower leaves, maintain airflow, and avoid watering foliage late in the day.',
      management: 'Use approved disease management based on label guidance and local agronomic advice.',
      severity: 'High',
      icon: '🍅',
      whenToSeekExpertHelp: 'Get expert help when lesion spread accelerates across multiple leaves or plants.',
    ),
    Disease(
      id: 'late-blight',
      name: 'Late Blight',
      affectedCrop: 'Tomato',
      symptoms: 'Water-soaked lesions, rapid leaf collapse and fruit damage.',
      causes: 'Cool, wet weather and persistent humidity.',
      riskFactors: 'Dense canopy and nearby infected plants.',
      prevention: 'Use resistant varieties and reduce humidity through canopy management.',
      management: 'Time intervention before the outbreak spreads widely; follow approved product labels.',
      severity: 'Critical',
      icon: '🍅',
      whenToSeekExpertHelp: 'Urgent support is advised if blight spreads quickly after rain or dew events.',
    ),
    Disease(
      id: 'anthracnose',
      name: 'Anthracnose',
      affectedCrop: 'Mango',
      symptoms: 'Dark sunken spots on fruit and leaves with poor quality output.',
      causes: 'Moisture, poor sanitation and weak orchard hygiene.',
      riskFactors: 'Frequent rainfall and damaged fruit tissue.',
      prevention: 'Maintain orchard hygiene and remove infected plant parts promptly.',
      management: 'Use approved orchard management and seek expert guidance for recurring outbreaks.',
      severity: 'Moderate',
      icon: '🥭',
      whenToSeekExpertHelp: 'Consult an orchard specialist if fruit lesions intensify on multiple trees.',
    ),
    Disease(
      id: 'powdery-mildew',
      name: 'Powdery Mildew',
      affectedCrop: 'Rose',
      symptoms: 'White powder-like coating on leaves and flowers with stunted growth.',
      causes: 'Dry warm weather and dense foliage.',
      riskFactors: 'Poor airflow and high humidity under crop canopy.',
      prevention: 'Maintain spacing, sanitize beds and reduce dense overcrowding.',
      management: 'Apply approved preventive programs and follow expert recommendations for recurring outbreaks.',
      severity: 'Medium',
      icon: '🌹',
      whenToSeekExpertHelp: 'Seek help if the disease spreads rapidly across buds and young foliage.',
    ),
    Disease(
      id: 'blight',
      name: 'Leaf Blight',
      affectedCrop: 'Maize',
      symptoms: 'Large necrotic lesions and early yellowing of leaf tissue.',
      causes: 'High humidity and susceptible planting material.',
      riskFactors: 'Repeated wet weather and narrow planting patterns.',
      prevention: 'Use resistant varieties and improve field airflow.',
      management: 'Follow approved crop protection plans and monitor on a fixed interval.',
      severity: 'Moderate',
      icon: '🌽',
      whenToSeekExpertHelp: 'Get expert advice when leaf blight remains active after initial interventions.',
    ),
  ];

  static Disease? findById(String id) {
    for (final disease in diseases) {
      if (disease.id == id) return disease;
    }
    return null;
  }

  static List<Disease> forCrop(String cropName) {
    if (cropName.isEmpty) return diseases;
    return diseases.where((disease) => disease.affectedCrop == cropName).toList();
  }
}
