import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

enum CombatElement {
  psychic,
  cyber,
  holy,
  royal,
  brawl,
  steel,
  arcane,
  shadow,
  beast,
  undead,
  voidType,
}

extension CombatElementMeta on CombatElement {
  String get label => switch (this) {
        CombatElement.psychic => 'PSYCHIC',
        CombatElement.cyber => 'CYBER',
        CombatElement.holy => 'HOLY',
        CombatElement.royal => 'ROYAL',
        CombatElement.brawl => 'BRAWL',
        CombatElement.steel => 'STEEL',
        CombatElement.arcane => 'ARCANE',
        CombatElement.shadow => 'SHADOW',
        CombatElement.beast => 'BEAST',
        CombatElement.undead => 'UNDEAD',
        CombatElement.voidType => 'VOID',
      };

  Color get color => switch (this) {
        CombatElement.psychic => const Color(0xFFFF6EC7),
        CombatElement.cyber => AppTheme.accentCyan,
        CombatElement.holy => const Color(0xFFFFE57F),
        CombatElement.royal => const Color(0xFFFFD166),
        CombatElement.brawl => const Color(0xFFFF9F68),
        CombatElement.steel => const Color(0xFF94A3B8),
        CombatElement.arcane => AppTheme.accentLavender,
        CombatElement.shadow => const Color(0xFFC084FC),
        CombatElement.beast => const Color(0xFF5CF2C7),
        CombatElement.undead => const Color(0xFF818CF8),
        CombatElement.voidType => const Color(0xFFFF3B6B),
      };

  bool isSuperEffectiveAgainst(CombatElement defender) {
    return switch (this) {
      CombatElement.holy => defender == CombatElement.undead ||
          defender == CombatElement.shadow ||
          defender == CombatElement.voidType,
      CombatElement.psychic || CombatElement.arcane =>
        defender == CombatElement.beast || defender == CombatElement.steel,
      CombatElement.cyber =>
        defender == CombatElement.arcane || defender == CombatElement.voidType,
      CombatElement.royal || CombatElement.steel =>
        defender == CombatElement.shadow || defender == CombatElement.beast,
      CombatElement.brawl || CombatElement.shadow =>
        defender == CombatElement.psychic || defender == CombatElement.undead,
      _ => false,
    };
  }
}

enum CombatSkillEffect {
  none,
  stun,
  weaken,
  healSelf,
  healParty,
  shield,
  evade,
  desperate,
  pierce,
}

class CombatSkill {
  const CombatSkill({
    required this.id,
    required this.name,
    required this.element,
    required this.power,
    required this.manaCost,
    required this.description,
    this.effect = CombatSkillEffect.none,
    this.price = 0,
    this.rarityLabel = 'INNATE',
  });

  final String id;
  final String name;
  final CombatElement element;
  final int power;
  final int manaCost;
  final String description;
  final CombatSkillEffect effect;
  final int price;
  final String rarityLabel;
}

enum EquipmentSlot { weapon, armor, relic }

extension EquipmentSlotMeta on EquipmentSlot {
  String get label => switch (this) {
        EquipmentSlot.weapon => 'Weapon',
        EquipmentSlot.armor => 'Armor',
        EquipmentSlot.relic => 'Relic',
      };

  IconData get icon => switch (this) {
        EquipmentSlot.weapon => Icons.gavel_rounded,
        EquipmentSlot.armor => Icons.shield_rounded,
        EquipmentSlot.relic => Icons.auto_awesome_rounded,
      };
}

class EquipmentItem {
  const EquipmentItem({
    required this.id,
    required this.name,
    required this.slot,
    required this.price,
    required this.rarityLabel,
    required this.color,
    this.atkBonus = 0,
    this.defBonus = 0,
    this.hpBonus = 0,
    this.mpBonus = 0,
    this.critBonusPercent = 0,
  });

  final String id;
  final String name;
  final EquipmentSlot slot;
  final int price;
  final String rarityLabel;
  final Color color;
  final int atkBonus;
  final int defBonus;
  final int hpBonus;
  final int mpBonus;
  final int critBonusPercent;

  String get statsSummary {
    final List<String> parts = [];
    if (atkBonus > 0) parts.add('+$atkBonus ATK');
    if (defBonus > 0) parts.add('+$defBonus DEF');
    if (hpBonus > 0) parts.add('+$hpBonus Max HP');
    if (mpBonus > 0) parts.add('+$mpBonus Max MP');
    if (critBonusPercent > 0) parts.add('+$critBonusPercent% Crit');
    return parts.join(' • ');
  }
}

