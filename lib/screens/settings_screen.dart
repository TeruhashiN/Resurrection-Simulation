import 'package:material_ui/material_ui.dart';
import '../models/app_settings.dart';
import '../services/sound_service.dart';
import '../theme/app_theme.dart';
import '../utils/app_strings.dart';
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
        final AppStrings s = AppStrings(settings.language);
        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            title: Text(
              s.settings,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
              ),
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
                        title: s.languageSection,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.languageSubtitle,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppTheme.mutedText,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _LanguageChip(
                                        key: const Key('lang_english_button'),
                                        label: 'English',
                                        selected: settings.language ==
                                            AppLanguage.english,
                                        onTap: () {
                                          SoundService.instance.playButton(
                                            ButtonSoundType.click,
                                            enabled: settings.soundEnabled,
                                          );
                                          settings.setLanguage(
                                            AppLanguage.english,
                                          );
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: _LanguageChip(
                                        key: const Key('lang_chinese_button'),
                                        label: '中文 (简体)',
                                        selected: settings.language ==
                                            AppLanguage.chinese,
                                        onTap: () {
                                          SoundService.instance.playButton(
                                            ButtonSoundType.click,
                                            enabled: settings.soundEnabled,
                                          );
                                          settings.setLanguage(
                                            AppLanguage.chinese,
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _SettingsCard(
                        title: s.audioSection,
                        children: [
                          SwitchListTile.adaptive(
                            title: Text(s.soundEffects),
                            subtitle: Text(s.soundEffectsSub),
                            value: settings.soundEnabled,
                            activeThumbColor: AppTheme.accentCyan,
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
                                    Text(
                                      s.ambienceVolume,
                                      style: const TextStyle(fontSize: 15),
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
                        title: s.experienceSection,
                        children: [
                          SwitchListTile.adaptive(
                            title: Text(s.haptics),
                            subtitle: Text(s.hapticsSub),
                            value: settings.hapticsEnabled,
                            activeThumbColor: AppTheme.accentCyan,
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
                            title: Text(s.ambientParticles),
                            subtitle: Text(s.ambientParticlesSub),
                            value: settings.ambientParticlesEnabled,
                            activeThumbColor: AppTheme.accentCyan,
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

class _LanguageChip extends StatelessWidget {
  const _LanguageChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: selected
                ? AppTheme.accentCyan.withValues(alpha: 0.18)
                : AppTheme.deepNight.withValues(alpha: 0.6),
            border: Border.all(
              color: selected
                  ? AppTheme.accentCyan
                  : AppTheme.accentLavender.withValues(alpha: 0.3),
              width: selected ? 1.6 : 1.0,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (selected) ...[
                const Icon(
                  Icons.check_circle_rounded,
                  size: 16,
                  color: AppTheme.accentCyan,
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: selected ? AppTheme.accentCyan : AppTheme.softWhite,
                ),
              ),
            ],
          ),
        ),
      ),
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
      child: Material(
        type: MaterialType.transparency,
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
      ),
    );
  }
}
