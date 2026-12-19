import 'dart:async';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../models/app_settings.dart';
import '../models/life_choice.dart';
import '../services/save_service.dart';
import '../services/sound_service.dart';
import '../theme/app_theme.dart';
import '../widgets/character_avatar.dart';
import '../widgets/dream_background.dart';
import 'simulation_screen.dart';

class _FamilyMember {
  _FamilyMember({
    required this.name,
    required this.relation,
    required this.gender,
    required this.age,
    required this.bond,
  });

  final String name;
  final String relation;
  final CharacterGender gender;
  int age;
  int bond;
  bool isAlive = true;
  bool talkedThisYear = false;
}

class _LifeLogEntry {
  const _LifeLogEntry({
    required this.age,
    required this.title,
    required this.detail,
    required this.accentColor,
  });

  final int age;
  final String title;
  final String detail;
  final Color accentColor;
}

class _PowerAction {
  const _PowerAction({
    required this.title,
    required this.subtitle,
    required this.minAge,
    required this.manaCost,
    required this.icon,
    required this.healthDelta,
    required this.intelligenceDelta,
    required this.wealthDelta,
    required this.skillsDelta,
    required this.cashDelta,
    required this.logMessage,
  });

  final String title;
  final String subtitle;
  final int minAge;
  final int manaCost;
  final IconData icon;
  final int healthDelta;
  final int intelligenceDelta;
  final int wealthDelta;
  final int skillsDelta;
  final int cashDelta;
  final String logMessage;
}

class _JobRole {
  const _JobRole({
    required this.id,
    required this.title,
    required this.sector,
    required this.minAge,
    required this.yearlySalary,
    required this.shiftPay,
    required this.synergyOriginId,
    required this.schemeTitle,
    required this.schemeSuccessLog,
    required this.schemeFailLog,
    required this.schemeReward,
    required this.icon,
  });

  final String id;
  final String title;
  final String sector;
  final int minAge;
  final int yearlySalary;
  final int shiftPay;
  final String synergyOriginId;
  final String schemeTitle;
  final String schemeSuccessLog;
  final String schemeFailLog;
  final int schemeReward;
  final IconData icon;
}

class _StoreItem {
  const _StoreItem({
    required this.name,
    required this.subtitle,
    required this.price,
    required this.minAge,
    required this.icon,
    required this.healthDelta,
    required this.intelligenceDelta,
    required this.wealthDelta,
    required this.skillsDelta,
    required this.powersDelta,
  });

  final String name;
  final String subtitle;
  final int price;
  final int minAge;
  final IconData icon;
  final int healthDelta;
  final int intelligenceDelta;
  final int wealthDelta;
  final int skillsDelta;
  final int powersDelta;
}

class LifeGameplayScreen extends StatefulWidget {
  const LifeGameplayScreen({
    super.key,
    required this.settings,
    required this.destiny,
    this.savedGame,
  });

  final AppSettings settings;
  final RolledDestiny destiny;
  final GameSaveData? savedGame;

  @override
  State<LifeGameplayScreen> createState() => _LifeGameplayScreenState();
}

class _LifeGameplayScreenState extends State<LifeGameplayScreen> {
  final Random _random = Random();
  final ScrollController _logScrollController = ScrollController();

  late int _age;
  late int _cash;
  late LifeStats _stats;
  late List<_LifeLogEntry> _logs;
  late List<_FamilyMember> _family;
  bool _powerUsedThisYear = false;
  bool _restedThisYear = false;
  bool _parentsDivorced = false;
  int _actionsLeftThisYear = 2;
  _JobRole? _currentJob;

  static const int _maxActionsPerYear = 2;

  LifeOrigin get _origin => widget.destiny.origin;
  UniqueTrait get _trait => widget.destiny.trait;

  @override
  void initState() {
    super.initState();
    final GameSaveData? save = widget.savedGame;
    if (save != null) {
      _age = save.age;
      _cash = save.cash;
      _stats = LifeStats(
        health: save.health,
        intelligence: save.intelligence,
        wealth: save.wealth,
        skills: save.skills,
        powers: save.powers,
      );
      _powerUsedThisYear = save.powerUsedThisYear;
      _restedThisYear = save.restedThisYear;
      _parentsDivorced = save.parentsDivorced;
      _actionsLeftThisYear = save.actionsLeftThisYear;
      _currentJob = save.currentJobId == null
          ? null
          : _availableJobs
              .where((j) => j.id == save.currentJobId)
              .cast<_JobRole?>()
              .firstOrNull;
      _family = save.family.isNotEmpty
          ? save.family.map((m) {
              final member = _FamilyMember(
                name: m.name,
                relation: m.relation,
                gender: m.genderName == 'girl'
                    ? CharacterGender.girl
                    : CharacterGender.boy,
                age: m.age,
                bond: m.bond,
              );
              member.isAlive = m.isAlive;
              member.talkedThisYear = m.talkedThisYear;
              return member;
            }).toList()
          : _generateRandomFamily();
      _logs = save.logs.isNotEmpty
          ? save.logs
              .map(
                (l) => _LifeLogEntry(
                  age: l.age,
                  title: l.title,
                  detail: l.detail,
                  accentColor: Color(l.accentColorValue),
                ),
              )
              .toList()
          : [
              _LifeLogEntry(
                age: _age,
                title: 'Resumed Life',
                detail:
                    'Welcome back, ${widget.destiny.fullName} (${_origin.name}).',
                accentColor: _origin.accentColor,
              ),
            ];
    } else {
      _age = 0;
      _stats = widget.destiny.finalStats;
      _cash = _startingCashForOrigin(_origin.id);
      _family = _generateRandomFamily();
      final String familySummary =
          _family.map((m) => '${m.relation} (${m.name})').join(', ');
      _logs = [
        _LifeLogEntry(
          age: 0,
          title:
              'Born as ${widget.destiny.fullName} (${widget.destiny.gender.label})',
          detail:
              'You opened your eyes as a ${_origin.name} (${_origin.subtitle}). Blessed with ${_trait.name} and a spark of ${_origin.signaturePower.name} (${_stats.powers} Mana).\nFamily: $familySummary.',
          accentColor: _origin.accentColor,
        ),
      ];
      _persistSave();
    }
  }

