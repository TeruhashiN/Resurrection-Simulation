import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

enum ChoiceRarity { common, rare, epic, mythic }

enum CharacterGender { boy, girl }

extension CharacterGenderMeta on CharacterGender {
  String get label => switch (this) {
        CharacterGender.boy => 'Boy',
        CharacterGender.girl => 'Girl',
      };

  IconData get icon => switch (this) {
        CharacterGender.boy => Icons.male_rounded,
        CharacterGender.girl => Icons.female_rounded,
      };

  Color get color => switch (this) {
        CharacterGender.boy => AppTheme.accentCyan,
        CharacterGender.girl => const Color(0xFFFF85C0),
      };
}

const List<String> kBoyFirstNames = [
  'Liam',
  'Kai',
  'Ethan',
  'Leo',
  'Ren',
  'Aiden',
  'Julian',
  'Caleb',
];

const List<String> kGirlFirstNames = [
  'Aria',
  'Luna',
  'Maya',
  'Hana',
  'Chloe',
  'Nova',
  'Iris',
  'Sofia',
];

const List<String> kFamilySurnames = [
  'Vance',
  'Kurosawa',
  'Mercer',
  'Solis',
  'Reyes',
  'Valen',
  'Cross',
  'Moreau',
];

extension ChoiceRarityMeta on ChoiceRarity {
  String get label => switch (this) {
        ChoiceRarity.common => 'COMMON',
        ChoiceRarity.rare => 'RARE',
        ChoiceRarity.epic => 'EPIC',
        ChoiceRarity.mythic => 'MYTHIC',
      };

  Color get color => switch (this) {
        ChoiceRarity.common => AppTheme.mutedText,
        ChoiceRarity.rare => AppTheme.accentCyan,
        ChoiceRarity.epic => AppTheme.accentLavender,
        ChoiceRarity.mythic => const Color(0xFFFF6EC7),
      };
}

class LifeStats {
  const LifeStats({
    required this.health,
    required this.intelligence,
    required this.wealth,
    required this.skills,
    required this.powers,
  });

  final int health;
  final int intelligence;
  final int wealth;
  final int skills;
  final int powers;

  LifeStats applyBonus(LifeStats bonus) {
    return LifeStats(
      health: (health + bonus.health).clamp(0, 100),
      intelligence: (intelligence + bonus.intelligence).clamp(0, 100),
      wealth: (wealth + bonus.wealth).clamp(0, 100),
      skills: (skills + bonus.skills).clamp(0, 100),
      powers: (powers + bonus.powers).clamp(0, 100),
    );
  }
}

class SignaturePower {
  const SignaturePower({
    required this.name,
    required this.description,
    required this.icon,
  });

  final String name;
  final String description;
  final IconData icon;
}

class UniqueTrait {
  const UniqueTrait({
    required this.id,
    required this.name,
    required this.description,
    required this.bonusSummary,
    required this.statBonus,
    required this.icon,
    required this.rarity,
  });

  final String id;
  final String name;
  final String description;
  final String bonusSummary;
  final LifeStats statBonus;
  final IconData icon;
  final ChoiceRarity rarity;
}

class LifeOrigin {
  const LifeOrigin({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.description,
    required this.perks,
    required this.icon,
    required this.accentColor,
    required this.rarity,
    required this.dropChancePercent,
    required this.signaturePower,
    required this.baseStats,
    required this.connectedTraits,
  });

  final String id;
  final String name;
  final String subtitle;
  final String description;
  final List<String> perks;
  final IconData icon;
  final Color accentColor;
  final ChoiceRarity rarity;
  final int dropChancePercent;
  final SignaturePower signaturePower;
  final LifeStats baseStats;
  final List<UniqueTrait> connectedTraits;
}

class RolledDestiny {
  const RolledDestiny({
    required this.firstName,
    required this.surname,
    required this.gender,
    required this.origin,
    required this.trait,
    required this.finalStats,
  });

  final String firstName;
  final String surname;
  final CharacterGender gender;
  final LifeOrigin origin;
  final UniqueTrait trait;
  final LifeStats finalStats;

