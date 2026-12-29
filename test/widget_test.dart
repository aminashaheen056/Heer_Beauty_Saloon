import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:heer_beauty_saloon/admin/admin_theme.dart';
import 'package:heer_beauty_saloon/theme/heer_theme.dart';

void main() {
  test('HeerColors exposes required brand palette values', () {
    expect(HeerColors.warmCream, equals(const Color(0xFFFFF7F0)));
    expect(HeerColors.dustyRose, equals(const Color(0xFFBD6877)));
    expect(HeerColors.elegantGold, equals(const Color(0xFFC9913D)));
    expect(HeerColors.blushPink, equals(const Color(0xFFD88C95)));
    expect(HeerColors.darkMocha, equals(const Color(0xFF49352E)));
    expect(HeerColors.softBeige, equals(const Color(0xFFE8DCCB)));
  });

  testWidgets('AdminUi.emptyState displays empty message and action', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: HeerTheme.lightTheme,
        home: Scaffold(
          body: AdminUi.emptyState(
            'No staff members added yet.',
            subtitle: 'Add active staff records in Staff Management.',
            action: TextButton(
              onPressed: () {},
              child: const Text('Add Staff'),
            ),
          ),
        ),
      ),
    );

    expect(find.text('No staff members added yet.'), findsOneWidget);
    expect(
      find.text('Add active staff records in Staff Management.'),
      findsOneWidget,
    );
    expect(find.text('Add Staff'), findsOneWidget);
  });

  testWidgets('AdminHBars shows empty period notice and formats non-empty data', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: HeerTheme.lightTheme,
        home: const Scaffold(
          body: Column(
            children: [
              AdminHBars(data: {}),
              AdminHBars(data: {'Hair Services': 15000}),
            ],
          ),
        ),
      ),
    );

    expect(find.text('No data for this period'), findsOneWidget);
    expect(find.text('Hair Services'), findsOneWidget);
    expect(find.text('Rs. 15,000'), findsOneWidget);
  });

  testWidgets('AdminBarChart renders bars and labels cleanly', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: HeerTheme.lightTheme,
        home: const Scaffold(
          body: AdminBarChart(
            data: [
              MapEntry('Mon', 0),
              MapEntry('Tue', 5000),
              MapEntry('Wed', 2500),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Mon'), findsOneWidget);
    expect(find.text('Tue'), findsOneWidget);
    expect(find.text('Wed'), findsOneWidget);
  });
}
