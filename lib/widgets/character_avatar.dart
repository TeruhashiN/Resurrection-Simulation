import 'package:material_ui/material_ui.dart';
import '../models/life_choice.dart';
import '../theme/app_theme.dart';

/// Hair, outfit, and accessory options for Dress Up & Salon.
class AvatarStyleOptions {
  static const List<String> hairStyles = [
    'Classic Short',
    'Spiky Anime',
    'Side Sweep',
    'Long Flowing',
    'Cute Twin-Tails',
    'Sleek Bob',
  ];

  static const List<({String name, Color color})> hairColors = [
    (name: 'Jet Black', color: Color(0xFF202336)),
    (name: 'Chestnut', color: Color(0xFF5C3A28)),
    (name: 'Golden', color: Color(0xFFE6B84C)),
    (name: 'Crimson', color: Color(0xFFC93B52)),
    (name: 'Silver', color: Color(0xFFDDE3F2)),
    (name: 'Ocean Blue', color: Color(0xFF3B82F6)),
    (name: 'Violet', color: Color(0xFF9B6BFF)),
    (name: 'Sakura', color: Color(0xFFFF85C0)),
  ];

  static const List<({String name, Color primary, Color accent})> outfits = [
    (name: 'Casual Tee', primary: Color(0xFF2B6CB0), accent: Color(0xFF7CE8FF)),
    (name: 'Royal Robe', primary: Color(0xFF6B21A8), accent: Color(0xFFFFD166)),
    (name: 'Formal Suit', primary: Color(0xFF1E293B), accent: Color(0xFFE2E8F0)),
    (name: 'Evening Dress', primary: Color(0xFFBE185D), accent: Color(0xFFFFC1E3)),
    (name: 'Cyber Hoodie', primary: Color(0xFF0F766E), accent: Color(0xFF5CF2C7)),
    (name: 'Mystic Cloak', primary: Color(0xFF312E81), accent: Color(0xFFB794F6)),
  ];

  static const List<String> accessories = [
    'None',
    'Glasses',
    'Cool Shades',
    'Headband',
    'Cozy Scarf',
  ];
}

/// A stylized vector portrait avatar that adapts dynamically to
/// [gender], [age] (Baby 0-4 -> Kid 5-12 -> Teen 13-19 -> Adult 20-54 -> Elder 55+),
/// and optional Dress Up customizations ([hairStyle], [hairColorIndex],
/// [outfitStyle], [accessoryStyle]).
class CharacterAvatar extends StatelessWidget {
  const CharacterAvatar({
    super.key,
    required this.gender,
    required this.age,
    this.size = 46,
    this.isAlive = true,
    this.hasCrown = false,
    this.seed = 0,
    this.hairStyle,
    this.hairColorIndex,
    this.outfitStyle,
    this.accessoryStyle,
  });

