import 'package:resurrection_simulation/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Start Menu displays title and Start, Settings, Exit buttons',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ResurrectionSimulationApp());

    expect(find.text('Resurrection Simulation'), findsOneWidget);
    expect(find.text('Another Life'), findsOneWidget);
    expect(find.byKey(const Key('menu_start_button')), findsOneWidget);
    expect(find.byKey(const Key('menu_settings_button')), findsOneWidget);
    expect(find.byKey(const Key('menu_exit_button')), findsOneWidget);
    expect(find.text('Start'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Exit'), findsOneWidget);
  });

  testWidgets('Tapping Start navigates to the simulation screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ResurrectionSimulationApp());

    await tester.tap(find.byKey(const Key('menu_start_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Entering Another Life...'), findsOneWidget);
    expect(find.text('Return to Menu'), findsOneWidget);
  });

  testWidgets('Tapping Settings navigates to the settings screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ResurrectionSimulationApp());

    await tester.tap(find.byKey(const Key('menu_settings_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Sound Effects'), findsOneWidget);
    expect(find.text('Haptic Feedback'), findsOneWidget);
    expect(find.text('Ambient Particles'), findsOneWidget);
  });

  testWidgets('Tapping Exit opens confirmation dialog',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ResurrectionSimulationApp());

    await tester.tap(find.byKey(const Key('menu_exit_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Exit Resurrection Simulation'), findsOneWidget);
  });
}
