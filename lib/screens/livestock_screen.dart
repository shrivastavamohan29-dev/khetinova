import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class LivestockScreen extends StatelessWidget {
  const LivestockScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppTheme.background,
    appBar: AppBar(title: const Text('Livestock Support')),
    body: ListView(padding: const EdgeInsets.all(20), children: const [
      Text('Livestock Health', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
      SizedBox(height: 8), Text('Get guidance for cattle, goat, sheep and poultry.'), SizedBox(height: 24),
      _Info(title: '🐄 Cattle', text: 'Health monitoring and issue reporting.'),
      SizedBox(height: 12), _Info(title: '🐐 Goat & Sheep', text: 'Symptoms, prevention and expert support.'),
      SizedBox(height: 12), _Info(title: '🐔 Poultry', text: 'Report visible issues and maintain health history.'),
    ]),
  );
}
class _Info extends StatelessWidget { final String title, text; const _Info({required this.title, required this.text}); @override Widget build(BuildContext c) => Card(child: ListTile(contentPadding: const EdgeInsets.all(16), title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)), subtitle: Padding(padding: const EdgeInsets.only(top: 6), child: Text(text)), trailing: const Icon(Icons.chevron_right_rounded))); }
