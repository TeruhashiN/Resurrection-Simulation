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

const List<String> kMotherFirstNames = [
  'Elena',
  'Clara',
  'Sora',
  'Mina',
  'Isabella',
  'Nadia',
  'Freya',
  'Lina',
];

const List<String> kFatherFirstNames = [
  'Arthur',
  'Lucas',
  'Mateo',
  'Dante',
  'Kenji',
  'Roman',
  'Victor',
  'Noah',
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

class ParentGenes {
  const ParentGenes({
    required this.name,
    required this.health,
    required this.intelligence,
    required this.wealth,
    required this.skills,
    required this.powers,
  });

  final String name;
  final int health;
  final int intelligence;
  final int wealth;
  final int skills;
  final int powers;

  ParentGenes withSurname(String newSurname) {
    final List<String> parts = name.trim().split(RegExp(r'\s+'));
    final String first = parts.isNotEmpty ? parts.first : name;
    return ParentGenes(
      name: '$first $newSurname',
      health: health,
      intelligence: intelligence,
      wealth: wealth,
      skills: skills,
      powers: powers,
    );
  }
}

class RolledDestiny {
  const RolledDestiny({
    required this.firstName,
    required this.surname,
    required this.gender,
    required this.origin,
    required this.trait,
    required this.finalStats,
    this.momGenes,
    this.dadGenes,
  });

  final String firstName;
  final String surname;
  final CharacterGender gender;
  final LifeOrigin origin;
  final UniqueTrait trait;
  final LifeStats finalStats;
  final ParentGenes? momGenes;
  final ParentGenes? dadGenes;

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
      momGenes: momGenes?.withSurname(surname),
      dadGenes: dadGenes?.withSurname(surname),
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

/// Generates randomized genetic stats for a parent or partner based on origin
/// and organic variance so every family line feels distinct.
ParentGenes generateRandomParentGenes({
  required String name,
  required String originId,
  required Random random,
  bool isSoulmate = false,
}) {
  final LifeOrigin origin = findOriginById(originId);
  final bool isGeneric = originId == 'general';
  final int soulmateBoost = isSoulmate ? 8 : 0;

  int rollGene(int center, int spread, int minVal, int maxVal) {
    final int delta = random.nextInt(spread * 2 + 1) - spread;
    return (center + delta + soulmateBoost).clamp(minVal, maxVal);
  }

  if (isGeneric) {
    return ParentGenes(
      name: name,
      health: rollGene(58, 30, 22, 95),
      intelligence: rollGene(55, 32, 20, 96),
      wealth: rollGene(45, 34, 10, 95),
      skills: rollGene(54, 32, 20, 95),
      powers: rollGene(15, 11, 5, 42),
    );
  }

  return ParentGenes(
    name: name,
    health: rollGene(origin.baseStats.health, 24, 24, 95),
    intelligence: rollGene(origin.baseStats.intelligence, 26, 18, 95),
    wealth: originId == 'poor'
        ? rollGene(origin.baseStats.wealth + 6, 12, 4, 34)
        : rollGene(origin.baseStats.wealth, 22, 12, 95),
    skills: rollGene(origin.baseStats.skills, 26, 18, 95),
    powers: rollGene(origin.baseStats.powers + 3, 9, 4, 42),
  );
}

/// Computes randomized starting stats for a new character or newborn child by
/// blending Mom's and Dad's genes with random genetic dominance, mutations,
/// and the character's unique trait bonus.
LifeStats inheritStatsFromParents({
  required ParentGenes mom,
  required ParentGenes dad,
  required LifeStats traitBonus,
  required Random random,
}) {
  int blendStat(
    int momVal,
    int dadVal,
    int bonus, {
    required int mutationSpread,
    required int minVal,
    required int maxVal,
  }) {
    // Random genetic dominance per stat: 25%..75% from Mom, remainder from Dad
    final double momWeight = 0.25 + (random.nextDouble() * 0.50);
    final double blended = (momVal * momWeight) + (dadVal * (1.0 - momWeight));

    // Standard organic variance + small chance of prodigy spike or recessive dip
    int mutation = random.nextInt(mutationSpread * 2 + 1) - mutationSpread;
    final int rarityRoll = random.nextInt(100);
    if (rarityRoll < 10) {
      // Rare genetic prodigy mutation!
      mutation += (mutationSpread ~/ 2) + 4;
    } else if (rarityRoll >= 92) {
      // Rare recessive dip
      mutation -= (mutationSpread ~/ 2) + 2;
    }

    return (blended.round() + mutation + bonus).clamp(minVal, maxVal);
  }

  return LifeStats(
    health: blendStat(
      mom.health,
      dad.health,
      traitBonus.health,
      mutationSpread: 9,
      minVal: 22,
      maxVal: 100,
    ),
    intelligence: blendStat(
      mom.intelligence,
      dad.intelligence,
      traitBonus.intelligence,
      mutationSpread: 10,
      minVal: 14,
      maxVal: 100,
    ),
    wealth: blendStat(
      mom.wealth,
      dad.wealth,
      traitBonus.wealth,
      mutationSpread: 8,
      minVal: 4,
      maxVal: 100,
    ),
    skills: blendStat(
      mom.skills,
      dad.skills,
      traitBonus.skills,
      mutationSpread: 10,
      minVal: 14,
      maxVal: 100,
    ),
    powers: blendStat(
      mom.powers,
      dad.powers,
      traitBonus.powers,
      mutationSpread: 5,
      minVal: 4,
      maxVal: 100,
    ),
  );
}

/// Generates a complete destiny for a specifically chosen [LifeOrigin],
/// rolling randomized Mom & Dad genes and deriving starting stats from them.
RolledDestiny createDestinyForOrigin(
  LifeOrigin origin,
  Random random, {
  CharacterGender? preferredGender,
}) {
  final UniqueTrait chosenTrait = origin.connectedTraits[
      random.nextInt(origin.connectedTraits.length)];
  final CharacterGender gender = preferredGender ??
      (random.nextBool() ? CharacterGender.boy : CharacterGender.girl);
  final List<String> namePool =
      gender == CharacterGender.boy ? kBoyFirstNames : kGirlFirstNames;
  final String firstName = namePool[random.nextInt(namePool.length)];
  final String surname = kFamilySurnames[random.nextInt(kFamilySurnames.length)];

  final List<String> momPool =
      kMotherFirstNames.where((n) => n != firstName).toList();
  final List<String> dadPool =
      kFatherFirstNames.where((n) => n != firstName).toList();
  final String momName =
      '${momPool[random.nextInt(momPool.length)]} $surname';
  final String dadName =
      '${dadPool[random.nextInt(dadPool.length)]} $surname';

  final ParentGenes momGenes = generateRandomParentGenes(
    name: momName,
    originId: origin.id,
    random: random,
  );
  final ParentGenes dadGenes = generateRandomParentGenes(
    name: dadName,
    originId: origin.id,
    random: random,
  );
  final LifeStats finalStats = inheritStatsFromParents(
    mom: momGenes,
    dad: dadGenes,
    traitBonus: chosenTrait.statBonus,
    random: random,
  );

  return RolledDestiny(
    firstName: firstName,
    surname: surname,
    gender: gender,
    origin: origin,
    trait: chosenTrait,
    finalStats: finalStats,
    momGenes: momGenes,
    dadGenes: dadGenes,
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

/// Passive, non-Mana-consuming age-scaled awakening stage tied to each Role.
/// Unlocks automatically at milestone ages to raise stat Max Caps & combat power.
class RolePowerStage {
  const RolePowerStage({
    required this.stageNumber,
    required this.unlockAge,
    required this.title,
    required this.subtitle,
    this.maxHealthBonus = 0,
    this.maxIntelligenceBonus = 0,
    this.maxWealthBonus = 0,
    this.maxSkillsBonus = 0,
    this.maxManaBonus = 0,
    this.dungeonAtkBonus = 0,
    this.dungeonDefBonus = 0,
  });

  final int stageNumber;
  final int unlockAge;
  final String title;
  final String subtitle;
  final int maxHealthBonus;
  final int maxIntelligenceBonus;
  final int maxWealthBonus;
  final int maxSkillsBonus;
  final int maxManaBonus;
  final int dungeonAtkBonus;
  final int dungeonDefBonus;

  String get romanStage => switch (stageNumber) {
        1 => 'I',
        2 => 'II',
        3 => 'III',
        4 => 'IV',
        5 => 'V',
        6 => 'VI',
        _ => '$stageNumber',
      };

  String get bonusSummary {
    final List<String> parts = [];
    if (maxHealthBonus > 0) parts.add('+$maxHealthBonus Max Health');
    if (maxIntelligenceBonus > 0) parts.add('+$maxIntelligenceBonus Max INT');
    if (maxWealthBonus > 0) parts.add('+$maxWealthBonus Max Wealth');
    if (maxSkillsBonus > 0) parts.add('+$maxSkillsBonus Max Skills');
    if (maxManaBonus > 0) parts.add('+$maxManaBonus Max Mana');
    if (dungeonAtkBonus > 0) parts.add('+$dungeonAtkBonus ATK');
    if (dungeonDefBonus > 0) parts.add('+$dungeonDefBonus DEF');
    return parts.join(' • ');
  }
}

class RolePowerTotals {
  const RolePowerTotals({
    this.unlockedStages = 0,
    this.totalStages = 6,
    this.maxHealth = 0,
    this.maxIntelligence = 0,
    this.maxWealth = 0,
    this.maxSkills = 0,
    this.maxMana = 0,
    this.dungeonAtk = 0,
    this.dungeonDef = 0,
  });

  final int unlockedStages;
  final int totalStages;
  final int maxHealth;
  final int maxIntelligence;
  final int maxWealth;
  final int maxSkills;
  final int maxMana;
  final int dungeonAtk;
  final int dungeonDef;

  String get compactSummary {
    final List<String> parts = [];
    if (maxHealth > 0) parts.add('+$maxHealth HP Cap');
    if (maxSkills > 0) parts.add('+$maxSkills SKL Cap');
    if (maxIntelligence > 0) parts.add('+$maxIntelligence INT Cap');
    if (maxWealth > 0) parts.add('+$maxWealth WLT Cap');
    if (maxMana > 0) parts.add('+$maxMana MP Cap');
    if (dungeonAtk > 0) parts.add('+$dungeonAtk ATK');
    if (dungeonDef > 0) parts.add('+$dungeonDef DEF');
    return parts.isEmpty ? 'No stages awakened yet' : parts.join(' • ');
  }
}

const Map<String, List<RolePowerStage>> kRolePowerScales = {
  'poor': [
    RolePowerStage(
      stageNumber: 1,
      unlockAge: 8,
      title: 'Street Instinct',
      subtitle: 'Sharpens danger sense and early physical resilience.',
      maxHealthBonus: 5,
      maxSkillsBonus: 5,
      dungeonAtkBonus: 2,
    ),
    RolePowerStage(
      stageNumber: 2,
      unlockAge: 10,
      title: 'Iron Grit',
      subtitle: 'Hardship tempers your body, raising your Max Health cap.',
      maxHealthBonus: 10,
      maxSkillsBonus: 6,
      maxManaBonus: 4,
      dungeonAtkBonus: 3,
      dungeonDefBonus: 2,
    ),
    RolePowerStage(
      stageNumber: 3,
      unlockAge: 15,
      title: 'Unbreakable Will',
      subtitle: 'Refuse to fold under pressure; reflexes & street hustle surge.',
      maxHealthBonus: 12,
      maxSkillsBonus: 8,
      maxWealthBonus: 6,
      dungeonAtkBonus: 4,
      dungeonDefBonus: 3,
    ),
    RolePowerStage(
      stageNumber: 4,
      unlockAge: 20,
      title: 'Underdog Awakening',
      subtitle: 'Years of struggle forge elite endurance and combat intuition.',
      maxHealthBonus: 15,
      maxSkillsBonus: 10,
      maxIntelligenceBonus: 8,
      maxManaBonus: 8,
      dungeonAtkBonus: 6,
      dungeonDefBonus: 4,
    ),
    RolePowerStage(
      stageNumber: 5,
      unlockAge: 30,
      title: 'Apex Survivor',
      subtitle: 'Battle-hardened vitality that outlasts even noble bloodlines.',
      maxHealthBonus: 18,
      maxSkillsBonus: 12,
      maxWealthBonus: 10,
      maxManaBonus: 10,
      dungeonAtkBonus: 8,
      dungeonDefBonus: 6,
    ),
    RolePowerStage(
      stageNumber: 6,
      unlockAge: 45,
      title: 'Undying Legend',
      subtitle: 'Transcendent survivor aura — peak physical and combat caps.',
      maxHealthBonus: 25,
      maxSkillsBonus: 15,
      maxIntelligenceBonus: 12,
      maxManaBonus: 12,
      dungeonAtkBonus: 12,
      dungeonDefBonus: 8,
    ),
  ],
  'royalty': [
    RolePowerStage(
      stageNumber: 1,
      unlockAge: 8,
      title: 'Noble Bloodline',
      subtitle: 'Royal lineage awakens commanding presence and arcane affinity.',
      maxIntelligenceBonus: 5,
      maxWealthBonus: 6,
      maxManaBonus: 4,
      dungeonDefBonus: 2,
    ),
    RolePowerStage(
      stageNumber: 2,
      unlockAge: 10,
      title: 'Crown Vitality',
      subtitle: 'Royal conditioning & elixirs expand your Max Health & Fortune.',
      maxHealthBonus: 10,
      maxWealthBonus: 8,
      maxManaBonus: 6,
      dungeonAtkBonus: 3,
      dungeonDefBonus: 3,
    ),
    RolePowerStage(
      stageNumber: 3,
      unlockAge: 15,
      title: 'Sovereign Command',
      subtitle: 'Natural authority elevates mind, treasury ceiling, and mana.',
      maxHealthBonus: 8,
      maxIntelligenceBonus: 10,
      maxWealthBonus: 10,
      maxManaBonus: 8,
      dungeonAtkBonus: 4,
      dungeonDefBonus: 4,
    ),
    RolePowerStage(
      stageNumber: 4,
      unlockAge: 20,
      title: 'Imperial Majesty',
      subtitle: 'Full royal maturity amplifies all attributes across your realm.',
      maxHealthBonus: 12,
      maxIntelligenceBonus: 12,
      maxWealthBonus: 15,
      maxSkillsBonus: 10,
      maxManaBonus: 10,
      dungeonAtkBonus: 6,
      dungeonDefBonus: 5,
    ),
    RolePowerStage(
      stageNumber: 5,
      unlockAge: 30,
      title: 'Monarch\'s Dominion',
      subtitle: 'Ruler\'s aura strengthens your body, intellect, and imperial power.',
      maxHealthBonus: 15,
      maxIntelligenceBonus: 15,
      maxWealthBonus: 20,
      maxManaBonus: 12,
      dungeonAtkBonus: 8,
      dungeonDefBonus: 7,
    ),
    RolePowerStage(
      stageNumber: 6,
      unlockAge: 45,
      title: 'Eternal Emperor\'s Aura',
      subtitle: 'Supreme sovereign presence pushing every royal limit beyond mortal bounds.',
      maxHealthBonus: 20,
      maxIntelligenceBonus: 18,
      maxWealthBonus: 25,
      maxSkillsBonus: 15,
      maxManaBonus: 18,
      dungeonAtkBonus: 11,
      dungeonDefBonus: 10,
    ),
  ],
  'hacker': [
    RolePowerStage(
      stageNumber: 1,
      unlockAge: 8,
      title: 'Neural Spark',
      subtitle: 'Early cybernetic sync boosts mental processing and precision.',
      maxIntelligenceBonus: 6,
      maxSkillsBonus: 5,
      dungeonAtkBonus: 2,
    ),
    RolePowerStage(
      stageNumber: 2,
      unlockAge: 10,
      title: 'Subdermal Plating',
      subtitle: 'Micro-weave reinforcement expands Max Health & reflex ceilings.',
      maxHealthBonus: 10,
      maxIntelligenceBonus: 6,
      maxSkillsBonus: 6,
      dungeonAtkBonus: 3,
      dungeonDefBonus: 3,
    ),
    RolePowerStage(
      stageNumber: 3,
      unlockAge: 15,
      title: 'Overclocked Synapses',
      subtitle: 'High-frequency neural links elevate mind, skill, and energy.',
      maxHealthBonus: 8,
      maxIntelligenceBonus: 10,
      maxSkillsBonus: 10,
      maxManaBonus: 8,
      dungeonAtkBonus: 5,
      dungeonDefBonus: 3,
    ),
    RolePowerStage(
      stageNumber: 4,
      unlockAge: 20,
      title: 'Chrome Vanguard',
      subtitle: 'Military-grade augmentation scales combat & wealth capacity.',
      maxHealthBonus: 14,
      maxIntelligenceBonus: 12,
      maxSkillsBonus: 12,
      maxWealthBonus: 10,
      dungeonAtkBonus: 7,
      dungeonDefBonus: 5,
    ),
    RolePowerStage(
      stageNumber: 5,
      unlockAge: 30,
      title: 'Quantum Core',
      subtitle: 'Next-gen quantum processor unlocks massive intelligence & mana.',
      maxHealthBonus: 15,
      maxIntelligenceBonus: 16,
      maxSkillsBonus: 15,
      maxManaBonus: 14,
      dungeonAtkBonus: 9,
      dungeonDefBonus: 6,
    ),
    RolePowerStage(
      stageNumber: 6,
      unlockAge: 45,
      title: 'Singularity Ascendant',
      subtitle: 'Transcend flesh and steel with limitless cybernetic ceilings.',
      maxHealthBonus: 20,
      maxIntelligenceBonus: 22,
      maxSkillsBonus: 20,
      maxManaBonus: 18,
      dungeonAtkBonus: 13,
      dungeonDefBonus: 8,
    ),
  ],
  'alien': [
    RolePowerStage(
      stageNumber: 1,
      unlockAge: 8,
      title: 'Astral Awakening',
      subtitle: 'Starborn genes awaken deep psychic reserves and intellect.',
      maxIntelligenceBonus: 6,
      maxManaBonus: 8,
      dungeonAtkBonus: 2,
    ),
    RolePowerStage(
      stageNumber: 2,
      unlockAge: 10,
      title: 'Starborn Vessel',
      subtitle: 'Your alien physiology adapts, boosting Max Health & Mana caps.',
      maxHealthBonus: 10,
      maxIntelligenceBonus: 5,
      maxManaBonus: 10,
      dungeonAtkBonus: 3,
      dungeonDefBonus: 2,
    ),
    RolePowerStage(
      stageNumber: 3,
      unlockAge: 15,
      title: 'Psychic Resonance',
      subtitle: 'Expanded telepathic bandwidth raises mind and cosmic energy.',
      maxHealthBonus: 10,
      maxIntelligenceBonus: 12,
      maxManaBonus: 14,
      dungeonAtkBonus: 5,
      dungeonDefBonus: 4,
    ),
    RolePowerStage(
      stageNumber: 4,
      unlockAge: 20,
      title: 'Void Barrier',
      subtitle: 'Passive gravitational shielding hardens body and astral skill.',
      maxHealthBonus: 14,
      maxIntelligenceBonus: 14,
      maxSkillsBonus: 8,
      maxManaBonus: 18,
      dungeonAtkBonus: 6,
      dungeonDefBonus: 6,
    ),
    RolePowerStage(
      stageNumber: 5,
      unlockAge: 30,
      title: 'Nebula Convergence',
      subtitle: 'Cosmic energy saturates every cell for huge stat ceilings.',
      maxHealthBonus: 16,
      maxIntelligenceBonus: 18,
      maxSkillsBonus: 10,
      maxManaBonus: 22,
      dungeonAtkBonus: 9,
      dungeonDefBonus: 7,
    ),
    RolePowerStage(
      stageNumber: 6,
      unlockAge: 45,
      title: 'Celestial Overlord',
      subtitle: 'Unsealed starborn form with extraordinary mana and intellect.',
      maxHealthBonus: 22,
      maxIntelligenceBonus: 24,
      maxSkillsBonus: 14,
      maxManaBonus: 30,
      dungeonAtkBonus: 13,
      dungeonDefBonus: 9,
    ),
  ],
  'priest': [
    RolePowerStage(
      stageNumber: 1,
      unlockAge: 8,
      title: 'Blessing of Light',
      subtitle: 'Sacred grace fortifies your vitality and spiritual mana.',
      maxHealthBonus: 6,
      maxManaBonus: 6,
      dungeonDefBonus: 3,
    ),
    RolePowerStage(
      stageNumber: 2,
      unlockAge: 10,
      title: 'Sanctuary Body',
      subtitle: 'Divine protection significantly raises Max Health & Mana caps.',
      maxHealthBonus: 12,
      maxIntelligenceBonus: 5,
      maxManaBonus: 8,
      dungeonAtkBonus: 2,
      dungeonDefBonus: 4,
    ),
    RolePowerStage(
      stageNumber: 3,
      unlockAge: 15,
      title: 'Radiant Ward',
      subtitle: 'Holy aura shields you from harm and deepens wisdom.',
      maxHealthBonus: 14,
      maxIntelligenceBonus: 8,
      maxSkillsBonus: 6,
      maxManaBonus: 10,
      dungeonAtkBonus: 4,
      dungeonDefBonus: 5,
    ),
    RolePowerStage(
      stageNumber: 4,
      unlockAge: 20,
      title: 'Archon\'s Grace',
      subtitle: 'Blessed resilience and sanctuary blessings scale your limits.',
      maxHealthBonus: 18,
      maxIntelligenceBonus: 10,
      maxWealthBonus: 8,
      maxManaBonus: 14,
      dungeonAtkBonus: 5,
      dungeonDefBonus: 7,
    ),
    RolePowerStage(
      stageNumber: 5,
      unlockAge: 30,
      title: 'Seraphic Aegis',
      subtitle: 'Angelic defense grants immense Max Health and spiritual mana.',
      maxHealthBonus: 22,
      maxIntelligenceBonus: 14,
      maxSkillsBonus: 10,
      maxManaBonus: 18,
      dungeonAtkBonus: 7,
      dungeonDefBonus: 9,
    ),
    RolePowerStage(
      stageNumber: 6,
      unlockAge: 45,
      title: 'Saint of Immortality',
      subtitle: 'Pinnacle sacred vitality and unyielding divine protection.',
      maxHealthBonus: 30,
      maxIntelligenceBonus: 18,
      maxSkillsBonus: 14,
      maxManaBonus: 24,
      dungeonAtkBonus: 10,
      dungeonDefBonus: 12,
    ),
  ],
};

List<RolePowerStage> powerScaleForOrigin(String originId) {
  return kRolePowerScales[originId] ?? kRolePowerScales['poor']!;
}

RolePowerTotals powerScaleTotalsFor(String originId, int age) {
  final List<RolePowerStage> stages = powerScaleForOrigin(originId);
  int unlocked = 0;
  int hp = 0;
  int intel = 0;
  int wealth = 0;
  int skills = 0;
  int mana = 0;
  int atk = 0;
  int def = 0;

  for (final s in stages) {
    if (age >= s.unlockAge) {
      unlocked++;
      hp += s.maxHealthBonus;
      intel += s.maxIntelligenceBonus;
      wealth += s.maxWealthBonus;
      skills += s.maxSkillsBonus;
      mana += s.maxManaBonus;
      atk += s.dungeonAtkBonus;
      def += s.dungeonDefBonus;
    }
  }

  return RolePowerTotals(
    unlockedStages: unlocked,
    totalStages: stages.length,
    maxHealth: hp,
    maxIntelligence: intel,
    maxWealth: wealth,
    maxSkills: skills,
    maxMana: mana,
    dungeonAtk: atk,
    dungeonDef: def,
  );
}
