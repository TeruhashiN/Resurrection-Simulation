import 'package:material_ui/material_ui.dart';
import '../models/app_settings.dart';
import '../theme/app_theme.dart';
import '../widgets/dream_background.dart';
import '../widgets/menu_button.dart';

/// Placeholder screen entered when the user taps "Start" on the Start Menu.
class SimulationScreen extends StatelessWidget {
  const SimulationScreen({
    super.key,
    required this.settings,
  });

  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          'Another Life',
          style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.8),
        ),
      ),
      body: DreamBackground(
        animateParticles: settings.ambientParticlesEnabled,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.auto_awesome_rounded,
                      size: 64,
                      color: AppTheme.accentCyan,
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Choose Your Next Life',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Your second chance begins here. Ready to shape the world, gifts, and destiny of your next life.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        color: AppTheme.mutedText,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 36),
                    MenuButton(
                      label: 'Return to Menu',
                      icon: Icons.arrow_back_rounded,
                      variant: MenuButtonVariant.secondary,
                      hapticsEnabled: settings.hapticsEnabled,
                      soundEnabled: settings.soundEnabled,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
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
