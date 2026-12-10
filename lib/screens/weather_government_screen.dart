import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'government_services_screen.dart';
import 'weather_screen.dart';

class WeatherGovernmentScreen extends StatefulWidget {
  const WeatherGovernmentScreen({super.key});

  @override
  State<WeatherGovernmentScreen> createState() => _WeatherGovernmentScreenState();
}

class _WeatherGovernmentScreenState extends State<WeatherGovernmentScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Weather & Govt Services'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Weather'),
            Tab(text: 'Government'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          WeatherScreen(),
          GovernmentServicesScreen(),
        ],
      ),
    );
  }
}

