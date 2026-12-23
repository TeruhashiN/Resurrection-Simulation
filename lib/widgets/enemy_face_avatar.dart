import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../models/isekai_combat.dart';
import '../theme/app_theme.dart';

enum _EnemyArchetype {
  slime,
  goblin,
  undead,
  beast,
  golem,
  demon,
}

/// Custom-painted expressive Enemy Monster Face portrait for Dungeon combat.
/// Reacts dynamically to taking hits (wincing), Stunned (dizzy), Defeated (X-eyes),
/// Boss crowns, and MEGA Evolution fire/aura!
class EnemyFaceAvatar extends StatelessWidget {
  const EnemyFaceAvatar({
    super.key,
    required this.name,
    required this.element,
    this.size = 58,
    this.isBoss = false,
    this.isMega = false,
    this.isHurt = false,
    this.isStunned = false,
    this.isDefeated = false,
  });

  final String name;
  final CombatElement element;
  final double size;
  final bool isBoss;
  final bool isMega;
  final bool isHurt;
  final bool isStunned;
  final bool isDefeated;

  _EnemyArchetype _resolveArchetype() {
    final String lower = name.toLowerCase();
    if (lower.contains('slime')) return _EnemyArchetype.slime;
    if (lower.contains('goblin') || lower.contains('orc') || lower.contains('sapper')) {
      return _EnemyArchetype.goblin;
    }
    if (lower.contains('bone') ||
        lower.contains('skeleton') ||
        lower.contains('ghoul') ||
        lower.contains('phantom') ||
        lower.contains('lich') ||
        lower.contains('paladin') ||
        element == CombatElement.undead) {
      return _EnemyArchetype.undead;
    }
    if (lower.contains('golem') ||
        lower.contains('sentinel') ||
        lower.contains('mimic') ||
        lower.contains('gargoyle') ||
        lower.contains('beetle')) {
      return _EnemyArchetype.golem;
    }
    if (lower.contains('rat') ||
        lower.contains('bat') ||
        lower.contains('warg') ||
        lower.contains('hound') ||
        lower.contains('chimera') ||
        lower.contains('serpent') ||
        lower.contains('dragon') ||
        lower.contains('wyrm') ||
        element == CombatElement.beast) {
      return _EnemyArchetype.beast;
    }
    return _EnemyArchetype.demon;
  }

  @override
  Widget build(BuildContext context) {
    final Color ringColor = isHurt
        ? Colors.white
        : isDefeated
            ? AppTheme.mutedText
            : isMega
                ? const Color(0xFFFFD166)
                : isBoss
                    ? AppTheme.exitCoral
                    : element.color;

    return AnimatedOpacity(
      opacity: isDefeated ? 0.45 : 1.0,
      duration: const Duration(milliseconds: 260),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              (isHurt ? AppTheme.exitCoral : element.color)
                  .withValues(alpha: isMega ? 0.48 : 0.30),
              AppTheme.deepNight,
            ],
          ),
          border: Border.all(
            color: ringColor,
            width: isMega ? 2.6 : (isBoss ? 2.2 : 1.6),
          ),
          boxShadow: [
            if (isMega || isBoss || isHurt)
              BoxShadow(
                color: (isHurt
                        ? AppTheme.exitCoral
                        : isMega
                            ? const Color(0xFFFF6EC7)
                            : element.color)
                    .withValues(alpha: 0.65),
                blurRadius: isMega ? 16 : 11,
                spreadRadius: isMega ? 2 : 1,
              ),
          ],
        ),
        child: ClipOval(
          child: CustomPaint(
            size: Size(size, size),
            painter: _EnemyFacePainter(
              archetype: _resolveArchetype(),
              accent: element.color,
              isBoss: isBoss,
              isMega: isMega,
              isHurt: isHurt,
              isStunned: isStunned,
              isDefeated: isDefeated,
            ),
          ),
        ),
      ),
    );
  }
}

class _EnemyFacePainter extends CustomPainter {
  const _EnemyFacePainter({
    required this.archetype,
    required this.accent,
    required this.isBoss,
    required this.isMega,
    required this.isHurt,
    required this.isStunned,
    required this.isDefeated,
  });

  final _EnemyArchetype archetype;
  final Color accent;
  final bool isBoss;
  final bool isMega;
  final bool isHurt;
  final bool isStunned;
  final bool isDefeated;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Offset c = Offset(w / 2, h / 2);

