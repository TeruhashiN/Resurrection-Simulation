import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import '../utils/app_strings.dart';

enum AppLanguage { english, chinese }

enum AppBackgroundTheme {
  cosmicIndigo,
  oledNight,
  warmSepia,
  forestCalm,
  oceanSlate,
  velvetDusk,
}

extension AppBackgroundThemeMeta on AppBackgroundTheme {
  String get label => switch (this) {
        AppBackgroundTheme.cosmicIndigo => 'Cosmic Indigo',
        AppBackgroundTheme.oledNight => 'OLED Pitch Dark',
        AppBackgroundTheme.warmSepia => 'Warm Eye-Care',
        AppBackgroundTheme.forestCalm => 'Deep Forest Calm',
        AppBackgroundTheme.oceanSlate => 'Soft Ocean Slate',
        AppBackgroundTheme.velvetDusk => 'Velvet Twilight',
      };

  String get subtitle => switch (this) {
        AppBackgroundTheme.cosmicIndigo => 'Classic starry indigo',
        AppBackgroundTheme.oledNight => 'Ultra low glare',
        AppBackgroundTheme.warmSepia => 'Low blue-light warm',
        AppBackgroundTheme.forestCalm => 'Relaxing pine green',
        AppBackgroundTheme.oceanSlate => 'Balanced matte slate',
        AppBackgroundTheme.velvetDusk => 'Gentle warm plum',
      };

  List<Color> get gradientColors => switch (this) {
        AppBackgroundTheme.cosmicIndigo => const [
            AppTheme.deepNight,
            AppTheme.midnightIndigo,
            AppTheme.twilightViolet,
            AppTheme.deepNight,
          ],
        AppBackgroundTheme.oledNight => const [
            Color(0xFF040507),
            Color(0xFF0B0E14),
            Color(0xFF10151E),
            Color(0xFF040507),
          ],
        AppBackgroundTheme.warmSepia => const [
            Color(0xFF16110C),
            Color(0xFF231B14),
            Color(0xFF2E2219),
            Color(0xFF140F0B),
          ],
        AppBackgroundTheme.forestCalm => const [
            Color(0xFF071411),
            Color(0xFF0F231E),
            Color(0xFF153129),
            Color(0xFF071310),
          ],
        AppBackgroundTheme.oceanSlate => const [
            Color(0xFF0C151F),
            Color(0xFF152333),
            Color(0xFF1E3044),
            Color(0xFF0B141D),
          ],
        AppBackgroundTheme.velvetDusk => const [
            Color(0xFF160C19),
            Color(0xFF26142A),
            Color(0xFF331B36),
            Color(0xFF140B17),
          ],
      };

  List<Color> get sheetColors => switch (this) {
        AppBackgroundTheme.cosmicIndigo => const [
            AppTheme.midnightIndigo,
            AppTheme.deepNight,
          ],
        AppBackgroundTheme.oledNight => const [
            Color(0xFF0E1118),
            Color(0xFF050608),
          ],
        AppBackgroundTheme.warmSepia => const [
            Color(0xFF241B14),
            Color(0xFF15100C),
          ],
        AppBackgroundTheme.forestCalm => const [
            Color(0xFF10241F),
            Color(0xFF071411),
          ],
        AppBackgroundTheme.oceanSlate => const [
            Color(0xFF162434),
            Color(0xFF0C151F),
          ],
        AppBackgroundTheme.velvetDusk => const [
            Color(0xFF27142B),
            Color(0xFF150B18),
          ],
      };

  Color get glowPrimary => switch (this) {
        AppBackgroundTheme.cosmicIndigo => AppTheme.accentLavender,
        AppBackgroundTheme.oledNight => const Color(0xFF475569),
        AppBackgroundTheme.warmSepia => const Color(0xFFD99B5E),
        AppBackgroundTheme.forestCalm => const Color(0xFF4FD1A5),
        AppBackgroundTheme.oceanSlate => const Color(0xFF60A5FA),
        AppBackgroundTheme.velvetDusk => const Color(0xFFD97BB8),
      };

