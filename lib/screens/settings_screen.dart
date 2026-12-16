import 'package:material_ui/material_ui.dart';
import '../models/app_settings.dart';
import '../services/sound_service.dart';
import '../theme/app_theme.dart';
import '../widgets/dream_background.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.settings,
  });

  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            title: const Text(
              'Settings',
              style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.8),
            ),
          ),
          body: DreamBackground(
            animateParticles: settings.ambientParticlesEnabled,
            child: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      _SettingsCard(
                        title: 'Audio',
                        children: [
                          SwitchListTile.adaptive(
                            title: const Text('Sound Effects'),
                            subtitle: const Text('Enable ambient and UI audio'),
                            value: settings.soundEnabled,
                            activeColor: AppTheme.accentCyan,
                            onChanged: (value) {
                              settings.setSoundEnabled(value);
                              if (value) {
                                SoundService.instance.playButton(
                                  ButtonSoundType.click,
                                  enabled: true,
                                );
                              }
                            },
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Ambience Volume',
                                      style: TextStyle(fontSize: 15),
                                    ),
                                    Text(
                                      '${(settings.musicVolume * 100).round()}%',
                                      style: const TextStyle(
                                        color: AppTheme.accentCyan,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                                Slider.adaptive(
                                  value: settings.musicVolume,
                                  activeColor: AppTheme.accentCyan,
                                  onChanged: settings.soundEnabled
                                      ? settings.setMusicVolume
                                      : null,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _SettingsCard(
                        title: 'Experience',
                        children: [
                          SwitchListTile.adaptive(
                            title: const Text('Haptic Feedback'),
                            subtitle: const Text(
                              'Subtle tactile response on button taps',
                            ),
                            value: settings.hapticsEnabled,
                            activeColor: AppTheme.accentCyan,
                            onChanged: (value) {
                              SoundService.instance.playButton(
                                ButtonSoundType.click,
                                enabled: settings.soundEnabled,
                              );
                              settings.setHapticsEnabled(value);
                            },
                          ),
                          const Divider(height: 1, color: Colors.white12),
                          SwitchListTile.adaptive(
                            title: const Text('Ambient Particles'),
                            subtitle: const Text(
                              'Animated floating light orbs in the background',
                            ),
                            value: settings.ambientParticlesEnabled,
                            activeColor: AppTheme.accentCyan,
                            onChanged: (value) {
                              SoundService.instance.playButton(
                                ButtonSoundType.click,
                                enabled: settings.soundEnabled,
                              );
                              settings.setAmbientParticlesEnabled(value);
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.midnightIndigo.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppTheme.accentLavender.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
            child: Text(
              title.toUpperCase(),
              style: const TextStyle(
                color: AppTheme.accentLavender,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.4,
              ),
            ),
          ),
          ...children,
        ],
      ),
    );
  }
}