    final Color skinColor = isHurt
        ? const Color(0xFFFFB4B4)
        : switch (archetype) {
            _EnemyArchetype.slime => const Color(0xFF4CE0B3),
            _EnemyArchetype.goblin => const Color(0xFF6B9E59),
            _EnemyArchetype.undead => const Color(0xFFDCE2EC),
            _EnemyArchetype.beast => const Color(0xFF8A5E4B),
            _EnemyArchetype.golem => const Color(0xFF5D667A),
            _EnemyArchetype.demon => const Color(0xFF5A2A55),
          };

    final Color darkShade = Color.lerp(skinColor, Colors.black, 0.42)!;
    final Paint skinPaint = Paint()..color = skinColor;
    final Paint shadePaint = Paint()..color = darkShade;

    // Horns / Ears / Aura behind head
    if (archetype == _EnemyArchetype.demon || isMega || isBoss) {
      final Paint hornPaint = Paint()
        ..color = isMega ? const Color(0xFFFFD166) : const Color(0xFF2B1B2E);
      final Path leftHorn = Path()
        ..moveTo(c.dx - w * 0.22, c.dy - h * 0.16)
        ..quadraticBezierTo(
          c.dx - w * 0.36,
          c.dy - h * 0.36,
          c.dx - w * 0.20,
          c.dy - h * 0.44,
        )
        ..quadraticBezierTo(
          c.dx - w * 0.18,
          c.dy - h * 0.28,
          c.dx - w * 0.10,
          c.dy - h * 0.22,
        )
        ..close();
      final Path rightHorn = Path()
        ..moveTo(c.dx + w * 0.22, c.dy - h * 0.16)
        ..quadraticBezierTo(
          c.dx + w * 0.36,
          c.dy - h * 0.36,
          c.dx + w * 0.20,
          c.dy - h * 0.44,
        )
        ..quadraticBezierTo(
          c.dx + w * 0.18,
          c.dy - h * 0.28,
          c.dx + w * 0.10,
          c.dy - h * 0.22,
        )
        ..close();
      canvas.drawPath(leftHorn, hornPaint);
      canvas.drawPath(rightHorn, hornPaint);
    }

    if (archetype == _EnemyArchetype.goblin || archetype == _EnemyArchetype.beast) {
      // Pointed side ears
      final Path lEar = Path()
        ..moveTo(c.dx - w * 0.24, c.dy - h * 0.04)
        ..lineTo(c.dx - w * 0.44, c.dy - h * 0.16)
        ..lineTo(c.dx - w * 0.24, c.dy + h * 0.10)
        ..close();
      final Path rEar = Path()
        ..moveTo(c.dx + w * 0.24, c.dy - h * 0.04)
        ..lineTo(c.dx + w * 0.44, c.dy - h * 0.16)
        ..lineTo(c.dx + w * 0.24, c.dy + h * 0.10)
        ..close();
      canvas.drawPath(lEar, shadePaint);
      canvas.drawPath(rEar, shadePaint);
    }

