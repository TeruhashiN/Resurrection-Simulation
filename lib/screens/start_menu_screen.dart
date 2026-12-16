import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../models/app_settings.dart';
import '../theme/app_theme.dart';
import '../widgets/dream_background.dart';
import '../widgets/menu_button.dart';
import 'intro_story_screen.dart';
import 'settings_screen.dart';

class StartMenuScreen extends StatelessWidget {
  const StartMenuScreen({
    super.key,
    required this.settings,
  });

  final AppSettings settings;

  Future<void> _handleExit(BuildContext context) async {
    final bool isIOS = defaultTargetPlatform == TargetPlatform.iOS;

    final bool? shouldExit = await showAdaptiveDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog.adaptive(
          title: const Text('Exit Resurrection Simulation'),
          content: Text(
            isIOS
                ? 'On iOS, apps are closed by swiping up from the bottom of the screen. Would you like to stay in the menu?'
                : 'Are you sure you want to exit Resurrection Simulation : Another Life?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(isIOS ? 'Stay' : 'Cancel'),
            ),
            if (!isIOS)
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text(
                  'Exit',
                  style: TextStyle(color: AppTheme.exitCoral),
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

  void _openSimulation(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => IntroStoryScreen(settings: settings),
      ),
    );
  }

  void _openSettings(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsScreen(settings: settings),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        return Scaffold(
          body: DreamBackground(
            animateParticles: settings.ambientParticlesEnabled,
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
                        const Spacer(flex: 2),
                        // Emblem
                        Container(
                          width: 84,
                          height: 84,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                AppTheme.accentCyan.withValues(alpha: 0.32),
                                AppTheme.accentLavender.withValues(alpha: 0.14),
                                Colors.transparent,
                              ],
                            ),
                            border: Border.all(
                              color: AppTheme.accentCyan.withValues(alpha: 0.5),
                              width: 1.5,
                            ),
                          ),
                          child: const Icon(
                            Icons.nights_stay_rounded,
                            size: 40,
                            color: AppTheme.accentCyan,
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Title
                        ShaderMask(
                          shaderCallback: (bounds) => const LinearGradient(
                            colors: [
                              AppTheme.softWhite,
                              AppTheme.accentCyan,
                              AppTheme.accentLavender,
                            ],
                          ).createShader(bounds),
                          child: const Text(
                            'Resurrection Simulation',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.1,
                              color: Colors.white,
                              height: 1.15,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Another Life',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.accentCyan,
                            letterSpacing: 2.2,
                          ),
                        ),
                        const Spacer(flex: 2),
                        // Menu actions
                        MenuButton(
                          key: const Key('menu_start_button'),
                          label: 'Start',
                          icon: Icons.play_arrow_rounded,
                          variant: MenuButtonVariant.primary,
                          hapticsEnabled: settings.hapticsEnabled,
                          soundEnabled: settings.soundEnabled,
                          onPressed: () => _openSimulation(context),
                        ),
                        const SizedBox(height: 16),
                        MenuButton(
                          key: const Key('menu_settings_button'),
                          label: 'Settings',
                          icon: Icons.tune_rounded,
                          variant: MenuButtonVariant.secondary,
                          hapticsEnabled: settings.hapticsEnabled,
                          soundEnabled: settings.soundEnabled,
                          onPressed: () => _openSettings(context),
                        ),
                        const SizedBox(height: 16),
                        MenuButton(
                          key: const Key('menu_exit_button'),
                          label: 'Exit',
                          icon: Icons.power_settings_new_rounded,
                          variant: MenuButtonVariant.danger,
                          hapticsEnabled: settings.hapticsEnabled,
                          soundEnabled: settings.soundEnabled,
                          onPressed: () => _handleExit(context),
                        ),
                        const Spacer(),
                        const Text(
                          'v1.0.0 • iOS & Android',
                          style: TextStyle(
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
