import 'dart:math';
import 'package:material_ui/material_ui.dart';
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
}

enum _BattleType {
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

extension _BattleTypeMeta on _BattleType {
  String get label => switch (this) {
        _BattleType.psychic => 'PSYCHIC',
        _BattleType.cyber => 'CYBER',
        _BattleType.holy => 'HOLY',
        _BattleType.royal => 'ROYAL',
        _BattleType.brawl => 'BRAWL',
        _BattleType.steel => 'STEEL',
        _BattleType.arcane => 'ARCANE',
        _BattleType.shadow => 'SHADOW',
        _BattleType.beast => 'BEAST',
        _BattleType.undead => 'UNDEAD',
        _BattleType.voidType => 'VOID',
      };

  Color get color => switch (this) {
        _BattleType.psychic => const Color(0xFFFF6EC7),
        _BattleType.cyber => AppTheme.accentCyan,
        _BattleType.holy => const Color(0xFFFFE57F),
        _BattleType.royal => const Color(0xFFFFD166),
        _BattleType.brawl => const Color(0xFFFF9F68),
        _BattleType.steel => const Color(0xFF94A3B8),
        _BattleType.arcane => AppTheme.accentLavender,
        _BattleType.shadow => const Color(0xFFC084FC),
        _BattleType.beast => const Color(0xFF5CF2C7),
        _BattleType.undead => const Color(0xFF818CF8),
        _BattleType.voidType => const Color(0xFFFF3B6B),
      };

  bool isSuperEffectiveAgainst(_BattleType defender) {
    return switch (this) {
      _BattleType.holy => defender == _BattleType.undead ||
          defender == _BattleType.shadow ||
          defender == _BattleType.voidType,
      _BattleType.psychic || _BattleType.arcane =>
        defender == _BattleType.beast || defender == _BattleType.steel,
      _BattleType.cyber =>
        defender == _BattleType.arcane || defender == _BattleType.voidType,
      _BattleType.royal || _BattleType.steel =>
        defender == _BattleType.shadow || defender == _BattleType.beast,
      _BattleType.brawl || _BattleType.shadow =>
        defender == _BattleType.psychic || defender == _BattleType.undead,
      _ => false,
    };
  }
}

enum _MoveEffect {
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

class _BattleMove {
  const _BattleMove({
    required this.name,
    required this.type,
    required this.power,
    required this.manaCost,
    required this.description,
    this.effect = _MoveEffect.none,
  });

  final String name;
  final _BattleType type;
  final int power;
  final int manaCost;
  final String description;
  final _MoveEffect effect;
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
  final _BattleType type;
  final IconData icon;
  final Color accentColor;
  final int maxHp;
  int hp;
  final int maxMana;
  int mana;
  final List<_BattleMove> moves;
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
  final _BattleType type;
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

/// Pokémon-style animated turn-based Dungeon Raid dialog with Role-based
/// 4-move skill sets, Unique Trait passives, Elemental Type advantages,
/// switchable Party Members, 10% MEGA Evolution encounters, and risky Run.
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
        ? '⚡ MEGA EVOLUTION! A ferocious ${_currentEnemy.name} blocks your path! Go, ${_activeFighter.name}!'
        : _hasTeam
            ? 'A wild ${_currentEnemy.name} appeared! Go, ${_activeFighter.name}! (${widget.teamName})'
            : 'A wild ${_currentEnemy.name} appeared! What will ${_activeFighter.name} do?';
  }

  @override
  void dispose() {
    _idleController.dispose();
    super.dispose();
  }

  List<_BattleFighter> _buildParty() {
    final _BattleType playerType = switch (widget.originId) {
      'alien' => _BattleType.psychic,
      'hacker' => _BattleType.cyber,
      'priest' => _BattleType.holy,
      'royalty' => _BattleType.royal,
      _ => _BattleType.brawl,
    };

    final List<_BattleFighter> roster = [
      _BattleFighter(
        name: widget.playerName,
        roleLabel: '${widget.originName} • ${widget.uniqueTraitName}',
        type: playerType,
        icon: widget.powerIcon,
        accentColor: widget.accentColor,
        maxHp: 100,
        hp: widget.playerHealth.clamp(10, 100),
        maxMana: 100,
        mana: widget.playerMana.clamp(0, 100),
        moves: _movesForOrigin(widget.originId),
        isPlayer: true,
      ),
    ];

    for (final String member in widget.teamMembers) {
      roster.add(_buildAllyFighter(member));
    }
    return roster;
  }