/// Default 4 signature skills for each origin.
List<CombatSkill> defaultSkillsForOrigin(String originId) {
  return switch (originId) {
    'alien' => const [
        CombatSkill(
          id: 'origin_alien_1',
          name: 'Cosmic Strike',
          element: CombatElement.psychic,
          power: 18,
          manaCost: 0,
          description: 'Basic psychic strike',
        ),
        CombatSkill(
          id: 'origin_alien_2',
          name: 'Mind Control',
          element: CombatElement.psychic,
          power: 30,
          manaCost: 12,
          description: '65% Stun',
          effect: CombatSkillEffect.stun,
        ),
        CombatSkill(
          id: 'origin_alien_3',
          name: 'Gravity Crush',
          element: CombatElement.voidType,
          power: 40,
          manaCost: 18,
          description: 'Weakens foe',
          effect: CombatSkillEffect.weaken,
        ),
        CombatSkill(
          id: 'origin_alien_4',
          name: 'Starlight Mend',
          element: CombatElement.psychic,
          power: 24,
          manaCost: 10,
          description: 'Heal + Shield',
          effect: CombatSkillEffect.healSelf,
        ),
      ],
    'hacker' => const [
        CombatSkill(
          id: 'origin_hacker_1',
          name: 'Pulse Slash',
          element: CombatElement.cyber,
          power: 18,
          manaCost: 0,
          description: 'Basic cyber strike',
        ),
        CombatSkill(
          id: 'origin_hacker_2',
          name: 'Zero-Day Exploit',
          element: CombatElement.cyber,
          power: 34,
          manaCost: 12,
          description: 'Armor Pierce',
          effect: CombatSkillEffect.pierce,
        ),
        CombatSkill(
          id: 'origin_hacker_3',
          name: 'System Lockdown',
          element: CombatElement.cyber,
          power: 28,
          manaCost: 16,
          description: 'Stuns foe',
          effect: CombatSkillEffect.stun,
        ),
        CombatSkill(
          id: 'origin_hacker_4',
          name: 'Firewall Patch',
          element: CombatElement.cyber,
          power: 20,
          manaCost: 10,
          description: 'Heal + Shield',
          effect: CombatSkillEffect.shield,
        ),
      ],
    'priest' => const [
        CombatSkill(
          id: 'origin_priest_1',
          name: 'Sacred Smite',
          element: CombatElement.holy,
          power: 18,
          manaCost: 0,
          description: 'Basic holy strike',
        ),
        CombatSkill(
          id: 'origin_priest_2',
          name: 'Divine Judgment',
          element: CombatElement.holy,
          power: 38,
          manaCost: 14,
          description: 'Super vs Evil',
          effect: CombatSkillEffect.pierce,
        ),
        CombatSkill(
          id: 'origin_priest_3',
          name: 'Sanctuary Heal',
          element: CombatElement.holy,
          power: 28,
          manaCost: 12,
          description: 'Party Heal',
          effect: CombatSkillEffect.healParty,
        ),
        CombatSkill(
          id: 'origin_priest_4',
          name: 'Purifying Seal',
          element: CombatElement.holy,
          power: 28,
          manaCost: 14,
          description: 'Weakens foe',
          effect: CombatSkillEffect.weaken,
        ),
      ],
    'royalty' => const [
        CombatSkill(
          id: 'origin_royal_1',
          name: 'Sovereign Slash',
          element: CombatElement.royal,
          power: 19,
          manaCost: 0,
          description: 'Basic royal blade',
        ),
        CombatSkill(
          id: 'origin_royal_2',
          name: 'Royal Command',
          element: CombatElement.royal,
          power: 32,
          manaCost: 12,
          description: 'Weakens foe',
          effect: CombatSkillEffect.weaken,
        ),
        CombatSkill(
          id: 'origin_royal_3',
          name: 'Imperial Decree',
          element: CombatElement.royal,
          power: 42,
          manaCost: 18,
          description: 'Heavy + Shield',
          effect: CombatSkillEffect.shield,
        ),
        CombatSkill(
          id: 'origin_royal_4',
          name: 'Noble Rally',
          element: CombatElement.royal,
          power: 20,
          manaCost: 10,
          description: 'Party Heal',
          effect: CombatSkillEffect.healParty,
        ),
      ],
    _ => const [
        CombatSkill(
          id: 'origin_poor_1',
          name: 'Street Combo',
          element: CombatElement.brawl,
          power: 19,
          manaCost: 0,
          description: 'Fast basic strike',
        ),
        CombatSkill(
          id: 'origin_poor_2',
          name: 'Survival Instinct',
          element: CombatElement.brawl,
          power: 26,
          manaCost: 10,
          description: 'Evade next hit',
          effect: CombatSkillEffect.evade,
        ),
        CombatSkill(
          id: 'origin_poor_3',
          name: 'Desperate Finisher',
          element: CombatElement.brawl,
          power: 36,
          manaCost: 16,
          description: '1.5× DMG when HP<50%',
          effect: CombatSkillEffect.desperate,
        ),
        CombatSkill(
          id: 'origin_poor_4',
          name: 'Second Wind',
          element: CombatElement.brawl,
          power: 22,
          manaCost: 8,
          description: 'Heal + Shield',
          effect: CombatSkillEffect.healSelf,
        ),
      ],
  };
}

