import 'package:flutter/material.dart';

import '../data/disease_data.dart';
import '../models/disease.dart';
import '../theme/app_theme.dart';

class DiseaseGuideScreen extends StatefulWidget {
  const DiseaseGuideScreen({super.key});

  @override
  State<DiseaseGuideScreen> createState() => _DiseaseGuideScreenState();
}

class _DiseaseGuideScreenState extends State<DiseaseGuideScreen> {
  final TextEditingController _searchController = TextEditingController();
  String selectedCrop = 'All';
  String selectedSeverity = 'All';

  List<String> get crops => ['All', ...DiseaseData.diseases.map((disease) => disease.affectedCrop).toSet()];

  List<String> get severityFilters => ['All', 'Critical', 'High', 'Moderate', 'Medium'];

  List<Disease> get filteredDiseases {
    final query = _searchController.text.trim().toLowerCase();
    return DiseaseData.diseases.where((disease) {
      final matchesCrop = selectedCrop == 'All' || disease.affectedCrop == selectedCrop;
      final matchesSeverity = selectedSeverity == 'All' || disease.severity == selectedSeverity;
      final matchesQuery = query.isEmpty ||
          disease.name.toLowerCase().contains(query) ||
          disease.affectedCrop.toLowerCase().contains(query) ||
          disease.symptoms.toLowerCase().contains(query) ||
          disease.prevention.toLowerCase().contains(query) ||
          disease.management.toLowerCase().contains(query);
      return matchesCrop && matchesSeverity && matchesQuery;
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
      appBar: AppBar(title: const Text('Disease Guide')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Crop Health & Protection',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppTheme.textDark),
              ),
              const SizedBox(height: 8),
              const Text(
                'Search disease, pests and prevention routines.',
                style: TextStyle(fontSize: 14, color: AppTheme.textGrey),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  hintText: 'Search disease...',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
              const SizedBox(height: 16),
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
              const SizedBox(height: 12),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: severityFilters.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final severity = severityFilters[index];
                    final selected = selectedSeverity == severity;
                    return ChoiceChip(
                      label: Text(severity),
                      selected: selected,
                      onSelected: (_) => setState(() => selectedSeverity = severity),
                      selectedColor: AppTheme.primaryGreen,
                      labelStyle: TextStyle(color: selected ? Colors.white : AppTheme.textDark, fontWeight: FontWeight.w700),
                    );
                  },
                ),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: filteredDiseases.isEmpty
                    ? const Center(child: Text('No diseases found for this search.'))
                    : ListView.builder(
                        itemCount: filteredDiseases.length,
                        itemBuilder: (context, index) {
                          final disease = filteredDiseases[index];
                          return InkWell(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => DiseaseDetailScreen(disease: disease)),
                            ),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 14),
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: AppTheme.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(disease.icon, style: const TextStyle(fontSize: 26)),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          disease.name,
                                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.textDark),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: AppTheme.lightGreen,
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          disease.severity,
                                          style: const TextStyle(color: AppTheme.primaryGreen, fontWeight: FontWeight.w700, fontSize: 11),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Affected crop: ${disease.affectedCrop}',
                                    style: const TextStyle(color: AppTheme.primaryGreen, fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 12),
                                  _InfoRow(title: 'Symptoms', text: disease.symptoms),
                                  _InfoRow(title: 'Causes', text: disease.causes),
                                  _InfoRow(title: 'Risk factors', text: disease.riskFactors),
                                  _InfoRow(title: 'Prevention', text: disease.prevention),
                                  _InfoRow(title: 'Management', text: disease.management),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8E5),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Text(
                  'Pesticide and medicine guidance should follow approved product labels and qualified agricultural expert advice.',
                  style: TextStyle(fontSize: 12, color: AppTheme.textDark, height: 1.5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DiseaseDetailScreen extends StatelessWidget {
  final Disease disease;

  const DiseaseDetailScreen({super.key, required this.disease});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: Text(disease.name)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: AppTheme.lightGreen,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Center(child: Text(disease.icon, style: const TextStyle(fontSize: 30))),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(disease.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.textDark)),
                          const SizedBox(height: 6),
                          Text('Affected crop: ${disease.affectedCrop}', style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.primaryGreen)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              _InfoBlock(title: 'Symptoms', text: disease.symptoms),
              _InfoBlock(title: 'Causes', text: disease.causes),
              _InfoBlock(title: 'Risk', text: disease.riskFactors),
              _InfoBlock(title: 'Prevention', text: disease.prevention),
              _InfoBlock(title: 'Management', text: disease.management),
              _InfoBlock(title: 'When to seek expert help', text: disease.whenToSeekExpertHelp),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String title;
  final String text;

  const _InfoRow({required this.title, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppTheme.textDark)),
          const SizedBox(height: 4),
          Text(text, style: const TextStyle(fontSize: 13, color: AppTheme.textGrey, height: 1.5)),
        ],
      ),
    );
  }
}

class _InfoBlock extends StatelessWidget {
  final String title;
  final String text;

  const _InfoBlock({required this.title, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.textDark)),
          const SizedBox(height: 8),
          Text(text, style: const TextStyle(fontSize: 13, color: AppTheme.textGrey, height: 1.6)),
        ],
      ),
    );
  }
}
