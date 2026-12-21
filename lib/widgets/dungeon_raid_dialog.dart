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

class _StageEnemy {
  const _StageEnemy({
    required this.name,
    required this.maxHp,
    required this.attack,
    required this.isBoss,
  });

  final String name;
  final int maxHp;
  final int attack;
  final bool isBoss;
}

/// Multi-stage turn-based Dungeon Raid dialog with Normal Attack,
/// Signature Power Attack (Mana), and Royal Team / Guild Party Assist.
class DungeonRaidDialog extends StatefulWidget {
  const DungeonRaidDialog({
    super.key,
    required this.tier,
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

class _DungeonRaidDialogState extends State<DungeonRaidDialog> {
  final Random _random = Random();

  late List<_StageEnemy> _stages;
  int _stageIndex = 0;
  late int _enemyHp;
  late int _hp;
  late int _mana;
  int _manaSpent = 0;
  bool _teamUsedThisStage = false;
  late String _battleLog;

  bool get _hasTeam => widget.teamMembers.isNotEmpty;
  _StageEnemy get _currentEnemy => _stages[_stageIndex];

  @override
  void initState() {
    super.initState();
    _hp = widget.playerHealth.clamp(10, 100);
    _mana = widget.playerMana.clamp(0, 100);
    _stages = _stagesForTier(widget.tier);
    _enemyHp = _stages.first.maxHp;
    _battleLog = _hasTeam
        ? '${widget.teamName} entered ${widget.tier.label} with you! A ${_currentEnemy.name} blocks the path.'
        : 'You entered ${widget.tier.label} solo! A ${_currentEnemy.name} blocks the path.';
  }

  List<_StageEnemy> _stagesForTier(DungeonTier tier) {
    return switch (tier) {
      DungeonTier.fRank => const [
          _StageEnemy(name: 'Cave Slime', maxHp: 35, attack: 6, isBoss: false),
          _StageEnemy(name: 'Sewer Rat', maxHp: 45, attack: 8, isBoss: false),
          _StageEnemy(name: 'King Slime (BOSS)', maxHp: 65, attack: 10, isBoss: true),
        ],
      DungeonTier.eRank => const [
          _StageEnemy(name: 'Shadow Goblin', maxHp: 50, attack: 9, isBoss: false),
          _StageEnemy(name: 'Bone Archer', maxHp: 65, attack: 11, isBoss: false),
          _StageEnemy(name: 'Crypt Lord (BOSS)', maxHp: 90, attack: 14, isBoss: true),
        ],
      DungeonTier.dRank => const [
          _StageEnemy(name: 'Goblin Raider', maxHp: 65, attack: 11, isBoss: false),
          _StageEnemy(name: 'Goblin Shaman', maxHp: 80, attack: 13, isBoss: false),
          _StageEnemy(name: 'Hobgoblin Chief (BOSS)', maxHp: 110, attack: 16, isBoss: true),
        ],
      DungeonTier.cRank => const [
          _StageEnemy(name: 'Cursed Hound', maxHp: 80, attack: 13, isBoss: false),
          _StageEnemy(name: 'Phantom Knight', maxHp: 100, attack: 16, isBoss: false),
          _StageEnemy(name: 'Abyssal Warden (BOSS)', maxHp: 135, attack: 19, isBoss: true),
        ],
      DungeonTier.bRank => const [
          _StageEnemy(name: 'Crimson Gargoyle', maxHp: 100, attack: 16, isBoss: false),
          _StageEnemy(name: 'Vampire Duelist', maxHp: 125, attack: 19, isBoss: false),
          _StageEnemy(name: 'Blood Knight (BOSS)', maxHp: 165, attack: 23, isBoss: true),
        ],
      DungeonTier.aRank => const [
          _StageEnemy(name: 'Obsidian Sentinel', maxHp: 125, attack: 19, isBoss: false),
          _StageEnemy(name: 'Soul Weaver', maxHp: 150, attack: 22, isBoss: false),
          _StageEnemy(name: 'Dread Lich (BOSS)', maxHp: 200, attack: 26, isBoss: true),
        ],
      DungeonTier.sRank => const [
          _StageEnemy(name: 'Void Stalker', maxHp: 150, attack: 22, isBoss: false),
          _StageEnemy(name: 'Astral Golem', maxHp: 185, attack: 25, isBoss: false),
          _StageEnemy(name: 'Void Wyrm (BOSS)', maxHp: 240, attack: 30, isBoss: true),
        ],
      DungeonTier.ssRank => const [
          _StageEnemy(name: 'Starfall Titan', maxHp: 185, attack: 26, isBoss: false),
          _StageEnemy(name: 'Nebula Reaper', maxHp: 220, attack: 29, isBoss: false),
          _StageEnemy(name: 'Eclipse Leviathan (BOSS)', maxHp: 290, attack: 34, isBoss: true),
        ],
      DungeonTier.sssRank => const [
          _StageEnemy(name: 'Sovereign Vanguard', maxHp: 225, attack: 30, isBoss: false),
          _StageEnemy(name: 'Celestial Executioner', maxHp: 270, attack: 33, isBoss: false),
          _StageEnemy(name: 'Abyss Monarch (FINAL BOSS)', maxHp: 350, attack: 38, isBoss: true),
        ],
    };
  }

  void _finishRaid({required bool cleared, required bool retreated}) {
    final int stagesCleared = cleared ? _stages.length : _stageIndex;
    final int cashEarned = cleared
        ? widget.tier.totalReward
        : retreated
            ? ((widget.tier.totalReward * stagesCleared) ~/ (_stages.length * 2))
            : 0;
    final int healthDelta = _hp - widget.playerHealth;

    final String log = cleared
        ? 'Cleared all 3 stages of ${widget.tier.label}${_hasTeam ? ' with ${widget.teamName}' : ''}!'
        : retreated
            ? 'Retreated from ${widget.tier.label} after clearing $stagesCleared/3 stages.'
            : 'Defeated by ${_currentEnemy.name} on Stage ${_stageIndex + 1}/3 of ${widget.tier.label}!';

    widget.onStatsChanged?.call(_hp, _mana);
    Navigator.of(context).pop(
      DungeonRaidResult(
        cleared: cleared,
        retreated: retreated,
        stagesCleared: stagesCleared,
        cashEarned: cashEarned,
        finalHealth: _hp,
        finalMana: _mana,
        healthDelta: healthDelta,
        manaSpent: _manaSpent,
        summaryLog: log,
      ),
    );
  }

  void _syncMainStats() {
    widget.onStatsChanged?.call(_hp, _mana);
  }

  void _advanceOrWin(String hitText) {
    if (_stageIndex < _stages.length - 1) {
      setState(() {
        _stageIndex++;
        _enemyHp = _currentEnemy.maxHp;
        _teamUsedThisStage = false;
        final int heal = _hasTeam ? 8 : 3;
        _hp = (_hp + heal).clamp(1, 100);
        _battleLog =
            '$hitText Stage cleared! (+$heal HP recovery)\nStage ${_stageIndex + 1}/3: ${_currentEnemy.name} appears!';
      });
      _syncMainStats();
    } else {
      _finishRaid(cleared: true, retreated: false);
    }
  }

  void _enemyCounterAttack(String playerActionLog, {bool weakened = false}) {
    final int teamGuardMitigation = _hasTeam ? 4 : 0;
    final int rawAtk =
        _currentEnemy.attack + _random.nextInt(5) - teamGuardMitigation;
    final int damage = (weakened ? (rawAtk * 0.6).round() : rawAtk).clamp(3, 40);

    setState(() {
      _hp = (_hp - damage).clamp(0, 100);
      _battleLog =
          '$playerActionLog\n${_currentEnemy.name} strikes back for $damage DMG!';
    });
    _syncMainStats();

    if (_hp <= 0) {
      _finishRaid(cleared: false, retreated: false);
    }
  }

  void _normalAttack() {
    final int dmg = 16 +
        (widget.playerSkills ~/ 4) +
        (widget.playerIntelligence ~/ 8) +
        widget.academyCombatBonus +
        _random.nextInt(9);

    setState(() => _enemyHp = (_enemyHp - dmg).clamp(0, _currentEnemy.maxHp));
    final String msg = 'Normal Attack dealt $dmg DMG to ${_currentEnemy.name}!';
    if (_enemyHp <= 0) {
      _advanceOrWin(msg);
    } else {
      _enemyCounterAttack(msg);
    }
  }

  void _powerAttack() {
    const int cost = 12;
    if (_mana < cost) return;

    final int dmg = 30 +
        (widget.playerMana ~/ 3) +
        (widget.playerIntelligence ~/ 5) +
        _random.nextInt(14);

    setState(() {
      _mana -= cost;
      _manaSpent += cost;
      _enemyHp = (_enemyHp - dmg).clamp(0, _currentEnemy.maxHp);
    });
    _syncMainStats();
    final String msg =
        '${widget.powerName} blasted ${_currentEnemy.name} for $dmg DMG! (-$cost Mana)';
    if (_enemyHp <= 0) {
      _advanceOrWin(msg);
    } else {
      _enemyCounterAttack(msg, weakened: true);
    }
  }

  void _teamAssist() {
    if (!_hasTeam || _teamUsedThisStage) return;

    final int teamDmg = 26 + (widget.teamMembers.length * 10) + _random.nextInt(12);
    final int teamHeal = 8;

    setState(() {
      _teamUsedThisStage = true;
      _hp = (_hp + teamHeal).clamp(1, 100);
      _enemyHp = (_enemyHp - teamDmg).clamp(0, _currentEnemy.maxHp);
    });
    _syncMainStats();
    final String msg =
        '${widget.teamName} coordinated strike dealt $teamDmg DMG & healed +$teamHeal HP!';
    if (_enemyHp <= 0) {
      _advanceOrWin(msg);
    } else {
      _enemyCounterAttack(msg, weakened: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color tierColor = widget.tier.color;
    return PopScope(
      canPop: false,
      child: AlertDialog(
        backgroundColor: AppTheme.midnightIndigo,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: tierColor.withValues(alpha: 0.65)),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(Icons.local_fire_department_rounded, color: tierColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    AppStrings.t(
                      '${widget.tier.label} • Stage ${_stageIndex + 1}/${_stages.length}',
                    ),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.softWhite,
                    ),
                  ),
                ),
              ],
            ),
            if (_hasTeam) ...[
              const SizedBox(height: 4),
              Text(
                'Team: ${widget.teamName} (${widget.teamMembers.join(', ')})',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFFFD166),
                ),
              ),
            ],
          ],
        ),
        content: SizedBox(
          width: 300,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Enemy card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: AppTheme.deepNight.withValues(alpha: 0.8),
                  border: Border.all(
                    color: _currentEnemy.isBoss
                        ? AppTheme.exitCoral
                        : tierColor.withValues(alpha: 0.45),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            _currentEnemy.name,
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: _currentEnemy.isBoss
                                  ? AppTheme.exitCoral
                                  : AppTheme.softWhite,
                            ),
                          ),
                        ),
                        Text(
                          '$_enemyHp / ${_currentEnemy.maxHp} HP',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.exitCoral,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(5),
                      child: LinearProgressIndicator(
                        value: _enemyHp / _currentEnemy.maxHp,
                        minHeight: 7,
                        backgroundColor: Colors.white12,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppTheme.exitCoral,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              // Player HP & Mana
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Your HP: $_hp/100',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF5CF2C7),
                      ),
                    ),
                  ),
                  Text(
                    'Mana: $_mana/100',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFFF6EC7),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.white.withValues(alpha: 0.05),
                ),
                child: Text(
                  AppStrings.t(_battleLog),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.mutedText,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Combat buttons
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _normalAttack,
                  icon: const Icon(Icons.sports_martial_arts_rounded, size: 18),
                  label: Text(AppStrings.t('Normal Attack (0 Mana)')),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.accentCyan,
                    side: BorderSide(
                      color: AppTheme.accentCyan.withValues(alpha: 0.6),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _mana >= 12 ? _powerAttack : null,
                  icon: Icon(widget.powerIcon, size: 18),
                  label: Text(
                    AppStrings.t(
                      _mana >= 12
                          ? '${widget.powerName} (12 Mana)'
                          : 'Need 12 Mana',
                    ),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: widget.accentColor,
                    foregroundColor: AppTheme.deepNight,
                  ),
                ),
              ),
              if (_hasTeam) ...[
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _teamUsedThisStage ? null : _teamAssist,
                    icon: const Icon(Icons.groups_rounded, size: 18),
                    label: Text(
                      _teamUsedThisStage
                          ? '${widget.teamName} Ready Next Stage'
                          : '${widget.teamName} Strike (+Heal)',
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFFFD166),
                      foregroundColor: AppTheme.deepNight,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => _finishRaid(cleared: false, retreated: true),
            child: const Text(
              'Retreat',
              style: TextStyle(color: AppTheme.mutedText),
            ),
          ),
        ],
      ),
    );
  }
}
