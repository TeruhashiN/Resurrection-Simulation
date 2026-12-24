import 'package:material_ui/material_ui.dart';
import '../models/app_settings.dart';
import '../services/achievement_service.dart';
import '../services/sound_service.dart';
import '../theme/app_theme.dart';
import '../utils/app_strings.dart';
import '../widgets/dream_background.dart';
import 'achievements_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.settings,
  });

  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final achievements = AchievementService.instance;
    achievements.load();
    return ListenableBuilder(
      listenable: Listenable.merge([settings, achievements]),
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
                      const SizedBox(height: 16),
                      _SettingsCard(
                        title: AppStrings.t('Background & Eye Comfort'),
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppStrings.t(
                                    'Choose a soothing background theme that feels comfortable for your eyes.',
                                  ),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppTheme.mutedText,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                GridView.count(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 10,
                                  mainAxisSpacing: 10,
                                  childAspectRatio: 2.05,
                                  children: AppBackgroundTheme.values.map((bg) {
                                    final bool selected =
                                        settings.backgroundTheme == bg;
                                    return _BackgroundThemeCard(
                                      key: Key('bg_theme_${bg.name}'),
                                      theme: bg,
                                      selected: selected,
                                      onTap: () {
                                        SoundService.instance.playButton(
                                          ButtonSoundType.click,
                                          enabled: settings.soundEnabled,
                                        );
                                        settings.setBackgroundTheme(bg);
                                      },
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _SettingsCard(
                        title: AppStrings.t('Achievements & Records'),
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                key: const Key('settings_achievements_button'),
                                borderRadius: BorderRadius.circular(14),
                                onTap: () {
                                  SoundService.instance.playButton(
                                    ButtonSoundType.primary,
                                    enabled: settings.soundEnabled,
                                  );
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => AchievementsScreen(
                                        settings: settings,
                                      ),
                                    ),
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    color: AppTheme.deepNight
                                        .withValues(alpha: 0.62),
                                    border: Border.all(
                                      color: const Color(0xFFFFD166)
                                          .withValues(alpha: 0.42),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 42,
                                        height: 42,
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          color: const Color(0xFFFFD166)
                                              .withValues(alpha: 0.16),
                                          border: Border.all(
                                            color: const Color(0xFFFFD166)
                                                .withValues(alpha: 0.5),
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.emoji_events_rounded,
                                          color: Color(0xFFFFD166),
                                          size: 22,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    AppStrings.t(
                                                      'Overall Achievements',
                                                    ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      color: AppTheme.softWhite,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Text(
                                                  '${achievements.unlockedCount}/${achievements.totalCount}',
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w800,
                                                    color: Color(0xFFFFD166),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              AppStrings.t(
                                                'View all-time milestones & lifetime records across every life.',
                                              ),
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: AppTheme.mutedText,
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(5),
                                              child: LinearProgressIndicator(
                                                value: achievements.progress,
                                                minHeight: 5,
                                                backgroundColor: Colors.white12,
                                                valueColor:
                                                    const AlwaysStoppedAnimation<
                                                        Color>(
                                                  Color(0xFFFFD166),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      const Icon(
                                        Icons.chevron_right_rounded,
                                        color: Color(0xFFFFD166),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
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

class _BackgroundThemeCard extends StatelessWidget {
  const _BackgroundThemeCard({
    super.key,
    required this.theme,
    required this.selected,
    required this.onTap,
  });

  final AppBackgroundTheme theme;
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
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: theme.gradientColors,
            ),
            border: Border.all(
              color: selected
                  ? AppTheme.accentCyan
                  : theme.glowPrimary.withValues(alpha: 0.4),
              width: selected ? 1.8 : 1.0,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [theme.glowPrimary, theme.glowSecondary],
                  ),
                  border: Border.all(color: Colors.white24),
                ),
                child: selected
                    ? const Icon(
                        Icons.check_rounded,
                        size: 14,
                        color: Color(0xFF070B1E),
                      )
                    : null,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.t(theme.label),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: selected
                            ? AppTheme.accentCyan
                            : AppTheme.softWhite,
                      ),
                    ),
                    Text(
                      AppStrings.t(theme.subtitle),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppTheme.mutedText,
                      ),
                    ),
                  ],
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
