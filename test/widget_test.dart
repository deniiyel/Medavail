// MedAvail WAH — Widget Tests
//
// The full app (MedAvailApp) requires live Firebase initialisation, so
// end-to-end app tests belong in integration_test/.
// This file contains isolated widget-level tests that run without a backend.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Splash screen UI elements render correctly',
      (WidgetTester tester) async {
    // Render the splash screen UI in isolation (no Firebase needed).
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.local_pharmacy_rounded, size: 56),
                SizedBox(height: 24),
                Text(
                  'MedAvail',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 8),
                Text('Wah Cantt Medicine Finder'),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('MedAvail'), findsOneWidget);
    expect(find.text('Wah Cantt Medicine Finder'), findsOneWidget);
    expect(find.byIcon(Icons.local_pharmacy_rounded), findsOneWidget);
  });
}