  List<_BattleMove> _movesForOrigin(String originId) {
    return switch (originId) {
      'alien' => const [
          _BattleMove(
            name: 'Cosmic Strike',
            type: _BattleType.psychic,
            power: 18,
            manaCost: 0,
            description: '0 Mana • Basic hit',
          ),
          _BattleMove(
            name: 'Mind Control',
            type: _BattleType.psychic,
            power: 30,
            manaCost: 12,
            description: '12 Mana • 65% Stun',
            effect: _MoveEffect.stun,
          ),
          _BattleMove(
            name: 'Gravity Crush',
            type: _BattleType.voidType,
            power: 40,
            manaCost: 18,
            description: '18 Mana • Weakens foe',
            effect: _MoveEffect.weaken,
          ),
          _BattleMove(
            name: 'Starlight Mend',
            type: _BattleType.psychic,
            power: 24,
            manaCost: 10,
            description: '10 Mana • Heal + Shield',
            effect: _MoveEffect.healSelf,
          ),
        ],
      'hacker' => const [
          _BattleMove(
            name: 'Pulse Slash',
            type: _BattleType.cyber,
            power: 18,
            manaCost: 0,
            description: '0 Mana • Basic hit',
          ),
          _BattleMove(
            name: 'Zero-Day Exploit',
            type: _BattleType.cyber,
            power: 34,
            manaCost: 12,
            description: '12 Mana • Armor Pierce',
            effect: _MoveEffect.pierce,
          ),
          _BattleMove(
            name: 'System Lockdown',
            type: _BattleType.cyber,
            power: 28,
            manaCost: 16,
            description: '16 Mana • Stuns foe',
            effect: _MoveEffect.stun,
          ),
          _BattleMove(
            name: 'Firewall Patch',
            type: _BattleType.cyber,
            power: 20,
            manaCost: 10,
            description: '10 Mana • Heal + Shield',
            effect: _MoveEffect.shield,
          ),
        ],
      'priest' => const [
          _BattleMove(
            name: 'Sacred Smite',
            type: _BattleType.holy,
            power: 18,
            manaCost: 0,
            description: '0 Mana • Holy hit',
          ),
          _BattleMove(
            name: 'Divine Judgment',
            type: _BattleType.holy,
            power: 38,
            manaCost: 14,
            description: '14 Mana • Super vs Evil',
            effect: _MoveEffect.pierce,
          ),
          _BattleMove(
            name: 'Sanctuary Heal',
            type: _BattleType.holy,
            power: 28,
            manaCost: 12,
            description: '12 Mana • Party Heal',
            effect: _MoveEffect.healParty,
          ),
          _BattleMove(
            name: 'Purifying Seal',
            type: _BattleType.holy,
            power: 28,
            manaCost: 14,
            description: '14 Mana • Weakens foe',
            effect: _MoveEffect.weaken,
          ),
        ],
      'royalty' => const [
          _BattleMove(
            name: 'Sovereign Slash',
            type: _BattleType.royal,
            power: 19,
            manaCost: 0,
            description: '0 Mana • Royal blade',
          ),
          _BattleMove(
            name: 'Royal Command',
            type: _BattleType.royal,
            power: 32,
            manaCost: 12,
            description: '12 Mana • Weakens foe',
            effect: _MoveEffect.weaken,
          ),
          _BattleMove(
            name: 'Imperial Decree',
            type: _BattleType.royal,
            power: 42,
            manaCost: 18,
            description: '18 Mana • Heavy + Shield',
            effect: _MoveEffect.shield,
          ),
          _BattleMove(
            name: 'Noble Rally',
            type: _BattleType.royal,
            power: 20,
            manaCost: 10,
            description: '10 Mana • Heals Party',
            effect: _MoveEffect.healParty,
          ),
        ],
      _ => const [
          _BattleMove(
            name: 'Street Combo',
            type: _BattleType.brawl,
            power: 19,
            manaCost: 0,
            description: '0 Mana • Fast strike',
          ),
          _BattleMove(
            name: 'Survival Instinct',
            type: _BattleType.brawl,
            power: 26,
            manaCost: 10,
            description: '10 Mana • Evade next',
            effect: _MoveEffect.evade,
          ),
          _BattleMove(
            name: 'Desperate Finisher',
            type: _BattleType.brawl,
            power: 36,
            manaCost: 16,
            description: '16 Mana • Huge low-HP DMG',
            effect: _MoveEffect.desperate,
          ),
          _BattleMove(
            name: 'Second Wind',
            type: _BattleType.brawl,
            power: 22,
            manaCost: 8,
            description: '8 Mana • Heal +22 HP',
            effect: _MoveEffect.healSelf,
          ),
        ],
    };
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
        type: _BattleType.arcane,
        icon: Icons.auto_fix_high_rounded,
        accentColor: AppTheme.accentLavender,
        maxHp: 85 + tierBonus,
        hp: 85 + tierBonus,
        maxMana: 80,
        mana: 80,
        isPlayer: false,
        moves: const [
          _BattleMove(
            name: 'Mana Bolt',
            type: _BattleType.arcane,
            power: 18,
            manaCost: 0,
            description: '0 Mana • Basic spell',
          ),
          _BattleMove(
            name: 'Arcane Nova',
            type: _BattleType.arcane,
            power: 36,
            manaCost: 15,
            description: '15 Mana • Heavy blast',
          ),
          _BattleMove(
            name: 'Frost Bind',
            type: _BattleType.arcane,
            power: 24,
            manaCost: 14,
            description: '14 Mana • Stuns foe',
            effect: _MoveEffect.stun,
          ),
          _BattleMove(
            name: 'Aether Mend',
            type: _BattleType.holy,
            power: 22,
            manaCost: 12,
            description: '12 Mana • Heals Party',
            effect: _MoveEffect.healParty,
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
        type: _BattleType.steel,
        icon: Icons.shield_rounded,
        accentColor: const Color(0xFFFFD166),
        maxHp: 115 + tierBonus,
        hp: 115 + tierBonus,
        maxMana: 60,
        mana: 60,
        isPlayer: false,
        moves: const [
          _BattleMove(
            name: 'Shield Bash',
            type: _BattleType.steel,
            power: 18,
            manaCost: 0,
            description: '0 Mana • Solid hit',
          ),
          _BattleMove(
            name: 'Valor Cleave',
            type: _BattleType.royal,
            power: 32,
            manaCost: 12,
            description: '12 Mana • Strong slash',
          ),
          _BattleMove(
            name: 'Iron Taunt',
            type: _BattleType.steel,
            power: 22,
            manaCost: 10,
            description: '10 Mana • Weakens foe',
            effect: _MoveEffect.weaken,
          ),
          _BattleMove(
            name: 'Aegis Guard',
            type: _BattleType.steel,
            power: 20,
            manaCost: 10,
            description: '10 Mana • Heal + Shield',
            effect: _MoveEffect.shield,
          ),
        ],
      );
    }

    return _BattleFighter(
      name: memberName,
      roleLabel: 'Shadow Striker',
      type: _BattleType.shadow,
      icon: Icons.sports_martial_arts_rounded,
      accentColor: const Color(0xFF5CF2C7),
      maxHp: 95 + tierBonus,
      hp: 95 + tierBonus,
      maxMana: 70,
      mana: 70,
      isPlayer: false,
      moves: const [
        _BattleMove(
          name: 'Shadow Strike',
          type: _BattleType.shadow,
          power: 20,
          manaCost: 0,
          description: '0 Mana • Swift hit',
        ),
        _BattleMove(
          name: 'Venom Fang',
          type: _BattleType.shadow,
          power: 26,
          manaCost: 10,
          description: '10 Mana • Weakens foe',
          effect: _MoveEffect.weaken,
        ),
        _BattleMove(
          name: 'Smoke Veil',
          type: _BattleType.shadow,
          power: 22,
          manaCost: 10,
          description: '10 Mana • Evade next',
          effect: _MoveEffect.evade,
        ),
        _BattleMove(
          name: 'Assassinate',
          type: _BattleType.shadow,
          power: 38,
          manaCost: 16,
          description: '16 Mana • Armor Pierce',
          effect: _MoveEffect.pierce,
        ),
      ],
    );
  }

