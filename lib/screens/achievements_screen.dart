import 'package:material_ui/material_ui.dart';
import '../models/app_settings.dart';
import '../services/achievement_service.dart';
import '../services/sound_service.dart';
import '../theme/app_theme.dart';
import '../utils/app_strings.dart';
import '../widgets/dream_background.dart';

class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({
    super.key,
    required this.settings,
  });

  final AppSettings settings;

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> {
  AchievementCategory? _selectedCategory;

  @override
  void initState() {
    super.initState();
    AchievementService.instance.load();
  }

  String _formatCompactCash(int amount) {
    if (amount >= 1000000) {
      return '\$${(amount / 1000000).toStringAsFixed(1)}M';
    }
    if (amount >= 1000) {
      return '\$${(amount / 1000).toStringAsFixed(1)}K';
    }
    return '\$$amount';
  }

  Future<void> _confirmReset(BuildContext context) async {
    SoundService.instance.playButton(
      ButtonSoundType.danger,
      enabled: widget.settings.soundEnabled,
    );
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.midnightIndigo,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: AppTheme.exitCoral.withValues(alpha: 0.45),
          ),
        ),
        title: Text(
          AppStrings.t('Reset Achievements?'),
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            color: AppTheme.softWhite,
          ),
        ),
        content: Text(
          AppStrings.t(
            'This will clear all overall achievements and lifetime records across every playthrough. This cannot be undone.',
          ),
          style: const TextStyle(
            color: AppTheme.mutedText,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(AppStrings.t('Cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.exitCoral,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(AppStrings.t('Reset All')),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await AchievementService.instance.resetAll();
    }
  }

  @override
  Widget build(BuildContext context) {
    final achievements = AchievementService.instance;
    return ListenableBuilder(
      listenable: Listenable.merge([widget.settings, achievements]),
      builder: (context, _) {
        final List<AchievementDef> filtered = _selectedCategory == null
            ? kAllAchievements
            : kAllAchievements
                .where((a) => a.category == _selectedCategory)
                .toList();

        // Sort unlocked first within current filter for clarity
        final List<AchievementDef> ordered = [
          ...filtered.where((a) => achievements.isUnlocked(a.id)),
          ...filtered.where((a) => !achievements.isUnlocked(a.id)),
        ];

        final int percent = (achievements.progress * 100).round();

        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            title: Text(
              AppStrings.t('Overall Achievements'),
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
            ),
            actions: [
              if (achievements.unlockedCount > 0)
                IconButton(
                  tooltip: AppStrings.t('Reset Achievements?'),
                  onPressed: () => _confirmReset(context),
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppTheme.exitCoral,
                    size: 21,
                  ),
                ),
            ],
          ),
          body: DreamBackground(
            animateParticles: widget.settings.ambientParticlesEnabled,
            child: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Column(
                    children: [
                      // Overall progress & global records summary
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            color:
                                AppTheme.midnightIndigo.withValues(alpha: 0.78),
                            border: Border.all(
                              color: const Color(0xFFFFD166)
                                  .withValues(alpha: 0.4),
                            ),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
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
                                      size: 24,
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
                                                  'All-Time Milestones',
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w800,
                                                  color: AppTheme.softWhite,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              '${achievements.unlockedCount} / ${achievements.totalCount} ($percent%)',
                                              style: const TextStyle(
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w800,
                                                color: Color(0xFFFFD166),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          child: LinearProgressIndicator(
                                            value: achievements.progress,
                                            minHeight: 7,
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
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  _RecordPill(
                                    label: AppStrings.t('Best Age'),
                                    value: '${achievements.highestAgeEver}',
                                    color: AppTheme.accentCyan,
                                  ),
                                  const SizedBox(width: 6),
                                  _RecordPill(
                                    label: AppStrings.t('Peak Cash'),
                                    value: _formatCompactCash(
                                      achievements.highestCashEver,
                                    ),
                                    color: const Color(0xFFFFD166),
                                  ),
                                  const SizedBox(width: 6),
                                  _RecordPill(
                                    label: AppStrings.t('Dungeons'),
                                    value:
                                        '${achievements.totalDungeonsCleared}',
                                    color: const Color(0xFFFF9F43),
                                  ),
                                  const SizedBox(width: 6),
                                  _RecordPill(
                                    label: AppStrings.t('Races'),
                                    value: '${achievements.totalRacesWon}',
                                    color: const Color(0xFF4ADE80),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Category filter chips
                      SizedBox(
                        height: 36,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          children: [
                            _CategoryChip(
                              label: AppStrings.t('All'),
                              selected: _selectedCategory == null,
                              accent: AppTheme.accentCyan,
                              onTap: () {
                                SoundService.instance.playButton(
                                  ButtonSoundType.click,
                                  enabled: widget.settings.soundEnabled,
                                );
                                setState(() => _selectedCategory = null);
                              },
                            ),
                            ...AchievementCategory.values.map(
                              (cat) => Padding(
                                padding: const EdgeInsets.only(left: 8),
                                child: _CategoryChip(
                                  label: AppStrings.t(cat.label),
                                  selected: _selectedCategory == cat,
                                  accent: cat.color,
                                  onTap: () {
                                    SoundService.instance.playButton(
                                      ButtonSoundType.click,
                                      enabled: widget.settings.soundEnabled,
                                    );
                                    setState(() => _selectedCategory = cat);
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Achievement list
                      Expanded(
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                          itemCount: ordered.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final def = ordered[index];
                            final bool unlocked =
                                achievements.isUnlocked(def.id);
                            final String? date =
                                achievements.unlockedDate(def.id);
                            return _AchievementTile(
                              def: def,
                              unlocked: unlocked,
                              unlockedDate: date,
                            );
                          },
                        ),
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

class _RecordPill extends StatelessWidget {
  const _RecordPill({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: AppTheme.deepNight.withValues(alpha: 0.55),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Column(
          children: [
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 9.5,
                color: AppTheme.mutedText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: selected
                ? accent.withValues(alpha: 0.2)
                : AppTheme.midnightIndigo.withValues(alpha: 0.65),
            border: Border.all(
              color: selected ? accent : Colors.white12,
              width: selected ? 1.4 : 1.0,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: selected ? accent : AppTheme.mutedText,
            ),
          ),
        ),
      ),
    );
  }
}

class _AchievementTile extends StatelessWidget {
  const _AchievementTile({
    required this.def,
    required this.unlocked,
    this.unlockedDate,
  });

  final AchievementDef def;
  final bool unlocked;
  final String? unlockedDate;

  @override
  Widget build(BuildContext context) {
    final Color accent = unlocked ? def.tierColor : Colors.white24;
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: unlocked
            ? AppTheme.midnightIndigo.withValues(alpha: 0.85)
            : AppTheme.deepNight.withValues(alpha: 0.52),
        border: Border.all(
          color: unlocked
              ? accent.withValues(alpha: 0.55)
              : Colors.white.withValues(alpha: 0.1),
          width: unlocked ? 1.3 : 1.0,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: unlocked
                  ? accent.withValues(alpha: 0.18)
                  : Colors.white.withValues(alpha: 0.05),
              border: Border.all(
                color: unlocked ? accent.withValues(alpha: 0.55) : Colors.white12,
              ),
            ),
            child: Icon(
              unlocked ? def.icon : Icons.lock_outline_rounded,
              color: unlocked ? accent : Colors.white30,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        AppStrings.t(def.title),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: unlocked
                              ? AppTheme.softWhite
                              : AppTheme.softWhite.withValues(alpha: 0.58),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: unlocked
                            ? accent.withValues(alpha: 0.18)
                            : Colors.white.withValues(alpha: 0.06),
                      ),
                      child: Text(
                        AppStrings.t(def.tier),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: unlocked ? accent : Colors.white38,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  AppStrings.t(def.description),
                  style: TextStyle(
                    fontSize: 12,
                    color: unlocked
                        ? AppTheme.mutedText
                        : AppTheme.mutedText.withValues(alpha: 0.6),
                    height: 1.35,
                  ),
                ),
                if (unlocked && unlockedDate != null) ...[
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        size: 12,
                        color: accent,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${AppStrings.t('Unlocked')} • $unlockedDate',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: accent,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
