import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SchemesScreen extends StatelessWidget {
  const SchemesScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppTheme.background,
    appBar: AppBar(title: const Text('Agriculture Schemes')),
    body: ListView(padding: const EdgeInsets.all(20), children: const [
      Text('Farmer Support', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
      SizedBox(height: 8), Text('Keep government schemes and farmer support information in one place.'), SizedBox(height: 24),
      _Scheme(title: 'Income Support', text: 'Explore farmer income-support information.'),
      SizedBox(height: 12), _Scheme(title: 'Crop Insurance', text: 'Check crop insurance related guidance.'),
      SizedBox(height: 12), _Scheme(title: 'Subsidies & Inputs', text: 'Explore agriculture input and equipment support.'),
    ]),
  );
}
class _Scheme extends StatelessWidget { final String title, text; const _Scheme({required this.title, required this.text}); @override Widget build(BuildContext c) => Card(child: ListTile(contentPadding: const EdgeInsets.all(16), leading: const Icon(Icons.account_balance_rounded, color: AppTheme.primaryGreen), title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)), subtitle: Padding(padding: const EdgeInsets.only(top: 6), child: Text(text)), trailing: const Icon(Icons.chevron_right_rounded))); }
