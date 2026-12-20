import 'package:material_ui/material_ui.dart';
import '../models/life_choice.dart';
import '../theme/app_theme.dart';

/// A stylized vector portrait avatar that adapts dynamically to both
/// [gender] (Boy/Man vs Girl/Woman) and [age] (Baby -> Kid -> Teen/Adult -> Senior).
class CharacterAvatar extends StatelessWidget {
  const CharacterAvatar({
    super.key,
    required this.gender,
    required this.age,
    this.size = 46,
    this.isAlive = true,
    this.hasCrown = false,
    this.seed = 0,
  });

  final CharacterGender gender;
  final int age;
  final double size;
  final bool isAlive;
  final bool hasCrown;
  final int seed;

  @override
  Widget build(BuildContext context) {
    final bool isMale = gender == CharacterGender.boy;
    final Color ringColor = !isAlive
        ? AppTheme.mutedText
        : hasCrown
            ? const Color(0xFFFFD166)
            : isMale
                ? AppTheme.accentCyan
                : const Color(0xFFFF85C0);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            ringColor.withValues(alpha: isAlive ? 0.24 : 0.1),
            AppTheme.deepNight.withValues(alpha: 0.9),
          ],
        ),
        border: Border.all(
          color: ringColor.withValues(alpha: isAlive ? 0.85 : 0.35),
          width: 1.6,
        ),
      ),
      child: ClipOval(
        child: Opacity(
          opacity: isAlive ? 1.0 : 0.45,
          child: CustomPaint(
            painter: _AvatarPortraitPainter(
              isMale: isMale,
              age: age,
              accentColor: ringColor,
              hasCrown: hasCrown,
              seed: seed,
            ),
          ),
        ),
      ),
    );
  }
}

class _AvatarPortraitPainter extends CustomPainter {
  _AvatarPortraitPainter({
    required this.isMale,
    required this.age,
    required this.accentColor,
    required this.hasCrown,
    required this.seed,
  });

  final bool isMale;
  final int age;
  final Color accentColor;
  final bool hasCrown;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double cx = w * 0.5;

    final bool isBaby = age < 5;
    final bool isKid = age >= 5 && age < 13;
    final bool isMatureAdult = age >= 30 && age < 60;
    final bool isSenior = age >= 60;

    // Subtle skin & hair palette variations
    const List<Color> skinTones = [
      Color(0xFFF6D5B8),
      Color(0xFFE9BA94),
      Color(0xFFD59B72),
      Color(0xFFF3C8A8),
    ];
    const List<Color> darkHairTones = [
      Color(0xFF23263A),
      Color(0xFF4A312C),
      Color(0xFF2F243A),
      Color(0xFF5C3E2E),
    ];

    final Color skinColor = skinTones[seed.abs() % skinTones.length];
    final Color hairColor = isSenior
        ? const Color(0xFFDDE3F2)
        : darkHairTones[(seed.abs() + (isMale ? 0 : 1)) % darkHairTones.length];
    final Color shirtColor = isMale
        ? const Color(0xFF2B6CB0)
        : const Color(0xFFD53F8C);

    final Paint skinPaint = Paint()..color = skinColor;
    final Paint hairPaint = Paint()..color = hairColor;
    final Paint shirtPaint = Paint()..color = shirtColor;

    // Shoulders / outfit
    final Rect bodyRect = Rect.fromCenter(
      center: Offset(cx, h * 0.96),
      width: isBaby ? w * 0.58 : (isMale ? w * 0.78 : w * 0.68),
      height: h * 0.42,
    );
    canvas.drawOval(bodyRect, shirtPaint);

    // Back hair layer for females (so it sits behind the face)
    final double headRadius = isBaby ? w * 0.25 : (isKid ? w * 0.24 : w * 0.23);
    final Offset headCenter = Offset(cx, isBaby ? h * 0.52 : h * 0.47);

