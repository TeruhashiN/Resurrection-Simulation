import 'dart:async';
import 'package:audioplayers/audioplayers.dart';

enum ButtonSoundType { primary, click, danger }

/// Plays lightweight UI button sound effects across Web, Android, iOS, and Desktop.
class SoundService {
  SoundService._();

  static final SoundService instance = SoundService._();

  AudioPlayer? _player;

  static const Map<ButtonSoundType, String> _assetPaths = {
    ButtonSoundType.primary: 'sounds/button_primary.wav',
    ButtonSoundType.click: 'sounds/button_click.wav',
    ButtonSoundType.danger: 'sounds/button_danger.wav',
  };

  void playButton(
    ButtonSoundType type, {
    required bool enabled,
    double volume = 0.7,
  }) {
    if (!enabled) return;
    unawaited(_play(type, volume));
  }

  Future<void> _play(ButtonSoundType type, double volume) async {
    final String? path = _assetPaths[type];
    if (path == null) return;

    try {
      _player ??= AudioPlayer();
      await _player!.stop();
      await _player!.setVolume(volume.clamp(0.0, 1.0));
      await _player!.play(AssetSource(path));
    } catch (_) {
      // Ignore audio errors in headless/test environments or before user gesture.
    }
  }
}
