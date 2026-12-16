import 'package:flutter/foundation.dart';

/// Holds user-configurable settings for Resurrection Simulation : Another Life.
class AppSettings extends ChangeNotifier {
  bool _soundEnabled = true;
  double _musicVolume = 0.7;
  bool _hapticsEnabled = true;
  bool _ambientParticlesEnabled = true;

  bool get soundEnabled => _soundEnabled;
  double get musicVolume => _musicVolume;
  bool get hapticsEnabled => _hapticsEnabled;
  bool get ambientParticlesEnabled => _ambientParticlesEnabled;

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