    // Main Head Silhouette
    if (archetype == _EnemyArchetype.slime) {
      final Path blob = Path()
        ..moveTo(c.dx - w * 0.34, c.dy + h * 0.24)
        ..quadraticBezierTo(
          c.dx - w * 0.36,
          c.dy - h * 0.28,
          c.dx,
          c.dy - h * 0.28,
        )
        ..quadraticBezierTo(
          c.dx + w * 0.36,
          c.dy - h * 0.28,
          c.dx + w * 0.34,
          c.dy + h * 0.24,
        )
        ..quadraticBezierTo(
          c.dx,
          c.dy + h * 0.34,
          c.dx - w * 0.34,
          c.dy + h * 0.24,
        )
        ..close();
      canvas.drawPath(blob, skinPaint);
      // Glossy highlight
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(c.dx - w * 0.14, c.dy - h * 0.14),
          width: w * 0.14,
          height: h * 0.07,
        ),
        Paint()..color = Colors.white.withValues(alpha: 0.45),
      );
    } else if (archetype == _EnemyArchetype.golem) {
      final RRect stone = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(c.dx, c.dy + h * 0.03),
          width: w * 0.56,
          height: h * 0.58,
        ),
        Radius.circular(w * 0.12),
      );
      canvas.drawRRect(stone, skinPaint);
      // Rune crack lines
      final Paint crackPaint = Paint()
        ..color = accent.withValues(alpha: 0.7)
        ..strokeWidth = 1.4
        ..style = PaintingStyle.stroke;
      canvas.drawLine(
        Offset(c.dx, c.dy - h * 0.24),
        Offset(c.dx - w * 0.05, c.dy - h * 0.12),
        crackPaint,
      );
      canvas.drawLine(
        Offset(c.dx - w * 0.05, c.dy - h * 0.12),
        Offset(c.dx + w * 0.03, c.dy - h * 0.06),
        crackPaint,
      );
    } else if (archetype == _EnemyArchetype.undead) {
      // Cranium + jaw
      canvas.drawCircle(Offset(c.dx, c.dy - h * 0.04), w * 0.26, skinPaint);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(c.dx, c.dy + h * 0.18),
            width: w * 0.30,
            height: h * 0.20,
          ),
          Radius.circular(w * 0.06),
        ),
        skinPaint,
      );
      // Skull nose cavity
      canvas.drawPath(
        Path()
          ..moveTo(c.dx, c.dy + h * 0.03)
          ..lineTo(c.dx - w * 0.04, c.dy + h * 0.10)
          ..lineTo(c.dx + w * 0.04, c.dy + h * 0.10)
          ..close(),
        Paint()..color = const Color(0xFF141326),
      );
    } else {
      // Goblin / Beast / Demon head
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(c.dx, c.dy + h * 0.04),
          width: w * 0.56,
          height: h * 0.56,
        ),
        skinPaint,
      );
    }

    // Boss Crown
    if (isBoss) {
      final Paint crownPaint = Paint()..color = const Color(0xFFFFD166);
      final Path crown = Path()
        ..moveTo(c.dx - w * 0.17, c.dy - h * 0.22)
        ..lineTo(c.dx - w * 0.15, c.dy - h * 0.36)
        ..lineTo(c.dx - w * 0.06, c.dy - h * 0.28)
        ..lineTo(c.dx, c.dy - h * 0.40)
        ..lineTo(c.dx + w * 0.06, c.dy - h * 0.28)
        ..lineTo(c.dx + w * 0.15, c.dy - h * 0.36)
        ..lineTo(c.dx + w * 0.17, c.dy - h * 0.22)
        ..close();
      canvas.drawPath(crown, crownPaint);
    }

    // Eyes (react to Defeated / Hurt / Stunned / Normal)
    final Offset leftEye = Offset(c.dx - w * 0.11, c.dy - h * 0.03);
    final Offset rightEye = Offset(c.dx + w * 0.11, c.dy - h * 0.03);
    final double eyeR = w * 0.062;

    if (isDefeated) {
      final Paint xPaint = Paint()
        ..color = const Color(0xFF141326)
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round;
      for (final Offset e in [leftEye, rightEye]) {
        canvas.drawLine(
          Offset(e.dx - eyeR, e.dy - eyeR),
          Offset(e.dx + eyeR, e.dy + eyeR),
          xPaint,
        );
        canvas.drawLine(
          Offset(e.dx + eyeR, e.dy - eyeR),
          Offset(e.dx - eyeR, e.dy + eyeR),
          xPaint,
        );
      }
    } else if (isHurt) {
      final Paint wincePaint = Paint()
        ..color = const Color(0xFF1A0A14)
        ..strokeWidth = 2.2
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      // > < wincing eyes
      canvas.drawPath(
        Path()
          ..moveTo(leftEye.dx - eyeR, leftEye.dy - eyeR * 0.8)
          ..lineTo(leftEye.dx + eyeR * 0.8, leftEye.dy)
          ..lineTo(leftEye.dx - eyeR, leftEye.dy + eyeR * 0.8),
        wincePaint,
      );
      canvas.drawPath(
        Path()
          ..moveTo(rightEye.dx + eyeR, rightEye.dy - eyeR * 0.8)
          ..lineTo(rightEye.dx - eyeR * 0.8, rightEye.dy)
          ..lineTo(rightEye.dx + eyeR, rightEye.dy + eyeR * 0.8),
        wincePaint,
      );
    } else if (isStunned) {
      final Paint dizzyPaint = Paint()
        ..color = const Color(0xFFFFD166)
        ..strokeWidth = 1.8
        ..style = PaintingStyle.stroke;
      canvas.drawCircle(leftEye, eyeR, dizzyPaint);
      canvas.drawCircle(leftEye, eyeR * 0.45, dizzyPaint);
      canvas.drawCircle(rightEye, eyeR, dizzyPaint);
      canvas.drawCircle(rightEye, eyeR * 0.45, dizzyPaint);
    } else {
      final Color eyeGlow = isMega
          ? const Color(0xFFFFD166)
          : archetype == _EnemyArchetype.slime
              ? const Color(0xFF0E1B24)
              : (isBoss ? const Color(0xFFFF3B6B) : const Color(0xFFFFE066));
      if (archetype == _EnemyArchetype.undead) {
        canvas.drawCircle(leftEye, eyeR * 1.25, Paint()..color = const Color(0xFF141326));
        canvas.drawCircle(rightEye, eyeR * 1.25, Paint()..color = const Color(0xFF141326));
        canvas.drawCircle(leftEye, eyeR * 0.55, Paint()..color = eyeGlow);
        canvas.drawCircle(rightEye, eyeR * 0.55, Paint()..color = eyeGlow);
      } else {
        canvas.drawCircle(leftEye, eyeR, Paint()..color = eyeGlow);
        canvas.drawCircle(rightEye, eyeR, Paint()..color = eyeGlow);
        if (archetype != _EnemyArchetype.slime) {
          // Fierce slit pupil
          canvas.drawRect(
            Rect.fromCenter(center: leftEye, width: eyeR * 0.42, height: eyeR * 1.3),
            Paint()..color = const Color(0xFF120A1E),
          );
          canvas.drawRect(
            Rect.fromCenter(center: rightEye, width: eyeR * 0.42, height: eyeR * 1.3),
            Paint()..color = const Color(0xFF120A1E),
          );
        }
      }
      // Angry furrowed eyebrows (except cute-menacing slime)
      if (archetype != _EnemyArchetype.slime) {
        final Paint browPaint = Paint()
          ..color = const Color(0xFF141326)
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(
          Offset(leftEye.dx - eyeR * 1.1, leftEye.dy - eyeR * 1.35),
          Offset(leftEye.dx + eyeR * 1.0, leftEye.dy - eyeR * 0.65),
          browPaint,
        );
        canvas.drawLine(
          Offset(rightEye.dx + eyeR * 1.1, rightEye.dy - eyeR * 1.35),
          Offset(rightEye.dx - eyeR * 1.0, rightEye.dy - eyeR * 0.65),
          browPaint,
        );
      }
    }

    // Mouth / Fangs
    final Paint mouthPaint = Paint()..color = const Color(0xFF1A0D1E);
    if (isHurt) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(c.dx, c.dy + h * 0.16),
          width: w * 0.16,
          height: h * 0.10,
        ),
        mouthPaint,
      );
    } else if (archetype == _EnemyArchetype.slime) {
      final Paint smilePaint = Paint()
        ..color = const Color(0xFF0E1B24)
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(c.dx, c.dy + h * 0.10),
          width: w * 0.22,
          height: h * 0.14,
        ),
        0.15 * pi,
        0.7 * pi,
        false,
        smilePaint,
      );
    } else {
      // Menacing snarl with sharp fangs
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(c.dx, c.dy + h * 0.17),
            width: w * 0.26,
            height: h * 0.09,
          ),
          Radius.circular(w * 0.04),
        ),
        mouthPaint,
      );
      final Paint fangPaint = Paint()..color = Colors.white;
      // Left & right fangs
      canvas.drawPath(
        Path()
          ..moveTo(c.dx - w * 0.09, c.dy + h * 0.13)
          ..lineTo(c.dx - w * 0.06, c.dy + h * 0.20)
          ..lineTo(c.dx - w * 0.03, c.dy + h * 0.13)
          ..close(),
        fangPaint,
      );
      canvas.drawPath(
        Path()
          ..moveTo(c.dx + w * 0.03, c.dy + h * 0.13)
          ..lineTo(c.dx + w * 0.06, c.dy + h * 0.20)
          ..lineTo(c.dx + w * 0.09, c.dy + h * 0.13)
          ..close(),
        fangPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _EnemyFacePainter oldDelegate) {
    return oldDelegate.archetype != archetype ||
        oldDelegate.accent != accent ||
        oldDelegate.isBoss != isBoss ||
        oldDelegate.isMega != isMega ||
        oldDelegate.isHurt != isHurt ||
        oldDelegate.isStunned != isStunned ||
        oldDelegate.isDefeated != isDefeated;
  }
}
