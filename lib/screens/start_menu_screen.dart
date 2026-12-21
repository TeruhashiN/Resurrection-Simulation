import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../models/app_settings.dart';
import '../models/life_choice.dart';
import '../services/save_service.dart';
import '../theme/app_theme.dart';
import '../utils/app_strings.dart';
import '../widgets/dream_background.dart';
import '../widgets/menu_button.dart';
import 'intro_story_screen.dart';
import 'life_gameplay_screen.dart';
import 'settings_screen.dart';

class StartMenuScreen extends StatefulWidget {
  const StartMenuScreen({
    super.key,
    required this.settings,
  });

  final AppSettings settings;

  @override
  State<StartMenuScreen> createState() => _StartMenuScreenState();
}

class _StartMenuScreenState extends State<StartMenuScreen> {
  GameSaveData? _savedGame;

  @override
  void initState() {
    super.initState();
    _loadSavedGame();
  }

  Future<void> _loadSavedGame() async {
    final GameSaveData? loaded = await SaveService.instance.loadGame();
    if (!mounted) return;
    setState(() => _savedGame = loaded);
  }

  Future<void> _handleExit(BuildContext context) async {
    final bool isIOS = defaultTargetPlatform == TargetPlatform.iOS;
    final AppStrings s = AppStrings(widget.settings.language);

    final bool? shouldExit = await showAdaptiveDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog.adaptive(
          title: Text(s.exitDialogTitle),
          content: Text(
            isIOS
                ? 'On iOS, apps are closed by swiping up from the bottom of the screen. Would you like to stay in the menu?'
                : s.exitDialogBody,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(isIOS ? s.stay : s.cancel),
            ),
            if (!isIOS)
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: Text(
                  s.exit,
                  style: const TextStyle(color: AppTheme.exitCoral),
                ),
              ),
          ],
        );
      },
    );

    if (shouldExit == true) {
      await SystemNavigator.pop();
    }
  }

  Future<void> _continueSavedGame(BuildContext context) async {
    final GameSaveData? save = _savedGame;
    if (save == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LifeGameplayScreen(
          settings: widget.settings,
          destiny: save.toRolledDestiny(),
          savedGame: save,
        ),
      ),
    );
    await _loadSavedGame();
  }

  Future<void> _startNewGame(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => IntroStoryScreen(settings: widget.settings),
      ),
    );
    await _loadSavedGame();
  }

  void _openSettings(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsScreen(settings: widget.settings),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final GameSaveData? save = _savedGame;
    final LifeOrigin? savedOrigin =
        save != null ? findOriginById(save.originId) : null;

    return ListenableBuilder(
      listenable: widget.settings,
      builder: (context, _) {
        final AppStrings s = AppStrings(widget.settings.language);
        return Scaffold(
          body: DreamBackground(
            animateParticles: widget.settings.ambientParticlesEnabled,
            child: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 24,
                    ),
                    child: Column(
                      children: [
                        const Spacer(flex: 1),
                        // Game Logo
                        Container(
                          width: 152,
                          height: 152,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFFFD166)
                                    .withValues(alpha: 0.35),
                                blurRadius: 24,
                                spreadRadius: 2,
                              ),
                              BoxShadow(
                                color: AppTheme.accentCyan
                                    .withValues(alpha: 0.22),
                                blurRadius: 32,
                                spreadRadius: 4,
                              ),
                            ],
                            border: Border.all(
                              color: const Color(0xFFFFD166)
                                  .withValues(alpha: 0.75),
                              width: 2.2,
                            ),
                          ),
                          child: ClipOval(
                            child: Image.asset(
                              'assets/images/game_logo.jpg',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        // Title
                        ShaderMask(
                          shaderCallback: (bounds) => const LinearGradient(
                            colors: [
                              AppTheme.softWhite,
                              AppTheme.accentCyan,
                              AppTheme.accentLavender,
                            ],
                          ).createShader(bounds),
                          child: Text(
                            s.appTitle,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.1,
                              color: Colors.white,
                              height: 1.15,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          s.appSubtitle,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.accentCyan,
                            letterSpacing: 2.2,
                          ),
                        ),
                        const Spacer(flex: 2),
                        if (save != null && savedOrigin != null) ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              color:
                                  AppTheme.midnightIndigo.withValues(alpha: 0.7),
                              border: Border.all(
                                color: savedOrigin.accentColor
                                    .withValues(alpha: 0.45),
                              ),
                            ),
                            child: Text(
                              s.isZh
                                  ? '存档: ${save.fullName} • ${savedOrigin.name} (${save.age} 岁)'
                                  : 'Saved: ${save.fullName} • ${savedOrigin.name} (Age ${save.age})',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: savedOrigin.accentColor,
                              ),
                            ),
                          ),
                          MenuButton(
                            key: const Key('menu_continue_button'),
                            label: s.continueGame,
                            icon: Icons.play_arrow_rounded,
                            variant: MenuButtonVariant.primary,
                            hapticsEnabled: widget.settings.hapticsEnabled,
                            soundEnabled: widget.settings.soundEnabled,
                            onPressed: () => _continueSavedGame(context),
                          ),
                          const SizedBox(height: 14),
                          MenuButton(
                            key: const Key('menu_start_button'),
                            label: s.newGame,
                            icon: Icons.refresh_rounded,
                            variant: MenuButtonVariant.secondary,
                            hapticsEnabled: widget.settings.hapticsEnabled,
                            soundEnabled: widget.settings.soundEnabled,
                            onPressed: () => _startNewGame(context),
                          ),
                        ] else
                          MenuButton(
                            key: const Key('menu_start_button'),
                            label: s.start,
                            icon: Icons.play_arrow_rounded,
                            variant: MenuButtonVariant.primary,
                            hapticsEnabled: widget.settings.hapticsEnabled,
                            soundEnabled: widget.settings.soundEnabled,
                            onPressed: () => _startNewGame(context),
                          ),
                        const SizedBox(height: 14),
                        MenuButton(
                          key: const Key('menu_settings_button'),
                          label: s.settings,
                          icon: Icons.tune_rounded,
                          variant: MenuButtonVariant.secondary,
                          hapticsEnabled: widget.settings.hapticsEnabled,
                          soundEnabled: widget.settings.soundEnabled,
                          onPressed: () => _openSettings(context),
                        ),
                        const SizedBox(height: 14),
                        MenuButton(
                          key: const Key('menu_exit_button'),
                          label: s.exit,
                          icon: Icons.power_settings_new_rounded,
                          variant: MenuButtonVariant.danger,
                          hapticsEnabled: widget.settings.hapticsEnabled,
                          soundEnabled: widget.settings.soundEnabled,
                          onPressed: () => _handleExit(context),
                        ),
                        const Spacer(),
                        Text(
                          s.autoSaveFooter,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.mutedText,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
                    ),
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