  /// Picks 2 distinct monsters from the tier's pool + the tier's Boss,
  /// with a 10% chance per stage for a MEGA Evolution encounter!
  List<_StageEnemy> _generateStagesForTier(DungeonTier tier) {
    final List<_StageEnemy> pool = _monsterPoolForTier(tier);
    final _StageEnemy boss = _bossForTier(tier);
    final List<_StageEnemy> shuffled = List<_StageEnemy>.of(pool)
      ..shuffle(_random);

    final List<_StageEnemy> chosen = [
      shuffled[0],
      shuffled[1],
      boss,
    ];

    return chosen.map((enemy) {
      // 10% chance to encounter a MEGA Evolution enemy!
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
            type: _BattleType.beast,
            icon: Icons.water_drop_rounded,
            maxHp: 40,
            attack: 7,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Sewer Rat',
            type: _BattleType.beast,
            icon: Icons.pest_control_rodent_rounded,
            maxHp: 50,
            attack: 9,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Spore Bat',
            type: _BattleType.shadow,
            icon: Icons.flutter_dash_rounded,
            maxHp: 46,
            attack: 8,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Moss Beetle',
            type: _BattleType.steel,
            icon: Icons.bug_report_rounded,
            maxHp: 54,
            attack: 8,
            isBoss: false,
          ),
        ],
      DungeonTier.eRank => const [
          _StageEnemy(
            name: 'Shadow Goblin',
            type: _BattleType.shadow,
            icon: Icons.dark_mode_rounded,
            maxHp: 58,
            attack: 10,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Bone Archer',
            type: _BattleType.undead,
            icon: Icons.gps_fixed_rounded,
            maxHp: 68,
            attack: 12,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Crypt Wisp',
            type: _BattleType.arcane,
            icon: Icons.flare_rounded,
            maxHp: 62,
            attack: 11,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Ghoul Stalker',
            type: _BattleType.undead,
            icon: Icons.coronavirus_rounded,
            maxHp: 72,
            attack: 12,
            isBoss: false,
          ),
        ],
      DungeonTier.dRank => const [
          _StageEnemy(
            name: 'Goblin Raider',
            type: _BattleType.beast,
            icon: Icons.sports_kabaddi_rounded,
            maxHp: 72,
            attack: 12,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Goblin Shaman',
            type: _BattleType.arcane,
            icon: Icons.auto_awesome_rounded,
            maxHp: 84,
            attack: 14,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Iron Warg',
            type: _BattleType.steel,
            icon: Icons.pets_rounded,
            maxHp: 88,
            attack: 14,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Trap Sapper',
            type: _BattleType.shadow,
            icon: Icons.local_fire_department_rounded,
            maxHp: 78,
            attack: 15,
            isBoss: false,
          ),
        ],
      DungeonTier.cRank => const [
          _StageEnemy(
            name: 'Cursed Hound',
            type: _BattleType.shadow,
            icon: Icons.pets_rounded,
            maxHp: 88,
            attack: 14,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Phantom Knight',
            type: _BattleType.undead,
            icon: Icons.shield_rounded,
            maxHp: 108,
            attack: 17,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Hex Warlock',
            type: _BattleType.psychic,
            icon: Icons.visibility_rounded,
            maxHp: 96,
            attack: 17,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Abyssal Mimic',
            type: _BattleType.voidType,
            icon: Icons.inventory_2_rounded,
            maxHp: 104,
            attack: 16,
            isBoss: false,
          ),
        ],
      DungeonTier.bRank => const [
          _StageEnemy(
            name: 'Crimson Gargoyle',
            type: _BattleType.steel,
            icon: Icons.air_rounded,
            maxHp: 112,
            attack: 17,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Vampire Duelist',
            type: _BattleType.shadow,
            icon: Icons.bloodtype_rounded,
            maxHp: 130,
            attack: 20,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Scarlet Mage',
            type: _BattleType.arcane,
            icon: Icons.whatshot_rounded,
            maxHp: 120,
            attack: 21,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Blood Chimera',
            type: _BattleType.beast,
            icon: Icons.cruelty_free_rounded,
            maxHp: 138,
            attack: 19,
            isBoss: false,
          ),
        ],
      DungeonTier.aRank => const [
          _StageEnemy(
            name: 'Obsidian Sentinel',
            type: _BattleType.steel,
            icon: Icons.fort_rounded,
            maxHp: 138,
            attack: 20,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Soul Weaver',
            type: _BattleType.psychic,
            icon: Icons.visibility_rounded,
            maxHp: 158,
            attack: 23,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Dread Paladin',
            type: _BattleType.undead,
            icon: Icons.gavel_rounded,
            maxHp: 165,
            attack: 22,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Rift Serpent',
            type: _BattleType.voidType,
            icon: Icons.waves_rounded,
            maxHp: 150,
            attack: 24,
            isBoss: false,
          ),
        ],
      DungeonTier.sRank => const [
          _StageEnemy(
            name: 'Void Stalker',
            type: _BattleType.voidType,
            icon: Icons.blur_on_rounded,
            maxHp: 165,
            attack: 23,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Astral Golem',
            type: _BattleType.arcane,
            icon: Icons.hub_rounded,
            maxHp: 195,
            attack: 26,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Chaos Valkyrie',
            type: _BattleType.shadow,
            icon: Icons.flash_on_rounded,
            maxHp: 180,
            attack: 27,
            isBoss: false,
          ),
        ],
      DungeonTier.ssRank => const [
          _StageEnemy(
            name: 'Starfall Titan',
            type: _BattleType.steel,
            icon: Icons.public_rounded,
            maxHp: 205,
            attack: 27,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Nebula Reaper',
            type: _BattleType.shadow,
            icon: Icons.cyclone_rounded,
            maxHp: 235,
            attack: 30,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Supernova Djinn',
            type: _BattleType.arcane,
            icon: Icons.wb_sunny_rounded,
            maxHp: 220,
            attack: 31,
            isBoss: false,
          ),
        ],
      DungeonTier.sssRank => const [
          _StageEnemy(
            name: 'Sovereign Vanguard',
            type: _BattleType.steel,
            icon: Icons.military_tech_rounded,
            maxHp: 245,
            attack: 31,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Celestial Executioner',
            type: _BattleType.arcane,
            icon: Icons.flash_on_rounded,
            maxHp: 285,
            attack: 34,
            isBoss: false,
          ),
          _StageEnemy(
            name: 'Chronos Behemoth',
            type: _BattleType.psychic,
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
          type: _BattleType.beast,
          icon: Icons.workspace_premium_rounded,
          maxHp: 75,
          attack: 12,
          isBoss: true,
        ),
      DungeonTier.eRank => const _StageEnemy(
          name: 'Crypt Lord (BOSS)',
          type: _BattleType.undead,
          icon: Icons.dangerous_rounded,
          maxHp: 100,
          attack: 15,
          isBoss: true,
        ),
      DungeonTier.dRank => const _StageEnemy(
          name: 'Hobgoblin Chief (BOSS)',
          type: _BattleType.steel,
          icon: Icons.gavel_rounded,
          maxHp: 120,
          attack: 17,
          isBoss: true,
        ),
      DungeonTier.cRank => const _StageEnemy(
          name: 'Abyssal Warden (BOSS)',
          type: _BattleType.voidType,
          icon: Icons.security_rounded,
          maxHp: 145,
          attack: 20,
          isBoss: true,
        ),
      DungeonTier.bRank => const _StageEnemy(
          name: 'Blood Knight (BOSS)',
          type: _BattleType.undead,
          icon: Icons.whatshot_rounded,
          maxHp: 175,
          attack: 24,
          isBoss: true,
        ),
      DungeonTier.aRank => const _StageEnemy(
          name: 'Dread Lich (BOSS)',
          type: _BattleType.undead,
          icon: Icons.psychology_rounded,
          maxHp: 215,
          attack: 27,
          isBoss: true,
        ),
      DungeonTier.sRank => const _StageEnemy(
          name: 'Void Wyrm (BOSS)',
          type: _BattleType.voidType,
          icon: Icons.local_fire_department_rounded,
          maxHp: 255,
          attack: 31,
          isBoss: true,
        ),
      DungeonTier.ssRank => const _StageEnemy(
          name: 'Eclipse Leviathan (BOSS)',
          type: _BattleType.voidType,
          icon: Icons.tsunami_rounded,
          maxHp: 310,
          attack: 35,
          isBoss: true,
        ),
      DungeonTier.sssRank => const _StageEnemy(
          name: 'Abyss Monarch (FINAL BOSS)',
          type: _BattleType.voidType,
          icon: Icons.workspace_premium_rounded,
          maxHp: 380,
          attack: 39,
          isBoss: true,
        ),
    };
  }