/// 12 Buyable Isekai Grimoire Fighting Skills.
const List<CombatSkill> kGrimoireStoreSkills = [
  CombatSkill(
    id: 'grim_fireball',
    name: 'Crimson Fireball',
    element: CombatElement.arcane,
    power: 34,
    manaCost: 10,
    description: 'Explosive fire spell • Armor Pierce',
    effect: CombatSkillEffect.pierce,
    price: 4500,
    rarityLabel: 'RARE',
  ),
  CombatSkill(
    id: 'grim_lightning_slash',
    name: 'Thunder Fang Slash',
    element: CombatElement.steel,
    power: 38,
    manaCost: 12,
    description: 'High-speed lightning sword art',
    price: 8500,
    rarityLabel: 'RARE',
  ),
  CombatSkill(
    id: 'grim_frost_prison',
    name: 'Glacial Prison',
    element: CombatElement.arcane,
    power: 32,
    manaCost: 14,
    description: 'Freezes enemy (65% Stun)',
    effect: CombatSkillEffect.stun,
    price: 14000,
    rarityLabel: 'RARE',
  ),
  CombatSkill(
    id: 'grim_holy_sanctuary',
    name: 'Grand Sanctuary',
    element: CombatElement.holy,
    power: 34,
    manaCost: 14,
    description: 'Heals entire party +34 HP',
    effect: CombatSkillEffect.healParty,
    price: 22000,
    rarityLabel: 'EPIC',
  ),
  CombatSkill(
    id: 'grim_shadow_step',
    name: 'Phantom Shadow Step',
    element: CombatElement.shadow,
    power: 40,
    manaCost: 12,
    description: 'Strike from darkness • Evade next hit',
    effect: CombatSkillEffect.evade,
    price: 32000,
    rarityLabel: 'EPIC',
  ),
  CombatSkill(
    id: 'grim_dragon_roar',
    name: 'Dragon Emperor Roar',
    element: CombatElement.royal,
    power: 46,
    manaCost: 16,
    description: 'Crushing aura • Weakens enemy ATK',
    effect: CombatSkillEffect.weaken,
    price: 48000,
    rarityLabel: 'EPIC',
  ),
  CombatSkill(
    id: 'grim_aegis_reflect',
    name: 'Aegis Counter',
    element: CombatElement.steel,
    power: 38,
    manaCost: 14,
    description: 'Heavy slash • +10 HP & Shield',
    effect: CombatSkillEffect.shield,
    price: 62000,
    rarityLabel: 'EPIC',
  ),
  CombatSkill(
    id: 'grim_void_annihilate',
    name: 'Void Annihilation',
    element: CombatElement.voidType,
    power: 56,
    manaCost: 20,
    description: 'Rift beam • Armor Pierce',
    effect: CombatSkillEffect.pierce,
    price: 95000,
    rarityLabel: 'LEGENDARY',
  ),
  CombatSkill(
    id: 'grim_crimson_berserk',
    name: 'Crimson Berserker',
    element: CombatElement.brawl,
    power: 52,
    manaCost: 18,
    description: '1.5× DMG when HP < 50%',
    effect: CombatSkillEffect.desperate,
    price: 115000,
    rarityLabel: 'LEGENDARY',
  ),
  CombatSkill(
    id: 'grim_celestial_judgment',
    name: 'Celestial Spear',
    element: CombatElement.holy,
    power: 60,
    manaCost: 22,
    description: 'Divine lance • Super vs Undead/Void',
    effect: CombatSkillEffect.pierce,
    price: 145000,
    rarityLabel: 'LEGENDARY',
  ),
  CombatSkill(
    id: 'grim_chrono_edge',
    name: 'Chrono Time Stop',
    element: CombatElement.psychic,
    power: 50,
    manaCost: 22,
    description: 'Halts time • 65% Stun',
    effect: CombatSkillEffect.stun,
    price: 210000,
    rarityLabel: 'MYTHIC',
  ),
  CombatSkill(
    id: 'grim_monarch_meteor',
    name: 'Monarch\'s Starfall',
    element: CombatElement.voidType,
    power: 74,
    manaCost: 28,
    description: 'Ultimate Isekai meteor cataclysm',
    effect: CombatSkillEffect.pierce,
    price: 350000,
    rarityLabel: 'MYTHIC',
  ),
];

