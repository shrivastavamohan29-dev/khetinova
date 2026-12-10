import '../models/agri_models.dart';

class MockData {
  static const List<Product> products = [
    Product(
      id: 'seed-1',
      name: 'Premium Wheat Seeds',
      category: 'Seeds',
      price: '₹1,299',
      rating: 4.8,
      seller: 'GreenRise Agro',
      description: 'High germination, drought-tolerant seeds for quality yield.',
    ),
    Product(
      id: 'fert-1',
      name: 'Organic Fertilizer',
      category: 'Fertilizers',
      price: '₹799',
      rating: 4.6,
      seller: 'SoilWise',
      description: 'Balanced nutrition for strong root and crop development.',
    ),
    Product(
      id: 'protection-1',
      name: 'Crop Protection Kit',
      category: 'Crop Protection',
      price: '₹1,499',
      rating: 4.7,
      seller: 'AgroGuard',
      description: 'Useful for seasonal crop health and pest prevention.',
    ),
    Product(
      id: 'irri-1',
      name: 'Drip Irrigation Kit',
      category: 'Irrigation',
      price: '₹2,499',
      rating: 4.9,
      seller: 'WaterSmart',
      description: 'Efficient water management for vegetables and orchard crops.',
    ),
  ];

  static const List<MarketPrice> marketPrices = [
    MarketPrice(
      crop: 'Wheat',
      price: '₹2,450',
      previous: '₹2,390',
      trend: '+2.5%',
      location: 'Punjab',
      market: 'Ludhiana APMC',
    ),
    MarketPrice(
      crop: 'Rice',
      price: '₹3,120',
      previous: '₹3,070',
      trend: '+1.6%',
      location: 'Haryana',
      market: 'Karnal Mandi',
    ),
    MarketPrice(
      crop: 'Maize',
      price: '₹2,080',
      previous: '₹2,150',
      trend: '-3.0%',
      location: 'Madhya Pradesh',
      market: 'Indore Mandi',
    ),
    MarketPrice(
      crop: 'Cotton',
      price: '₹6,350',
      previous: '₹6,200',
      trend: '+2.4%',
      location: 'Gujarat',
      market: 'Rajkot APMC',
    ),
  ];

  static const List<FarmerListing> listings = [
    FarmerListing(
      id: 'listing-1',
      crop: 'Rice',
      quantity: '1200 kg',
      price: '₹2,900 / quintal',
      location: 'Karnal',
      seller: 'Rajesh S.',
      status: 'Active',
    ),
    FarmerListing(
      id: 'listing-2',
      crop: 'Wheat',
      quantity: '800 kg',
      price: '₹2,520 / quintal',
      location: 'Ludhiana',
      seller: 'Harpreet K.',
      status: 'Offer Received',
    ),
    FarmerListing(
      id: 'listing-3',
      crop: 'Tomato',
      quantity: '600 kg',
      price: '₹14 / kg',
      location: 'Nashik',
      seller: 'Vikram P.',
      status: 'Sold',
    ),
  ];

  static const List<dynamic> diseases = [
    {
      'id': 'wheat-rust',
      'name': 'Leaf Rust',
      'crop': 'Wheat',
      'category': 'Disease',
      'symptoms': 'Orange-brown leaf pustules and premature yellowing.',
      'causes': 'Humid weather and susceptible wheat varieties.',
      'prevention': 'Use resistant varieties and maintain proper spacing.',
      'treatment': 'Follow approved fungicide products and expert guidance.',
      'risk': 'Moderate',
    },
    {
      'id': 'tomato-blight',
      'name': 'Early Blight',
      'crop': 'Tomato',
      'category': 'Disease',
      'symptoms': 'Dark lesions on leaves with concentric rings.',
      'causes': 'Warm, wet conditions and poor airflow.',
      'prevention': 'Prune leaves, reduce humidity and rotate crops.',
      'treatment': 'Use recommended disease management based on label instructions.',
      'risk': 'High',
    },
    {
      'id': 'rice-borer',
      'name': 'Stem Borer',
      'crop': 'Rice',
      'category': 'Pest',
      'symptoms': 'Dead hearts and white heads in the field.',
      'causes': 'Larval infestation during crop growth.',
      'prevention': 'Use proper field sanitation and pest monitoring.',
      'treatment': 'Coordinate with agronomy experts and approved plant protection products.',
      'risk': 'High',
    },
  ];

  static const List<Scheme> schemes = [
    Scheme(
      id: 'scheme-1',
      name: 'Kisan Credit Card Support',
      department: 'Ministry of Agriculture',
      eligibility: 'Small and marginal farmers with active landholding records.',
      benefits: 'Access to seasonal credit, crop loans and working capital support.',
      status: 'Open',
      type: 'Farmer Support',
    ),
    Scheme(
      id: 'scheme-2',
      name: 'PM-KISAN Support',
      department: 'Government of India',
      eligibility: 'Eligible farmer families meeting state verification requirements.',
      benefits: 'Direct income support to registered farmers.',
      status: 'Active',
      type: 'Central',
    ),
    Scheme(
      id: 'scheme-3',
      name: 'Micro Irrigation Assistance',
      department: 'State Agriculture Department',
      eligibility: 'Farmers adopting efficient irrigation technologies.',
      benefits: 'Subsidy support and equipment assistance for irrigation modernization.',
      status: 'Review',
      type: 'Equipment',
    ),
  ];

  static const List<String> learningCategories = [
    'All',
    'Field Crops',
    'Vegetable Science',
    'Fruit Science',
    'Flower Science',
    'Spice Crops',
    'Medicinal Crops',
    'Plantation Crops',
    'Livestock',
  ];
}
