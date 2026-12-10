import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SellCropScreen extends StatefulWidget {
  const SellCropScreen({super.key});

  @override
  State<SellCropScreen> createState() => _SellCropScreenState();
}

class _SellCropScreenState extends State<SellCropScreen> {
  final cropController = TextEditingController();
  final quantityController = TextEditingController();
  final priceController = TextEditingController();

  @override
  void dispose() {
    cropController.dispose();
    quantityController.dispose();
    priceController.dispose();
    super.dispose();
  }

  void _publish() {
    if (cropController.text.trim().isEmpty ||
        quantityController.text.trim().isEmpty ||
        priceController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all crop details.')),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Crop listing created successfully.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('Sell Crop')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Create a crop listing', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
            const SizedBox(height: 8),
            const Text('Add your crop details and reach potential buyers.', style: TextStyle(color: AppTheme.textGrey)),
            const SizedBox(height: 24),
            TextField(controller: cropController, decoration: const InputDecoration(labelText: 'Crop name', hintText: 'e.g. Wheat')),
            const SizedBox(height: 14),
            TextField(controller: quantityController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Quantity (kg)')),
            const SizedBox(height: 14),
            TextField(controller: priceController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Expected price (₹/kg)')),
            const SizedBox(height: 22),
            SizedBox(width: double.infinity, height: 54, child: ElevatedButton.icon(onPressed: _publish, icon: const Icon(Icons.publish_rounded), label: const Text('Publish Listing'))),
          ],
        ),
      ),
    );
  }
}
