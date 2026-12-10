class GovernmentServiceItem {
  final String serviceName;
  final String category;
  final String description;
  final String eligibility;
  final String statusLabel;

  const GovernmentServiceItem({
    required this.serviceName,
    required this.category,
    required this.description,
    required this.eligibility,
    required this.statusLabel,
  });
}

class GovernmentServiceData {
  static const List<GovernmentServiceItem> demoServices = [
    GovernmentServiceItem(
      serviceName: 'PM-Kisan Samman Nidhi',
      category: 'Government Schemes',
      description: 'Income support for eligible farmer families for agricultural needs and seasonal support.',
      eligibility: 'Registered cultivator households with valid land records',
      statusLabel: 'Demo eligibility data',
    ),
    GovernmentServiceItem(
      serviceName: 'Soil Health Card Scheme',
      category: 'Soil Health Services',
      description: 'Review soil nutrient status and get balanced input recommendations for better crop planning.',
      eligibility: 'Farmers seeking a soil nutrient and fertilizer assessment',
      statusLabel: 'Demo service info',
    ),
    GovernmentServiceItem(
      serviceName: 'Crop Insurance Support',
      category: 'Crop Insurance',
      description: 'Guidance on crop protection, risk mitigation and insurance-related documentation.',
      eligibility: 'Farmers with insurable crops and registered plots',
      statusLabel: 'Demo guidance only',
    ),
    GovernmentServiceItem(
      serviceName: 'Agriculture Department Advisory',
      category: 'Official Advisories',
      description: 'Updates on seasonal crop advice, pest warnings and recommended agronomic practices.',
      eligibility: 'All registered and active farmers',
      statusLabel: 'Demo advisory feed',
    ),
    GovernmentServiceItem(
      serviceName: 'Subsidy for Farm Inputs',
      category: 'Subsidies',
      description: 'Support for seeds, fertilizers, irrigation equipment and productivity-enhancing inputs.',
      eligibility: 'Eligible small and marginal farmers based on scheme criteria',
      statusLabel: 'Demo subsidy details',
    ),
    GovernmentServiceItem(
      serviceName: 'Farmer Service Centre',
      category: 'Farmer Services',
      description: 'Contact and guidance support for farm registration, crop advisory and departmental help.',
      eligibility: 'Farmers needing local support and rural service information',
      statusLabel: 'Demo local service info',
    ),
  ];
}