  void _persistSave() {
    if (_stats.health <= 0) return;
    final List<_LifeLogEntry> recentLogs =
        _logs.length > 60 ? _logs.sublist(_logs.length - 60) : _logs;
    unawaited(
      SaveService.instance.saveGame(
        GameSaveData(
          firstName: widget.destiny.firstName,
          surname: widget.destiny.surname,
          genderName: widget.destiny.gender.name,
          originId: _origin.id,
          traitId: _trait.id,
          age: _age,
          cash: _cash,
          health: _stats.health,
          intelligence: _stats.intelligence,
          wealth: _stats.wealth,
          skills: _stats.skills,
          powers: _stats.powers,
          powerUsedThisYear: _powerUsedThisYear,
          restedThisYear: _restedThisYear,
          parentsDivorced: _parentsDivorced,
          actionsLeftThisYear: _actionsLeftThisYear,
          currentJobId: _currentJob?.id,
          family: _family
              .map(
                (m) => SavedFamilyMember(
                  name: m.name,
                  relation: m.relation,
                  genderName: m.gender.name,
                  age: m.age,
                  bond: m.bond,
                  isAlive: m.isAlive,
                  talkedThisYear: m.talkedThisYear,
                ),
              )
              .toList(),
          logs: recentLogs
              .map(
                (l) => SavedLogEntry(
                  age: l.age,
                  title: l.title,
                  detail: l.detail,
                  accentColorValue: l.accentColor.toARGB32(),
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  List<_FamilyMember> _generateRandomFamily() {
    const List<String> maleNames = [
      'Arthur',
      'Lucas',
      'Mateo',
      'Dante',
      'Kenji',
      'Roman',
      'Victor',
      'Noah',
    ];
    const List<String> femaleNames = [
      'Elena',
      'Clara',
      'Sora',
      'Mina',
      'Isabella',
      'Nadia',
      'Freya',
      'Lina',
    ];

    final String lastName = widget.destiny.surname;
    final List<String> usedFirstNames = [widget.destiny.firstName];

    String pickName(List<String> pool) {
      final List<String> remaining =
          pool.where((n) => !usedFirstNames.contains(n)).toList();
      final String first = remaining.isNotEmpty
          ? remaining[_random.nextInt(remaining.length)]
          : pool[_random.nextInt(pool.length)];
      usedFirstNames.add(first);
      return '$first $lastName';
    }

    final List<_FamilyMember> members = [];

    if (_random.nextInt(100) < 82) {
      members.add(
        _FamilyMember(
          name: pickName(femaleNames),
          relation: 'Mother',
          gender: CharacterGender.girl,
          age: 22 + _random.nextInt(18),
          bond: 65 + _random.nextInt(30),
        ),
      );
    }
    if (_random.nextInt(100) < 75) {
      members.add(
        _FamilyMember(
          name: pickName(maleNames),
          relation: 'Father',
          gender: CharacterGender.boy,
          age: 24 + _random.nextInt(19),
          bond: 55 + _random.nextInt(35),
        ),
      );
    }
    if (_random.nextInt(100) < 48) {
      members.add(
        _FamilyMember(
          name: pickName(maleNames),
          relation: 'Brother',
          gender: CharacterGender.boy,
          age: 1 + _random.nextInt(11),
          bond: 50 + _random.nextInt(35),
        ),
      );
    }
    if (_random.nextInt(100) < 48) {
      members.add(
        _FamilyMember(
          name: pickName(femaleNames),
          relation: 'Sister',
          gender: CharacterGender.girl,
          age: 1 + _random.nextInt(11),
          bond: 50 + _random.nextInt(35),
        ),
      );
    }
    if (_random.nextInt(100) < 45) {
      members.add(
        _FamilyMember(
          name: pickName(maleNames),
          relation: 'Uncle',
          gender: CharacterGender.boy,
          age: 26 + _random.nextInt(22),
          bond: 45 + _random.nextInt(35),
        ),
      );
    }
    if (_random.nextInt(100) < 45) {
      members.add(
        _FamilyMember(
          name: pickName(femaleNames),
          relation: 'Auntie',
          gender: CharacterGender.girl,
          age: 25 + _random.nextInt(22),
          bond: 45 + _random.nextInt(35),
        ),
      );
    }
    if (_random.nextInt(100) < 42) {
      members.add(
        _FamilyMember(
          name: pickName(femaleNames),
          relation: 'Grandma',
          gender: CharacterGender.girl,
          age: 56 + _random.nextInt(18),
          bond: 60 + _random.nextInt(35),
        ),
      );
    }
    if (_random.nextInt(100) < 38) {
      members.add(
        _FamilyMember(
          name: pickName(maleNames),
          relation: 'Grandpa',
          gender: CharacterGender.boy,
          age: 58 + _random.nextInt(18),
          bond: 55 + _random.nextInt(35),
        ),
      );
    }

    // Ensure the player always starts with at least 2 family members
    if (members.length < 2) {
      if (!members.any((m) => m.relation == 'Mother')) {
        members.insert(
          0,
          _FamilyMember(
            name: pickName(femaleNames),
            relation: 'Mother',
            gender: CharacterGender.girl,
            age: 25 + _random.nextInt(12),
            bond: 70 + _random.nextInt(25),
          ),
        );
      }
      if (members.length < 2 && !members.any((m) => m.relation == 'Grandma')) {
        members.add(
          _FamilyMember(
            name: pickName(femaleNames),
            relation: 'Grandma',
            gender: CharacterGender.girl,
            age: 58 + _random.nextInt(14),
            bond: 65 + _random.nextInt(25),
          ),
        );
      }
    }

    return members;
  }

  @override
  void dispose() {
    _logScrollController.dispose();
    super.dispose();
  }

  int _startingCashForOrigin(String id) {
    return switch (id) {
      'royalty' => 6000,
      'hacker' => 900,
      'alien' => 600,
      'priest' => 350,
      'poor' => 100,
      _ => 250,
    };
  }

  String _formatCash(int amount) {
    final String raw = amount.abs().toString();
    final StringBuffer buf = StringBuffer();
    for (int i = 0; i < raw.length; i++) {
      final int fromEnd = raw.length - i;
      if (i > 0 && fromEnd % 3 == 0) {
        buf.write(',');
      }
      buf.write(raw[i]);
    }
    return amount < 0 ? '-\$$buf' : '\$$buf';
  }

  void _playTap([ButtonSoundType type = ButtonSoundType.click]) {
    if (widget.settings.hapticsEnabled) {
      HapticFeedback.selectionClick();
    }
    SoundService.instance.playButton(
      type,
      enabled: widget.settings.soundEnabled,
    );
  }

  void _applyChanges({
    int health = 0,
    int intelligence = 0,
    int wealth = 0,
    int skills = 0,
    int powers = 0,
    int cash = 0,
    required String title,
    required String detail,
    Color? accentColor,
  }) {
    setState(() {
      _stats = LifeStats(
        health: (_stats.health + health).clamp(0, 100),
        intelligence: (_stats.intelligence + intelligence).clamp(0, 100),
        wealth: (_stats.wealth + wealth).clamp(0, 100),
        skills: (_stats.skills + skills).clamp(0, 100),
        powers: (_stats.powers + powers).clamp(0, 100),
      );
      _cash = (_cash + cash).clamp(0, 999999999);
      _logs.add(
        _LifeLogEntry(
          age: _age,
          title: title,
          detail: detail,
          accentColor: accentColor ?? AppTheme.accentCyan,
        ),
      );
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_logScrollController.hasClients) {
        _logScrollController.animateTo(
          _logScrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOut,
        );
      }
    });

    if (_stats.health <= 0) {
      unawaited(SaveService.instance.clearSave());
      _showGameOverDialog();
    } else {
      _persistSave();
    }
  }

  Future<void> _ageUp() async {
    _playTap(ButtonSoundType.primary);
    setState(() {
      _age++;
      _powerUsedThisYear = false;
      _restedThisYear = false;
      _actionsLeftThisYear = _maxActionsPerYear;
      for (final member in _family) {
        if (!member.isAlive) continue;
        member.age++;
        member.talkedThisYear = false;
        // Elderly family members have a small natural chance to pass away
        if (member.age >= 82 && _random.nextInt(100) < 12) {
          member.isAlive = false;
          _logs.add(
            _LifeLogEntry(
              age: _age,
              title: '${member.relation} Passed Away',
              detail:
                  'Your ${member.relation.toLowerCase()}, ${member.name}, passed away peacefully at age ${member.age}.',
              accentColor: AppTheme.exitCoral,
            ),
          );
        }
      }
      final int yearlyAllowance = switch (_origin.id) {
        'royalty' => 1200,
        'hacker' => 300,
        'alien' => 250,
        'priest' => 180,
        'poor' => 80,
        _ => 150,
      };
      final int jobSalary = _currentJob?.yearlySalary ?? 0;
      final int totalIncome = yearlyAllowance + jobSalary;
      _cash += totalIncome;
      // Natural Mana growth & regeneration as you mature
      final int manaRegen = _age < 8 ? 3 : (_age < 18 ? 5 : 7);
      final int ageHealthDrain = _age >= 45 ? -2 : 0;
      _stats = LifeStats(
        health: (_stats.health + ageHealthDrain).clamp(0, 100),
        intelligence: _stats.intelligence,
        wealth: _stats.wealth,
        skills: _stats.skills,
        powers: (_stats.powers + manaRegen).clamp(0, 100),
      );
      final String? milestone = _milestoneMessageForAge(_age);
      final String incomeNote = _currentJob != null
          ? '+${_formatCash(totalIncome)} income (incl. ${_currentJob!.title} salary), +$manaRegen Mana'
          : '+${_formatCash(totalIncome)} yearly income, +$manaRegen Mana';
      _logs.add(
        _LifeLogEntry(
          age: _age,
          title: 'Turned Age $_age',
          detail: milestone != null
              ? '$milestone ($incomeNote)'
              : 'Another year passes in your new life. ($incomeNote)',
          accentColor:
              milestone != null ? AppTheme.accentCyan : AppTheme.accentLavender,
        ),
      );
    });

    if (_stats.health <= 0) {
      unawaited(SaveService.instance.clearSave());
      _showGameOverDialog();
      return;
    }
    _persistSave();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_logScrollController.hasClients) {
        _logScrollController.animateTo(
          _logScrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOut,
        );
      }
    });

    // Rare random encounters start at Age 6+ (~22% chance) with per-event age gates
    if (_age >= 6 && _random.nextInt(100) < 22) {
      await _showRandomLifeEvent();
    }
  }

  Future<void> _showRandomLifeEvent() async {
    final List<_FamilyMember> livingFamily =
        _family.where((m) => m.isAlive).toList();
    final _FamilyMember? mother = livingFamily
        .where((m) => m.relation == 'Mother')
        .cast<_FamilyMember?>()
        .firstOrNull;
    final _FamilyMember? father = livingFamily
        .where((m) => m.relation == 'Father')
        .cast<_FamilyMember?>()
        .firstOrNull;

    final List<String> pool = [];
    if (_age >= 6 && !_parentsDivorced && mother != null && father != null) {
      pool.add('divorce');
    }
    if (_age >= 7 && livingFamily.length >= 2) {
      pool.add('family_fight');
    }
    if (_age >= 10) {
      pool.add('architect_glitch');
      pool.add('sudden_crisis');
    }
    if (_age >= 11) {
      pool.add('stealing');
    }
    if (_age >= 12) {
      pool.add('resurrected_soul');
    }
    if (_age >= 14) {
      pool.add('deadly_ambush');
    }

    if (pool.isEmpty) return;
    final String picked = pool[_random.nextInt(pool.length)];

    switch (picked) {
      case 'divorce':
        await _showDivorceEvent(mother!, father!);
      case 'family_fight':
        final List<_FamilyMember> shuffled = List.of(livingFamily)..shuffle(_random);
        await _showFamilyFightEvent(shuffled[0], shuffled[1]);
      case 'stealing':
        await _showStealingEvent();
      case 'deadly_ambush':
        await _showDeadlyAmbushEvent();
      case 'resurrected_soul':
        await _showResurrectedSoulEvent();
      case 'architect_glitch':
        await _showArchitectGlitchEvent();
      default:
        await _showSuddenCrisisEvent();
    }
  }

  Future<void> _showEventDialog({
    required String title,
    required String description,
    required IconData icon,
    required Color accentColor,
    required List<Widget> Function(BuildContext dialogContext) actionsBuilder,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.midnightIndigo,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: BorderSide(color: accentColor.withValues(alpha: 0.6)),
          ),
          title: Row(
            children: [
              Icon(icon, color: accentColor),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17.5,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.softWhite,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            description,
            style: const TextStyle(
              fontSize: 14,
              color: AppTheme.mutedText,
              height: 1.5,
            ),
          ),
          actions: actionsBuilder(dialogContext),
        );
      },
    );
  }

