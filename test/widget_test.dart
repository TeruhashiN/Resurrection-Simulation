import 'package:resurrection_simulation/main.dart';
import 'package:material_ui/material_ui.dart';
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

  testWidgets(
      'Tapping Start plays the intro story before entering Another Life',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ResurrectionSimulationApp());

    await tester.tap(find.byKey(const Key('menu_start_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Page 1: accident
    expect(find.text('The Final Crossing'), findsOneWidget);

    // Advance through all 4 story pages
    for (int i = 0; i < 3; i++) {
      await tester.tap(find.byKey(const Key('story_continue_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    // Final page offers to choose next life
    expect(find.text('Your Choice Awaits'), findsOneWidget);
    expect(find.text('Choose Next Life'), findsOneWidget);

    await tester.tap(find.byKey(const Key('story_continue_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Role selection screen shows Royalty & Poor unlocked, other roles locked
    expect(find.text('Choose Your Character'), findsOneWidget);
    expect(find.byKey(const Key('select_origin_royalty')), findsOneWidget);
    expect(find.byKey(const Key('select_origin_poor')), findsOneWidget);
    expect(find.text('LOCKED'), findsNWidgets(3));

    // Select Royalty to preview identity & stats
    await tester.tap(find.byKey(const Key('select_origin_royalty')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Scroll slightly so full identity & stats card is visible in 800x600 viewport
    await tester.drag(find.byType(ListView).first, const Offset(0, -300));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('NEW IDENTITY'), findsOneWidget);
    expect(find.byKey(const Key('first_name_field')), findsOneWidget);
    expect(find.byKey(const Key('surname_field')), findsOneWidget);
    expect(find.text('SIGNATURE POWER'), findsOneWidget);
    expect(find.text('CONNECTED UNIQUE TRAIT'), findsOneWidget);
    await tester.drag(find.byType(ListView).first, const Offset(0, -300));
    await tester.pump();
    expect(find.text('STARTING LIFE STATS'), findsOneWidget);
    expect(find.text('Intelligence'), findsOneWidget);
    expect(find.text('Skills'), findsOneWidget);
    expect(find.text('Powers (Mana)'), findsOneWidget);

    // Begin Another Life enters the playable life simulator with bottom dock
    await tester.tap(find.byKey(const Key('begin_life_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byKey(const Key('appbar_settings_button')), findsOneWidget);
    expect(find.byKey(const Key('appbar_inventory_button')), findsOneWidget);
    expect(find.byKey(const Key('dock_school_button')), findsOneWidget);
    expect(find.byKey(const Key('dock_bond_button')), findsOneWidget);
    expect(find.byKey(const Key('dock_age_button')), findsOneWidget);
    expect(find.byKey(const Key('dock_powers_button')), findsOneWidget);
    expect(find.byKey(const Key('dock_activities_button')), findsOneWidget);

    // Tap + Age to advance to Age 1
    await tester.tap(find.byKey(const Key('dock_age_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Turned Age 1'), findsOneWidget);

    // At Age 1, School hub shows Education & Campus and Classes & Training (Age 5+ lock)
    await tester.tap(find.byKey(const Key('dock_school_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Education & Campus'), findsOneWidget);
    expect(find.text('Classes & Training'), findsOneWidget);
    expect(find.text('Age 5+'), findsNWidgets(2));

    // Dismiss full-screen School view and open Activities Category Hub
    await tester.tap(find.byKey(const Key('sheet_close_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byKey(const Key('dock_activities_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Royalty'), findsOneWidget);
    expect(find.text('Gear & Market'), findsOneWidget);
    expect(find.text('Adventure & Combat'), findsOneWidget);
    expect(find.text('Career'), findsOneWidget);
    expect(find.text('Lifestyle'), findsOneWidget);
    expect(find.text('Bet & Games'), findsOneWidget);
    expect(find.text('Surrender'), findsOneWidget);

    // Open Gear & Market category to verify Normal Store & Black Market
    await tester.tap(find.text('Gear & Market'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Normal Store'), findsOneWidget);
    expect(find.text('Black Market'), findsOneWidget);

    // Dismiss Activities and open Bond to verify random family members
    await tester.tap(find.byKey(const Key('sheet_close_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byKey(const Key('dock_bond_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('Bonds • Family'), findsOneWidget);

    // Dismiss Bond and open Powers to verify Age 8+ awakening lock
    await tester.tap(find.byKey(const Key('sheet_close_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byKey(const Key('dock_powers_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Age 8+'), findsOneWidget);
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

    await tester.drag(find.byType(ListView).first, const Offset(0, -350));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Warm Eye-Care'), findsOneWidget);
    expect(find.text('OLED Pitch Dark'), findsOneWidget);

    await tester.drag(find.byType(ListView).first, const Offset(0, -450));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.byKey(const Key('settings_achievements_button')), findsOneWidget);
    expect(find.text('Overall Achievements'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const Key('settings_achievements_button')),
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('settings_achievements_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('All-Time Milestones'), findsOneWidget);
    expect(find.text('Another Beginning'), findsOneWidget);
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