  Color get glowSecondary => switch (this) {
        AppBackgroundTheme.cosmicIndigo => AppTheme.accentCyan,
        AppBackgroundTheme.oledNight => const Color(0xFF334155),
        AppBackgroundTheme.warmSepia => const Color(0xFFB57C4A),
        AppBackgroundTheme.forestCalm => const Color(0xFF38BDF8),
        AppBackgroundTheme.oceanSlate => const Color(0xFF7CE8FF),
        AppBackgroundTheme.velvetDusk => const Color(0xFFA78BFA),
      };
}

/// Holds user-configurable settings for Resurrection Simulation : Another Life.
class AppSettings extends ChangeNotifier {
  static const String _langPrefKey = 'resurrection_sim_lang_v1';
  static const String _bgPrefKey = 'resurrection_sim_bg_v1';

  /// Live notifier listened to by DreamBackground & modal sheets app-wide.
  static final ValueNotifier<AppBackgroundTheme> backgroundNotifier =
      ValueNotifier<AppBackgroundTheme>(AppBackgroundTheme.cosmicIndigo);

  bool _soundEnabled = true;
  double _musicVolume = 0.7;
  bool _hapticsEnabled = true;
  bool _ambientParticlesEnabled = true;
  AppLanguage _language = AppLanguage.english;
  AppBackgroundTheme _backgroundTheme = AppBackgroundTheme.cosmicIndigo;

  bool get soundEnabled => _soundEnabled;
  double get musicVolume => _musicVolume;
  bool get hapticsEnabled => _hapticsEnabled;
  bool get ambientParticlesEnabled => _ambientParticlesEnabled;
  AppLanguage get language => _language;
  AppBackgroundTheme get backgroundTheme => _backgroundTheme;

  Future<void> loadSavedPreferences() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      bool changed = false;
      final String? savedLang = prefs.getString(_langPrefKey);
      if (savedLang == 'chinese' && _language != AppLanguage.chinese) {
        _language = AppLanguage.chinese;
        AppStrings.current = _language;
        changed = true;
      }
      final String? savedBg = prefs.getString(_bgPrefKey);
      if (savedBg != null) {
        for (final theme in AppBackgroundTheme.values) {
          if (theme.name == savedBg && _backgroundTheme != theme) {
            _backgroundTheme = theme;
            backgroundNotifier.value = theme;
            changed = true;
            break;
          }
        }
      }
      if (changed) notifyListeners();
    } catch (_) {
      // Ignore storage errors in headless/test environments.
    }
  }

  void setBackgroundTheme(AppBackgroundTheme value) {
    if (_backgroundTheme == value) return;
    _backgroundTheme = value;
    backgroundNotifier.value = value;
    notifyListeners();
    unawaited(_persistBackgroundTheme(value));
  }

  Future<void> _persistBackgroundTheme(AppBackgroundTheme value) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_bgPrefKey, value.name);
    } catch (_) {
      // Ignore storage errors in headless/test environments.
    }
  }

  void setLanguage(AppLanguage value) {
    if (_language == value) return;
    _language = value;
    AppStrings.current = value;
    notifyListeners();
    unawaited(_persistLanguage(value));
  }

  Future<void> _persistLanguage(AppLanguage value) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_langPrefKey, value.name);
    } catch (_) {
      // Ignore storage errors in headless/test environments.
    }
  }

  void setSoundEnabled(bool value) {
    if (_soundEnabled == value) return;
    _soundEnabled = value;
    notifyListeners();
  }

  void setMusicVolume(double value) {
    final clamped = value.clamp(0.0, 1.0);
    if (_musicVolume == clamped) return;
    _musicVolume = clamped;
    notifyListeners();
  }

  void setHapticsEnabled(bool value) {
    if (_hapticsEnabled == value) return;
    _hapticsEnabled = value;
    notifyListeners();
  }

  void setAmbientParticlesEnabled(bool value) {
    if (_ambientParticlesEnabled == value) return;
    _ambientParticlesEnabled = value;
    notifyListeners();
  }
}
