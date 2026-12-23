import 'dart:async';
import 'package:audioplayers/audioplayers.dart';

enum ButtonSoundType {
  primary,
  click,
  danger,
  chest,
  sword,
  magic,
  enemyHit,
  heal,
  bossRoar,
}

/// Plays lightweight UI button sound effects across Web, Android, iOS, and Desktop.
class SoundService {
  SoundService._();

  static final SoundService instance = SoundService._();

  AudioPlayer? _player;
  AudioPlayer? _voicePlayer;

  static const Map<ButtonSoundType, String> _assetPaths = {
    ButtonSoundType.primary: 'sounds/button_primary.wav',
    ButtonSoundType.click: 'sounds/button_click.wav',
    ButtonSoundType.danger: 'sounds/button_danger.wav',
    ButtonSoundType.chest: 'sounds/chest_open.wav',
    ButtonSoundType.sword: 'sounds/sword_slash.wav',
    ButtonSoundType.magic: 'sounds/magic_cast.wav',
    ButtonSoundType.enemyHit: 'sounds/enemy_hit.wav',
    ButtonSoundType.heal: 'sounds/heal_chime.wav',
    ButtonSoundType.bossRoar: 'sounds/boss_roar.wav',
  };

  void playButton(
    ButtonSoundType type, {
    required bool enabled,
    double volume = 0.7,
  }) {
    if (!enabled) return;
    unawaited(_play(type, volume));
  }

  void playVoice(String assetPath, {required bool enabled, double volume = 0.9}) {
    if (!enabled) return;
    unawaited(_playVoice(assetPath, volume));
  }

  void stopVoice() {
    unawaited(_stopVoice());
  }

  Future<void> _playVoice(String assetPath, double volume) async {
    try {
      _voicePlayer ??= AudioPlayer();
      await _voicePlayer!.stop();
      await _voicePlayer!.setVolume(volume.clamp(0.0, 1.0));
      await _voicePlayer!.play(AssetSource(assetPath));
    } catch (_) {
      // Ignore audio errors in headless/test environments or before user gesture.
    }
  }

  Future<void> _stopVoice() async {
    try {
      await _voicePlayer?.stop();
    } catch (_) {
      // Ignore errors in headless/test environments.
    }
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