  final CharacterGender gender;
  final int age;
  final double size;
  final bool isAlive;
  final bool hasCrown;
  final int seed;
  final int? hairStyle;
  final int? hairColorIndex;
  final int? outfitStyle;
  final int? accessoryStyle;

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
            AppTheme.deepNight.withValues(alpha: 0.92),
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
              hairStyle: hairStyle,
              hairColorIndex: hairColorIndex,
              outfitStyle: outfitStyle,
              accessoryStyle: accessoryStyle,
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
    required this.hairStyle,
    required this.hairColorIndex,
    required this.outfitStyle,
    required this.accessoryStyle,
  });

  final bool isMale;
  final int age;
  final Color accentColor;
  final bool hasCrown;
  final int seed;
  final int? hairStyle;
  final int? hairColorIndex;
  final int? outfitStyle;
  final int? accessoryStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double cx = w * 0.5;

    final bool isBaby = age < 5;
    final bool isKid = age >= 5 && age < 13;
    final bool isTeen = age >= 13 && age < 20;
    final bool isAdult = age >= 20 && age < 55;
    final bool isSenior = age >= 55;

    // Skin tones
    const List<Color> skinTones = [
      Color(0xFFF6D5B8),
      Color(0xFFE9BA94),
      Color(0xFFD59B72),
      Color(0xFFF3C8A8),
    ];
    final Color skinColor = skinTones[seed.abs() % skinTones.length];

    // Hair color (custom or age/seed default)
    final Color hairColor = hairColorIndex != null
        ? AvatarStyleOptions
            .hairColors[hairColorIndex! % AvatarStyleOptions.hairColors.length]
            .color
        : isSenior
            ? const Color(0xFFDDE3F2)
            : AvatarStyleOptions
                .hairColors[(seed.abs() + (isMale ? 0 : 1)) % 4]
                .color;

    // Hair style (custom or age/gender default)
    final int resolvedHair = hairStyle ??
        (isMale
            ? (isTeen ? 1 : (isKid ? 2 : 0))
            : (isKid ? 4 : (isTeen ? 5 : 3)));

    // Outfit (custom or age/gender default)
    final int resolvedOutfit = outfitStyle ??
        (hasCrown
            ? 1
            : isTeen
                ? 4
                : isAdult || isSenior
                    ? (isMale ? 2 : 3)
                    : 0);
    final outfitSpec = AvatarStyleOptions
        .outfits[resolvedOutfit % AvatarStyleOptions.outfits.length];
    final Color shirtColor = isBaby
        ? (isMale ? const Color(0xFF60A5FA) : const Color(0xFFF472B6))
        : outfitSpec.primary;
    final Color trimColor = outfitSpec.accent;

    final int resolvedAccessory = accessoryStyle ?? (isSenior ? 1 : 0);

    final Paint skinPaint = Paint()..color = skinColor;
    final Paint hairPaint = Paint()..color = hairColor;
    final Paint shirtPaint = Paint()..color = shirtColor;
    final Paint trimPaint = Paint()..color = trimColor;

    // Proportions vary visibly by life stage!
    final double headRadius = isBaby
        ? w * 0.275
        : isKid
            ? w * 0.245
            : isTeen
                ? w * 0.232
                : w * 0.225;
    final Offset headCenter = Offset(
      cx,
      isBaby
          ? h * 0.50
          : isKid
              ? h * 0.48
              : h * 0.45,
    );

    // 1. Back hair layer (behind head & shoulders)
    if (!isBaby) {
      if (resolvedHair == 3) {
        // Long Flowing Hair
        final RRect longHair = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx, headCenter.dy + headRadius * 0.58),
            width: headRadius * 2.45,
            height: headRadius * 2.55,
          ),
          Radius.circular(headRadius * 0.85),
        );
        canvas.drawRRect(longHair, hairPaint);
      } else if (resolvedHair == 4) {
        // Cute Twin-Tails
        canvas.drawCircle(
          Offset(cx - headRadius * 1.12, headCenter.dy + headRadius * 0.15),
          headRadius * 0.44,
          hairPaint,
        );
        canvas.drawCircle(
          Offset(cx + headRadius * 1.12, headCenter.dy + headRadius * 0.15),
          headRadius * 0.44,
          hairPaint,
        );
        // Hair ties
        canvas.drawCircle(
          Offset(cx - headRadius * 0.92, headCenter.dy - headRadius * 0.05),
          headRadius * 0.14,
          trimPaint,
        );
        canvas.drawCircle(
          Offset(cx + headRadius * 0.92, headCenter.dy - headRadius * 0.05),
          headRadius * 0.14,
          trimPaint,
        );
      } else if (resolvedHair == 5) {
        // Sleek Bob
        final RRect bob = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx, headCenter.dy + headRadius * 0.22),
            width: headRadius * 2.32,
            height: headRadius * 1.95,
          ),
          Radius.circular(headRadius * 0.72),
        );
        canvas.drawRRect(bob, hairPaint);
      } else if (!isMale && isSenior && hairStyle == null) {
        // Classic Senior Bun
        canvas.drawCircle(
          Offset(cx, headCenter.dy - headRadius * 0.98),
          headRadius * 0.45,
          hairPaint,
        );
      }
    }

    // 2. Shoulders / Outfit (distinct by age & outfit style)
    final double shoulderW = isBaby
        ? w * 0.54
        : isKid
            ? w * 0.64
            : isTeen
                ? (isMale ? w * 0.72 : w * 0.66)
                : (isMale ? w * 0.82 : w * 0.72);
    final Rect bodyRect = Rect.fromCenter(
      center: Offset(cx, h * 0.97),
      width: shoulderW,
      height: isBaby ? h * 0.36 : h * 0.44,
    );
    canvas.drawOval(bodyRect, shirtPaint);

    // Outfit details
    if (isBaby) {
      // Cute white baby bib
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(cx, h * 0.78),
          width: w * 0.36,
          height: h * 0.24,
        ),
        0,
        3.14159,
        true,
        Paint()..color = const Color(0xFFF8FAFC),
      );
    } else if (resolvedOutfit == 1) {
      // Royal Robe golden sash & V-trim
      final Path trim = Path()
        ..moveTo(cx - shoulderW * 0.18, h * 0.75)
        ..lineTo(cx, h * 0.94)
        ..lineTo(cx + shoulderW * 0.18, h * 0.75);
      canvas.drawPath(
        trim,
        Paint()
          ..color = trimColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.055,
      );
    } else if (resolvedOutfit == 2) {
      // Formal Suit white shirt V + tie
      final Path vShirt = Path()
        ..moveTo(cx - shoulderW * 0.16, h * 0.74)
        ..lineTo(cx, h * 0.96)
        ..lineTo(cx + shoulderW * 0.16, h * 0.74)
        ..close();
      canvas.drawPath(vShirt, Paint()..color = const Color(0xFFF8FAFC));
      canvas.drawLine(
        Offset(cx, h * 0.77),
        Offset(cx, h * 0.96),
        Paint()
          ..color = const Color(0xFFE11D48)
          ..strokeWidth = w * 0.05,
      );
    } else if (resolvedOutfit == 3) {
      // Evening Dress pearl necklace
      for (int i = -2; i <= 2; i++) {
        canvas.drawCircle(
          Offset(cx + i * w * 0.055, h * 0.79 + (i.abs() == 2 ? -2 : 0)),
          w * 0.02,
          Paint()..color = trimColor,
        );
      }
    } else if (resolvedOutfit == 4) {
      // Cyber Hoodie neon collar zip
      canvas.drawLine(
        Offset(cx, h * 0.75),
        Offset(cx, h * 0.98),
        Paint()
          ..color = trimColor
          ..strokeWidth = w * 0.038,
      );
    } else if (resolvedOutfit == 5) {
      // Mystic Cloak clasp
      canvas.drawCircle(Offset(cx, h * 0.80), w * 0.045, trimPaint);
    }

    // 3. Neck
    if (!isBaby) {
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(cx, headCenter.dy + headRadius * 0.94),
          width: headRadius * (isAdult && isMale ? 0.62 : 0.50),
          height: headRadius * 0.62,
        ),
        skinPaint,
      );
    }

    // Cozy Scarf accessory (sits over neck)
    if (resolvedAccessory == 4 && !isBaby) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx, headCenter.dy + headRadius * 1.06),
            width: headRadius * 1.55,
            height: headRadius * 0.42,
          ),
          Radius.circular(headRadius * 0.2),
        ),
        Paint()..color = const Color(0xFFFF7B9C),
      );
    }

    // 4. Head (slightly taller/more angular for Teens/Adults, rounder for Baby/Kid)
    if (isBaby || isKid) {
      canvas.drawCircle(headCenter, headRadius, skinPaint);
    } else {
      canvas.drawOval(
        Rect.fromCenter(
          center: headCenter,
          width: headRadius * (isMale ? 1.92 : 1.86),
          height: headRadius * 2.12,
        ),
        skinPaint,
      );
    }

    // 5. Front / Top Hair Styling
    if (isBaby) {
      // Cute baby curl on top
      final Path curl = Path()
        ..moveTo(cx - headRadius * 0.16, headCenter.dy - headRadius * 0.92)
        ..quadraticBezierTo(
          cx + headRadius * 0.08,
          headCenter.dy - headRadius * 1.38,
          cx + headRadius * 0.28,
          headCenter.dy - headRadius * 0.86,
        );
      canvas.drawPath(
        curl,
        Paint()
          ..color = hairColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.055
          ..strokeCap = StrokeCap.round,
      );
    } else {
      // Base hair cap
      final Rect hairCap = Rect.fromCenter(
        center: Offset(cx, headCenter.dy - headRadius * 0.28),
        width: headRadius * 2.12,
        height: headRadius * 1.52,
      );
      canvas.drawArc(hairCap, 3.14159, 3.14159, true, hairPaint);

      if (resolvedHair == 1) {
        // Spiky Anime bangs
        final Path spikes = Path()
          ..moveTo(cx - headRadius * 0.95, headCenter.dy - headRadius * 0.35)
          ..lineTo(cx - headRadius * 0.55, headCenter.dy - headRadius * 1.25)
          ..lineTo(cx - headRadius * 0.15, headCenter.dy - headRadius * 0.72)
          ..lineTo(cx + headRadius * 0.12, headCenter.dy - headRadius * 1.32)
          ..lineTo(cx + headRadius * 0.45, headCenter.dy - headRadius * 0.72)
          ..lineTo(cx + headRadius * 0.82, headCenter.dy - headRadius * 1.18)
          ..lineTo(cx + headRadius * 0.95, headCenter.dy - headRadius * 0.35)
          ..close();
        canvas.drawPath(spikes, hairPaint);
      } else if (resolvedHair == 2) {
        // Stylish Side Sweep bangs
        final Path sweep = Path()
          ..moveTo(cx - headRadius * 0.96, headCenter.dy - headRadius * 0.45)
          ..quadraticBezierTo(
            cx + headRadius * 0.1,
            headCenter.dy - headRadius * 0.08,
            cx + headRadius * 0.92,
            headCenter.dy - headRadius * 0.52,
          )
          ..lineTo(cx + headRadius * 0.92, headCenter.dy - headRadius * 0.85)
          ..lineTo(cx - headRadius * 0.96, headCenter.dy - headRadius * 0.85)
          ..close();
        canvas.drawPath(sweep, hairPaint);
      } else {
        // Side locks / temples
        canvas.drawRect(
          Rect.fromLTWH(
            cx - headRadius * 1.02,
            headCenter.dy - headRadius * 0.32,
            headRadius * 0.22,
            headRadius * (resolvedHair == 0 ? 0.42 : 0.68),
          ),
          hairPaint,
        );
        canvas.drawRect(
          Rect.fromLTWH(
            cx + headRadius * 0.80,
            headCenter.dy - headRadius * 0.32,
            headRadius * 0.22,
            headRadius * (resolvedHair == 0 ? 0.42 : 0.68),
          ),
          hairPaint,
        );
      }
    }

    // Headband accessory
    if (resolvedAccessory == 3 && !isBaby) {
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(cx, headCenter.dy - headRadius * 0.12),
          width: headRadius * 2.02,
          height: headRadius * 1.72,
        ),
        3.55,
        2.32,
        false,
        Paint()
          ..color = const Color(0xFFFFD166)
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.055,
      );
    }

    // 6. Eyes & Brows (bigger sparkling eyes for Baby/Kid, sharper for Teen/Adult)
    final Paint eyePaint = Paint()..color = const Color(0xFF1A1E33);
    final double eyeY = headCenter.dy + headRadius * 0.06;
    final double eyeDx = headRadius * 0.37;
    final double eyeR = isBaby
        ? w * 0.044
        : isKid
            ? w * 0.040
            : w * 0.034;
    canvas.drawCircle(Offset(cx - eyeDx, eyeY), eyeR, eyePaint);
    canvas.drawCircle(Offset(cx + eyeDx, eyeY), eyeR, eyePaint);

    // Eye highlights for Baby, Kid & Teen
    if (isBaby || isKid || isTeen) {
      final Paint shinePaint = Paint()..color = Colors.white;
      canvas.drawCircle(
        Offset(cx - eyeDx - eyeR * 0.28, eyeY - eyeR * 0.28),
        eyeR * 0.34,
        shinePaint,
      );
      canvas.drawCircle(
        Offset(cx + eyeDx - eyeR * 0.28, eyeY - eyeR * 0.28),
        eyeR * 0.34,
        shinePaint,
      );
    }

    // Defined eyebrows for Teen / Adult / Senior
    if (!isBaby && !isKid) {
      final Paint browPaint = Paint()
        ..color = hairColor.withValues(alpha: 0.9)
        ..strokeWidth = w * (isMale ? 0.034 : 0.024)
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        Offset(cx - eyeDx - headRadius * 0.18, eyeY - headRadius * 0.22),
        Offset(cx - eyeDx + headRadius * 0.16, eyeY - headRadius * 0.24),
        browPaint,
      );
      canvas.drawLine(
        Offset(cx + eyeDx - headRadius * 0.16, eyeY - headRadius * 0.24),
        Offset(cx + eyeDx + headRadius * 0.18, eyeY - headRadius * 0.22),
        browPaint,
      );
    }

    // Eyewear accessories (Glasses or Cool Shades)
    if (resolvedAccessory == 1) {
      final Paint glassesPaint = Paint()
        ..color = AppTheme.softWhite.withValues(alpha: 0.88)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.03;
      canvas.drawCircle(
          Offset(cx - eyeDx, eyeY), headRadius * 0.25, glassesPaint);
      canvas.drawCircle(
          Offset(cx + eyeDx, eyeY), headRadius * 0.25, glassesPaint);
      canvas.drawLine(
        Offset(cx - eyeDx + headRadius * 0.25, eyeY),
        Offset(cx + eyeDx - headRadius * 0.25, eyeY),
        glassesPaint,
      );
    } else if (resolvedAccessory == 2) {
      final Paint shadesPaint = Paint()..color = const Color(0xFF0F172A);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx - eyeDx, eyeY),
            width: headRadius * 0.58,
            height: headRadius * 0.38,
          ),
          Radius.circular(headRadius * 0.1),
        ),
        shadesPaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx + eyeDx, eyeY),
            width: headRadius * 0.58,
            height: headRadius * 0.38,
          ),
          Radius.circular(headRadius * 0.1),
        ),
        shadesPaint,
      );
      canvas.drawLine(
        Offset(cx - eyeDx + headRadius * 0.28, eyeY - headRadius * 0.04),
        Offset(cx + eyeDx - headRadius * 0.28, eyeY - headRadius * 0.04),
        Paint()
          ..color = const Color(0xFFFFD166)
          ..strokeWidth = w * 0.03,
      );
    }

    // Rosy cheeks for Baby, Kid & Female
    if (isBaby || isKid || !isMale) {
      final Paint blushPaint = Paint()
        ..color = const Color(0xFFFF7B9C).withValues(alpha: isBaby ? 0.38 : 0.25);
      canvas.drawCircle(
        Offset(cx - headRadius * 0.56, headCenter.dy + headRadius * 0.26),
        headRadius * 0.16,
        blushPaint,
      );
      canvas.drawCircle(
        Offset(cx + headRadius * 0.56, headCenter.dy + headRadius * 0.26),
        headRadius * 0.16,
        blushPaint,
      );
    }

    // 7. Mouth / Baby Pacifier / Adult Facial Hair
    if (isBaby) {
      // Cute baby pacifier!
      final Color paciColor =
          isMale ? AppTheme.accentCyan : const Color(0xFFFF85C0);
      canvas.drawCircle(
        Offset(cx, headCenter.dy + headRadius * 0.44),
        headRadius * 0.22,
        Paint()..color = paciColor,
      );
      canvas.drawCircle(
        Offset(cx, headCenter.dy + headRadius * 0.44),
        headRadius * 0.10,
        Paint()..color = const Color(0xFFF8FAFC),
      );
    } else {
      // Mustache / beard for Mature Adult & Senior Men (Age 30+)
      if (isMale && age >= 30) {
        final Paint facialHairPaint = Paint()
          ..color = hairColor.withValues(alpha: 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.042
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(
          Offset(cx - headRadius * 0.26, headCenter.dy + headRadius * 0.36),
          Offset(cx + headRadius * 0.26, headCenter.dy + headRadius * 0.36),
          facialHairPaint,
        );
        if (age < 55) {
          canvas.drawArc(
            Rect.fromCenter(
              center: Offset(cx, headCenter.dy + headRadius * 0.34),
              width: headRadius * 1.15,
              height: headRadius * 1.15,
            ),
            0.35,
            2.44,
            false,
            facialHairPaint,
          );
        }
      }

      // Friendly smile
      final Paint mouthPaint = Paint()
        ..color = !isMale && (isTeen || isAdult)
            ? const Color(0xFFD53F8C)
            : const Color(0xFF4A2525)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.036
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(cx, headCenter.dy + headRadius * 0.44),
          width: headRadius * 0.56,
          height: headRadius * 0.34,
        ),
        0.15,
        2.84,
        false,
        mouthPaint,
      );
    }

    // 8. Golden Royal Crown
    if (hasCrown) {
      final double crownBottom = headCenter.dy - headRadius * 0.82;
      final double crownTop = crownBottom - headRadius * 0.62;
      final double crownHalfW = headRadius * 0.72;

      final Path crownPath = Path()
        ..moveTo(cx - crownHalfW, crownBottom)
        ..lineTo(cx - crownHalfW * 0.9, crownTop + headRadius * 0.14)
        ..lineTo(cx - crownHalfW * 0.42, crownBottom - headRadius * 0.24)
        ..lineTo(cx, crownTop)
        ..lineTo(cx + crownHalfW * 0.42, crownBottom - headRadius * 0.24)
        ..lineTo(cx + crownHalfW * 0.9, crownTop + headRadius * 0.14)
        ..lineTo(cx + crownHalfW, crownBottom)
        ..close();

      canvas.drawPath(crownPath, Paint()..color = const Color(0xFFFFD166));
      canvas.drawPath(
        crownPath,
        Paint()
          ..color = const Color(0xFFB7791F)
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.024,
      );
      canvas.drawCircle(
        Offset(cx, crownBottom - headRadius * 0.16),
        w * 0.032,
        Paint()..color = const Color(0xFFFF4D6D),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AvatarPortraitPainter oldDelegate) {
    return oldDelegate.isMale != isMale ||
        oldDelegate.age != age ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.hasCrown != hasCrown ||
        oldDelegate.seed != seed ||
        oldDelegate.hairStyle != hairStyle ||
        oldDelegate.hairColorIndex != hairColorIndex ||
        oldDelegate.outfitStyle != outfitStyle ||
        oldDelegate.accessoryStyle != accessoryStyle;
  }
}