/// Buyable Weapons, Armor & Relics for the Isekai Armory.
const List<EquipmentItem> kArmoryEquipment = [
  // Weapons
  EquipmentItem(
    id: 'eq_wpn_iron_sword',
    name: 'Iron Broadsword',
    slot: EquipmentSlot.weapon,
    price: 4000,
    rarityLabel: 'COMMON',
    color: Color(0xFF94A3B8),
    atkBonus: 8,
  ),
  EquipmentItem(
    id: 'eq_wpn_silver_blade',
    name: 'Silver Knight Blade',
    slot: EquipmentSlot.weapon,
    price: 18000,
    rarityLabel: 'RARE',
    color: AppTheme.accentCyan,
    atkBonus: 16,
    critBonusPercent: 5,
  ),
  EquipmentItem(
    id: 'eq_wpn_dragon_greatsword',
    name: 'Dragonbone Greatsword',
    slot: EquipmentSlot.weapon,
    price: 72000,
    rarityLabel: 'EPIC',
    color: AppTheme.accentLavender,
    atkBonus: 28,
    critBonusPercent: 10,
  ),
  EquipmentItem(
    id: 'eq_wpn_excalibur',
    name: 'Excalibur of Dawn',
    slot: EquipmentSlot.weapon,
    price: 280000,
    rarityLabel: 'MYTHIC',
    color: Color(0xFFFFD166),
    atkBonus: 44,
    mpBonus: 12,
    critBonusPercent: 15,
  ),

  // Armor
  EquipmentItem(
    id: 'eq_arm_leather',
    name: 'Leather Scout Tunic',
    slot: EquipmentSlot.armor,
    price: 3500,
    rarityLabel: 'COMMON',
    color: Color(0xFF94A3B8),
    defBonus: 4,
    hpBonus: 15,
  ),
  EquipmentItem(
    id: 'eq_arm_steel_plate',
    name: 'Steel Plate Armor',
    slot: EquipmentSlot.armor,
    price: 16000,
    rarityLabel: 'RARE',
    color: AppTheme.accentCyan,
    defBonus: 8,
    hpBonus: 30,
  ),
  EquipmentItem(
    id: 'eq_arm_mithril',
    name: 'Mithril Royal Mail',
    slot: EquipmentSlot.armor,
    price: 65000,
    rarityLabel: 'EPIC',
    color: AppTheme.accentLavender,
    defBonus: 14,
    hpBonus: 50,
  ),
  EquipmentItem(
    id: 'eq_arm_aegis',
    name: 'Aegis Sovereign Plate',
    slot: EquipmentSlot.armor,
    price: 250000,
    rarityLabel: 'MYTHIC',
    color: Color(0xFFFFD166),
    defBonus: 22,
    hpBonus: 80,
  ),

  // Relics
  EquipmentItem(
    id: 'eq_rel_mana_ring',
    name: 'Apprentice Mana Ring',
    slot: EquipmentSlot.relic,
    price: 9500,
    rarityLabel: 'RARE',
    color: AppTheme.accentCyan,
    atkBonus: 5,
    mpBonus: 15,
  ),
  EquipmentItem(
    id: 'eq_rel_phoenix_amulet',
    name: 'Phoenix Feather Amulet',
    slot: EquipmentSlot.relic,
    price: 38000,
    rarityLabel: 'EPIC',
    color: AppTheme.exitCoral,
    hpBonus: 25,
    mpBonus: 20,
  ),
  EquipmentItem(
    id: 'eq_rel_archmage_seal',
    name: 'Archmage Crown Seal',
    slot: EquipmentSlot.relic,
    price: 125000,
    rarityLabel: 'LEGENDARY',
    color: AppTheme.accentLavender,
    atkBonus: 14,
    mpBonus: 35,
    critBonusPercent: 8,
  ),
  EquipmentItem(
    id: 'eq_rel_astral_core',
    name: 'Monarch\'s Astral Core',
    slot: EquipmentSlot.relic,
    price: 320000,
    rarityLabel: 'MYTHIC',
    color: Color(0xFFFFD166),
    atkBonus: 22,
    hpBonus: 40,
    mpBonus: 40,
    critBonusPercent: 12,
  ),
];

CombatSkill? findCombatSkillById(String id, String originId) {
  for (final s in defaultSkillsForOrigin(originId)) {
    if (s.id == id) return s;
  }
  for (final s in kGrimoireStoreSkills) {
    if (s.id == id) return s;
  }
  return null;
}

EquipmentItem? findEquipmentById(String? id) {
  if (id == null) return null;
  for (final e in kArmoryEquipment) {
    if (e.id == id) return e;
  }
  return null;
}
