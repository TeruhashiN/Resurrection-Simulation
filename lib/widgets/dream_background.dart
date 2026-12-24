import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../models/app_settings.dart';

/// Animated dreamy background that adapts live to the user's chosen
/// eye-comfort [AppBackgroundTheme] in Settings.
class DreamBackground extends StatefulWidget {
  const DreamBackground({
    super.key,
    required this.child,
    this.animateParticles = true,
  });

  final Widget child;
  final bool animateParticles;

  @override
  State<DreamBackground> createState() => _DreamBackgroundState();
}

class _DreamBackgroundState extends State<DreamBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_DreamOrb> _orbs;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    );

    final random = math.Random(42);
    _orbs = List.generate(22, (index) {
      return _DreamOrb(
        x: random.nextDouble(),
        y: random.nextDouble(),
        radius: 2.0 + random.nextDouble() * 5.0,
        speed: 0.15 + random.nextDouble() * 0.45,
        phase: random.nextDouble() * math.pi * 2,
        isCyan: index.isEven,
      );
    });

    if (widget.animateParticles) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant DreamBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animateParticles != oldWidget.animateParticles) {
      if (widget.animateParticles) {
        _controller.repeat();
      } else {
        _controller.stop();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppBackgroundTheme>(
      valueListenable: AppSettings.backgroundNotifier,
      builder: (context, bgTheme, _) {
        return Stack(
          fit: StackFit.expand,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 350),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: bgTheme.gradientColors,
                  stops: const [0.0, 0.35, 0.72, 1.0],
                ),
              ),
            ),
            if (widget.animateParticles)
              AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  return CustomPaint(
                    painter: _DreamParticlesPainter(
                      orbs: _orbs,
                      progress: _controller.value,
                      primaryGlow: bgTheme.glowPrimary,
                      secondaryGlow: bgTheme.glowSecondary,
                      isLowGlare: bgTheme == AppBackgroundTheme.oledNight,
                    ),
                  );
                },
              ),
            widget.child,
          ],
        );
      },
    );
  }
}

class _DreamOrb {
  const _DreamOrb({
    required this.x,
    required this.y,
    required this.radius,
    required this.speed,
    required this.phase,
    required this.isCyan,
  });

  final double x;
  final double y;
  final double radius;
  final double speed;
  final double phase;
  final bool isCyan;
}

class _DreamParticlesPainter extends CustomPainter {
  const _DreamParticlesPainter({
    required this.orbs,
    required this.progress,
    required this.primaryGlow,
    required this.secondaryGlow,
    this.isLowGlare = false,
  });

  final List<_DreamOrb> orbs;
  final double progress;
  final Color primaryGlow;
  final Color secondaryGlow;
  final bool isLowGlare;

  @override
  void paint(Canvas canvas, Size size) {
    final double glowScale = isLowGlare ? 0.35 : 1.0;

    // Soft ambient nebula glows
    final topGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          primaryGlow.withValues(alpha: 0.16 * glowScale),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.2, size.height * 0.2),
          radius: size.width * 0.65,
        ),
      );
    canvas.drawRect(Offset.zero & size, topGlow);

    final bottomGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          secondaryGlow.withValues(alpha: 0.12 * glowScale),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.85, size.height * 0.78),
          radius: size.width * 0.6,
        ),
      );
    canvas.drawRect(Offset.zero & size, bottomGlow);

    // Floating lucid particles
    for (final orb in orbs) {
      final dy = (orb.y - progress * orb.speed) % 1.0;
      final yPos = (dy < 0 ? dy + 1.0 : dy) * size.height;
      final sway = math.sin(progress * math.pi * 2 + orb.phase) * 18.0;
      final xPos = orb.x * size.width + sway;
      final twinkle = (0.25 +
              0.55 *
                  (0.5 + 0.5 * math.sin(progress * math.pi * 4 + orb.phase))) *
          (isLowGlare ? 0.45 : 1.0);

      final color = (orb.isCyan ? secondaryGlow : primaryGlow)
          .withValues(alpha: twinkle);

      final paint = Paint()
        ..color = color
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

      canvas.drawCircle(Offset(xPos, yPos), orb.radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DreamParticlesPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.primaryGlow != primaryGlow ||
        oldDelegate.secondaryGlow != secondaryGlow ||
        oldDelegate.isLowGlare != isLowGlare;
  }
}
