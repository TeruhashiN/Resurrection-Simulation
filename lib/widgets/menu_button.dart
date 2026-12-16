import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../services/sound_service.dart';
import '../theme/app_theme.dart';

enum MenuButtonVariant { primary, secondary, danger }

class MenuButton extends StatefulWidget {
  const MenuButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.variant = MenuButtonVariant.secondary,
    this.hapticsEnabled = true,
    this.soundEnabled = true,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final MenuButtonVariant variant;
  final bool hapticsEnabled;
  final bool soundEnabled;

  @override
  State<MenuButton> createState() => _MenuButtonState();
}

class _MenuButtonState extends State<MenuButton> {
  bool _isPressed = false;

  void _handleTap() {
    if (widget.hapticsEnabled) {
      HapticFeedback.lightImpact();
    }
    final ButtonSoundType soundType = switch (widget.variant) {
      MenuButtonVariant.primary => ButtonSoundType.primary,
      MenuButtonVariant.secondary => ButtonSoundType.click,
      MenuButtonVariant.danger => ButtonSoundType.danger,
    };
    SoundService.instance.playButton(
      soundType,
      enabled: widget.soundEnabled,
    );
    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    final bool isPrimary = widget.variant == MenuButtonVariant.primary;
    final bool isDanger = widget.variant == MenuButtonVariant.danger;

    final Color borderColor = isPrimary
        ? AppTheme.accentCyan.withValues(alpha: 0.75)
        : isDanger
            ? AppTheme.exitCoral.withValues(alpha: 0.55)
            : AppTheme.accentLavender.withValues(alpha: 0.45);

    final Color textColor = isPrimary
        ? AppTheme.deepNight
        : isDanger
            ? AppTheme.exitCoral
            : AppTheme.softWhite;

    final BoxDecoration decoration = isPrimary
        ? BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: const LinearGradient(
              colors: [AppTheme.accentCyan, AppTheme.accentLavender],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            boxShadow: [
              BoxShadow(
                color: AppTheme.accentCyan.withValues(alpha: 0.35),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          )
        : BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: AppTheme.midnightIndigo.withValues(alpha: 0.65),
            border: Border.all(color: borderColor, width: 1.3),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.25),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          );

    return AnimatedScale(
      scale: _isPressed ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOut,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onHighlightChanged: (value) => setState(() => _isPressed = value),
          onTap: _handleTap,
          child: Ink(
            height: 60,
            width: double.infinity,
            decoration: decoration,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(widget.icon, color: textColor, size: 22),
                const SizedBox(width: 12),
                Text(
                  widget.label,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 17,
                    fontWeight: isPrimary ? FontWeight.w700 : FontWeight.w600,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
