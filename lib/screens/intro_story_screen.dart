import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../models/app_settings.dart';
import '../services/sound_service.dart';
import '../theme/app_theme.dart';
import '../utils/app_strings.dart';
import '../widgets/dream_background.dart';
import '../widgets/menu_button.dart';
import 'simulation_screen.dart';

class _StoryPage {
  const _StoryPage({
    required this.chapter,
    required this.title,
    required this.narration,
    required this.icon,
    required this.accentColor,
  });

  final String chapter;
  final String title;
  final String narration;
  final IconData icon;
  final Color accentColor;
}

class IntroStoryScreen extends StatefulWidget {
  const IntroStoryScreen({
    super.key,
    required this.settings,
  });

  final AppSettings settings;

  @override
  State<IntroStoryScreen> createState() => _IntroStoryScreenState();
}

class _IntroStoryScreenState extends State<IntroStoryScreen> {
  static const List<_StoryPage> _pages = [
    _StoryPage(
      chapter: 'PROLOGUE • I',
      title: 'The Final Crossing',
      narration:
          'It happened in a single heartbeat — blinding headlights on a rain-slicked street, the screech of brakes, and then... silence. Your human life ended before you ever had the chance to say goodbye.',
      icon: Icons.flash_on_rounded,
      accentColor: AppTheme.exitCoral,
    ),
    _StoryPage(
      chapter: 'PROLOGUE • II',
      title: 'Between Worlds',
      narration:
          'When you open your eyes, the pain is gone. You stand adrift in an endless sea of starlight, suspended between the world you lost and whatever lies beyond.',
      icon: Icons.nights_stay_rounded,
      accentColor: AppTheme.accentLavender,
    ),
    _StoryPage(
      chapter: 'PROLOGUE • III',
      title: 'A Second Chance',
      narration:
          '"Your thread was cut too soon," a calm voice echoes through the void. "Because your story ended by accident, you are granted a rare mercy — a resurrection into another life."',
      icon: Icons.auto_awesome_rounded,
      accentColor: AppTheme.accentCyan,
    ),
    _StoryPage(
      chapter: 'PROLOGUE • IV',
      title: 'Your Choice Awaits',
      narration:
          '"Before you are reborn, the canvas is yours. Choose who you wish to become, what you value most, and the destiny you want in your next life."',
      icon: Icons.explore_rounded,
      accentColor: AppTheme.accentCyan,
    ),
  ];

  static const List<_StoryPage> _pagesZh = [
    _StoryPage(
      chapter: '序章 • 一',
      title: '雨夜的终点',
      narration:
          '一切发生在刹那之间——雨夜街道上刺眼的车灯、急促的刹车声，随后陷入无尽寂静。你尚未道别，凡人的一生便戛然而止。',
      icon: Icons.flash_on_rounded,
      accentColor: AppTheme.exitCoral,
    ),
    _StoryPage(
      chapter: '序章 • 二',
      title: '星海彼岸',
      narration:
          '再次睁开双眼时，痛苦已然消散。你漂浮在一片无边无际的星光之海，停驻在逝去的尘世与未知彼岸之间。',
      icon: Icons.nights_stay_rounded,
      accentColor: AppTheme.accentLavender,
    ),
    _StoryPage(
      chapter: '序章 • 三',
      title: '第二次机会',
      narration:
          '“你的命运之线断得太早了。”平静的声音在虚空中回荡，“因意外而终结的灵魂，将获得罕见的恩赐——重活一世。”',
      icon: Icons.auto_awesome_rounded,
      accentColor: AppTheme.accentCyan,
    ),
    _StoryPage(
      chapter: '序章 • 四',
      title: '命运由你开启',
      narration:
          '“在转生之前，命运之轮已为你准备就绪。踏上新的人生旅途，去书写属于你的来生传奇吧。”',
      icon: Icons.explore_rounded,
      accentColor: AppTheme.accentCyan,
    ),
  ];

  int _currentIndex = 0;
  bool _voiceMuted = false;

  bool get _isLastPage => _currentIndex == _pages.length - 1;

  @override
  void initState() {
    super.initState();
    _playSceneVoice(0);
  }

  @override
  void dispose() {
    SoundService.instance.stopVoice();
    super.dispose();
  }

  void _playSceneVoice(int index) {
    if (_voiceMuted || !widget.settings.soundEnabled) return;
    final bool isZh = AppStrings(widget.settings.language).isZh;
    final String prefix = isZh ? 'prologue_zh' : 'prologue_en';
    SoundService.instance.playVoice(
      'sounds/${prefix}_${index + 1}.mp3',
      enabled: widget.settings.soundEnabled,
    );
  }

