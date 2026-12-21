import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/app_strings.dart';

enum AppLanguage { english, chinese }

/// Holds user-configurable settings for Resurrection Simulation : Another Life.
class AppSettings extends ChangeNotifier {
  static const String _langPrefKey = 'resurrection_sim_lang_v1';

  bool _soundEnabled = true;
  double _musicVolume = 0.7;
  bool _hapticsEnabled = true;
  bool _ambientParticlesEnabled = true;
  AppLanguage _language = AppLanguage.english;

  bool get soundEnabled => _soundEnabled;
  double get musicVolume => _musicVolume;
  bool get hapticsEnabled => _hapticsEnabled;
  bool get ambientParticlesEnabled => _ambientParticlesEnabled;
  AppLanguage get language => _language;

  Future<void> loadSavedPreferences() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? savedLang = prefs.getString(_langPrefKey);
      if (savedLang == 'chinese' && _language != AppLanguage.chinese) {
        _language = AppLanguage.chinese;
        AppStrings.current = _language;
        notifyListeners();
      }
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
