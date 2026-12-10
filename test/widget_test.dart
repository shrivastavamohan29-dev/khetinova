import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khetinova/main.dart';
import 'package:khetinova/screens/home_screen.dart';

void main() {
  testWidgets('AgriNova app loads', (WidgetTester tester) async {
    await tester.pumpWidget(const AgriNovaApp());

    expect(find.byType(AgriNovaApp), findsOneWidget);
  });

  testWidgets('Home screen includes premium learning card', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: HomeScreen(),
      ),
    );

    expect(find.text('AgriNova Learning'), findsOneWidget);
    expect(find.text('Master crops, diseases and modern farming.'), findsOneWidget);
  });
}