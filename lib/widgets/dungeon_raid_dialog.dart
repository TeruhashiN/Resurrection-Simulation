import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../models/isekai_combat.dart';
import '../services/sound_service.dart';
import '../theme/app_theme.dart';
import '../utils/app_strings.dart';

enum DungeonTier {
  fRank,
  eRank,
  dRank,
  cRank,
  bRank,
  aRank,
  sRank,
  ssRank,
  sssRank,
}

extension DungeonTierMeta on DungeonTier {
  String get label => switch (this) {
        DungeonTier.fRank => 'F-Rank Slime Cellar',
        DungeonTier.eRank => 'E-Rank Shadow Crypt',
        DungeonTier.dRank => 'D-Rank Goblin Fortress',
        DungeonTier.cRank => 'C-Rank Cursed Abyss',
        DungeonTier.bRank => 'B-Rank Crimson Spire',
        DungeonTier.aRank => 'A-Rank Obsidian Sanctum',
        DungeonTier.sRank => 'S-Rank Void Rift',
        DungeonTier.ssRank => 'SS-Rank Astral Cataclysm',
        DungeonTier.sssRank => 'SSS-Rank Monarch\'s Throne',
      };

  String get rankCode => switch (this) {
        DungeonTier.fRank => 'F-Rank',
        DungeonTier.eRank => 'E-Rank',
        DungeonTier.dRank => 'D-Rank',
        DungeonTier.cRank => 'C-Rank',
        DungeonTier.bRank => 'B-Rank',
        DungeonTier.aRank => 'A-Rank',
        DungeonTier.sRank => 'S-Rank',
        DungeonTier.ssRank => 'SS-Rank',
        DungeonTier.sssRank => 'SSS-Rank',
      };

  int get entryFee => switch (this) {
        DungeonTier.fRank => 50,
        DungeonTier.eRank => 100,
        DungeonTier.dRank => 180,
        DungeonTier.cRank => 300,
        DungeonTier.bRank => 500,
        DungeonTier.aRank => 800,
        DungeonTier.sRank => 1200,
        DungeonTier.ssRank => 2000,
        DungeonTier.sssRank => 3500,
      };

  int get totalReward => switch (this) {
        DungeonTier.fRank => 300,
        DungeonTier.eRank => 650,
        DungeonTier.dRank => 1100,
        DungeonTier.cRank => 1800,
        DungeonTier.bRank => 3000,
        DungeonTier.aRank => 5000,
        DungeonTier.sRank => 8500,
        DungeonTier.ssRank => 15000,
        DungeonTier.sssRank => 30000,
      };

  Color get color => switch (this) {
        DungeonTier.fRank => AppTheme.mutedText,
        DungeonTier.eRank => const Color(0xFF5CF2C7),
        DungeonTier.dRank => AppTheme.accentCyan,
        DungeonTier.cRank => AppTheme.accentLavender,
        DungeonTier.bRank => const Color(0xFFFFD166),
        DungeonTier.aRank => const Color(0xFFFF9F68),
        DungeonTier.sRank => AppTheme.exitCoral,
        DungeonTier.ssRank => const Color(0xFFFF6EC7),
        DungeonTier.sssRank => const Color(0xFFFF3B6B),
      };
}

class DungeonRaidResult {
  const DungeonRaidResult({
    required this.cleared,
    required this.retreated,
    required this.stagesCleared,
    required this.cashEarned,
    required this.finalHealth,
    required this.finalMana,
    required this.healthDelta,
    required this.manaSpent,
    required this.summaryLog,
    this.droppedEquipment,
  });

  final bool cleared;
  final bool retreated;
  final int stagesCleared;
  final int cashEarned;
  final int finalHealth;
  final int finalMana;
  final int healthDelta;
  final int manaSpent;
  final String summaryLog;
  final EquipmentItem? droppedEquipment;
}

class _BattleFighter {
  _BattleFighter({
    required this.name,
    required this.roleLabel,
    required this.type,
    required this.icon,
    required this.accentColor,
    required this.maxHp,
    required this.hp,
    required this.maxMana,
    required this.mana,
    required this.moves,
    required this.isPlayer,
  });

  final String name;
  final String roleLabel;
  final CombatElement type;
  final IconData icon;
  final Color accentColor;
  final int maxHp;
  int hp;
  final int maxMana;
  int mana;
  final List<CombatSkill> moves;
  final bool isPlayer;
  bool shielded = false;
  bool evading = false;

  bool get isFainted => hp <= 0;
}

class _StageEnemy {
  const _StageEnemy({
    required this.name,
    required this.type,
    required this.icon,
    required this.maxHp,
    required this.attack,
    required this.isBoss,
    this.isMega = false,
  });

  final String name;
  final CombatElement type;
  final IconData icon;
  final int maxHp;
  final int attack;
  final bool isBoss;
  final bool isMega;

  _StageEnemy toMegaEvolution() {
    return _StageEnemy(
      name: 'MEGA $name',
      type: type,
      icon: icon,
      maxHp: (maxHp * 1.45).round(),
      attack: (attack * 1.3).round(),
      isBoss: isBoss,
      isMega: true,
    );
  }
}

enum _CommandView { root, fight, party }

/// Full Isekai RPG turn-based Dungeon Raid dialog with custom Grimoire Skill Sets,
/// Equipment (Weapon/Armor/Relic) bonuses, Overdrive Limit Break gauge,
/// Elemental Type advantages, switchable Party Members, 10% MEGA Evolutions, and risky Run.
class DungeonRaidDialog extends StatefulWidget {
  const DungeonRaidDialog({
    super.key,
    required this.tier,
    required this.playerName,
    required this.originId,
    required this.originName,
    required this.uniqueTraitName,
    required this.powerName,
    required this.powerIcon,
    required this.accentColor,
    required this.playerHealth,
    required this.playerMana,
    required this.playerSkills,
    required this.playerIntelligence,
    required this.academyCombatBonus,
    required this.teamName,
    required this.teamMembers,
    required this.equippedSkills,
    this.equippedWeapon,
    this.equippedArmor,
    this.equippedRelic,
    this.onStatsChanged,
  });

  final DungeonTier tier;
  final String playerName;
  final String originId;
  final String originName;
  final String uniqueTraitName;
  final String powerName;
  final IconData powerIcon;
  final Color accentColor;
  final int playerHealth;
  final int playerMana;
  final int playerSkills;
  final int playerIntelligence;
  final int academyCombatBonus;
  final String? teamName;
  final List<String> teamMembers;
  final List<CombatSkill> equippedSkills;
  final EquipmentItem? equippedWeapon;
  final EquipmentItem? equippedArmor;
  final EquipmentItem? equippedRelic;
  final void Function(int currentHp, int currentMana)? onStatsChanged;

  @override
  State<DungeonRaidDialog> createState() => _DungeonRaidDialogState();
}