  String get fullName => '$firstName $surname';

  RolledDestiny copyWithName({
    required String firstName,
    required String surname,
  }) {
    return RolledDestiny(
      firstName: firstName,
      surname: surname,
      gender: gender,
      origin: origin,
      trait: trait,
      finalStats: finalStats,
    );
  }
}

const List<LifeOrigin> kLifeOrigins = [
  LifeOrigin(
    id: 'alien',
    name: 'Alien',
    subtitle: 'Starborn Visitor',
    description:
        'Awaken on Earth in a cosmic vessel disguised as human, carrying forbidden starborn instincts and unmatched intellect.',
    perks: ['Cosmic Mind', 'Hidden Form', 'Otherworldly'],
    icon: Icons.rocket_launch_rounded,
    accentColor: Color(0xFFFF6EC7),
    rarity: ChoiceRarity.mythic,
    dropChancePercent: 5,
    signaturePower: SignaturePower(
      name: 'Mind Control',
      description:
          'Bend human thoughts, erase memories, or command targets without raising suspicion.',
      icon: Icons.psychology_alt_rounded,
    ),
    baseStats: LifeStats(
      health: 65,
      intelligence: 62,
      wealth: 25,
      skills: 45,
      powers: 16,
    ),
    connectedTraits: [
      UniqueTrait(
        id: 'reality_glitch',
        name: 'Glitch in Reality',
        description:
            'Once per lifetime, bend cosmic laws to rewrite a fatal outcome into a miracle.',
        bonusSummary: '+6 Mana • +10 Health',
        statBonus: LifeStats(
          health: 10,
          intelligence: 0,
          wealth: 0,
          skills: 0,
          powers: 6,
        ),
        icon: Icons.bolt_rounded,
        rarity: ChoiceRarity.mythic,
      ),
      UniqueTrait(
        id: 'cosmic_telepathy',
        name: 'Cosmic Telepathy',
        description:
            'Sense unspoken intentions and effortlessly blend into human society while uncovering secrets.',
        bonusSummary: '+8 Intelligence • +6 Mana',
        statBonus: LifeStats(
          health: 0,
          intelligence: 8,
          wealth: 0,
          skills: 0,
          powers: 6,
        ),
        icon: Icons.wifi_tethering_rounded,
        rarity: ChoiceRarity.epic,
      ),
    ],
  ),
  LifeOrigin(
    id: 'hacker',
    name: 'Hacker',
    subtitle: 'Ghost in the Grid',
    description:
        'Reborn in the neon underbelly with a razor-sharp mind wired to breach networks, secrets, and digital empires.',
    perks: ['Cyber Mastery', 'Stealth', 'Darknet Access'],
    icon: Icons.terminal_rounded,
    accentColor: AppTheme.accentLavender,
    rarity: ChoiceRarity.epic,
    dropChancePercent: 12,
    signaturePower: SignaturePower(
      name: 'Hacking',
      description:
          'Breach secure networks, rewrite digital identities, drain vaults, and control connected systems.',
      icon: Icons.code_rounded,
    ),
    baseStats: LifeStats(
      health: 55,
      intelligence: 58,
      wealth: 30,
      skills: 52,
      powers: 13,
    ),
    connectedTraits: [
      UniqueTrait(
        id: 'zero_day_prodigy',
        name: 'Zero-Day Prodigy',
        description:
            'Crack high-security vaults and corporate firewalls before anyone realizes you were there.',
        bonusSummary: '+6 Mana • +12 Wealth',
        statBonus: LifeStats(
          health: 0,
          intelligence: 0,
          wealth: 12,
          skills: 0,
          powers: 6,
        ),
        icon: Icons.memory_rounded,
        rarity: ChoiceRarity.epic,
      ),
      UniqueTrait(
        id: 'time_echo',
        name: 'Time Echo',
        description:
            'Glimpse ten seconds ahead to dodge digital traps, ambushes, and bad deals.',
        bonusSummary: '+8 Intelligence • +8 Skills',
        statBonus: LifeStats(
          health: 0,
          intelligence: 8,
          wealth: 0,
          skills: 8,
          powers: 0,
        ),
        icon: Icons.hourglass_top_rounded,
        rarity: ChoiceRarity.rare,
      ),
    ],
  ),
  LifeOrigin(
    id: 'priest',
    name: 'Priest',
    subtitle: 'Keeper of Faith',
    description:
        'Guided by quiet devotion and spiritual wisdom, able to mend broken hearts, earn deep trust, and sense unseen forces.',
    perks: ['Sanctuary', 'Inner Peace', 'Devotion'],
    icon: Icons.auto_awesome_rounded,
    accentColor: AppTheme.accentCyan,
    rarity: ChoiceRarity.rare,
    dropChancePercent: 23,
    signaturePower: SignaturePower(
      name: 'Divine Blessing',
      description:
          'Heal wounds, banish dark forces, and inspire unwavering loyalty through sacred power.',
      icon: Icons.wb_sunny_rounded,
    ),
    baseStats: LifeStats(
      health: 60,
      intelligence: 50,
      wealth: 22,
      skills: 44,
      powers: 11,
    ),
    connectedTraits: [
      UniqueTrait(
        id: 'soul_sight',
        name: 'Soul Sight',
        description:
            'Perceive hidden intentions, unspoken lies, and the faint aura of other resurrected souls.',
        bonusSummary: '+6 Mana • +8 Intelligence',
        statBonus: LifeStats(
          health: 0,
          intelligence: 8,
          wealth: 0,
          skills: 0,
          powers: 6,
        ),
        icon: Icons.visibility_rounded,
        rarity: ChoiceRarity.epic,
      ),
      UniqueTrait(
        id: 'sacred_aura',
        name: 'Sacred Aura',
        description:
            'Radiate calm grace that disarms hostility and earns instant trust from strangers.',
        bonusSummary: '+10 Skills • +10 Health',
        statBonus: LifeStats(
          health: 10,
          intelligence: 0,
          wealth: 0,
          skills: 10,
          powers: 0,
        ),
        icon: Icons.favorite_rounded,
        rarity: ChoiceRarity.rare,
      ),
    ],
  ),
  LifeOrigin(
    id: 'royalty',
    name: 'Royalty',
    subtitle: 'Heir to the Crown',
    description:
        'Born into gilded halls of wealth, power, and court intrigue — where every ally shines bright and may hide a blade.',
    perks: ['Vast Wealth', 'Influence', 'Noble Blood'],
    icon: Icons.workspace_premium_rounded,
    accentColor: Color(0xFFFFD166),
    rarity: ChoiceRarity.common,
    dropChancePercent: 30,
    signaturePower: SignaturePower(
      name: 'Royal Command',
      description:
          'Issue decrees that sway nobles, guards, and institutions through undeniable authority.',
      icon: Icons.gavel_rounded,
    ),
    baseStats: LifeStats(
      health: 60,
      intelligence: 45,
      wealth: 68,
      skills: 40,
      powers: 8,
    ),
    connectedTraits: [
      UniqueTrait(
        id: 'silver_tongue',
        name: 'Silver Tongue',
        description:
            'Your words carry royal weight that sways nobles, rivals, and crowds effortlessly.',
        bonusSummary: '+10 Skills • +5 Mana',
        statBonus: LifeStats(
          health: 0,
          intelligence: 0,
          wealth: 0,
          skills: 10,
          powers: 5,
        ),
        icon: Icons.record_voice_over_rounded,
        rarity: ChoiceRarity.rare,
      ),
      UniqueTrait(
        id: 'phantom_luck',
        name: 'Phantom Luck',
        description:
            'Uncanny fortune helps you slip past palace scandals, plots, and risky gambles.',
        bonusSummary: '+8 Wealth • +5 Mana',
        statBonus: LifeStats(
          health: 0,
          intelligence: 0,
          wealth: 8,
          skills: 0,
          powers: 5,
        ),
        icon: Icons.casino_rounded,
        rarity: ChoiceRarity.epic,
      ),
    ],
  ),
  LifeOrigin(
    id: 'poor',
    name: 'Poor',
    subtitle: 'Forged in Struggle',
    description:
        'Begin with nothing to your name, yet carry unbreakable grit, sharp street instincts, and everything left to conquer.',
    perks: ['Iron Grit', 'Street Smarts', 'Underdog Rise'],
    icon: Icons.hiking_rounded,
    accentColor: AppTheme.exitCoral,
    rarity: ChoiceRarity.common,
    dropChancePercent: 30,
    signaturePower: SignaturePower(
      name: 'Survival Instinct',
      description:
          'Sense hidden danger early, spot rare street opportunities, and turn desperate odds into comebacks.',
      icon: Icons.local_fire_department_rounded,
    ),
    baseStats: LifeStats(
      health: 58,
      intelligence: 40,
      wealth: 8,
      skills: 48,
      powers: 6,
    ),
    connectedTraits: [
      UniqueTrait(
        id: 'past_life_memory',
        name: 'Memory of Past Life',
        description:
            'Retain vivid knowledge and instincts from your previous human life to rise from nothing.',
        bonusSummary: '+12 Intelligence • +10 Wealth',
        statBonus: LifeStats(
          health: 0,
          intelligence: 12,
          wealth: 10,
          skills: 0,
          powers: 0,
        ),
        icon: Icons.psychology_rounded,
        rarity: ChoiceRarity.rare,
      ),
      UniqueTrait(
        id: 'iron_will',
        name: 'Iron Will',
        description:
            'Thrive under hardship and bounce back stronger from setbacks that would break others.',
        bonusSummary: '+12 Health • +10 Skills',
        statBonus: LifeStats(
          health: 12,
          intelligence: 0,
          wealth: 0,
          skills: 10,
          powers: 0,
        ),
        icon: Icons.shield_rounded,
        rarity: ChoiceRarity.rare,
      ),
    ],
  ),
];