  void _toggleVoice() {
    setState(() => _voiceMuted = !_voiceMuted);
    if (_voiceMuted) {
      SoundService.instance.stopVoice();
    } else {
      _playSceneVoice(_currentIndex);
    }
  }

  void _advance({bool playSound = false}) {
    if (widget.settings.hapticsEnabled) {
      HapticFeedback.selectionClick();
    }
    if (playSound) {
      SoundService.instance.playButton(
        _isLastPage ? ButtonSoundType.primary : ButtonSoundType.click,
        enabled: widget.settings.soundEnabled,
      );
    }
    if (_isLastPage) {
      _enterSimulation();
    } else {
      final int next = _currentIndex + 1;
      setState(() => _currentIndex = next);
      _playSceneVoice(next);
    }
  }

  void _enterSimulation() {
    SoundService.instance.stopVoice();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => SimulationScreen(settings: widget.settings),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppStrings s = AppStrings(widget.settings.language);
    final List<_StoryPage> activePages = s.isZh ? _pagesZh : _pages;
    final _StoryPage page = activePages[_currentIndex];

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          s.prologue,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
        ),
        actions: [
          IconButton(
            key: const Key('story_voice_toggle_button'),
            tooltip: _voiceMuted ? 'Unmute Narration' : 'Mute Narration',
            onPressed: _toggleVoice,
            icon: Icon(
              _voiceMuted
                  ? Icons.volume_off_rounded
                  : Icons.record_voice_over_rounded,
              color: _voiceMuted ? AppTheme.mutedText : AppTheme.accentCyan,
              size: 21,
            ),
          ),
          TextButton(
            key: const Key('story_skip_button'),
            onPressed: () {
              SoundService.instance.playButton(
                ButtonSoundType.click,
                enabled: widget.settings.soundEnabled,
              );
              _enterSimulation();
            },
            child: Text(
              s.skip,
              style: const TextStyle(
                color: AppTheme.mutedText,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.6,
              ),
            ),
          ),
        ],
      ),
      body: DreamBackground(
        animateParticles: widget.settings.ambientParticlesEnabled,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 20,
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: Center(
                        child: SingleChildScrollView(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => _advance(playSound: true),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 350),
                              switchInCurve: Curves.easeOutCubic,
                              switchOutCurve: Curves.easeInCubic,
                              transitionBuilder: (child, animation) {
                                final slide = Tween<Offset>(
                                  begin: const Offset(0, 0.06),
                                  end: Offset.zero,
                                ).animate(animation);
                                return FadeTransition(
                                  opacity: animation,
                                  child: SlideTransition(
                                    position: slide,
                                    child: child,
                                  ),
                                );
                              },
                              child: Container(
                                key: ValueKey<int>(_currentIndex),
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 28,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(24),
                                  color: AppTheme.midnightIndigo.withValues(
                                    alpha: 0.72,
                                  ),
                                  border: Border.all(
                                    color:
                                        page.accentColor.withValues(alpha: 0.4),
                                    width: 1.3,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: page.accentColor
                                          .withValues(alpha: 0.14),
                                      blurRadius: 28,
                                      offset: const Offset(0, 12),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 64,
                                      height: 64,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: page.accentColor.withValues(
                                          alpha: 0.14,
                                        ),
                                        border: Border.all(
                                          color: page.accentColor.withValues(
                                            alpha: 0.5,
                                          ),
                                          width: 1.3,
                                        ),
                                      ),
                                      child: Icon(
                                        page.icon,
                                        size: 30,
                                        color: page.accentColor,
                                      ),
                                    ),
                                    const SizedBox(height: 18),
                                    Text(
                                      page.chapter,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: page.accentColor,
                                        letterSpacing: 2.0,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      page.title,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w800,
                                        color: AppTheme.softWhite,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      page.narration,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 15.5,
                                        color: AppTheme.mutedText,
                                        height: 1.65,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Progress indicators
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_pages.length, (index) {
                        final bool isActive = index == _currentIndex;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: isActive ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            color: isActive
                                ? page.accentColor
                                : AppTheme.mutedText.withValues(alpha: 0.35),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 20),
                    MenuButton(
                      key: const Key('story_continue_button'),
                      label: _isLastPage ? s.chooseNextLife : s.next,
                      icon: _isLastPage
                          ? Icons.auto_awesome_rounded
                          : Icons.arrow_forward_rounded,
                      variant: _isLastPage
                          ? MenuButtonVariant.primary
                          : MenuButtonVariant.secondary,
                      hapticsEnabled: widget.settings.hapticsEnabled,
                      soundEnabled: widget.settings.soundEnabled,
                      onPressed: _advance,
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