  void _syncMainStats() {
    widget.onStatsChanged?.call(_playerFighter.hp, _playerFighter.mana);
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
    final int cashEarned = baseReward + megaBonus;
    final int finalHp = _playerFighter.hp.clamp(0, 100);
    final int finalMana = _playerFighter.mana.clamp(0, 100);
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
      ),
    );
  }

  int _effectiveManaCost(_BattleMove move, _BattleFighter fighter) {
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

  Future<void> _useMove(_BattleMove move) async {
    if (_isAnimating) return;
    final _BattleFighter fighter = _activeFighter;
    final int cost = _effectiveManaCost(move, fighter);
    if (fighter.mana < cost) return;

    setState(() {
      _isAnimating = true;
      _commandView = _CommandView.root;
      fighter.mana = (fighter.mana - cost).clamp(0, fighter.maxMana);
      if (fighter.isPlayer) _manaSpent += cost;
    });

    final List<String> logLines = [];

    // Pure heal / support moves
    if (move.effect == _MoveEffect.healSelf) {
      final int heal = move.power + (widget.playerIntelligence ~/ 10);
      setState(() {
        fighter.hp = (fighter.hp + heal).clamp(1, fighter.maxHp);
        fighter.shielded = true;
        _battleLog =
            '${fighter.name} used ${move.name}! Recovered +$heal HP & raised a Shield!';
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

    if (move.effect == _MoveEffect.healParty) {
      final int heal = move.power;
      setState(() {
        for (final _BattleFighter ally in _party) {
          if (!ally.isFainted) {
            ally.hp = (ally.hp + heal).clamp(1, ally.maxHp);
          }
        }
        _battleLog =
            '${fighter.name} used ${move.name}! Active party recovered +$heal HP!';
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

    // Offensive move calculation
    double dmg = move.power.toDouble() +
        (fighter.isPlayer
            ? (widget.playerSkills * 0.22) +
                (widget.playerIntelligence * 0.12) +
                widget.academyCombatBonus
            : (widget.tier.index * 3.5) + 8) +
        _random.nextInt(8);

    if (move.effect == _MoveEffect.desperate &&
        fighter.hp < fighter.maxHp * 0.5) {
      dmg *= 1.5;
      logLines.add('Desperate power surges!');
    }

    if (fighter.isPlayer && _isArcaneTrait && cost > 0) {
      dmg *= 1.2;
    }

    final bool superEffective =
        move.type.isSuperEffectiveAgainst(_currentEnemy.type);
    if (superEffective) {
      dmg *= 1.4;
    }

    final double critChance =
        (fighter.isPlayer && _isCritTrait) ? 0.30 : 0.12;
    final bool isCrit = _random.nextDouble() < critChance;
    if (isCrit) {
      dmg *= 1.45;
    }

    final int finalDmg = dmg.round().clamp(8, 240);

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
      if (move.effect == _MoveEffect.stun && _random.nextDouble() < 0.65) {
        _enemyStunned = true;
      }
      if (move.effect == _MoveEffect.weaken) {
        _enemyWeakened = true;
      }
      if (move.effect == _MoveEffect.shield) {
        fighter.shielded = true;
        fighter.hp = (fighter.hp + 10).clamp(1, fighter.maxHp);
      }
      if (move.effect == _MoveEffect.evade) {
        fighter.evading = true;
      }
      if (move.effect == _MoveEffect.stun && _enemyStunned) {
        msg.write(' ${_currentEnemy.name} is STUNNED!');
      } else if (move.effect == _MoveEffect.weaken) {
        msg.write(' Enemy ATK lowered!');
      } else if (move.effect == _MoveEffect.evade) {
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
          isCrit || superEffective ? const Color(0xFFFFD166) : move.type.color,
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
    final _BattleFighter fighter = _activeFighter;
    const int manaGain = 14;
    final int hpGain = fighter.isPlayer && _isResilienceTrait ? 10 : 6;
    setState(() {
      _isAnimating = true;
      _commandView = _CommandView.root;
      fighter.shielded = true;
      fighter.mana = (fighter.mana + manaGain).clamp(0, fighter.maxMana);
      fighter.hp = (fighter.hp + hpGain).clamp(1, fighter.maxHp);
      _battleLog =
          '${fighter.name} focused & guarded! (+$hpGain HP, +$manaGain Mana, 50% DMG reduction)';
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
    setState(() {
      _isAnimating = true;
      _commandView = _CommandView.root;
    });

    // Escape chance: harder against Bosses and MEGA Evolutions
    final double baseChance = _currentEnemy.isMega
        ? 0.30
        : _currentEnemy.isBoss
            ? 0.45
            : 0.65;
    final double skillBonus = (widget.playerSkills / 100.0) * 0.15;
    final double escapeChance = (baseChance + skillBonus).clamp(0.25, 0.85);

    if (_random.nextDouble() < escapeChance) {
      setState(() {
        _battleLog = 'Got away safely from ${_currentEnemy.name}!';
      });
      await Future<void>.delayed(const Duration(milliseconds: 420));
      if (!mounted) return;
      _finishRaid(cleared: false, retreated: true);
    } else {
      final String failMsg =
          'Couldn\'t escape! ${_currentEnemy.name} blocked your path and strikes instantly!';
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
        _battleLog = 'Go, $incomingName! Enter the battle!';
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
        final int stageHeal = _isResilienceTrait ? 10 : 6;
        for (final _BattleFighter ally in _party) {
          if (!ally.isFainted) {
            ally.hp = (ally.hp + stageHeal).clamp(1, ally.maxHp);
            ally.mana = (ally.mana + 8).clamp(0, ally.maxMana);
          }
        }
        final String intro = _currentEnemy.isMega
            ? '⚡ MEGA EVOLUTION! A ferocious ${_currentEnemy.name} appeared!'
            : 'A wild ${_currentEnemy.name} appeared!';
        _battleLog = '$hitText\nStage cleared! (+$stageHeal HP, +8 Mana)\n$intro';
      });
      _syncMainStats();
    } else {
      _finishRaid(cleared: true, retreated: false);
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
      setState(() {
        target.evading = false;
      });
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
            '$playerActionLog\n${_currentEnemy.name} dealt $damage DMG — ${target.name} fainted! Choose your next fighter!';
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

  Widget _typeBadge(_BattleType type) {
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
            childAspectRatio: 2.15,
            children: fighter.moves.map((move) {
              final int cost = _effectiveManaCost(move, fighter);
              final bool canUse =
                  !_isAnimating && !fighter.isFainted && fighter.mana >= cost;
              final bool superEff =
                  move.type.isSuperEffectiveAgainst(_currentEnemy.type) &&
                      move.effect != _MoveEffect.healSelf &&
                      move.effect != _MoveEffect.healParty;
              return InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: canUse ? () => _useMove(move) : null,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: canUse
                        ? move.type.color.withValues(alpha: 0.14)
                        : AppTheme.deepNight.withValues(alpha: 0.45),
                    border: Border.all(
                      color: canUse
                          ? move.type.color.withValues(alpha: 0.65)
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
                        '${move.type.label} • ${cost == 0 ? '0 MP' : '$cost MP'}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: canUse
                              ? move.type.color
                              : AppTheme.mutedText.withValues(alpha: 0.6),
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

    // Classic Pokémon 2x2 Root Command Menu
    return GridView.count(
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color tierColor =
        _currentEnemy.isMega ? const Color(0xFFFF6EC7) : widget.tier.color;
    final _BattleFighter active = _activeFighter;

    return PopScope(
      canPop: false,
      child: AlertDialog(
        backgroundColor: AppTheme.midnightIndigo,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(
            color: tierColor.withValues(alpha: _currentEnemy.isMega ? 0.9 : 0.65),
            width: _currentEnemy.isMega ? 1.8 : 1.0,
          ),
        ),
        titlePadding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
        contentPadding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
        title: Row(
          children: [
            Icon(
              _currentEnemy.isMega
                  ? Icons.auto_awesome_rounded
                  : Icons.local_fire_department_rounded,
              color: tierColor,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                AppStrings.t(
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
          width: 340,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Pokémon-style Animated Battle Arena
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
                      // Enemy Row (Top-Right)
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
                          // Animated Enemy Sprite + Floating Damage Popup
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

                      // Active Fighter Row (Bottom-Left)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Animated Player / Ally Sprite + Floating Popup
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

                // Classic Battle Dialogue Box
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

                // Command Menu (FIGHT / PARTY / GUARD / RUN)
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
      onTap: enabled ? onTap : null,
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
