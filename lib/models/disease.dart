class Disease {
  final String id;
  final String name;
  final String affectedCrop;
  final String symptoms;
  final String causes;
  final String riskFactors;
  final String prevention;
  final String management;
  final String severity;
  final String icon;
  final String whenToSeekExpertHelp;

  const Disease({
    required this.id,
    required this.name,
    required this.affectedCrop,
    required this.symptoms,
    required this.causes,
    required this.riskFactors,
    required this.prevention,
    required this.management,
    required this.severity,
    required this.icon,
    required this.whenToSeekExpertHelp,
  });
}