    if (!isMale && !isBaby) {
      if (isSenior) {
        // Classic silver bun on top for Grandma / senior woman
        canvas.drawCircle(
          Offset(cx, headCenter.dy - headRadius * 0.95),
          headRadius * 0.48,
          hairPaint,
        );
      } else if (isKid) {
        // Cute side pigtails for young girl
        canvas.drawCircle(
          Offset(cx - headRadius * 1.05, headCenter.dy + headRadius * 0.1),
          headRadius * 0.42,
          hairPaint,
        );
        canvas.drawCircle(
          Offset(cx + headRadius * 1.05, headCenter.dy + headRadius * 0.1),
          headRadius * 0.42,
          hairPaint,
        );
      } else {
        // Long flowing hair behind shoulders for teen/adult woman
        final RRect longHair = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx, headCenter.dy + headRadius * 0.45),
            width: headRadius * 2.35,
            height: headRadius * 2.3,
          ),
          Radius.circular(headRadius * 0.8),
        );
        canvas.drawRRect(longHair, hairPaint);
      }
    }

    // Neck
    if (!isBaby) {
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(cx, headCenter.dy + headRadius * 0.95),
          width: headRadius * 0.55,
          height: headRadius * 0.6,
        ),
        skinPaint,
      );
    }

    // Head
    canvas.drawCircle(headCenter, headRadius, skinPaint);

    // Top hair styling
    if (isBaby) {
      // Tiny baby curl on top
      final Path curl = Path()
        ..moveTo(cx - headRadius * 0.15, headCenter.dy - headRadius * 0.9)
        ..quadraticBezierTo(
          cx + headRadius * 0.1,
          headCenter.dy - headRadius * 1.32,
          cx + headRadius * 0.25,
          headCenter.dy - headRadius * 0.85,
        );
      canvas.drawPath(
        curl,
        Paint()
          ..color = hairColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.055
          ..strokeCap = StrokeCap.round,
      );
    } else if (isMale) {
      // Short masculine cropped hair
      final Rect hairCap = Rect.fromCenter(
        center: Offset(cx, headCenter.dy - headRadius * 0.28),
        width: headRadius * 2.08,
        height: headRadius * 1.45,
      );
      canvas.drawArc(hairCap, 3.14159, 3.14159, true, hairPaint);
      // Slight side temples
      canvas.drawRect(
        Rect.fromLTWH(
          cx - headRadius * 1.02,
          headCenter.dy - headRadius * 0.3,
          headRadius * 0.22,
          headRadius * 0.42,
        ),
        hairPaint,
      );
      canvas.drawRect(
        Rect.fromLTWH(
          cx + headRadius * 0.8,
          headCenter.dy - headRadius * 0.3,
          headRadius * 0.22,
          headRadius * 0.42,
        ),
        hairPaint,
      );
    } else {
      // Soft parted feminine bangs/crown
      final Rect crown = Rect.fromCenter(
        center: Offset(cx, headCenter.dy - headRadius * 0.26),
        width: headRadius * 2.12,
        height: headRadius * 1.5,
      );
      canvas.drawArc(crown, 3.14159, 3.14159, true, hairPaint);
    }

    // Eyes
    final Paint eyePaint = Paint()..color = const Color(0xFF1A1E33);
    final double eyeY = headCenter.dy + headRadius * 0.04;
    final double eyeDx = headRadius * 0.38;
    final double eyeR = w * 0.036;
    canvas.drawCircle(Offset(cx - eyeDx, eyeY), eyeR, eyePaint);
    canvas.drawCircle(Offset(cx + eyeDx, eyeY), eyeR, eyePaint);

    // Glasses for seniors (Age 60+)
    if (isSenior) {
      final Paint glassesPaint = Paint()
        ..color = AppTheme.softWhite.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.032;
      canvas.drawCircle(Offset(cx - eyeDx, eyeY), headRadius * 0.26, glassesPaint);
      canvas.drawCircle(Offset(cx + eyeDx, eyeY), headRadius * 0.26, glassesPaint);
      canvas.drawLine(
        Offset(cx - eyeDx + headRadius * 0.26, eyeY),
        Offset(cx + eyeDx - headRadius * 0.26, eyeY),
        glassesPaint,
      );
    }

    // Subtle blush cheeks for babies, kids, and women
    if (isBaby || !isMale) {
      final Paint blushPaint = Paint()
        ..color = const Color(0xFFFF7B9C).withValues(alpha: 0.28);
      canvas.drawCircle(
        Offset(cx - headRadius * 0.56, headCenter.dy + headRadius * 0.24),
        headRadius * 0.16,
        blushPaint,
      );
      canvas.drawCircle(
        Offset(cx + headRadius * 0.56, headCenter.dy + headRadius * 0.24),
        headRadius * 0.16,
        blushPaint,
      );
    }

    // Neat beard / mustache for adult & senior men (Age 30+)
    if (isMale && (isMatureAdult || isSenior)) {
      final Paint facialHairPaint = Paint()
        ..color = hairColor.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.045
        ..strokeCap = StrokeCap.round;
      // Mustache
      canvas.drawLine(
        Offset(cx - headRadius * 0.26, headCenter.dy + headRadius * 0.34),
        Offset(cx + headRadius * 0.26, headCenter.dy + headRadius * 0.34),
        facialHairPaint,
      );
      // Chin beard for mature adult men
      if (isMatureAdult) {
        final Rect chinRect = Rect.fromCenter(
          center: Offset(cx, headCenter.dy + headRadius * 0.32),
          width: headRadius * 1.15,
          height: headRadius * 1.15,
        );
        canvas.drawArc(
          chinRect,
          0.35,
          2.44,
          false,
          Paint()
            ..color = hairColor.withValues(alpha: 0.7)
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * 0.04,
        );
      }
    }

    // Smile
    final Paint smilePaint = Paint()
      ..color = const Color(0xFF4A2B2B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.032
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(cx, headCenter.dy + headRadius * 0.36),
        width: headRadius * 0.55,
        height: headRadius * 0.34,
      ),
      0.2,
      2.74,
      false,
      smilePaint,
    );

    // Golden Royal Crown on top of head for active Royalty & Royal Parents
    if (hasCrown) {
      final double crownBottom = headCenter.dy - headRadius * 0.78;
      final double crownTop = crownBottom - headRadius * 0.65;
      final double halfW = headRadius * 0.72;
      final Path crownPath = Path()
        ..moveTo(cx - halfW, crownBottom)
        ..lineTo(cx - halfW * 1.08, crownTop + headRadius * 0.14)
        ..lineTo(cx - halfW * 0.42, crownBottom - headRadius * 0.28)
        ..lineTo(cx, crownTop)
        ..lineTo(cx + halfW * 0.42, crownBottom - headRadius * 0.28)
        ..lineTo(cx + halfW * 1.08, crownTop + headRadius * 0.14)
        ..lineTo(cx + halfW, crownBottom)
        ..close();

      canvas.drawPath(crownPath, Paint()..color = const Color(0xFFFFD166));
      canvas.drawPath(
        crownPath,
        Paint()
          ..color = const Color(0xFFB7791F)
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.024,
      );
      // Center jewel
      canvas.drawCircle(
        Offset(cx, crownBottom - headRadius * 0.16),
        w * 0.032,
        Paint()..color = AppTheme.exitCoral,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AvatarPortraitPainter oldDelegate) {
    return oldDelegate.isMale != isMale ||
        oldDelegate.age != age ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.hasCrown != hasCrown ||
        oldDelegate.seed != seed;
  }
}