  Future<void> _showDivorceEvent(_FamilyMember mother, _FamilyMember father) {
    final bool canUsePower = _age >= 10;
    return _showEventDialog(
      title: 'Parents on the Brink of Divorce',
      description:
          '${mother.name} (Mother) and ${father.name} (Father) are in a tearful shouting match and talking about filing for divorce. What do you do?',
      icon: Icons.heart_broken_rounded,
      accentColor: AppTheme.exitCoral,
      actionsBuilder: (dialogContext) => [
        TextButton(
          onPressed: () {
            _playTap();
            Navigator.of(dialogContext).pop();
            setState(() {
              _parentsDivorced = true;
              mother.bond = (mother.bond - 12).clamp(0, 100);
              father.bond = (father.bond - 15).clamp(0, 100);
            });
            _applyChanges(
              health: -4,
              title: 'Parents Divorced',
              detail:
                  'You stayed silent as ${mother.name} and ${father.name} finalized their divorce. The house feels colder now. (-4 Health, Bond dropped)',
              accentColor: AppTheme.exitCoral,
            );
          },
          child: const Text(
            'Stay silent',
            style: TextStyle(color: AppTheme.mutedText),
          ),
        ),
        TextButton(
          onPressed: () {
            _playTap();
            Navigator.of(dialogContext).pop();
            final bool saved = _random.nextBool();
            if (saved) {
              setState(() {
                mother.bond = (mother.bond + 10).clamp(0, 100);
                father.bond = (father.bond + 10).clamp(0, 100);
              });
              _applyChanges(
                intelligence: 2,
                title: 'Saved Parents\' Marriage',
                detail:
                    'Your heartfelt plea reminded ${mother.name} and ${father.name} why they loved each other. They called off the divorce! (+10 Bond with both)',
                accentColor: const Color(0xFF5CF2C7),
              );
            } else {
              setState(() {
                _parentsDivorced = true;
                mother.bond = (mother.bond - 6).clamp(0, 100);
                father.bond = (father.bond - 8).clamp(0, 100);
              });
              _applyChanges(
                health: -3,
                title: 'Parents Divorced',
                detail:
                    'You tried to mediate, but the rift was too deep. ${mother.name} and ${father.name} still went through with the divorce. (-3 Health)',
                accentColor: AppTheme.exitCoral,
              );
            }
          },
          child: const Text(
            'Plead with them',
            style: TextStyle(color: AppTheme.accentCyan),
          ),
        ),
        if (canUsePower)
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: _origin.accentColor,
              foregroundColor: AppTheme.deepNight,
            ),
            onPressed: () {
              _playTap(ButtonSoundType.primary);
              Navigator.of(dialogContext).pop();
              setState(() {
                mother.bond = (mother.bond + 14).clamp(0, 100);
                father.bond = (father.bond + 14).clamp(0, 100);
              });
              _applyChanges(
                health: -5,
                powers: 3,
                title: 'Healed Family with ${_origin.signaturePower.name}',
                detail:
                    'You subtly used ${_origin.signaturePower.name} to dissolve their anger and mend their marriage. (-5 Health, +3 Powers, +14 Bond)',
                accentColor: _origin.accentColor,
              );
            },
            icon: Icon(_origin.signaturePower.icon, size: 17),
            label: Text('Use ${_origin.signaturePower.name}'),
          ),
      ],
    );
  }

  Future<void> _showFamilyFightEvent(_FamilyMember a, _FamilyMember b) {
    final bool canUsePower = _age >= 10;
    return _showEventDialog(
      title: 'Explosive Family Fight',
      description:
          'Your ${a.relation.toLowerCase()} (${a.name}) and ${b.relation.toLowerCase()} (${b.name}) got into a furious fight over money and old grudges!',
      icon: Icons.warning_amber_rounded,
      accentColor: const Color(0xFFFF9F68),
      actionsBuilder: (dialogContext) => [
        TextButton(
          onPressed: () {
            _playTap();
            Navigator.of(dialogContext).pop();
            setState(() {
              a.bond = (a.bond - 10).clamp(0, 100);
              b.bond = (b.bond - 10).clamp(0, 100);
            });
            _applyChanges(
              title: 'Ignored Family Fight',
              detail:
                  'You walked away while ${a.name} and ${b.name} shouted at each other. Tension lingered for months. (-10 Bond with both)',
              accentColor: AppTheme.mutedText,
            );
          },
          child: const Text(
            'Stay out of it',
            style: TextStyle(color: AppTheme.mutedText),
          ),
        ),
        TextButton(
          onPressed: () {
            _playTap();
            Navigator.of(dialogContext).pop();
            setState(() {
              a.bond = (a.bond + 7).clamp(0, 100);
              b.bond = (b.bond + 7).clamp(0, 100);
            });
            _applyChanges(
              health: -4,
              skills: 2,
              title: 'Broke Up Family Fight',
              detail:
                  'You stepped between ${a.name} and ${b.name} and calmed them down before fists flew. (-4 Health, +2 Skills, +7 Bond)',
              accentColor: AppTheme.accentCyan,
            );
          },
          child: const Text(
            'Break it up',
            style: TextStyle(color: AppTheme.accentCyan),
          ),
        ),
        if (canUsePower)
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: _origin.accentColor,
              foregroundColor: AppTheme.deepNight,
            ),
            onPressed: () {
              _playTap(ButtonSoundType.primary);
              Navigator.of(dialogContext).pop();
              setState(() {
                a.bond = (a.bond + 10).clamp(0, 100);
                b.bond = (b.bond + 10).clamp(0, 100);
              });
              _applyChanges(
                health: -4,
                powers: 3,
                title: 'Stopped Fight with ${_origin.signaturePower.name}',
                detail:
                    'You intervened with ${_origin.signaturePower.name}, ending the brawl in seconds. (-4 Health, +3 Powers, +10 Bond)',
                accentColor: _origin.accentColor,
              );
            },
            icon: Icon(_origin.signaturePower.icon, size: 17),
            label: Text('Use ${_origin.signaturePower.name}'),
          ),
      ],
    );
  }

  Future<void> _showStealingEvent() {
    return _showEventDialog(
      title: 'Temptation to Steal',
      description:
          'You spot an unlocked courier case overflowing with cash and a luxury watch in an empty hallway. Nobody is looking.',
      icon: Icons.masks_rounded,
      accentColor: const Color(0xFFFFD166),
      actionsBuilder: (dialogContext) => [
        TextButton(
          onPressed: () {
            _playTap();
            Navigator.of(dialogContext).pop();
            _applyChanges(
              intelligence: 2,
              health: 1,
              title: 'Resisted Stealing',
              detail:
                  'You walked past the case cleanly without risking your future. (+2 Intelligence, +1 Health)',
              accentColor: AppTheme.accentCyan,
            );
          },
          child: const Text(
            'Walk away',
            style: TextStyle(color: AppTheme.mutedText),
          ),
        ),
        TextButton(
          onPressed: () {
            _playTap();
            Navigator.of(dialogContext).pop();
            final bool success = _random.nextInt(100) < (35 + _stats.skills ~/ 2);
            if (success) {
              _applyChanges(
                cash: 650,
                skills: 3,
                wealth: 2,
                title: 'Pulled Off a Theft',
                detail:
                    'You snatched the valuables and slipped into the crowd undetected! (+\$650, +3 Skills)',
                accentColor: const Color(0xFFFFD166),
              );
            } else {
              _applyChanges(
                cash: -350,
                health: -10,
                title: 'Caught Stealing!',
                detail:
                    'Security tackled you at the exit! You were fined \$350 and bruised badly. (-\$350, -10 Health)',
                accentColor: AppTheme.exitCoral,
              );
            }
          },
          child: const Text(
            'Steal it (Risky)',
            style: TextStyle(color: Color(0xFFFFD166)),
          ),
        ),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: _origin.accentColor,
            foregroundColor: AppTheme.deepNight,
          ),
          onPressed: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(dialogContext).pop();
            final bool success =
                _random.nextInt(100) < (50 + _stats.powers ~/ 2);
            if (success) {
              _applyChanges(
                cash: 750,
                health: -4,
                powers: 3,
                wealth: 2,
                title: 'Heist with ${_origin.signaturePower.name}',
                detail:
                    'You used ${_origin.signaturePower.name} to bypass cameras and guards, escaping with \$750! (-4 Health, +\$750, +3 Powers)',
                accentColor: _origin.accentColor,
              );
            } else {
              _applyChanges(
                cash: -400,
                health: -12,
                title: 'Power Heist Backfired!',
                detail:
                    'A silent alarm tripped before you could escape! You paid \$400 in fines and took a beating. (-\$400, -12 Health)',
                accentColor: AppTheme.exitCoral,
              );
            }
          },
          icon: Icon(_origin.signaturePower.icon, size: 17),
          label: Text('Use ${_origin.signaturePower.name}'),
        ),
      ],
    );
  }

  Future<void> _showDeadlyAmbushEvent() {
    return _showEventDialog(
      title: 'Deadly Alley Ambush',
      description:
          'A ruthless armed attacker corners you in a dark alley demanding everything you own — and raises a blade to kill you!',
      icon: Icons.dangerous_rounded,
      accentColor: AppTheme.exitCoral,
      actionsBuilder: (dialogContext) => [
        TextButton(
          onPressed: () {
            _playTap();
            Navigator.of(dialogContext).pop();
            _applyChanges(
              cash: -250,
              health: -12,
              title: 'Escaped Ambush',
              detail:
                  'You threw your wallet and sprinted away with a deep cut on your shoulder. (-\$250, -12 Health)',
              accentColor: AppTheme.mutedText,
            );
          },
          child: const Text(
            'Flee',
            style: TextStyle(color: AppTheme.mutedText),
          ),
        ),
        TextButton(
          onPressed: () {
            _playTap();
            Navigator.of(dialogContext).pop();
            final bool won = _random.nextInt(100) < (30 + _stats.skills * 0.6);
            if (won) {
              _applyChanges(
                cash: 550,
                health: -9,
                skills: 4,
                title: 'Survived Lethal Fight',
                detail:
                    'In self-defense, you disarmed and fatally struck the attacker before vanishing into the night. (-9 Health, +\$550, +4 Skills)',
                accentColor: const Color(0xFFFF9F68),
              );
            } else {
              _applyChanges(
                health: -24,
                cash: -300,
                title: 'Severely Wounded in Ambush',
                detail:
                    'The attacker overpowered you and left you bleeding in the alley! (-24 Health, -\$300)',
                accentColor: AppTheme.exitCoral,
              );
            }
          },
          child: const Text(
            'Fight to Kill',
            style: TextStyle(color: AppTheme.exitCoral),
          ),
        ),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: _origin.accentColor,
            foregroundColor: AppTheme.deepNight,
          ),
          onPressed: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(dialogContext).pop();
            final bool won = _random.nextInt(100) < (45 + _stats.powers * 0.55);
            if (won) {
              _applyChanges(
                cash: 650,
                health: -6,
                powers: 5,
                title: 'Eliminated Threat with ${_origin.signaturePower.name}',
                detail:
                    'You unleashed ${_origin.signaturePower.name} at full force, neutralizing the attacker instantly. (-6 Health, +5 Powers, +\$650)',
                accentColor: _origin.accentColor,
              );
            } else {
              _applyChanges(
                health: -18,
                powers: 2,
                title: 'Ambush Overwhelmed You',
                detail:
                    'Your power faltered under pressure and the attacker slashed you before fleeing! (-18 Health)',
                accentColor: AppTheme.exitCoral,
              );
            }
          },
          icon: Icon(_origin.signaturePower.icon, size: 17),
          label: Text('Unleash ${_origin.signaturePower.name}'),
        ),
      ],
    );
  }

  Future<void> _showResurrectedSoulEvent() {
    return _showEventDialog(
      title: 'Another Resurrected Soul',
      description:
          'You lock eyes with a stranger in the crowd and feel the exact same mark from the Void! Another resurrected human is secretly living in this city.',
      icon: Icons.auto_awesome_rounded,
      accentColor: AppTheme.accentLavender,
      actionsBuilder: (dialogContext) => [
        TextButton(
          onPressed: () {
            _playTap();
            Navigator.of(dialogContext).pop();
            _applyChanges(
              skills: 2,
              title: 'Avoided Resurrected Stranger',
              detail:
                  'You masked your aura and blended into the crowd before they noticed you. (+2 Skills)',
              accentColor: AppTheme.mutedText,
            );
          },
          child: const Text(
            'Hide your aura',
            style: TextStyle(color: AppTheme.mutedText),
          ),
        ),
        TextButton(
          onPressed: () {
            _playTap();
            Navigator.of(dialogContext).pop();
            _applyChanges(
              health: -3,
              intelligence: 4,
              powers: 4,
              cash: 300,
              title: 'Secret Pact with a Resurrected Soul',
              detail:
                  'You exchanged secrets about the afterlife and shared hidden techniques. (-3 Health, +4 Intelligence, +4 Powers, +\$300)',
              accentColor: AppTheme.accentCyan,
            );
          },
          child: const Text(
            'Form Secret Pact',
            style: TextStyle(color: AppTheme.accentCyan),
          ),
        ),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: _origin.accentColor,
            foregroundColor: AppTheme.deepNight,
          ),
          onPressed: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(dialogContext).pop();
            final bool won = _random.nextInt(100) < (35 + _stats.powers * 0.55);
            if (won) {
              _applyChanges(
                health: -8,
                powers: 8,
                skills: 3,
                title: 'Absorbed Resurrected Energy!',
                detail:
                    'You won a hidden soul duel using ${_origin.signaturePower.name} and absorbed a surge of cosmic power! (-8 Health, +8 Powers, +3 Skills)',
                accentColor: _origin.accentColor,
              );
            } else {
              _applyChanges(
                health: -16,
                powers: 1,
                title: 'Lost Soul Duel',
                detail:
                    'The other resurrected human was far stronger than expected and blasted you back! (-16 Health)',
                accentColor: AppTheme.exitCoral,
              );
            }
          },
          icon: const Icon(Icons.bolt_rounded, size: 17),
          label: const Text('Challenge & Absorb'),
        ),
      ],
    );
  }

  Future<void> _showArchitectGlitchEvent() {
    return _showEventDialog(
      title: 'A Glitch in the Sky',
      description:
          'Time freezes for five seconds. A glowing rift opens above you and whispers a forbidden memory from your life before the accident.',
      icon: Icons.blur_on_rounded,
      accentColor: AppTheme.accentCyan,
      actionsBuilder: (dialogContext) => [
        TextButton(
          onPressed: () {
            _playTap();
            Navigator.of(dialogContext).pop();
            _applyChanges(
              health: 2,
              title: 'Ignored the Void Whisper',
              detail:
                  'You closed your eyes until time resumed, keeping your sanity intact. (+2 Health)',
              accentColor: AppTheme.mutedText,
            );
          },
          child: const Text(
            'Ignore it',
            style: TextStyle(color: AppTheme.mutedText),
          ),
        ),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: AppTheme.accentCyan,
            foregroundColor: AppTheme.deepNight,
          ),
          onPressed: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(dialogContext).pop();
            if (_random.nextInt(100) < 65) {
              _applyChanges(
                health: -4,
                powers: 6,
                intelligence: 4,
                title: 'Touched the Void Rift',
                detail:
                    'Forbidden knowledge flooded your mind before the sky sealed shut! (-4 Health, +6 Powers, +4 Intelligence)',
                accentColor: AppTheme.accentCyan,
              );
            } else {
              _applyChanges(
                health: -12,
                powers: 2,
                title: 'Void Backlash!',
                detail:
                    'The rift snapped violently, scorching your nerves with cosmic static. (-12 Health, +2 Powers)',
                accentColor: AppTheme.exitCoral,
              );
            }
          },
          icon: const Icon(Icons.auto_awesome_rounded, size: 17),
          label: const Text('Reach into Rift'),
        ),
      ],
    );
  }

  Future<void> _showSuddenCrisisEvent() {
    return _showEventDialog(
      title: 'Sudden Crisis',
      description:
          'A reckless driver nearly swerves into you — a chilling echo of the accident that ended your previous life.',
      icon: _origin.signaturePower.icon,
      accentColor: _origin.accentColor,
      actionsBuilder: (dialogContext) => [
        TextButton(
          onPressed: () {
            _playTap();
            Navigator.of(dialogContext).pop();
            _applyChanges(
              health: -5,
              skills: 2,
              title: 'Escaped Traffic Crisis',
              detail:
                  'You dove out of the way with scraped knees, grateful to cheat fate once more. (-5 Health, +2 Skills)',
              accentColor: AppTheme.accentCyan,
            );
          },
          child: const Text(
            'Dive out of the way',
            style: TextStyle(color: AppTheme.mutedText),
          ),
        ),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: _origin.accentColor,
            foregroundColor: AppTheme.deepNight,
          ),
          onPressed: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(dialogContext).pop();
            _applyChanges(
              health: -3,
              powers: 3,
              title: 'Defied Fate with ${_origin.signaturePower.name}',
              detail:
                  'Your ${_origin.signaturePower.name} kicked in at the last millisecond — not even fate can claim you twice! (-3 Health, +3 Powers)',
              accentColor: _origin.accentColor,
            );
          },
          icon: Icon(_origin.signaturePower.icon, size: 17),
          label: Text('React with ${_origin.signaturePower.name}'),
        ),
      ],
    );
  }

  List<_PowerAction> _powerActionsForOrigin() {
    return switch (_origin.id) {
      'alien' => const [
          _PowerAction(
            title: 'Read Minds',
            subtitle: '12 Mana • -3 Health • +4 Intelligence',
            minAge: 8,
            manaCost: 12,
            icon: Icons.psychology_alt_rounded,
            healthDelta: -3,
            intelligenceDelta: 4,
            wealthDelta: 0,
            skillsDelta: 2,
            cashDelta: 0,
            logMessage:
                'You spent 12 Mana on Mind Control to scan nearby thoughts and absorb hidden knowledge. (+4 Intelligence, +2 Skills)',
          ),
          _PowerAction(
            title: 'Erase Suspicion',
            subtitle: '20 Mana • -3 Health • +5 Skills',
            minAge: 14,
            manaCost: 20,
            icon: Icons.visibility_off_rounded,
            healthDelta: -3,
            intelligenceDelta: 2,
            wealthDelta: 0,
            skillsDelta: 5,
            cashDelta: 0,
            logMessage:
                'You spent 20 Mana to wipe a witness\'s memory cleanly, keeping your starborn identity safe. (+5 Skills, +2 Intelligence)',
          ),
          _PowerAction(
            title: 'Influence a Tycoon',
            subtitle: '30 Mana • -4 Health • +\$750 • +3 Wealth',
            minAge: 18,
            manaCost: 30,
            icon: Icons.attach_money_rounded,
            healthDelta: -4,
            intelligenceDelta: 0,
            wealthDelta: 3,
            skillsDelta: 0,
            cashDelta: 750,
            logMessage:
                'Spending 30 Mana on Mind Control, you nudged a wealthy executive to wire you funds. (+\$750, +3 Wealth)',
          ),
        ],
      'hacker' => const [
          _PowerAction(
            title: 'Write Zero-Day Exploit',
            subtitle: '12 Mana • -4 Health • +4 Skills • +2 Intelligence',
            minAge: 8,
            manaCost: 12,
            icon: Icons.code_rounded,
            healthDelta: -4,
            intelligenceDelta: 2,
            wealthDelta: 0,
            skillsDelta: 4,
            cashDelta: 0,
            logMessage:
                'You channeled 12 Mana into forging a custom zero-day exploit. (+4 Skills, +2 Intelligence)',
          ),
          _PowerAction(
            title: 'Infiltrate Research Lab',
            subtitle: '20 Mana • -4 Health • +5 Intelligence • +3 Skills',
            minAge: 14,
            manaCost: 20,
            icon: Icons.science_rounded,
            healthDelta: -4,
            intelligenceDelta: 5,
            wealthDelta: 0,
            skillsDelta: 3,
            cashDelta: 0,
            logMessage:
                'You spent 20 Mana breaching a corporate lab server and downloaded classified research. (+5 Intelligence, +3 Skills)',
          ),
          _PowerAction(
            title: 'Siphon Crypto Vault',
            subtitle: '30 Mana • -5 Health • +\$700 • +3 Wealth',
            minAge: 18,
            manaCost: 30,
            icon: Icons.currency_bitcoin_rounded,
            healthDelta: -5,
            intelligenceDelta: 0,
            wealthDelta: 3,
            skillsDelta: 0,
            cashDelta: 700,
            logMessage:
                'You burned 30 Mana cracking an offshore crypto vault overnight. (+\$700, +3 Wealth)',
          ),
        ],
      'priest' => const [
          _PowerAction(
            title: 'Sacred Healing',
            subtitle: '12 Mana • Costs \$100 • +6 Health',
            minAge: 8,
            manaCost: 12,
            icon: Icons.favorite_rounded,
            healthDelta: 6,
            intelligenceDelta: 0,
            wealthDelta: 0,
            skillsDelta: 1,
            cashDelta: -100,
            logMessage:
                'You spent 12 Mana and a \$100 offering to invoke Divine Blessing and mend your wounds. (+6 Health)',
          ),
          _PowerAction(
            title: 'Sermon of Wisdom',
            subtitle: '20 Mana • -3 Health • +4 Intelligence • +\$250',
            minAge: 14,
            manaCost: 20,
            icon: Icons.menu_book_rounded,
            healthDelta: -3,
            intelligenceDelta: 4,
            wealthDelta: 1,
            skillsDelta: 3,
            cashDelta: 250,
            logMessage:
                'Channeling 20 Mana, your sermon deeply moved the town and brought humble donations. (+4 Intelligence, +\$250)',
          ),
          _PowerAction(
            title: 'Perform Exorcism',
            subtitle: '30 Mana • -5 Health • +\$550 • +4 Skills',
            minAge: 18,
            manaCost: 30,
            icon: Icons.wb_sunny_rounded,
            healthDelta: -5,
            intelligenceDelta: 0,
            wealthDelta: 2,
            skillsDelta: 4,
            cashDelta: 550,
            logMessage:
                'You expended 30 Mana banishing a dark presence with Divine Blessing. (+\$550, +4 Skills)',
          ),
        ],
      'royalty' => const [
          _PowerAction(
            title: 'Summon Grand Tutors',
            subtitle: '12 Mana • Costs \$250 • +5 Intelligence • +3 Skills',
            minAge: 8,
            manaCost: 12,
            icon: Icons.school_rounded,
            healthDelta: -2,
            intelligenceDelta: 5,
            wealthDelta: 0,
            skillsDelta: 3,
            cashDelta: -250,
            logMessage:
                'Using 12 Mana of Royal Command, elite scholars drilled you in statecraft. (-\$250, +5 Intelligence, +3 Skills)',
          ),
          _PowerAction(
            title: 'Decree of Authority',
            subtitle: '20 Mana • -4 Health • +3 Wealth • +\$350',
            minAge: 14,
            manaCost: 20,
            icon: Icons.gavel_rounded,
            healthDelta: -4,
            intelligenceDelta: 0,
            wealthDelta: 3,
            skillsDelta: 3,
            cashDelta: 350,
            logMessage:
                'You spent 20 Mana issuing a commanding decree that forced rival houses to comply. (+3 Wealth, +\$350)',
          ),
          _PowerAction(
            title: 'Collect Royal Tribute',
            subtitle: '30 Mana • -4 Health • +\$950 • +3 Wealth',
            minAge: 18,
            manaCost: 30,
            icon: Icons.workspace_premium_rounded,
            healthDelta: -4,
            intelligenceDelta: 0,
            wealthDelta: 3,
            skillsDelta: 0,
            cashDelta: 950,
            logMessage:
                'You spent 30 Mana exercising Royal Command to collect tribute from noble estates. (+\$950, +3 Wealth)',
          ),
        ],
      _ => const [
          _PowerAction(
            title: 'Endure & Adapt',
            subtitle: '10 Mana • Costs \$50 • +5 Health • +3 Skills',
            minAge: 8,
            manaCost: 10,
            icon: Icons.shield_rounded,
            healthDelta: 5,
            intelligenceDelta: 0,
            wealthDelta: 0,
            skillsDelta: 3,
            cashDelta: -50,
            logMessage:
                'You spent 10 Mana patching yourself up and sharpening your street reflexes. (-\$50, +5 Health, +3 Skills)',
          ),
          _PowerAction(
            title: 'Street Hustle',
            subtitle: '18 Mana • -5 Health • +\$420 • +3 Skills',
            minAge: 14,
            manaCost: 18,
            icon: Icons.local_fire_department_rounded,
            healthDelta: -5,
            intelligenceDelta: 0,
            wealthDelta: 2,
            skillsDelta: 3,
            cashDelta: 420,
            logMessage:
                'Spending 18 Mana on Survival Instinct, you spotted a lucrative street deal. (+\$420, +3 Skills)',
          ),
          _PowerAction(
            title: 'Scavenge Hidden Cache',
            subtitle: '26 Mana • -5 Health • +\$600 • +3 Wealth',
            minAge: 18,
            manaCost: 26,
            icon: Icons.explore_rounded,
            healthDelta: -5,
            intelligenceDelta: 2,
            wealthDelta: 3,
            skillsDelta: 0,
            cashDelta: 600,
            logMessage:
                'Spending 26 Mana on Survival Instinct, you uncovered a forgotten stash of valuables. (+\$600, +3 Wealth)',
          ),
        ],
    };
  }

  static const List<_JobRole> _availableJobs = [
    _JobRole(
      id: 'computer_systems',
      title: 'Computer Systems Analyst',
      sector: 'Tech & Computers',
      minAge: 16,
      yearlySalary: 550,
      shiftPay: 420,
      synergyOriginId: 'hacker',
      schemeTitle: 'Hack Company System & Demand Ransom',
      schemeSuccessLog:
          'You locked down the company servers and demanded an untraceable ransom payout!',
      schemeFailLog:
          'Cybersecurity traced the breach straight to your terminal. You were fired and fined!',
      schemeReward: 1850,
      icon: Icons.computer_rounded,
    ),
    _JobRole(
      id: 'corporate_aide',
      title: 'Corporate Executive Aide',
      sector: 'Finance & Boardroom',
      minAge: 18,
      yearlySalary: 850,
      shiftPay: 600,
      synergyOriginId: 'alien',
      schemeTitle: 'Mind Control Board for Secret Payout',
      schemeSuccessLog:
          'You subtly influenced the executives to sign off on a confidential bonus wired straight to you!',
      schemeFailLog:
          'An internal auditor noticed the unauthorized transfer. You lost your job and paid a heavy fine!',
      schemeReward: 2200,
      icon: Icons.apartment_rounded,
    ),
    _JobRole(
      id: 'sanctuary_director',
      title: 'Sanctuary & Charity Coordinator',
      sector: 'Faith & Community',
      minAge: 16,
      yearlySalary: 450,
      shiftPay: 360,
      synergyOriginId: 'priest',
      schemeTitle: 'Channel Blessing for Grand Donation Drive',
      schemeSuccessLog:
          'Your radiant aura moved wealthy patrons to pour generous offerings into your cause!',
      schemeFailLog:
          'Skeptics questioned your methods and suspended your position pending review.',
      schemeReward: 1450,
      icon: Icons.volunteer_activism_rounded,
    ),
    _JobRole(
      id: 'court_advisor',
      title: 'Royal Court Advisor',
      sector: 'Politics & Nobility',
      minAge: 18,
      yearlySalary: 950,
      shiftPay: 650,
      synergyOriginId: 'royalty',
      schemeTitle: 'Issue Decree for Noble Levy',
      schemeSuccessLog:
          'Backed by commanding authority, rival nobles paid your treasury levy without protest!',
      schemeFailLog:
          'A rival faction exposed your decree and had you dismissed from court with a fine!',
      schemeReward: 2400,
      icon: Icons.account_balance_rounded,
    ),
    _JobRole(
      id: 'underground_broker',
      title: 'Night Courier & Street Broker',
      sector: 'Underground Logistics',
      minAge: 16,
      yearlySalary: 500,
      shiftPay: 400,
      synergyOriginId: 'poor',
      schemeTitle: 'Hijack Rival Syndicate Drop',
      schemeSuccessLog:
          'Your instincts led you to the drop first — you vanished with the entire cash briefcase!',
      schemeFailLog:
          'It was a setup! You took a beating escaping and lost your broker contacts.',
      schemeReward: 1650,
      icon: Icons.local_shipping_rounded,
    ),
  ];

  int _jobSchemeSuccessChance(_JobRole job) {
    final bool hasSynergy = _origin.id == job.synergyOriginId;
    final int base = hasSynergy ? 45 : 15;
    final int statBoost = (_stats.powers * 0.45 + _stats.intelligence * 0.1).round();
    return (base + statBoost).clamp(15, 95);
  }

  String? _milestoneMessageForAge(int age) {
    return switch (age) {
      5 => 'School unlocked! You can now Study Hard in School.',
      6 => 'Store (Vitality Elixir) & Skill Training in Activities are now unlocked!',
      8 => 'Your Signature Power (${_origin.signaturePower.name}) has awakened! Check Powers.',
      10 => 'Dungeon unlocked in Activities! Tactics Club & Ancient Grimoire are also available.',
      12 => 'Secret Power Training in School is now unlocked!',
      14 => 'Tier 2 ${_origin.signaturePower.name} ability & Aether Power Core unlocked!',
      16 => 'Careers & Jobs unlocked in Activities! You can now get a job and use your power at work.',
      18 => 'Adulthood reached! Final ${_origin.signaturePower.name} ability, Executive Jobs & Investment Deeds unlocked!',
      _ => null,
    };
  }

  static const List<_StoreItem> _storeItems = [
    _StoreItem(
      name: 'Vitality Elixir',
      subtitle: '+6 Health',
      price: 450,
      minAge: 6,
      icon: Icons.healing_rounded,
      healthDelta: 6,
      intelligenceDelta: 0,
      wealthDelta: 0,
      skillsDelta: 0,
      powersDelta: 0,
    ),
    _StoreItem(
      name: 'Ancient Grimoire',
      subtitle: '+4 Intelligence • +2 Skills',
      price: 900,
      minAge: 10,
      icon: Icons.auto_stories_rounded,
      healthDelta: 0,
      intelligenceDelta: 4,
      wealthDelta: 0,
      skillsDelta: 2,
      powersDelta: 0,
    ),
    _StoreItem(
      name: 'Aether Power Core',
      subtitle: '+18 Mana (Powers)',
      price: 1200,
      minAge: 10,
      icon: Icons.bolt_rounded,
      healthDelta: 0,
      intelligenceDelta: 0,
      wealthDelta: 0,
      skillsDelta: 0,
      powersDelta: 18,
    ),
    _StoreItem(
      name: 'Rare Investment Deed',
      subtitle: '+5 Wealth',
      price: 2500,
      minAge: 18,
      icon: Icons.diamond_rounded,
      healthDelta: 0,
      intelligenceDelta: 0,
      wealthDelta: 5,
      skillsDelta: 0,
      powersDelta: 0,
    ),
  ];

  void _openSchoolSheet() {
    _playTap();
    final bool hasActions = _actionsLeftThisYear > 0;
    final bool canStudy = _age >= 5 && hasActions && _cash >= 50;
    final bool canClub = _age >= 10 && hasActions && _cash >= 120;
    final bool canTrainPower = _age >= 12 && hasActions && _cash >= 250;

    _showActionSheet(
      title: 'School & Academy',
      subtitle: _age < 5
          ? 'School begins at Age 5 — tap + Age to grow up!'
          : 'Age $_age • Actions left this year: $_actionsLeftThisYear/$_maxActionsPerYear',
      icon: Icons.school_rounded,
      accentColor: AppTheme.accentCyan,
      children: [
        _SheetActionTile(
          icon: Icons.menu_book_rounded,
          color: AppTheme.accentCyan,
          title: 'Study Hard  •  \$50',
          subtitle: !hasActions
              ? 'No actions left this year — tap + Age'
              : _age >= 5 && _cash < 50
                  ? 'Need \$50 for books (-3 Health • +3 Intelligence • +2 Skills)'
                  : '-3 Health • +3 Intelligence • +2 Skills',
          enabled: canStudy,
          lockLabel: _age < 5 ? 'Age 5+' : null,
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            setState(() => _actionsLeftThisYear--);
            _applyChanges(
              cash: -50,
              health: -3,
              intelligence: 3,
              skills: 2,
              title: 'Studied Hard',
              detail:
                  'Paid \$50 for study materials and hit the books hard. (-3 Health, +3 Intelligence, +2 Skills)',
              accentColor: AppTheme.accentCyan,
            );
          },
        ),
        _SheetActionTile(
          icon: Icons.groups_rounded,
          color: AppTheme.accentLavender,
          title: 'Join Tactics & Debate Club  •  \$120',
          subtitle: !hasActions
              ? 'No actions left this year — tap + Age'
              : _age >= 10 && _cash < 120
                  ? 'Need \$120 club dues (-4 Health • +4 Skills • +2 Intelligence)'
                  : '-4 Health • +4 Skills • +2 Intelligence',
          enabled: canClub,
          lockLabel: _age < 10 ? 'Age 10+' : null,
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            setState(() => _actionsLeftThisYear--);
            _applyChanges(
              cash: -120,
              health: -4,
              skills: 4,
              intelligence: 2,
              title: 'Joined Tactics Club',
              detail:
                  'Paid \$120 dues and sharpened your strategy against tough rivals. (-4 Health, +4 Skills, +2 Intelligence)',
              accentColor: AppTheme.accentLavender,
            );
          },
        ),
        _SheetActionTile(
          icon: Icons.bolt_rounded,
          color: _origin.accentColor,
          title: 'Secret Mana Training  •  \$250',
          subtitle: !hasActions
              ? 'No actions left this year — tap + Age'
              : _age >= 12 && _cash < 250
                  ? 'Need \$250 for gear (-5 Health • +12 Mana • +2 Intelligence)'
                  : '-5 Health • +12 Mana • +2 Intelligence',
          enabled: canTrainPower,
          lockLabel: _age < 12 ? 'Age 12+' : null,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            setState(() => _actionsLeftThisYear--);
            _applyChanges(
              cash: -250,
              health: -5,
              powers: 12,
              intelligence: 2,
              title: 'Trained ${_origin.signaturePower.name} Mana',
              detail:
                  'Spent \$250 on training supplies and expanded your Mana pool. (-5 Health, +12 Mana, +2 Intelligence)',
              accentColor: _origin.accentColor,
            );
          },
        ),
      ],
    );
  }

  void _openStoreSheet() {
    _playTap();
    _showActionSheet(
      title: 'Black Market & Store',
      subtitle: _age < 6
          ? 'First items unlock at Age 6 • Balance: ${_formatCash(_cash)}'
          : 'Age $_age • Balance: ${_formatCash(_cash)}',
      icon: Icons.storefront_rounded,
      accentColor: const Color(0xFFFFD166),
      onBack: _openActivitiesSheet,
      children: _storeItems.map((item) {
        final bool meetsAge = _age >= item.minAge;
        final bool canAfford = _cash >= item.price;
        final bool enabled = meetsAge && canAfford;

        return _SheetActionTile(
          icon: item.icon,
          color: enabled ? const Color(0xFFFFD166) : AppTheme.mutedText,
          title: '${item.name}  •  ${_formatCash(item.price)}',
          subtitle: !meetsAge
              ? '${item.subtitle} (Unlocks at Age ${item.minAge})'
              : canAfford
                  ? item.subtitle
                  : '${item.subtitle} (Not enough cash)',
          enabled: enabled,
          lockLabel: meetsAge ? null : 'Age ${item.minAge}+',
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            _applyChanges(
              health: item.healthDelta,
              intelligence: item.intelligenceDelta,
              wealth: item.wealthDelta,
              skills: item.skillsDelta,
              powers: item.powersDelta,
              cash: -item.price,
              title: 'Purchased ${item.name}',
              detail:
                  'Bought ${item.name} for ${_formatCash(item.price)}. (${item.subtitle})',
              accentColor: const Color(0xFFFFD166),
            );
          },
        );
      }).toList(),
    );
  }

  void _openPowersSheet() {
    _playTap();
    final List<_PowerAction> actions = _powerActionsForOrigin();
    _showActionSheet(
      title: '${_origin.signaturePower.name} (${_stats.powers}/100 Mana)',
      subtitle: _age < 8
          ? 'Your power awakens at Age 8 — Mana grows as you age up!'
          : _powerUsedThisYear
              ? 'Power recharging — tap + Age to use again next year.'
              : _origin.signaturePower.description,
      icon: _origin.signaturePower.icon,
      accentColor: _origin.accentColor,
      children: actions.map((action) {
        final bool meetsAge = _age >= action.minAge;
        final bool hasMana = _stats.powers >= action.manaCost;
        final bool canAfford = action.cashDelta >= 0 || _cash >= -action.cashDelta;
        final bool enabled =
            meetsAge && hasMana && !_powerUsedThisYear && canAfford;
        return _SheetActionTile(
          icon: action.icon,
          color: enabled ? _origin.accentColor : AppTheme.mutedText,
          title: action.title,
          subtitle: !meetsAge
              ? '${action.subtitle} (Unlocks at Age ${action.minAge})'
              : !hasMana
                  ? 'Need ${action.manaCost} Mana (You have ${_stats.powers})'
                  : !canAfford
                      ? '${action.subtitle} (Not enough cash)'
                      : action.subtitle,
          enabled: enabled,
          lockLabel: meetsAge ? null : 'Age ${action.minAge}+',
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            setState(() => _powerUsedThisYear = true);
            _applyChanges(
              health: action.healthDelta,
              intelligence: action.intelligenceDelta,
              wealth: action.wealthDelta,
              skills: action.skillsDelta,
              powers: -action.manaCost,
              cash: action.cashDelta,
              title: '${_origin.signaturePower.name}: ${action.title}',
              detail: action.logMessage,
              accentColor: _origin.accentColor,
            );
          },
        );
      }).toList(),
    );
  }

  void _openActivitiesSheet() {
    _playTap();
    final bool hasActions = _actionsLeftThisYear > 0;
    final bool canRest = !_restedThisYear && hasActions && _cash >= 40;
    final bool canTrain = _age >= 6 && hasActions && _cash >= 80;
    final bool canDungeon = _age >= 10 && hasActions && _cash >= 100;
    final bool canContract = _age >= 18 && hasActions && _cash >= 200;

    _showActionSheet(
      title: 'Activities & Life',
      subtitle:
          'Age $_age • Actions left this year: $_actionsLeftThisYear/$_maxActionsPerYear',
      icon: Icons.explore_rounded,
      accentColor: AppTheme.accentLavender,
      children: [
        _SheetActionTile(
          icon: Icons.storefront_rounded,
          color: const Color(0xFFFFD166),
          title: 'Black Market & Store',
          subtitle: _age < 6
              ? 'First items unlock at Age 6 • Balance: ${_formatCash(_cash)}'
              : 'Buy elixirs, grimoires & power cores • ${_formatCash(_cash)}',
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openStoreSheet();
          },
        ),
        _SheetActionTile(
          icon: Icons.self_improvement_rounded,
          color: AppTheme.accentCyan,
          title: 'Rest & Mana Recovery  •  \$40',
          subtitle: _restedThisYear
              ? 'Already rested this year — tap + Age'
              : !hasActions
                  ? 'No actions left this year — tap + Age'
                  : _cash < 40
                      ? 'Need \$40 (+4 Health • +6 Mana)'
                      : 'Once/year • +4 Health • +6 Mana',
          enabled: canRest,
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            setState(() {
              _restedThisYear = true;
              _actionsLeftThisYear--;
            });
            _applyChanges(
              cash: -40,
              health: 4,
              powers: 6,
              title: 'Rest & Mana Recovery',
              detail:
                  'Spent \$40 on herbal remedies and meditation to recover health and Mana. (+4 Health, +6 Mana)',
              accentColor: AppTheme.accentCyan,
            );
          },
        ),
        _SheetActionTile(
          icon: Icons.fitness_center_rounded,
          color: AppTheme.accentLavender,
          title: 'Train Skills & Reflexes  •  \$80',
          subtitle: !hasActions
              ? 'No actions left this year — tap + Age'
              : _age >= 6 && _cash < 80
                  ? 'Need \$80 gym fee (-4 Health • +4 Skills)'
                  : '-4 Health • +4 Skills',
          enabled: canTrain,
          lockLabel: _age < 6 ? 'Age 6+' : null,
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            setState(() => _actionsLeftThisYear--);
            _applyChanges(
              cash: -80,
              health: -4,
              skills: 4,
              title: 'Intense Training',
              detail:
                  'Paid \$80 for combat & reflex drills. (-4 Health, +4 Skills)',
              accentColor: AppTheme.accentLavender,
            );
          },
        ),
        _SheetActionTile(
          icon: Icons.local_fire_department_rounded,
          color: AppTheme.exitCoral,
          title: 'Enter Dungeon  •  \$100',
          subtitle: !hasActions
              ? 'No actions left this year — tap + Age'
              : _age >= 10 && _cash < 100
                  ? 'Need \$100 entry fee — fight monsters for cash!'
                  : 'Fight monsters for cash & power (High Health risk!)',
          enabled: canDungeon,
          lockLabel: _age < 10 ? 'Age 10+' : null,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            _openDungeonDialog();
          },
        ),
        _SheetActionTile(
          icon: Icons.work_rounded,
          color: const Color(0xFF5CF2C7),
          title: _currentJob == null
              ? 'Careers & Jobs'
              : 'Job: ${_currentJob!.title}',
          subtitle: _currentJob == null
              ? 'Apply for a job & use your power on the system!'
              : 'Work shift or use ${_origin.signaturePower.name} at work',
          enabled: _age >= 16,
          lockLabel: _age < 16 ? 'Age 16+' : null,
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openJobsSheet();
          },
        ),
        _SheetActionTile(
          icon: Icons.business_center_rounded,
          color: const Color(0xFFFFD166),
          title: 'High-Stakes Contract  •  \$200',
          subtitle: !hasActions
              ? 'No actions left this year — tap + Age'
              : _age >= 18 && _cash < 200
                  ? 'Need \$200 prep (-12 Health • +\$1,100 • +4 Skills)'
                  : '-12 Health • +\$1,100 • +4 Skills • +2 Wealth',
          enabled: canContract,
          lockLabel: _age < 18 ? 'Age 18+' : null,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            setState(() => _actionsLeftThisYear--);
            _applyChanges(
              cash: 900,
              skills: 4,
              wealth: 2,
              health: -12,
              title: 'Completed High-Stakes Contract',
              detail:
                  'Invested \$200 and completed a grueling contract for \$1,100 gross payout. (-12 Health, +\$900 net, +4 Skills)',
              accentColor: const Color(0xFFFFD166),
            );
          },
        ),
      ],
    );
  }

  void _openBondSheet() {
    _playTap();
    final int livingCount = _family.where((m) => m.isAlive).length;
    _showActionSheet(
      title: 'Bonds • Family ($livingCount)',
      subtitle: 'Tap a family member to talk, build your bond, or ask for help.',
      icon: Icons.favorite_rounded,
      accentColor: AppTheme.exitCoral,
      children: _family.map((member) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Material(
            color: AppTheme.deepNight
                .withValues(alpha: member.isAlive ? 0.68 : 0.3),
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: member.isAlive
                  ? () {
                      _playTap();
                      Navigator.of(context).pop();
                      _openFamilyMemberActions(member);
                    }
                  : null,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: member.isAlive
                        ? AppTheme.exitCoral.withValues(alpha: 0.35)
                        : Colors.white12,
                  ),
                ),
                child: Row(
                  children: [
                    CharacterAvatar(
                      gender: member.gender,
                      age: member.age,
                      size: 46,
                      isAlive: member.isAlive,
                      seed: member.name.hashCode,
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
                                  member.name,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    color: member.isAlive
                                        ? AppTheme.softWhite
                                        : AppTheme.mutedText,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  color: AppTheme.accentLavender
                                      .withValues(alpha: 0.16),
                                ),
                                child: Text(
                                  member.relation.toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.accentLavender,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            member.isAlive
                                ? 'Age ${member.age} • Bond ${member.bond}%'
                                : 'Passed away at Age ${member.age}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.mutedText,
                            ),
                          ),
                          if (member.isAlive) ...[
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: member.bond / 100,
                                minHeight: 5,
                                backgroundColor: Colors.white10,
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  AppTheme.exitCoral,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (member.isAlive)
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: AppTheme.exitCoral,
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  void _openFamilyMemberActions(_FamilyMember member) {
    final bool canAskMoney = _age >= 8 && !member.talkedThisYear;
    final bool canGift = _age >= 8 && _cash >= 80 && !member.talkedThisYear;

    _showActionSheet(
      title: '${member.name} (${member.relation})',
      subtitle:
          '${member.gender.label} • Age ${member.age} • Bond: ${member.bond}%',
      icon: member.gender.icon,
      leadingWidget: CharacterAvatar(
        gender: member.gender,
        age: member.age,
        size: 38,
        isAlive: member.isAlive,
        seed: member.name.hashCode,
      ),
      accentColor: member.gender.color,
      onBack: _openBondSheet,
      children: [
        _SheetActionTile(
          icon: Icons.chat_bubble_outline_rounded,
          color: AppTheme.accentCyan,
          title: 'Talk & Spend Time',
          subtitle: member.talkedThisYear
              ? 'Already spent time together this year — tap + Age'
              : 'Strengthen your bond (+8 Bond • +1 Health)',
          enabled: !member.talkedThisYear,
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            setState(() {
              member.talkedThisYear = true;
              member.bond = (member.bond + 8).clamp(0, 100);
            });
            _applyChanges(
              health: 1,
              title: 'Talked with ${member.relation}',
              detail:
                  'You had a warm conversation with ${member.name} (${member.relation}). Bond rose to ${member.bond}%.',
              accentColor: AppTheme.exitCoral,
            );
          },
        ),
        _SheetActionTile(
          icon: Icons.card_giftcard_rounded,
          color: const Color(0xFFFFD166),
          title: 'Give a Gift  •  \$80',
          subtitle: member.talkedThisYear
              ? 'Already interacted this year — tap + Age'
              : _age < 8
                  ? 'Unlocks at Age 8'
                  : _cash < 80
                      ? 'Need \$80 (+15 Bond)'
                      : '+15 Bond with ${member.relation}',
          enabled: canGift,
          lockLabel: _age < 8 ? 'Age 8+' : null,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            setState(() {
              member.talkedThisYear = true;
              member.bond = (member.bond + 15).clamp(0, 100);
            });
            _applyChanges(
              cash: -80,
              title: 'Gifted ${member.relation}',
              detail:
                  'You bought a thoughtful \$80 gift for ${member.name}. Their eyes lit up! (Bond ${member.bond}%)',
              accentColor: const Color(0xFFFFD166),
            );
          },
        ),
        _SheetActionTile(
          icon: Icons.payments_rounded,
          color: const Color(0xFF5CF2C7),
          title: 'Ask for Allowance / Money',
          subtitle: member.talkedThisYear
              ? 'Already interacted this year — tap + Age'
              : _age < 8
                  ? 'Unlocks at Age 8'
                  : 'Higher bond = higher chance to receive \$60–\$180 (-5 Bond)',
          enabled: canAskMoney,
          lockLabel: _age < 8 ? 'Age 8+' : null,
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            setState(() => member.talkedThisYear = true);
            final bool agreed = _random.nextInt(100) < member.bond;
            if (agreed) {
              final int amount = 60 + _random.nextInt(121);
              setState(() => member.bond = (member.bond - 5).clamp(0, 100));
              _applyChanges(
                cash: amount,
                title: '${member.relation} Helped You Out',
                detail:
                    '${member.name} smiled and slipped you ${_formatCash(amount)}. (Bond ${member.bond}%)',
                accentColor: const Color(0xFF5CF2C7),
              );
            } else {
              setState(() => member.bond = (member.bond - 8).clamp(0, 100));
              _applyChanges(
                title: '${member.relation} Refused',
                detail:
                    '${member.name} told you to earn your own money. (Bond ${member.bond}%)',
                accentColor: AppTheme.mutedText,
              );
            }
          },
        ),
      ],
    );
  }

  void _openJobsSheet() {
    final bool hasActions = _actionsLeftThisYear > 0;
    if (_currentJob != null) {
      final _JobRole job = _currentJob!;
      final int successChance = _jobSchemeSuccessChance(job);
      final bool hasSynergy = _origin.id == job.synergyOriginId;

      _showActionSheet(
        title: job.title,
        subtitle:
            '${job.sector} • Salary ${_formatCash(job.yearlySalary)}/yr • Actions left: $_actionsLeftThisYear/$_maxActionsPerYear',
        icon: job.icon,
        accentColor: const Color(0xFF5CF2C7),
        onBack: _openActivitiesSheet,
        children: [
          _SheetActionTile(
            icon: Icons.work_outline_rounded,
            color: const Color(0xFF5CF2C7),
            title: 'Work Shift  •  +${_formatCash(job.shiftPay)}',
            subtitle: !hasActions
                ? 'No actions left this year — tap + Age'
                : '-7 Health • +${_formatCash(job.shiftPay)} • +3 Skills',
            enabled: hasActions,
            onTap: () {
              _playTap();
              Navigator.of(context).pop();
              setState(() => _actionsLeftThisYear--);
              _applyChanges(
                cash: job.shiftPay,
                skills: 3,
                health: -7,
                wealth: 1,
                title: 'Worked as ${job.title}',
                detail:
                    'You put in a solid shift in ${job.sector}. (-7 Health, +${_formatCash(job.shiftPay)}, +3 Skills)',
                accentColor: const Color(0xFF5CF2C7),
              );
            },
          ),
          _SheetActionTile(
            icon: _origin.signaturePower.icon,
            color: _stats.powers >= 18 ? _origin.accentColor : AppTheme.mutedText,
            title: '${job.schemeTitle} ($successChance% • 18 Mana)',
            subtitle: !hasActions
                ? 'No actions left this year — tap + Age'
                : _stats.powers < 18
                    ? 'Need 18 Mana (You have ${_stats.powers})'
                    : hasSynergy
                        ? 'POWER SYNERGY! Reward: ${_formatCash(job.schemeReward)} • Risk: Fired & fined'
                        : 'No origin synergy • Reward: ${_formatCash(job.schemeReward)} • High risk of getting caught!',
            enabled: hasActions && _stats.powers >= 18,
            onTap: () {
              _playTap(ButtonSoundType.primary);
              Navigator.of(context).pop();
              setState(() => _actionsLeftThisYear--);
              final bool success = _random.nextInt(100) < successChance;
              if (success) {
                _applyChanges(
                  cash: job.schemeReward,
                  health: -5,
                  powers: -18,
                  wealth: 4,
                  title: '${job.schemeTitle} — Success!',
                  detail:
                      '${job.schemeSuccessLog} (+${_formatCash(job.schemeReward)}, -18 Mana, +4 Wealth, -5 Health)',
                  accentColor: _origin.accentColor,
                );
              } else {
                setState(() => _currentJob = null);
                _applyChanges(
                  cash: -450,
                  health: -12,
                  powers: -18,
                  title: 'Caught at ${job.title}!',
                  detail:
                      '${job.schemeFailLog} (Fired, -18 Mana, -\$450 fine, -12 Health)',
                  accentColor: AppTheme.exitCoral,
                );
              }
            },
          ),
          _SheetActionTile(
            icon: Icons.exit_to_app_rounded,
            color: AppTheme.exitCoral,
            title: 'Quit Job',
            subtitle: 'Leave ${job.title} to apply elsewhere',
            onTap: () {
              _playTap(ButtonSoundType.danger);
              Navigator.of(context).pop();
              setState(() => _currentJob = null);
              _applyChanges(
                title: 'Quit ${job.title}',
                detail: 'You resigned from ${job.title} to pursue a new path.',
                accentColor: AppTheme.mutedText,
              );
            },
          ),
        ],
      );
      return;
    }

    _showActionSheet(
      title: 'Careers & Jobs',
      subtitle:
          'Pick a job — matching your ${_origin.name} power gives a huge success boost!',
      icon: Icons.work_rounded,
      accentColor: const Color(0xFF5CF2C7),
      onBack: _openActivitiesSheet,
      children: _availableJobs.map((job) {
        final bool meetsAge = _age >= job.minAge;
        final bool hasSynergy = _origin.id == job.synergyOriginId;
        final int chance = _jobSchemeSuccessChance(job);
        return _SheetActionTile(
          icon: job.icon,
          color: hasSynergy ? _origin.accentColor : const Color(0xFF5CF2C7),
          title: hasSynergy
              ? '${job.title} ★ (${job.sector})'
              : '${job.title} (${job.sector})',
          subtitle: !meetsAge
              ? 'Salary ${_formatCash(job.yearlySalary)}/yr • Unlocks at Age ${job.minAge}'
              : hasSynergy
                  ? 'SYNERGY ($chance% power scheme) • Salary ${_formatCash(job.yearlySalary)}/yr'
                  : 'Salary ${_formatCash(job.yearlySalary)}/yr • Scheme chance: $chance%',
          enabled: meetsAge,
          lockLabel: meetsAge ? null : 'Age ${job.minAge}+',
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            setState(() => _currentJob = job);
            _applyChanges(
              title: 'Hired as ${job.title}',
              detail:
                  'You joined ${job.sector} earning ${_formatCash(job.yearlySalary)}/yr. Open Activities → Job to work or unleash ${_origin.signaturePower.name}!',
              accentColor: hasSynergy ? _origin.accentColor : const Color(0xFF5CF2C7),
            );
          },
        );
      }).toList(),
    );
  }

  void _openDungeonDialog() {
    setState(() {
      _cash = (_cash - 100).clamp(0, 999999999);
      _actionsLeftThisYear--;
    });

    final List<Map<String, Object>> monsters = [
      {
        'rank': 'E-RANK',
        'name': 'Shadow Goblin',
        'difficulty': 45,
        'reward': 550,
        'winDamage': 8,
        'loseDamage': 20,
      },
      {
        'rank': 'C-RANK',
        'name': 'Phantom Knight',
        'difficulty': 70,
        'reward': 1250,
        'winDamage': 14,
        'loseDamage': 28,
      },
      {
        'rank': 'S-RANK',
        'name': 'Void Wyrm',
        'difficulty': 92,
        'reward': 2800,
        'winDamage': 20,
        'loseDamage': 38,
      },
    ];

    final Map<String, Object> monster =
        monsters[_random.nextInt(monsters.length)];
    final String rank = monster['rank']! as String;
    final String name = monster['name']! as String;
    final int difficulty = monster['difficulty']! as int;
    final int reward = monster['reward']! as int;
    final int winDamage = monster['winDamage']! as int;
    final int loseDamage = monster['loseDamage']! as int;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.midnightIndigo,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: BorderSide(
              color: AppTheme.exitCoral.withValues(alpha: 0.65),
            ),
          ),
          title: Row(
            children: [
              const Icon(
                Icons.local_fire_department_rounded,
                color: AppTheme.exitCoral,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '$rank Dungeon: $name',
                  style: const TextStyle(
                    fontSize: 17.5,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.softWhite,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            'You paid \$100 to enter the rift and encountered a $name (Threat $difficulty).\n\n'
            'Victory Bounty: ${_formatCash(reward)}\n'
            'Choose how you fight — losing will cost heavy Health!',
            style: const TextStyle(
              fontSize: 14,
              color: AppTheme.mutedText,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                _playTap();
                Navigator.of(dialogContext).pop();
                _applyChanges(
                  title: 'Retreated from Dungeon',
                  detail:
                      'You slipped out of the $rank Dungeon before engaging the $name. (-\$100 entry fee)',
                  accentColor: AppTheme.mutedText,
                );
              },
              child: const Text(
                'Retreat',
                style: TextStyle(color: AppTheme.mutedText),
              ),
            ),
            TextButton(
              onPressed: () {
                _playTap();
                Navigator.of(dialogContext).pop();
                final int score =
                    ((_stats.skills + _stats.intelligence) ~/ 2) +
                        _random.nextInt(30);
                if (score >= difficulty) {
                  _applyChanges(
                    cash: reward,
                    health: -winDamage,
                    skills: 3,
                    wealth: 2,
                    title: 'Slayed $name ($rank)',
                    detail:
                        'You defeated the $name with pure skill and claimed ${_formatCash(reward)}! (-$winDamage Health, +3 Skills)',
                    accentColor: const Color(0xFF5CF2C7),
                  );
                } else {
                  _applyChanges(
                    health: -loseDamage,
                    skills: 1,
                    title: 'Defeated by $name ($rank)',
                    detail:
                        'The $name overwhelmed you! You barely escaped empty-handed. (-$loseDamage Health)',
                    accentColor: AppTheme.exitCoral,
                  );
                }
              },
              child: const Text(
                'Fight (Skills)',
                style: TextStyle(color: AppTheme.accentCyan),
              ),
            ),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: _origin.accentColor,
                foregroundColor: AppTheme.deepNight,
              ),
              onPressed: _stats.powers >= 15
                  ? () {
                      _playTap(ButtonSoundType.primary);
                      Navigator.of(dialogContext).pop();
                      final int score =
                          _stats.powers + 18 + _random.nextInt(30);
                      if (score >= difficulty) {
                        final int totalDamage = winDamage + 2;
                        _applyChanges(
                          cash: reward,
                          health: -totalDamage,
                          powers: -15,
                          skills: 2,
                          wealth: 2,
                          title:
                              'Crushed $name with ${_origin.signaturePower.name}',
                          detail:
                              'You spent 15 Mana unleashing ${_origin.signaturePower.name} to slay the $name and looted ${_formatCash(reward)}! (-$totalDamage Health, -15 Mana)',
                          accentColor: _origin.accentColor,
                        );
                      } else {
                        final int totalDamage = loseDamage + 3;
                        _applyChanges(
                          health: -totalDamage,
                          powers: -15,
                          title: 'Overpowered by $name ($rank)',
                          detail:
                              'Even spending 15 Mana on ${_origin.signaturePower.name} wasn\'t enough against the $name. (-$totalDamage Health, -15 Mana)',
                          accentColor: AppTheme.exitCoral,
                        );
                      }
                    }
                  : null,
              icon: Icon(_origin.signaturePower.icon, size: 17),
              label: Text(
                _stats.powers >= 15
                    ? 'Use ${_origin.signaturePower.name} (15 Mana)'
                    : 'Need 15 Mana',
              ),
            ),
          ],
        );
      },
    );
  }

  void _showActionSheet({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color accentColor,
    required List<Widget> children,
    VoidCallback? onBack,
    Widget? leadingWidget,
  }) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.midnightIndigo,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    if (onBack != null) ...[
                      IconButton(
                        key: const Key('sheet_back_button'),
                        tooltip: 'Back',
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 34,
                          minHeight: 34,
                        ),
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          color: AppTheme.softWhite,
                          size: 22,
                        ),
                        onPressed: () {
                          _playTap();
                          Navigator.of(sheetContext).pop();
                          onBack();
                        },
                      ),
                      const SizedBox(width: 4),
                    ],
                    leadingWidget ?? Icon(icon, color: accentColor, size: 24),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.softWhite,
                        ),
                      ),
                    ),
                    IconButton(
                      key: const Key('sheet_close_button'),
                      tooltip: 'Close',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 34,
                        minHeight: 34,
                      ),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppTheme.mutedText,
                        size: 22,
                      ),
                      onPressed: () {
                        _playTap();
                        Navigator.of(sheetContext).pop();
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.mutedText,
                  ),
                ),
                const SizedBox(height: 14),
                ...children,
              ],
            ),
          ),
        );
      },
    );
  }

  void _showGameOverDialog() {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.midnightIndigo,
          title: const Text('End of This Life'),
          content: Text(
            'Your life as ${_origin.name} ended at Age $_age with ${_formatCash(_cash)} and Powers at ${_stats.powers}.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                Navigator.of(context).pop();
              },
              child: const Text('Main Menu'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) => SimulationScreen(settings: widget.settings),
                  ),
                );
              },
              child: const Text('Reincarnate Again'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          '${widget.destiny.fullName} • Age $_age',
          style: const TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.5),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: const Color(0xFFFFD166).withValues(alpha: 0.16),
                  border: Border.all(
                    color: const Color(0xFFFFD166).withValues(alpha: 0.5),
                  ),
                ),
                child: Text(
                  _formatCash(_cash),
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFFFD166),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: DreamBackground(
        animateParticles: widget.settings.ambientParticlesEnabled,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                children: [
                  // Character banner
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        color: AppTheme.midnightIndigo.withValues(alpha: 0.78),
                        border: Border.all(
                          color: _origin.accentColor.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Row(
                        children: [
                          CharacterAvatar(
                            gender: widget.destiny.gender,
                            age: _age,
                            size: 46,
                            seed: widget.destiny.fullName.hashCode,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${_origin.name} (${widget.destiny.gender.label} • ${_origin.rarity.label}) • ${_trait.name}',
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.softWhite,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Power: ${_origin.signaturePower.name}  •  Actions: $_actionsLeftThisYear/$_maxActionsPerYear',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: _origin.accentColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Life journal timeline
                  Expanded(
                    child: ListView.separated(
                      controller: _logScrollController,
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                      itemCount: _logs.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final _LifeLogEntry entry = _logs[index];
                        return Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            color: AppTheme.midnightIndigo.withValues(alpha: 0.68),
                            border: Border.all(
                              color: entry.accentColor.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      color: entry.accentColor
                                          .withValues(alpha: 0.16),
                                    ),
                                    child: Text(
                                      'AGE ${entry.age}',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: entry.accentColor,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      entry.title,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.softWhite,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                entry.detail,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.mutedText,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  // Compact 5-stat bar strip
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                    decoration: BoxDecoration(
                      color: AppTheme.deepNight.withValues(alpha: 0.85),
                      border: Border(
                        top: BorderSide(
                          color: AppTheme.accentLavender.withValues(alpha: 0.22),
                        ),
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _CompactStat(
                                label: 'Health',
                                value: _stats.health,
                                color: const Color(0xFF5CF2C7),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _CompactStat(
                                label: 'Intelligence',
                                value: _stats.intelligence,
                                color: AppTheme.accentCyan,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(
                              child: _CompactStat(
                                label: 'Wealth',
                                value: _stats.wealth,
                                color: const Color(0xFFFFD166),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _CompactStat(
                                label: 'Skills',
                                value: _stats.skills,
                                color: AppTheme.accentLavender,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _CompactStat(
                                label: 'Powers (Mana)',
                                value: _stats.powers,
                                color: const Color(0xFFFF6EC7),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // BitLife-inspired bottom action dock with Powers
                  Container(
                    padding: const EdgeInsets.fromLTRB(10, 8, 10, 12),
                    decoration: BoxDecoration(
                      color: AppTheme.midnightIndigo.withValues(alpha: 0.94),
                      border: Border(
                        top: BorderSide(
                          color: AppTheme.accentCyan.withValues(alpha: 0.25),
                        ),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _DockButton(
                          key: const Key('dock_school_button'),
                          icon: Icons.school_rounded,
                          label: 'School',
                          color: AppTheme.accentCyan,
                          onTap: _openSchoolSheet,
                        ),
                        _DockButton(
                          key: const Key('dock_bond_button'),
                          icon: Icons.favorite_rounded,
                          label: 'Bond',
                          color: AppTheme.exitCoral,
                          onTap: _openBondSheet,
                        ),
                        // Center + Age button
                        GestureDetector(
                          key: const Key('dock_age_button'),
                          onTap: _ageUp,
                          child: Container(
                            width: 66,
                            height: 66,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                colors: [
                                  AppTheme.accentCyan,
                                  AppTheme.accentLavender,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.accentCyan
                                      .withValues(alpha: 0.45),
                                  blurRadius: 16,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.add_rounded,
                                  color: AppTheme.deepNight,
                                  size: 24,
                                ),
                                Text(
                                  'Age',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.deepNight,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        _DockButton(
                          key: const Key('dock_powers_button'),
                          icon: _origin.signaturePower.icon,
                          label: 'Powers',
                          color: _origin.accentColor,
                          badgeDot: _age >= 8 && !_powerUsedThisYear,
                          onTap: _openPowersSheet,
                        ),
                        _DockButton(
                          key: const Key('dock_activities_button'),
                          icon: Icons.explore_rounded,
                          label: 'Activities',
                          color: AppTheme.accentLavender,
                          onTap: _openActivitiesSheet,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CompactStat extends StatelessWidget {
  const _CompactStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.mutedText,
                ),
              ),
            ),
            Text(
              '$value',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: value / 100,
            minHeight: 5,
            backgroundColor: Colors.white10,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

class _DockButton extends StatelessWidget {
  const _DockButton({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.badgeDot = false,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool badgeDot;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(icon, color: color, size: 24),
                if (badgeDot)
                  Positioned(
                    right: -3,
                    top: -3,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: color,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppTheme.softWhite,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetActionTile extends StatelessWidget {
  const _SheetActionTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.enabled = true,
    this.lockLabel,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool enabled;
  final String? lockLabel;

  @override
  Widget build(BuildContext context) {
    final Color effectiveColor = enabled ? color : AppTheme.mutedText;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppTheme.deepNight.withValues(alpha: enabled ? 0.65 : 0.35),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: enabled ? onTap : null,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: effectiveColor.withValues(alpha: enabled ? 0.4 : 0.15),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  lockLabel != null ? Icons.lock_rounded : icon,
                  color: effectiveColor,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: enabled
                              ? AppTheme.softWhite
                              : AppTheme.mutedText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppTheme.mutedText,
                        ),
                      ),
                    ],
                  ),
                ),
                if (lockLabel != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.white10,
                    ),
                    child: Text(
                      lockLabel!,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.mutedText,
                      ),
                    ),
                  )
                else
                  Icon(
                    Icons.chevron_right_rounded,
                    color: effectiveColor,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
