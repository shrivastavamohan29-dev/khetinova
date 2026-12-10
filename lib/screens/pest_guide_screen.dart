import 'package:flutter/material.dart';

import '../data/pest_data.dart';
import '../models/pest.dart';
import '../theme/app_theme.dart';

class PestGuideScreen extends StatefulWidget {
  const PestGuideScreen({super.key});

  @override
  State<PestGuideScreen> createState() => _PestGuideScreenState();
}

class _PestGuideScreenState extends State<PestGuideScreen> {
  final TextEditingController _searchController = TextEditingController();
  String selectedCrop = 'All';
  String selectedSeverity = 'All';

  List<String> get crops => ['All', ...PestData.pests.map((p) => p.affectedCrop).toSet()];

  List<String> get severityFilters => ['All', 'High', 'Moderate', 'Medium'];

  List<Pest> get filteredPests {
    final query = _searchController.text.trim().toLowerCase();
    return PestData.pests.where((pest) {
      final matchesCrop = selectedCrop == 'All' || pest.affectedCrop == selectedCrop;
      final matchesSeverity = selectedSeverity == 'All' || pest.severity == selectedSeverity;
      final matchesQuery = query.isEmpty ||
          pest.name.toLowerCase().contains(query) ||
          pest.affectedCrop.toLowerCase().contains(query) ||
          pest.symptoms.toLowerCase().contains(query) ||
          pest.prevention.toLowerCase().contains(query);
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
      appBar: AppBar(title: const Text('Pest Guide')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Pest & Crop Protection', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppTheme.textDark)),
              const SizedBox(height: 8),
              const Text('Search pests, crop damage and prevention plans.', style: TextStyle(fontSize: 14, color: AppTheme.textGrey)),
              const SizedBox(height: 18),
              TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  hintText: 'Search pest...',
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
                child: filteredPests.isEmpty
                    ? const Center(child: Text('No pest records found for this filter.'))
                    : ListView.builder(
                        itemCount: filteredPests.length,
                        itemBuilder: (context, index) {
                          final pest = filteredPests[index];
                          return InkWell(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => PestDetailScreen(pest: pest)),
                            ),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 14),
                              padding: const EdgeInsets.all(16),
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
                                      Text(pest.icon, style: const TextStyle(fontSize: 28)),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(pest.name, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: AppTheme.textDark)),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: AppTheme.lightGreen,
                                          borderRadius: BorderRadius.circular(14),
                                        ),
                                        child: Text(pest.severity, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.primaryGreen)),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Text('Affected crop: ${pest.affectedCrop}', style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.primaryGreen)),
                                  const SizedBox(height: 10),
                                  _InfoRow(title: 'Symptoms / Damage', text: pest.symptoms),
                                  _InfoRow(title: 'Prevention', text: pest.prevention),
                                  _InfoRow(title: 'Management', text: pest.management),
                                ],
                              ),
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

class PestDetailScreen extends StatelessWidget {
  final Pest pest;

  const PestDetailScreen({super.key, required this.pest});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: Text(pest.name)),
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
                      child: Center(child: Text(pest.icon, style: const TextStyle(fontSize: 30))),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(pest.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.textDark)),
                          const SizedBox(height: 6),
                          Text('Affected crop: ${pest.affectedCrop}', style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.primaryGreen)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              _InfoBlock(title: 'Symptoms / Damage', text: pest.symptoms),
              _InfoBlock(title: 'Prevention', text: pest.prevention),
              _InfoBlock(title: 'Management', text: pest.management),
              _InfoBlock(title: 'Severity', text: pest.severity),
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