LifeOrigin findOriginById(String id) {
  return kLifeOrigins.firstWhere(
    (origin) => origin.id == id,
    orElse: () => kLifeOrigins.last,
  );
}

UniqueTrait findTraitById(LifeOrigin origin, String traitId) {
  return origin.connectedTraits.firstWhere(
    (trait) => trait.id == traitId,
    orElse: () => origin.connectedTraits.first,
  );
}

/// Generates a complete destiny for a specifically chosen [LifeOrigin].
RolledDestiny createDestinyForOrigin(
  LifeOrigin origin,
  Random random, {
  CharacterGender? preferredGender,
}) {
  final UniqueTrait chosenTrait = origin.connectedTraits[
      random.nextInt(origin.connectedTraits.length)];
  final LifeStats finalStats =
      origin.baseStats.applyBonus(chosenTrait.statBonus);
  final CharacterGender gender = preferredGender ??
      (random.nextBool() ? CharacterGender.boy : CharacterGender.girl);
  final List<String> namePool =
      gender == CharacterGender.boy ? kBoyFirstNames : kGirlFirstNames;
  final String firstName = namePool[random.nextInt(namePool.length)];
  final String surname = kFamilySurnames[random.nextInt(kFamilySurnames.length)];

  return RolledDestiny(
    firstName: firstName,
    surname: surname,
    gender: gender,
    origin: origin,
    trait: chosenTrait,
    finalStats: finalStats,
  );
}

/// Weighted random fate roller that picks a LifeOrigin by rarity odds
/// and automatically pairs it with one of its connected unique traits.
RolledDestiny rollRandomDestiny(Random random) {
  final int totalWeight = kLifeOrigins.fold<int>(
    0,
    (sum, origin) => sum + origin.dropChancePercent,
  );
  int roll = random.nextInt(totalWeight);

  LifeOrigin chosenOrigin = kLifeOrigins.last;
  for (final origin in kLifeOrigins) {
    roll -= origin.dropChancePercent;
    if (roll < 0) {
      chosenOrigin = origin;
      break;
    }
  }

  return createDestinyForOrigin(chosenOrigin, random);
}
