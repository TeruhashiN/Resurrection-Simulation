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

  testWidgets('Tapping Start plays the intro story before entering Another Life',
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

    // Fate roll screen shows rarity pool and Roll Fate button
    expect(find.text('Roll Your Fate'), findsOneWidget);
    expect(find.textContaining('Alien • MYTHIC'), findsOneWidget);
    expect(find.textContaining('Hacker • EPIC'), findsOneWidget);
    expect(find.textContaining('Priest • RARE'), findsOneWidget);
    expect(find.textContaining('Royalty • COMMON'), findsOneWidget);
    expect(find.textContaining('Poor • COMMON'), findsOneWidget);

    // Tap Roll Fate and let the roll animation finish
    await tester.tap(find.byKey(const Key('roll_fate_button')));
    await tester.pump(const Duration(seconds: 2));

    expect(find.text('NEW IDENTITY'), findsOneWidget);
    expect(find.byKey(const Key('first_name_field')), findsOneWidget);
    expect(find.byKey(const Key('surname_field')), findsOneWidget);
    expect(find.text('SIGNATURE POWER'), findsOneWidget);
    expect(find.text('CONNECTED UNIQUE TRAIT'), findsOneWidget);
    expect(find.text('STARTING LIFE STATS'), findsOneWidget);
    expect(find.text('Intelligence'), findsOneWidget);
    expect(find.text('Skills'), findsOneWidget);
    expect(find.text('Powers (Mana)'), findsOneWidget);

    // Begin Another Life enters the playable life simulator with bottom dock
    await tester.tap(find.byKey(const Key('begin_life_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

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

    // At Age 1, School items should show Age 5+ lock badge
    await tester.tap(find.byKey(const Key('dock_school_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Age 5+'), findsOneWidget);

    // Dismiss School sheet and open Activities to verify Dungeon (Age 10+)
    await tester.tapAt(const Offset(10, 10));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byKey(const Key('dock_activities_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Normal Store'), findsOneWidget);
    expect(find.text('Black Market'), findsOneWidget);
    expect(find.textContaining('Enter Dungeon'), findsOneWidget);
    expect(find.text('Age 10+'), findsAtLeastNWidgets(2));
    expect(find.textContaining('Careers & Jobs'), findsOneWidget);

    // Dismiss Activities and open Bond to verify random family members
    await tester.tapAt(const Offset(10, 10));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byKey(const Key('dock_bond_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('Bonds • Family'), findsOneWidget);

    // Dismiss Bond and open Powers to verify Age 8+ awakening lock
    await tester.tapAt(const Offset(10, 10));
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
