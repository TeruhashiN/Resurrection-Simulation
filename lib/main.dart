import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'models/app_settings.dart';
import 'screens/start_menu_screen.dart';
import 'services/achievement_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait orientation for a focused mobile experience on iOS & Android.
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Style system status and navigation bars to blend with the dark theme.
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: AppTheme.deepNight,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const ResurrectionSimulationApp());
}

class ResurrectionSimulationApp extends StatefulWidget {
  const ResurrectionSimulationApp({super.key});

  @override
  State<ResurrectionSimulationApp> createState() =>
      _ResurrectionSimulationAppState();
}

class _ResurrectionSimulationAppState extends State<ResurrectionSimulationApp> {
  final AppSettings _settings = AppSettings();

  @override
  void initState() {
    super.initState();
    _settings.loadSavedPreferences();
    AchievementService.instance.load();
  }

  @override
  void dispose() {
    _settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Resurrection Simulation : Another Life',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: StartMenuScreen(settings: _settings),
    );
  }
}