class _DungeonRaidDialogState extends State<DungeonRaidDialog>
    with TickerProviderStateMixin {
  final Random _random = Random();

  late final AnimationController _idleController;
  late List<_StageEnemy> _stages;
  late List<_BattleFighter> _party;
  int _activeIndex = 0;
  int _stageIndex = 0;
  late int _enemyHp;
  bool _enemyStunned = false;
  bool _enemyWeakened = false;
  int _manaSpent = 0;
  int _megaDefeatedCount = 0;
  int _overdrive = 0; // 0..100 Isekai Limit Break Gauge
  bool _victoryChestMode = false;
  bool _chestOpened = false;
  int _pendingCashEarned = 0;
  EquipmentItem? _droppedEquipment;
  _CommandView _commandView = _CommandView.root;
  late String _battleLog;

  // Animation states
  bool _isAnimating = false;
  bool _playerLunging = false;
  bool _enemyLunging = false;
  bool _enemyHitFlash = false;
  bool _playerHitFlash = false;
  String? _enemyPopupText;
  Color _enemyPopupColor = AppTheme.exitCoral;
  String? _playerPopupText;
  Color _playerPopupColor = AppTheme.exitCoral;

  _BattleFighter get _activeFighter => _party[_activeIndex];
  _BattleFighter get _playerFighter => _party.first;
  _StageEnemy get _currentEnemy => _stages[_stageIndex];
  bool get _hasTeam => _party.length > 1;

  int get _gearAtk =>
      (widget.equippedWeapon?.atkBonus ?? 0) +
      (widget.equippedRelic?.atkBonus ?? 0);
  int get _gearDef =>
      (widget.equippedArmor?.defBonus ?? 0) +
      (widget.equippedRelic?.defBonus ?? 0);
  int get _gearHpBonus =>
      (widget.equippedArmor?.hpBonus ?? 0) +
      (widget.equippedRelic?.hpBonus ?? 0);
  int get _gearMpBonus =>
      (widget.equippedWeapon?.mpBonus ?? 0) +
      (widget.equippedRelic?.mpBonus ?? 0);
  int get _gearCritBonus =>
      (widget.equippedWeapon?.critBonusPercent ?? 0) +
      (widget.equippedRelic?.critBonusPercent ?? 0);

  bool get _isCritTrait => const {
        'Phantom Luck',
        'Glitch in Reality',
        'Time Echo',
      }.contains(widget.uniqueTraitName);

  bool get _isArcaneTrait => const {
        'Cosmic Telepathy',
        'Zero-Day Prodigy',
        'Soul Sight',
        'Sacred Aura',
      }.contains(widget.uniqueTraitName);

  bool get _isResilienceTrait => const {
        'Iron Will',
        'Memory of Past Life',
        'Silver Tongue',
      }.contains(widget.uniqueTraitName);

  @override
  void initState() {
    super.initState();
    _idleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _stages = _generateStagesForTier(widget.tier);
    _enemyHp = _stages.first.maxHp;
    _party = _buildParty();
    _battleLog = _currentEnemy.isMega
        ? '⚡ MEGA EVOLUTION! A ferocious ${_currentEnemy.name} surges with abyssal mana! Ready your blade, ${_activeFighter.name}!'
        : _hasTeam
            ? 'Gate Entered! ${_currentEnemy.name} blocks the chamber! (${widget.teamName} standing by)'
            : 'Gate Entered! A wild ${_currentEnemy.name} emerges from the shadows!';
  }

  @override
  void dispose() {
    _idleController.dispose();
    super.dispose();
  }

  List<_BattleFighter> _buildParty() {
    final CombatElement playerType = switch (widget.originId) {
      'alien' => CombatElement.psychic,
      'hacker' => CombatElement.cyber,
      'priest' => CombatElement.holy,
      'royalty' => CombatElement.royal,
      _ => CombatElement.brawl,
    };

    final List<CombatSkill> activeSkills = widget.equippedSkills.isNotEmpty
        ? widget.equippedSkills
        : defaultSkillsForOrigin(widget.originId);

    final int playerMaxHp = 100 + _gearHpBonus;
    final int playerStartHp =
        (widget.playerHealth + _gearHpBonus).clamp(10, playerMaxHp);
    final int playerMaxMp = 100 + _gearMpBonus;
    final int playerStartMp =
        (widget.playerMana + _gearMpBonus).clamp(0, playerMaxMp);

    final List<_BattleFighter> roster = [
      _BattleFighter(
        name: widget.playerName,
        roleLabel: '${widget.originName} • ${widget.uniqueTraitName}',
        type: playerType,
        icon: widget.powerIcon,
        accentColor: widget.accentColor,
        maxHp: playerMaxHp,
        hp: playerStartHp,
        maxMana: playerMaxMp,
        mana: playerStartMp,
        moves: activeSkills,
        isPlayer: true,
      ),
    ];

    for (final String member in widget.teamMembers) {
      roster.add(_buildAllyFighter(member));
    }
    return roster;
  }

  _BattleFighter _buildAllyFighter(String memberName) {
    final String lower = memberName.toLowerCase();
    final int tierBonus = widget.tier.index * 10;

    if (lower.contains('mage') ||
        lower.contains('arcane') ||
        lower.contains('wizard') ||
        lower.contains('cleric') ||
        lower.contains('healer')) {
      return _BattleFighter(
        name: memberName,
        roleLabel: 'Arcane Support',
        type: CombatElement.arcane,
        icon: Icons.auto_fix_high_rounded,
        accentColor: AppTheme.accentLavender,
        maxHp: 85 + tierBonus,
        hp: 85 + tierBonus,
        maxMana: 80,
        mana: 80,
        isPlayer: false,
        moves: const [
          CombatSkill(
            id: 'ally_mage_1',
            name: 'Mana Bolt',
            element: CombatElement.arcane,
            power: 18,
            manaCost: 0,
            description: 'Basic spell',
          ),
          CombatSkill(
            id: 'ally_mage_2',
            name: 'Arcane Nova',
            element: CombatElement.arcane,
            power: 36,
            manaCost: 15,
            description: 'Heavy blast',
          ),
          CombatSkill(
            id: 'ally_mage_3',
            name: 'Frost Bind',
            element: CombatElement.arcane,
            power: 24,
            manaCost: 14,
            description: 'Stuns foe',
            effect: CombatSkillEffect.stun,
          ),
          CombatSkill(
            id: 'ally_mage_4',
            name: 'Aether Mend',
            element: CombatElement.holy,
            power: 22,
            manaCost: 12,
            description: 'Heals Party',
            effect: CombatSkillEffect.healParty,
          ),
        ],
      );
    }

    if (lower.contains('captain') ||
        lower.contains('knight') ||
        lower.contains('paladin') ||
        lower.contains('tank') ||
        lower.contains('vanguard') ||
        lower.contains('guard')) {
      return _BattleFighter(
        name: memberName,
        roleLabel: 'Vanguard Tank',
        type: CombatElement.steel,
        icon: Icons.shield_rounded,
        accentColor: const Color(0xFFFFD166),
        maxHp: 115 + tierBonus,
        hp: 115 + tierBonus,
        maxMana: 60,
        mana: 60,
        isPlayer: false,
        moves: const [
          CombatSkill(
            id: 'ally_tank_1',
            name: 'Shield Bash',
            element: CombatElement.steel,
            power: 18,
            manaCost: 0,
            description: 'Solid hit',
          ),
          CombatSkill(
            id: 'ally_tank_2',
            name: 'Valor Cleave',
            element: CombatElement.royal,
            power: 32,
            manaCost: 12,
            description: 'Strong slash',
          ),
          CombatSkill(
            id: 'ally_tank_3',
            name: 'Iron Taunt',
            element: CombatElement.steel,
            power: 22,
            manaCost: 10,
            description: 'Weakens foe',
            effect: CombatSkillEffect.weaken,
          ),
          CombatSkill(
            id: 'ally_tank_4',
            name: 'Aegis Guard',
            element: CombatElement.steel,
            power: 20,
            manaCost: 10,
            description: 'Heal + Shield',
            effect: CombatSkillEffect.shield,
          ),
        ],
      );
    }

    return _BattleFighter(
      name: memberName,
      roleLabel: 'Shadow Striker',
      type: CombatElement.shadow,
      icon: Icons.sports_martial_arts_rounded,
      accentColor: const Color(0xFF5CF2C7),
      maxHp: 95 + tierBonus,
      hp: 95 + tierBonus,
      maxMana: 70,
      mana: 70,
      isPlayer: false,
      moves: const [
        CombatSkill(
          id: 'ally_rogue_1',
          name: 'Shadow Strike',
          element: CombatElement.shadow,
          power: 20,
          manaCost: 0,
          description: 'Swift hit',
        ),
        CombatSkill(
          id: 'ally_rogue_2',
          name: 'Venom Fang',
          element: CombatElement.shadow,
          power: 26,
          manaCost: 10,
          description: 'Weakens foe',
          effect: CombatSkillEffect.weaken,
        ),
        CombatSkill(
          id: 'ally_rogue_3',
          name: 'Smoke Veil',
          element: CombatElement.shadow,
          power: 22,
          manaCost: 10,
          description: 'Evade next',
          effect: CombatSkillEffect.evade,
        ),
        CombatSkill(
          id: 'ally_rogue_4',
          name: 'Assassinate',
          element: CombatElement.shadow,
          power: 38,
          manaCost: 16,
          description: 'Armor Pierce',
          effect: CombatSkillEffect.pierce,
        ),
      ],
    );
  }

  List<_StageEnemy> _generateStagesForTier(DungeonTier tier) {
    final List<_StageEnemy> pool = _monsterPoolForTier(tier);
    final _StageEnemy boss = _bossForTier(tier);
    final List<_StageEnemy> shuffled = List<_StageEnemy>.of(pool)
      ..shuffle(_random);

    final List<_StageEnemy> chosen = [shuffled[0], shuffled[1], boss];
    return chosen.map((enemy) {
      if (_random.nextDouble() < 0.10) {
        return enemy.toMegaEvolution();
      }
      return enemy;
    }).toList();
  }

  List<_StageEnemy> _monsterPoolForTier(DungeonTier tier) {
    return switch (tier) {
      DungeonTier.fRank => const [
          _StageEnemy(
            name: 'Cave Slime',
            type: CombatElement.beast,
            icon: Icons.water_drop_rounded,
            maxHp: 40,
            attack: 7,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Sewer Rat',
            type: CombatElement.beast,
            icon: Icons.pest_control_rodent_rounded,
            maxHp: 50,
            attack: 9,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Spore Bat',
            type: CombatElement.shadow,
            icon: Icons.flutter_dash_rounded,
            maxHp: 46,
            attack: 8,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Moss Beetle',
            type: CombatElement.steel,
            icon: Icons.bug_report_rounded,
            maxHp: 54,
            attack: 8,
            isBoss: false,
          ),
        ],
      DungeonTier.eRank => const [
          _StageEnemy(
            name: 'Shadow Goblin',
            type: CombatElement.shadow,
            icon: Icons.dark_mode_rounded,
            maxHp: 58,
            attack: 10,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Bone Archer',
            type: CombatElement.undead,
            icon: Icons.gps_fixed_rounded,
            maxHp: 68,
            attack: 12,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Crypt Wisp',
            type: CombatElement.arcane,
            icon: Icons.flare_rounded,
            maxHp: 62,
            attack: 11,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Ghoul Stalker',
            type: CombatElement.undead,
            icon: Icons.coronavirus_rounded,
            maxHp: 72,
            attack: 12,
            isBoss: false,
          ),
        ],
      DungeonTier.dRank => const [
          _StageEnemy(
            name: 'Goblin Raider',
            type: CombatElement.beast,
            icon: Icons.sports_kabaddi_rounded,
            maxHp: 72,
            attack: 12,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Goblin Shaman',
            type: CombatElement.arcane,
            icon: Icons.auto_awesome_rounded,
            maxHp: 84,
            attack: 14,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Iron Warg',
            type: CombatElement.steel,
            icon: Icons.pets_rounded,
            maxHp: 88,
            attack: 14,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Trap Sapper',
            type: CombatElement.shadow,
            icon: Icons.local_fire_department_rounded,
            maxHp: 78,
            attack: 15,
            isBoss: false,
          ),
        ],
      DungeonTier.cRank => const [
          _StageEnemy(
            name: 'Cursed Hound',
            type: CombatElement.shadow,
            icon: Icons.pets_rounded,
            maxHp: 88,
            attack: 14,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Phantom Knight',
            type: CombatElement.undead,
            icon: Icons.shield_rounded,
            maxHp: 108,
            attack: 17,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Hex Warlock',
            type: CombatElement.psychic,
            icon: Icons.visibility_rounded,
            maxHp: 96,
            attack: 17,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Abyssal Mimic',
            type: CombatElement.voidType,
            icon: Icons.inventory_2_rounded,
            maxHp: 104,
            attack: 16,
            isBoss: false,
          ),
        ],
      DungeonTier.bRank => const [
          _StageEnemy(
            name: 'Crimson Gargoyle',
            type: CombatElement.steel,
            icon: Icons.air_rounded,
            maxHp: 112,
            attack: 17,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Vampire Duelist',
            type: CombatElement.shadow,
            icon: Icons.bloodtype_rounded,
            maxHp: 130,
            attack: 20,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Scarlet Mage',
            type: CombatElement.arcane,
            icon: Icons.whatshot_rounded,
            maxHp: 120,
            attack: 21,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Blood Chimera',
            type: CombatElement.beast,
            icon: Icons.cruelty_free_rounded,
            maxHp: 138,
            attack: 19,
            isBoss: false,
          ),
        ],
      DungeonTier.aRank => const [
          _StageEnemy(
            name: 'Obsidian Sentinel',
            type: CombatElement.steel,
            icon: Icons.fort_rounded,
            maxHp: 138,
            attack: 20,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Soul Weaver',
            type: CombatElement.psychic,
            icon: Icons.visibility_rounded,
            maxHp: 158,
            attack: 23,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Dread Paladin',
            type: CombatElement.undead,
            icon: Icons.gavel_rounded,
            maxHp: 165,
            attack: 22,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Rift Serpent',
            type: CombatElement.voidType,
            icon: Icons.waves_rounded,
            maxHp: 150,
            attack: 24,
            isBoss: false,
          ),
        ],
      DungeonTier.sRank => const [
          _StageEnemy(
            name: 'Void Stalker',
            type: CombatElement.voidType,
            icon: Icons.blur_on_rounded,
            maxHp: 165,
            attack: 23,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Astral Golem',
            type: CombatElement.arcane,
            icon: Icons.hub_rounded,
            maxHp: 195,
            attack: 26,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Chaos Valkyrie',
            type: CombatElement.shadow,
            icon: Icons.flash_on_rounded,
            maxHp: 180,
            attack: 27,
            isBoss: false,
          ),
        ],
      DungeonTier.ssRank => const [
          _StageEnemy(
            name: 'Starfall Titan',
            type: CombatElement.steel,
            icon: Icons.public_rounded,
            maxHp: 205,
            attack: 27,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Nebula Reaper',
            type: CombatElement.shadow,
            icon: Icons.cyclone_rounded,
            maxHp: 235,
            attack: 30,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Supernova Djinn',
            type: CombatElement.arcane,
            icon: Icons.wb_sunny_rounded,
            maxHp: 220,
            attack: 31,
            isBoss: false,
          ),
        ],
      DungeonTier.sssRank => const [
          _StageEnemy(
            name: 'Sovereign Vanguard',
            type: CombatElement.steel,
            icon: Icons.military_tech_rounded,
            maxHp: 245,
            attack: 31,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Celestial Executioner',
            type: CombatElement.arcane,
            icon: Icons.flash_on_rounded,
            maxHp: 285,
            attack: 34,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Chronos Behemoth',
            type: CombatElement.psychic,
            icon: Icons.hourglass_bottom_rounded,
            maxHp: 275,
            attack: 35,
            isBoss: false,
          ),
        ],
    };
  }

  _StageEnemy _bossForTier(DungeonTier tier) {
    return switch (tier) {
      DungeonTier.fRank => const _StageEnemy(
          name: 'King Slime (BOSS)',
          type: CombatElement.beast,
          icon: Icons.workspace_premium_rounded,
          maxHp: 75,
          attack: 12,
          isBoss: true,
        ),
      DungeonTier.eRank => const _StageEnemy(
          name: 'Crypt Lord (BOSS)',
          type: CombatElement.undead,
          icon: Icons.dangerous_rounded,
          maxHp: 100,
          attack: 15,
          isBoss: true,
        ),
      DungeonTier.dRank => const _StageEnemy(
          name: 'Hobgoblin Chief (BOSS)',
          type: CombatElement.steel,
          icon: Icons.gavel_rounded,
          maxHp: 120,
          attack: 17,
          isBoss: true,
        ),
      DungeonTier.cRank => const _StageEnemy(
          name: 'Abyssal Warden (BOSS)',
          type: CombatElement.voidType,
          icon: Icons.security_rounded,
          maxHp: 145,
          attack: 20,
          isBoss: true,
        ),
      DungeonTier.bRank => const _StageEnemy(
          name: 'Blood Knight (BOSS)',
          type: CombatElement.undead,
          icon: Icons.whatshot_rounded,
          maxHp: 175,
          attack: 24,
          isBoss: true,
        ),
      DungeonTier.aRank => const _StageEnemy(
          name: 'Dread Lich (BOSS)',
          type: CombatElement.undead,
          icon: Icons.psychology_rounded,
          maxHp: 215,
          attack: 27,
          isBoss: true,
        ),
      DungeonTier.sRank => const _StageEnemy(
          name: 'Void Wyrm (BOSS)',
          type: CombatElement.voidType,
          icon: Icons.local_fire_department_rounded,
          maxHp: 255,
          attack: 31,
          isBoss: true,
        ),
      DungeonTier.ssRank => const _StageEnemy(
          name: 'Eclipse Leviathan (BOSS)',
          type: CombatElement.voidType,
          icon: Icons.tsunami_rounded,
          maxHp: 310,
          attack: 35,
          isBoss: true,
        ),
      DungeonTier.sssRank => const _StageEnemy(
          name: 'Abyss Monarch (FINAL BOSS)',
          type: CombatElement.voidType,
          icon: Icons.workspace_premium_rounded,
          maxHp: 380,
          attack: 39,
          isBoss: true,
        ),
    };
  }

  int get _mappedMainHp =>
      ((_playerFighter.hp / _playerFighter.maxHp) * 100).round().clamp(0, 100);
  int get _mappedMainMana =>
      ((_playerFighter.mana / _playerFighter.maxMana) * 100)
          .round()
          .clamp(0, 100);

  void _syncMainStats() {
    widget.onStatsChanged?.call(_mappedMainHp, _mappedMainMana);
  }

  EquipmentItem? _rollRareEquipmentDrop() {
    // Low drop chance: 12% F-D, 18% C-A, 25% S-SSS (+10% if MEGA defeated)
    final int baseChance = widget.tier.index <= 2
        ? 12
        : widget.tier.index <= 5
            ? 18
            : 25;
    final int totalChance =
        baseChance + (_megaDefeatedCount > 0 ? 10 : 0);
    if (_random.nextInt(100) >= totalChance) return null;

    final Set<String> allowedRarities = widget.tier.index <= 2
        ? const {'COMMON', 'RARE'}
        : widget.tier.index <= 5
            ? const {'RARE', 'EPIC'}
            : const {'EPIC', 'LEGENDARY', 'MYTHIC'};

    final List<EquipmentItem> pool = kArmoryEquipment
        .where((e) => allowedRarities.contains(e.rarityLabel))
        .toList();
    if (pool.isEmpty) return null;
    return pool[_random.nextInt(pool.length)];
  }

  void _enterVictoryChest() {
    final int baseReward = widget.tier.totalReward;
    final int megaBonus = _megaDefeatedCount > 0
        ? (baseReward * 0.5 * _megaDefeatedCount).round()
        : 0;
    final EquipmentItem? drop = _rollRareEquipmentDrop();

    setState(() {
      _isAnimating = false;
      _victoryChestMode = true;
      _chestOpened = false;
      _pendingCashEarned = baseReward + megaBonus;
      _droppedEquipment = drop;
    });
  }

  void _finishRaid({required bool cleared, required bool retreated}) {
    final int stagesCleared = cleared ? _stages.length : _stageIndex;
    final int baseReward = cleared
        ? widget.tier.totalReward
        : retreated
            ? ((widget.tier.totalReward * stagesCleared) ~/ (_stages.length * 2))
            : 0;
    final int megaBonus = (cleared && _megaDefeatedCount > 0)
        ? (baseReward * 0.5 * _megaDefeatedCount).round()
        : 0;
    final int cashEarned = cleared ? _pendingCashEarned : (baseReward + megaBonus);
    final int finalHp = _mappedMainHp;
    final int finalMana = _mappedMainMana;
    final int healthDelta = finalHp - widget.playerHealth;

    final String megaText =
        megaBonus > 0 ? ' (incl. MEGA Slayer Bonus!)' : '';
    final String log = cleared
        ? 'Cleared all 3 stages of ${widget.tier.label}${_hasTeam ? ' with ${widget.teamName}' : ''}!$megaText'
        : retreated
            ? 'Escaped from ${widget.tier.label} after clearing $stagesCleared/3 stages.'
            : 'Party wiped by ${_currentEnemy.name} on Stage ${_stageIndex + 1}/3 of ${widget.tier.label}!';

    widget.onStatsChanged?.call(finalHp, finalMana);
    Navigator.of(context).pop(
      DungeonRaidResult(
        cleared: cleared,
        retreated: retreated,
        stagesCleared: stagesCleared,
        cashEarned: cashEarned,
        finalHealth: finalHp,
        finalMana: finalMana,
        healthDelta: healthDelta,
        manaSpent: _manaSpent,
        summaryLog: log,
        droppedEquipment: cleared ? _droppedEquipment : null,
      ),
    );
  }

  int _effectiveManaCost(CombatSkill move, _BattleFighter fighter) {
    if (move.manaCost <= 0) return 0;
    if (fighter.isPlayer && _isArcaneTrait) {
      return (move.manaCost - 2).clamp(1, 99);
    }
    return move.manaCost;
  }

  Future<void> _playPlayerAttackAnim({
    required String popup,
    required Color popupColor,
    required bool isHeal,
  }) async {
    if (!mounted) return;
    setState(() {
      _playerLunging = !isHeal;
      if (isHeal) {
        _playerPopupText = popup;
        _playerPopupColor = popupColor;
      } else {
        _enemyHitFlash = true;
        _enemyPopupText = popup;
        _enemyPopupColor = popupColor;
      }
    });
    await Future<void>.delayed(const Duration(milliseconds: 340));
    if (!mounted) return;
    setState(() {
      _playerLunging = false;
      _enemyHitFlash = false;
    });
    await Future<void>.delayed(const Duration(milliseconds: 220));
    if (!mounted) return;
    setState(() {
      _enemyPopupText = null;
      _playerPopupText = null;
    });
  }

  Future<void> _playEnemyAttackAnim({
    required String popup,
    required Color popupColor,
  }) async {
    if (!mounted) return;
    setState(() {
      _enemyLunging = true;
      _playerHitFlash = popup.startsWith('-');
      _playerPopupText = popup;
      _playerPopupColor = popupColor;
    });
    await Future<void>.delayed(const Duration(milliseconds: 360));
    if (!mounted) return;
    setState(() {
      _enemyLunging = false;
      _playerHitFlash = false;
    });
    await Future<void>.delayed(const Duration(milliseconds: 220));
    if (!mounted) return;
    setState(() {
      _playerPopupText = null;
    });
  }

  Future<void> _unleashOverdrive() async {
    if (_isAnimating || _overdrive < 100) return;
    SoundService.instance.playButton(ButtonSoundType.chest, enabled: true);
    final _BattleFighter fighter = _activeFighter;
    final int ultDmg = (58 +
            _gearAtk * 1.4 +
            (widget.playerSkills * 0.4) +
            (widget.playerIntelligence * 0.25) +
            _random.nextInt(18))
        .round()
        .clamp(45, 360);

    setState(() {
      _isAnimating = true;
      _commandView = _CommandView.root;
      _overdrive = 0;
      _enemyHp = (_enemyHp - ultDmg).clamp(0, _currentEnemy.maxHp);
      _enemyStunned = true;
      fighter.hp = (fighter.hp + 20).clamp(1, fighter.maxHp);
      _battleLog =
          '⚡ ISEKAI OVERDRIVE! ${fighter.name} unleashed ${widget.powerName} Awakening for $ultDmg DMG! (+20 HP, Enemy STUNNED!)';
    });
    _syncMainStats();

    await _playPlayerAttackAnim(
      popup: '-$ultDmg OVERDRIVE!',
      popupColor: const Color(0xFFFFD166),
      isHeal: false,
    );

    if (!mounted) return;
    if (_enemyHp <= 0) {
      _onEnemyDefeated(_battleLog);
    } else {
      await _enemyTurn(_battleLog);
    }
  }

  Future<void> _useMove(CombatSkill move) async {
    if (_isAnimating) return;
    final _BattleFighter fighter = _activeFighter;
    final int cost = _effectiveManaCost(move, fighter);
    if (fighter.mana < cost) return;
    SoundService.instance.playButton(
      cost > 0 ? ButtonSoundType.primary : ButtonSoundType.click,
      enabled: true,
    );

    setState(() {
      _isAnimating = true;
      _commandView = _CommandView.root;
      fighter.mana = (fighter.mana - cost).clamp(0, fighter.maxMana);
      if (fighter.isPlayer) _manaSpent += cost;
      _overdrive = (_overdrive + 22).clamp(0, 100);
    });

    final List<String> logLines = [];

    if (move.effect == CombatSkillEffect.healSelf) {
      final int heal = move.power + (widget.playerIntelligence ~/ 10);
      setState(() {
        fighter.hp = (fighter.hp + heal).clamp(1, fighter.maxHp);
        fighter.shielded = true;
        _battleLog =
            '${fighter.name} cast ${move.name}! Recovered +$heal HP & raised a Shield!';
      });
      _syncMainStats();
      await _playPlayerAttackAnim(
        popup: '+$heal HP',
        popupColor: const Color(0xFF5CF2C7),
        isHeal: true,
      );
      await _enemyTurn(_battleLog);
      return;
    }

    if (move.effect == CombatSkillEffect.healParty) {
      final int heal = move.power;
      setState(() {
        for (final _BattleFighter ally in _party) {
          if (!ally.isFainted) {
            ally.hp = (ally.hp + heal).clamp(1, ally.maxHp);
          }
        }
        _battleLog =
            '${fighter.name} cast ${move.name}! Active party recovered +$heal HP!';
      });
      _syncMainStats();
      await _playPlayerAttackAnim(
        popup: '+$heal PARTY',
        popupColor: const Color(0xFF5CF2C7),
        isHeal: true,
      );
      await _enemyTurn(_battleLog);
      return;
    }

    double dmg = move.power.toDouble() +
        (fighter.isPlayer
            ? _gearAtk +
                (widget.playerSkills * 0.22) +
                (widget.playerIntelligence * 0.12) +
                widget.academyCombatBonus
            : (widget.tier.index * 3.5) + 8) +
        _random.nextInt(8);

    if (move.effect == CombatSkillEffect.desperate &&
        fighter.hp < fighter.maxHp * 0.5) {
      dmg *= 1.5;
      logLines.add('Desperate power surges!');
    }

    if (fighter.isPlayer && _isArcaneTrait && cost > 0) {
      dmg *= 1.2;
    }

    final bool superEffective =
        move.element.isSuperEffectiveAgainst(_currentEnemy.type);
    if (superEffective) {
      dmg *= 1.4;
    }

    final double baseCrit = (fighter.isPlayer && _isCritTrait) ? 0.30 : 0.12;
    final double critChance =
        (baseCrit + (fighter.isPlayer ? _gearCritBonus / 100.0 : 0.0))
            .clamp(0.05, 0.75);
    final bool isCrit = _random.nextDouble() < critChance;
    if (isCrit) {
      dmg *= 1.45;
    }

    final int finalDmg = dmg.round().clamp(8, 340);

    final StringBuffer msg = StringBuffer(
      '${fighter.name} used ${move.name} for $finalDmg DMG!',
    );
    if (superEffective) msg.write(' It\'s SUPER EFFECTIVE!');
    if (isCrit) {
      msg.write(
        fighter.isPlayer && _isCritTrait
            ? ' [${widget.uniqueTraitName} CRIT!]'
            : ' Critical Hit!',
      );
    }

    setState(() {
      _enemyHp = (_enemyHp - finalDmg).clamp(0, _currentEnemy.maxHp);
      if (move.effect == CombatSkillEffect.stun &&
          _random.nextDouble() < 0.65) {
        _enemyStunned = true;
      }
      if (move.effect == CombatSkillEffect.weaken) {
        _enemyWeakened = true;
      }
      if (move.effect == CombatSkillEffect.shield) {
        fighter.shielded = true;
        fighter.hp = (fighter.hp + 10).clamp(1, fighter.maxHp);
      }
      if (move.effect == CombatSkillEffect.evade) {
        fighter.evading = true;
      }
      if (move.effect == CombatSkillEffect.stun && _enemyStunned) {
        msg.write(' ${_currentEnemy.name} is STUNNED!');
      } else if (move.effect == CombatSkillEffect.weaken) {
        msg.write(' Enemy ATK lowered!');
      } else if (move.effect == CombatSkillEffect.evade) {
        msg.write(' Ready to dodge!');
      }
      logLines.add(msg.toString());
      _battleLog = logLines.join('\n');
    });
    _syncMainStats();

    await _playPlayerAttackAnim(
      popup: isCrit
          ? '-$finalDmg CRIT!'
          : superEffective
              ? '-$finalDmg SUPER!'
              : '-$finalDmg',
      popupColor:
          isCrit || superEffective ? const Color(0xFFFFD166) : move.element.color,
      isHeal: false,
    );

    if (!mounted) return;
    if (_enemyHp <= 0) {
      _onEnemyDefeated(logLines.join('\n'));
    } else {
      await _enemyTurn(logLines.join('\n'));
    }
  }

  Future<void> _guardAndFocus() async {
    if (_isAnimating) return;
    SoundService.instance.playButton(ButtonSoundType.click, enabled: true);
    final _BattleFighter fighter = _activeFighter;
    const int manaGain = 14;
    final int hpGain = fighter.isPlayer && _isResilienceTrait ? 12 : 8;
    setState(() {
      _isAnimating = true;
      _commandView = _CommandView.root;
      fighter.shielded = true;
      fighter.mana = (fighter.mana + manaGain).clamp(0, fighter.maxMana);
      fighter.hp = (fighter.hp + hpGain).clamp(1, fighter.maxHp);
      _overdrive = (_overdrive + 18).clamp(0, 100);
      _battleLog =
          '${fighter.name} channeled mana & guarded! (+$hpGain HP, +$manaGain MP, +18% Overdrive)';
    });
    _syncMainStats();
    await _playPlayerAttackAnim(
      popup: 'GUARD +$hpGain',
      popupColor: const Color(0xFFFFD166),
      isHeal: true,
    );
    await _enemyTurn(_battleLog);
  }

  Future<void> _attemptRun() async {
    if (_isAnimating) return;
    SoundService.instance.playButton(ButtonSoundType.danger, enabled: true);
    setState(() {
      _isAnimating = true;
      _commandView = _CommandView.root;
    });

    final double baseChance = _currentEnemy.isMega
        ? 0.30
        : _currentEnemy.isBoss
            ? 0.45
            : 0.65;
    final double skillBonus = (widget.playerSkills / 100.0) * 0.15;
    final double escapeChance = (baseChance + skillBonus).clamp(0.25, 0.85);

    if (_random.nextDouble() < escapeChance) {
      setState(() {
        _battleLog = 'Escaped safely from ${_currentEnemy.name}!';
      });
      await Future<void>.delayed(const Duration(milliseconds: 420));
      if (!mounted) return;
      _finishRaid(cleared: false, retreated: true);
    } else {
      final String failMsg =
          'Couldn\'t escape! ${_currentEnemy.name} blocked the gate and strikes instantly!';
      setState(() {
        _battleLog = failMsg;
      });
      await Future<void>.delayed(const Duration(milliseconds: 260));
      await _enemyTurn(failMsg);
    }
  }

  Future<void> _switchToFighter(int index, {required bool freeSwitch}) async {
    if (_isAnimating || index == _activeIndex || _party[index].isFainted) {
      return;
    }
    final String incomingName = _party[index].name;
    setState(() {
      _activeIndex = index;
      _commandView = _CommandView.root;
    });
    if (freeSwitch) {
      setState(() {
        _isAnimating = false;
        _battleLog = 'Tag in, $incomingName! Enter the battle!';
      });
    } else {
      setState(() {
        _isAnimating = true;
        _battleLog = 'Switched out! Go, $incomingName!';
      });
      await Future<void>.delayed(const Duration(milliseconds: 280));
      await _enemyTurn('Switched out! Go, $incomingName!');
    }
  }

  void _onEnemyDefeated(String hitText) {
    if (_currentEnemy.isMega) {
      _megaDefeatedCount++;
    }
    if (_stageIndex < _stages.length - 1) {
      setState(() {
        _stageIndex++;
        _enemyHp = _currentEnemy.maxHp;
        _enemyStunned = false;
        _enemyWeakened = false;
        _commandView = _CommandView.root;
        _isAnimating = false;
        final int stageHeal = _isResilienceTrait ? 12 : 8;
        for (final _BattleFighter ally in _party) {
          if (!ally.isFainted) {
            ally.hp = (ally.hp + stageHeal).clamp(1, ally.maxHp);
            ally.mana = (ally.mana + 10).clamp(0, ally.maxMana);
          }
        }
        final String intro = _currentEnemy.isMega
            ? '⚡ MEGA EVOLUTION! A ferocious ${_currentEnemy.name} appeared!'
            : 'Next Chamber: ${_currentEnemy.name} blocks the path!';
        _battleLog =
            '$hitText\nChamber cleared! (+$stageHeal HP, +10 MP)\n$intro';
      });
      _syncMainStats();
    } else {
      _enterVictoryChest();
    }
  }

  Future<void> _enemyTurn(String playerActionLog) async {
    if (!mounted) return;
    final _BattleFighter target = _activeFighter;

    if (_enemyStunned) {
      setState(() {
        _enemyStunned = false;
        _isAnimating = false;
        _battleLog =
            '$playerActionLog\n${_currentEnemy.name} is stunned and couldn\'t move!';
      });
      return;
    }

    if (target.evading) {
      setState(() => target.evading = false);
      if (_random.nextDouble() < 0.70) {
        await _playEnemyAttackAnim(
          popup: 'DODGED!',
          popupColor: AppTheme.accentCyan,
        );
        if (!mounted) return;
        setState(() {
          _isAnimating = false;
          _battleLog =
              '$playerActionLog\n${target.name} swiftly dodged ${_currentEnemy.name}\'s attack!';
        });
        return;
      }
    }

    double rawAtk = (_currentEnemy.attack + _random.nextInt(5)).toDouble();
    if (_enemyWeakened) {
      rawAtk *= 0.72;
      _enemyWeakened = false;
    }
    if (target.isPlayer && _gearDef > 0) {
      rawAtk = (rawAtk - (_gearDef * 0.55)).clamp(3, 60);
    }
    if (target.shielded) {
      rawAtk *= 0.5;
      target.shielded = false;
    }
    if (target.isPlayer && _isResilienceTrait) {
      rawAtk *= 0.85;
    }
    final int damage = rawAtk.round().clamp(3, 55);

    setState(() {
      target.hp = (target.hp - damage).clamp(0, target.maxHp);
      _overdrive = (_overdrive + 15).clamp(0, 100);
    });
    _syncMainStats();

    await _playEnemyAttackAnim(
      popup: '-$damage',
      popupColor: AppTheme.exitCoral,
    );

    if (!mounted) return;
    if (target.isFainted) {
      final int nextAlive = _party.indexWhere((f) => !f.isFainted);
      if (nextAlive < 0) {
        _finishRaid(cleared: false, retreated: false);
        return;
      }
      setState(() {
        _isAnimating = false;
        _battleLog =
            '$playerActionLog\n${_currentEnemy.name} dealt $damage DMG — ${target.name} fell! Choose your next party member!';
        _commandView = _CommandView.party;
      });
      return;
    }

    setState(() {
      _isAnimating = false;
      _battleLog =
          '$playerActionLog\n${_currentEnemy.name} attacked ${target.name} for $damage DMG!';
    });
  }

  Color _hpBarColor(int hp, int maxHp) {
    final double ratio = maxHp > 0 ? hp / maxHp : 0;
    if (ratio > 0.5) return const Color(0xFF5CF2C7);
    if (ratio > 0.25) return const Color(0xFFFFD166);
    return AppTheme.exitCoral;
  }

  Widget _typeBadge(CombatElement type) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        color: type.color.withValues(alpha: 0.2),
        border: Border.all(color: type.color.withValues(alpha: 0.6)),
      ),
      child: Text(
        type.label,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w800,
          color: type.color,
          letterSpacing: 0.7,
        ),
      ),
    );
  }

  Widget _megaBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        gradient: const LinearGradient(
          colors: [Color(0xFFFF6EC7), Color(0xFFFFD166)],
        ),
      ),
      child: const Text(
        'MEGA',
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w900,
          color: Color(0xFF0B0A1A),
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  String _movePreviewText(CombatSkill move, _BattleFighter fighter) {
    if (move.effect == CombatSkillEffect.healSelf) {
      final int heal = move.power + (widget.playerIntelligence ~/ 10);
      return 'Heal +$heal HP • Shield';
    }
    if (move.effect == CombatSkillEffect.healParty) {
      return 'Party +${move.power} HP';
    }

    double base = move.power.toDouble() +
        (fighter.isPlayer
            ? _gearAtk +
                (widget.playerSkills * 0.22) +
                (widget.playerIntelligence * 0.12) +
                widget.academyCombatBonus
            : (widget.tier.index * 3.5) + 8);
    if (move.effect == CombatSkillEffect.desperate &&
        fighter.hp < fighter.maxHp * 0.5) {
      base *= 1.5;
    }
    if (fighter.isPlayer && _isArcaneTrait && move.manaCost > 0) {
      base *= 1.2;
    }
    final bool superEff =
        move.element.isSuperEffectiveAgainst(_currentEnemy.type);
    if (superEff) {
      base *= 1.4;
    }
    final int minDmg = base.round().clamp(8, 340);
    final int maxDmg = (base + (superEff ? 10 : 7)).round().clamp(minDmg, 340);

    final String effectTag = switch (move.effect) {
      CombatSkillEffect.stun => ' • Stun',
      CombatSkillEffect.weaken => ' • Weaken',
      CombatSkillEffect.shield => ' • +10 HP & Shield',
      CombatSkillEffect.evade => ' • Evade',
      CombatSkillEffect.desperate => ' • Low-HP ×1.5',
      CombatSkillEffect.pierce => ' • Pierce',
      _ => superEff ? ' • 1.4×' : '',
    };
    return '$minDmg–$maxDmg DMG$effectTag';
  }

  Widget _buildCommandArea() {
    if (_commandView == _CommandView.fight) {
      final _BattleFighter fighter = _activeFighter;
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1.65,
            children: fighter.moves.map((move) {
              final int cost = _effectiveManaCost(move, fighter);
              final bool canUse =
                  !_isAnimating && !fighter.isFainted && fighter.mana >= cost;
              final bool superEff =
                  move.element.isSuperEffectiveAgainst(_currentEnemy.type) &&
                      move.effect != CombatSkillEffect.healSelf &&
                      move.effect != CombatSkillEffect.healParty;
              final String preview = _movePreviewText(move, fighter);
              return InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: canUse ? () => _useMove(move) : null,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: canUse
                        ? move.element.color.withValues(alpha: 0.14)
                        : AppTheme.deepNight.withValues(alpha: 0.45),
                    border: Border.all(
                      color: canUse
                          ? move.element.color.withValues(alpha: 0.65)
                          : Colors.white12,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              AppStrings.t(move.name),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: canUse
                                    ? AppTheme.softWhite
                                    : AppTheme.mutedText,
                              ),
                            ),
                          ),
                          if (superEff)
                            const Text(
                              '★',
                              style: TextStyle(
                                fontSize: 11,
                                color: Color(0xFFFFD166),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${move.element.label} • ${cost == 0 ? '0 MP' : '$cost MP'}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: canUse
                              ? move.element.color
                              : AppTheme.mutedText.withValues(alpha: 0.6),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        preview,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: canUse
                              ? const Color(0xFF5CF2C7)
                              : AppTheme.mutedText.withValues(alpha: 0.55),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _isAnimating
                  ? null
                  : () => setState(() => _commandView = _CommandView.root),
              icon: const Icon(Icons.arrow_back_rounded, size: 15),
              label: Text(AppStrings.t('Back')),
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.mutedText,
                visualDensity: VisualDensity.compact,
              ),
            ),
          ),
        ],
      );
    }

    if (_commandView == _CommandView.party) {
      final bool mustSwitch = _activeFighter.isFainted;
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ...List.generate(_party.length, (i) {
            final _BattleFighter member = _party[i];
            final bool isCurrent = i == _activeIndex;
            final bool canSwitch =
                !_isAnimating && !isCurrent && !member.isFainted;
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: canSwitch
                    ? () => _switchToFighter(i, freeSwitch: mustSwitch)
                    : null,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: isCurrent
                        ? member.accentColor.withValues(alpha: 0.16)
                        : AppTheme.deepNight.withValues(alpha: 0.6),
                    border: Border.all(
                      color: isCurrent
                          ? member.accentColor
                          : member.isFainted
                              ? Colors.white12
                              : Colors.white24,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        member.icon,
                        size: 18,
                        color: member.isFainted
                            ? AppTheme.mutedText
                            : member.accentColor,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    member.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: member.isFainted
                                          ? AppTheme.mutedText
                                          : AppTheme.softWhite,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                _typeBadge(member.type),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              member.isFainted
                                  ? 'FAINTED'
                                  : 'HP ${member.hp}/${member.maxHp} • MP ${member.mana}/${member.maxMana}',
                              style: TextStyle(
                                fontSize: 10,
                                color: member.isFainted
                                    ? AppTheme.exitCoral
                                    : AppTheme.mutedText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        isCurrent
                            ? 'ACTIVE'
                            : member.isFainted
                                ? 'OUT'
                                : 'SWITCH',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: isCurrent
                              ? member.accentColor
                              : canSwitch
                                  ? const Color(0xFF5CF2C7)
                                  : AppTheme.mutedText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
          if (!mustSwitch)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _isAnimating
                    ? null
                    : () => setState(() => _commandView = _CommandView.root),
                icon: const Icon(Icons.arrow_back_rounded, size: 15),
                label: Text(AppStrings.t('Back')),
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.mutedText,
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ),
        ],
      );
    }

    // Root Isekai Command Menu + Overdrive Burst when 100%
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_overdrive >= 100) ...[
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFFFD166),
                foregroundColor: const Color(0xFF0B0A1A),
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
              onPressed: _isAnimating ? null : _unleashOverdrive,
              icon: const Icon(Icons.auto_awesome_rounded, size: 18),
              label: Text(
                AppStrings.t('⚡ UNLEASH OVERDRIVE BURST (FREE!)'),
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 2.5,
          children: [
            _PokemonMenuButton(
              label: AppStrings.t('FIGHT'),
              icon: Icons.flash_on_rounded,
              color: AppTheme.exitCoral,
              enabled: !_isAnimating,
              onTap: () => setState(() => _commandView = _CommandView.fight),
            ),
            _PokemonMenuButton(
              label: AppStrings.t(
                'PARTY (${_party.where((f) => !f.isFainted).length}/${_party.length})',
              ),
              icon: Icons.groups_rounded,
              color: const Color(0xFF5CF2C7),
              enabled: !_isAnimating,
              onTap: () => setState(() => _commandView = _CommandView.party),
            ),
            _PokemonMenuButton(
              label: AppStrings.t('GUARD / FOCUS'),
              icon: Icons.shield_rounded,
              color: const Color(0xFFFFD166),
              enabled: !_isAnimating,
              onTap: _guardAndFocus,
            ),
            _PokemonMenuButton(
              label: AppStrings.t('RUN'),
              icon: Icons.directions_run_rounded,
              color: AppTheme.mutedText,
              enabled: !_isAnimating,
              onTap: _attemptRun,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildVictoryChestView() {
    final EquipmentItem? drop = _droppedEquipment;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 6),
        Center(
          child: AnimatedBuilder(
            animation: _idleController,
            builder: (context, child) {
              final double bounce = _chestOpened
                  ? 0.0
                  : sin(_idleController.value * pi) * -8.0;
              return Transform.translate(
                offset: Offset(0, bounce),
                child: child,
              );
            },
            child: AnimatedScale(
              scale: _chestOpened ? 1.12 : 1.0,
              duration: const Duration(milliseconds: 350),
              curve: Curves.elasticOut,
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFFFD166)
                          .withValues(alpha: _chestOpened ? 0.45 : 0.25),
                      AppTheme.deepNight,
                    ],
                  ),
                  border: Border.all(
                    color: const Color(0xFFFFD166),
                    width: _chestOpened ? 2.6 : 1.8,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFFD166)
                          .withValues(alpha: _chestOpened ? 0.6 : 0.3),
                      blurRadius: _chestOpened ? 28 : 14,
                      spreadRadius: _chestOpened ? 4 : 1,
                    ),
                  ],
                ),
                child: Icon(
                  _chestOpened
                      ? Icons.auto_awesome_rounded
                      : Icons.card_giftcard_rounded,
                  size: 46,
                  color: const Color(0xFFFFD166),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          _chestOpened
              ? AppStrings.t('BOSS CHEST OPENED!')
              : AppStrings.t('DUNGEON CLEARED!'),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w900,
            color: Color(0xFFFFD166),
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 6),
        if (!_chestOpened) ...[
          Text(
            AppStrings.t(
              'All 3 stages of ${widget.tier.label} defeated! Open the golden boss chest to reveal your loot!',
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppTheme.mutedText,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFFFD166),
              foregroundColor: const Color(0xFF0B0A1A),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            onPressed: () {
              SoundService.instance
                  .playButton(ButtonSoundType.chest, enabled: true);
              setState(() => _chestOpened = true);
            },
            icon: const Icon(Icons.lock_open_rounded),
            label: Text(
              AppStrings.t('OPEN TREASURE CHEST'),
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
        ] else ...[
          // Animated Loot Reveal Cards
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 420),
            curve: Curves.easeOutBack,
            builder: (context, val, child) => Opacity(
              opacity: val.clamp(0.0, 1.0),
              child: Transform.scale(scale: 0.85 + 0.15 * val, child: child),
            ),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: AppTheme.deepNight.withValues(alpha: 0.8),
                    border: Border.all(
                      color: const Color(0xFFFFD166).withValues(alpha: 0.5),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.monetization_on_rounded,
                          color: Color(0xFFFFD166), size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          AppStrings.t(
                            'Bounty Reward: +\$$_pendingCashEarned${_megaDefeatedCount > 0 ? ' (MEGA Bonus!)' : ''}',
                          ),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFFFFD166),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: AppTheme.deepNight.withValues(alpha: 0.8),
                    border: Border.all(
                      color: AppTheme.accentCyan.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.diamond_rounded,
                          color: AppTheme.accentCyan, size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          AppStrings.t(
                            '${widget.tier.rankCode} Dungeon Monster Relic (Inventory)',
                          ),
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.softWhite,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (drop != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: LinearGradient(
                        colors: [
                          drop.color.withValues(alpha: 0.25),
                          AppTheme.deepNight,
                        ],
                      ),
                      border: Border.all(color: drop.color, width: 1.6),
                    ),
                    child: Row(
                      children: [
                        Icon(drop.slot.icon, color: drop.color, size: 26),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '✨ RARE ${drop.rarityLabel} ${drop.slot.label.toUpperCase()} DROP!',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  color: drop.color,
                                  letterSpacing: 0.8,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                drop.name,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.softWhite,
                                ),
                              ),
                              Text(
                                drop.statsSummary,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF5CF2C7),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF5CF2C7),
              foregroundColor: const Color(0xFF0B0A1A),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            onPressed: () {
              SoundService.instance
                  .playButton(ButtonSoundType.primary, enabled: true);
              _finishRaid(cleared: true, retreated: false);
            },
            icon: const Icon(Icons.check_circle_rounded),
            label: Text(
              AppStrings.t('CLAIM REWARDS'),
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color tierColor = _victoryChestMode
        ? const Color(0xFFFFD166)
        : _currentEnemy.isMega
            ? const Color(0xFFFF6EC7)
            : widget.tier.color;
    final _BattleFighter active = _activeFighter;

    return PopScope(
      canPop: false,
      child: AlertDialog(
        backgroundColor: AppTheme.midnightIndigo,
        insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(
            color: tierColor.withValues(
              alpha: (_currentEnemy.isMega || _victoryChestMode) ? 0.9 : 0.65,
            ),
            width: (_currentEnemy.isMega || _victoryChestMode) ? 1.8 : 1.0,
          ),
        ),
        titlePadding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
        contentPadding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
        title: Row(
          children: [
            Icon(
              _victoryChestMode
                  ? Icons.workspace_premium_rounded
                  : _currentEnemy.isMega
                      ? Icons.auto_awesome_rounded
                      : Icons.local_fire_department_rounded,
              color: tierColor,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _victoryChestMode
                    ? AppStrings.t('${widget.tier.label} • Victory!')
                    : AppStrings.t(
                        '${widget.tier.label} • Stage ${_stageIndex + 1}/${_stages.length}',
                      ),
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.softWhite,
                ),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 345,
          child: SingleChildScrollView(
            child: _victoryChestMode
                ? _buildVictoryChestView()
                : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Isekai Equipment & Overdrive Status Strip
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: AppTheme.deepNight.withValues(alpha: 0.72),
                    border: Border.all(
                      color: _overdrive >= 100
                          ? const Color(0xFFFFD166)
                          : Colors.white12,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppStrings.t(
                              'ATK +$_gearAtk • DEF +$_gearDef • CRIT +$_gearCritBonus%',
                            ),
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.accentCyan,
                            ),
                          ),
                          Text(
                            AppStrings.t('OVERDRIVE $_overdrive%'),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              color: _overdrive >= 100
                                  ? const Color(0xFFFFD166)
                                  : AppTheme.mutedText,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: (_overdrive / 100.0).clamp(0.0, 1.0),
                          minHeight: 5,
                          backgroundColor: Colors.white10,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            _overdrive >= 100
                                ? const Color(0xFFFFD166)
                                : const Color(0xFFFF6EC7),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Animated Battle Arena
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppTheme.deepNight,
                        tierColor.withValues(
                          alpha: _currentEnemy.isMega ? 0.24 : 0.14,
                        ),
                      ],
                    ),
                    border: Border.all(
                      color: tierColor.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Column(
                    children: [
                      // Enemy Row
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 5,
                                  runSpacing: 4,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      _currentEnemy.name,
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                        color: _currentEnemy.isMega
                                            ? const Color(0xFFFFD166)
                                            : _currentEnemy.isBoss
                                                ? AppTheme.exitCoral
                                                : AppTheme.softWhite,
                                      ),
                                    ),
                                    if (_currentEnemy.isMega) _megaBadge(),
                                    _typeBadge(_currentEnemy.type),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                TweenAnimationBuilder<double>(
                                  tween: Tween<double>(
                                    end: (_enemyHp / _currentEnemy.maxHp)
                                        .clamp(0.0, 1.0),
                                  ),
                                  duration: const Duration(milliseconds: 350),
                                  builder: (context, value, _) {
                                    return ClipRRect(
                                      borderRadius: BorderRadius.circular(999),
                                      child: LinearProgressIndicator(
                                        value: value,
                                        minHeight: 8,
                                        backgroundColor: Colors.white12,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                          _hpBarColor(
                                            _enemyHp,
                                            _currentEnemy.maxHp,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                const SizedBox(height: 3),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'HP $_enemyHp / ${_currentEnemy.maxHp}',
                                      style: const TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.mutedText,
                                      ),
                                    ),
                                    if (_enemyStunned || _enemyWeakened)
                                      Text(
                                        _enemyStunned ? 'STUNNED' : 'WEAKENED',
                                        style: const TextStyle(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xFFFFD166),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Stack(
                            clipBehavior: Clip.none,
                            alignment: Alignment.center,
                            children: [
                              AnimatedBuilder(
                                animation: _idleController,
                                builder: (context, child) {
                                  final double bob =
                                      sin(_idleController.value * pi) * -4.0;
                                  final double lungeX =
                                      _enemyLunging ? -22.0 : 0.0;
                                  final double shakeX =
                                      _enemyHitFlash ? 8.0 : 0.0;
                                  return AnimatedContainer(
                                    duration: const Duration(milliseconds: 160),
                                    transform: Matrix4.translationValues(
                                      lungeX + shakeX,
                                      bob,
                                      0,
                                    ),
                                    child: child,
                                  );
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 140),
                                  width: _currentEnemy.isMega ? 54 : 48,
                                  height: _currentEnemy.isMega ? 54 : 48,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: _enemyHitFlash
                                        ? AppTheme.exitCoral
                                            .withValues(alpha: 0.65)
                                        : _currentEnemy.type.color
                                            .withValues(alpha: 0.22),
                                    border: Border.all(
                                      color: _enemyHitFlash
                                          ? Colors.white
                                          : _currentEnemy.isMega
                                              ? const Color(0xFFFFD166)
                                              : _currentEnemy.type.color,
                                      width: _currentEnemy.isMega ? 2.4 : 1.5,
                                    ),
                                    boxShadow: _currentEnemy.isMega
                                        ? [
                                            BoxShadow(
                                              color: const Color(0xFFFF6EC7)
                                                  .withValues(alpha: 0.6),
                                              blurRadius: 14,
                                              spreadRadius: 2,
                                            ),
                                          ]
                                        : null,
                                  ),
                                  child: Icon(
                                    _currentEnemy.icon,
                                    color: _enemyHitFlash
                                        ? Colors.white
                                        : _currentEnemy.type.color,
                                    size: _currentEnemy.isMega ? 29 : 26,
                                  ),
                                ),
                              ),
                              if (_enemyHitFlash)
                                Container(
                                  width: 68,
                                  height: 68,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: _enemyPopupColor,
                                      width: 2.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: _enemyPopupColor
                                            .withValues(alpha: 0.65),
                                        blurRadius: 18,
                                        spreadRadius: 3,
                                      ),
                                    ],
                                  ),
                                ),
                              if (_enemyPopupText != null)
                                Positioned(
                                  top: -16,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      color: AppTheme.deepNight
                                          .withValues(alpha: 0.92),
                                      border: Border.all(
                                        color: _enemyPopupColor,
                                      ),
                                    ),
                                    child: Text(
                                      _enemyPopupText!,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w900,
                                        color: _enemyPopupColor,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),

                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Divider(color: Colors.white12, height: 1),
                      ),

                      // Active Hero / Party Fighter Row
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            alignment: Alignment.center,
                            children: [
                              AnimatedBuilder(
                                animation: _idleController,
                                builder: (context, child) {
                                  final double bob =
                                      cos(_idleController.value * pi) * -3.0;
                                  final double lungeX =
                                      _playerLunging ? 22.0 : 0.0;
                                  final double shakeX =
                                      _playerHitFlash ? -8.0 : 0.0;
                                  return AnimatedContainer(
                                    duration: const Duration(milliseconds: 160),
                                    transform: Matrix4.translationValues(
                                      lungeX + shakeX,
                                      bob,
                                      0,
                                    ),
                                    child: child,
                                  );
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 140),
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: _playerHitFlash
                                        ? AppTheme.exitCoral
                                            .withValues(alpha: 0.65)
                                        : active.accentColor
                                            .withValues(alpha: 0.22),
                                    border: Border.all(
                                      color: _playerHitFlash
                                          ? Colors.white
                                          : active.accentColor,
                                      width: 1.6,
                                    ),
                                  ),
                                  child: Icon(
                                    active.icon,
                                    color: _playerHitFlash
                                        ? Colors.white
                                        : active.accentColor,
                                    size: 25,
                                  ),
                                ),
                              ),
                              if (_playerPopupText != null)
                                Positioned(
                                  top: -16,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      color: AppTheme.deepNight
                                          .withValues(alpha: 0.92),
                                      border: Border.all(
                                        color: _playerPopupColor,
                                      ),
                                    ),
                                    child: Text(
                                      _playerPopupText!,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w900,
                                        color: _playerPopupColor,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        active.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w800,
                                          color: AppTheme.softWhite,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    _typeBadge(active.type),
                                  ],
                                ),
                                Text(
                                  active.roleLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: AppTheme.mutedText,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                TweenAnimationBuilder<double>(
                                  tween: Tween<double>(
                                    end: (active.hp / active.maxHp)
                                        .clamp(0.0, 1.0),
                                  ),
                                  duration: const Duration(milliseconds: 350),
                                  builder: (context, value, _) {
                                    return ClipRRect(
                                      borderRadius: BorderRadius.circular(999),
                                      child: LinearProgressIndicator(
                                        value: value,
                                        minHeight: 7,
                                        backgroundColor: Colors.white12,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                          _hpBarColor(active.hp, active.maxHp),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                const SizedBox(height: 3),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'HP ${active.hp}/${active.maxHp}',
                                      style: const TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF5CF2C7),
                                      ),
                                    ),
                                    Text(
                                      'MP ${active.mana}/${active.maxMana}',
                                      style: const TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFFFF6EC7),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // Battle Dialogue Box
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: AppTheme.deepNight.withValues(alpha: 0.78),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: Text(
                    _battleLog,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.38,
                      color: AppTheme.softWhite,
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // Command Menu
                _buildCommandArea(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PokemonMenuButton extends StatelessWidget {
  const _PokemonMenuButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
    this.enabled = true,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final Color effectiveColor = enabled ? color : AppTheme.mutedText;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: enabled
          ? () {
              SoundService.instance
                  .playButton(ButtonSoundType.click, enabled: true);
              onTap();
            }
          : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: effectiveColor.withValues(alpha: enabled ? 0.16 : 0.06),
          border: Border.all(
            color: effectiveColor.withValues(alpha: enabled ? 0.65 : 0.25),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: effectiveColor),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: effectiveColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
