import 'dart:async';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../models/app_settings.dart';
import '../models/isekai_combat.dart';
import '../models/life_choice.dart';
import '../services/achievement_service.dart';
import '../services/save_service.dart';
import '../services/sound_service.dart';
import '../theme/app_theme.dart';
import '../utils/app_strings.dart';
import '../widgets/casino_games_dialog.dart';
import '../widgets/character_avatar.dart';
import '../widgets/dream_background.dart';
import '../widgets/dungeon_raid_dialog.dart';
import '../widgets/prison_escape_game.dart';
import '../widgets/racing_game_dialog.dart';
import '../widgets/royal_chess_game.dart';
import '../widgets/steal_minigame_dialog.dart';
import 'settings_screen.dart';
import 'simulation_screen.dart';

class _AcademyOption {
  const _AcademyOption({
    required this.id,
    required this.name,
    required this.levelLabel,
    required this.specialty,
    required this.careerBonusSummary,
    required this.boostedJobIds,
    required this.minAge,
    required this.tuition,
    required this.principalTitle,
    required this.teacherTitle,
    required this.studentTitle,
    required this.studyManaBonus,
    required this.studyIntBonus,
    required this.studySkillBonus,
    required this.accentColor,
    required this.icon,
  });

  final String id;
  final String name;
  final String levelLabel;
  final String specialty;
  final String careerBonusSummary;
  final List<String> boostedJobIds;
  final int minAge;
  final int tuition;
  final String principalTitle;
  final String teacherTitle;
  final String studentTitle;
  final int studyManaBonus;
  final int studyIntBonus;
  final int studySkillBonus;
  final Color accentColor;
  final IconData icon;
}

class _FamilyMember {
  _FamilyMember({
    required this.name,
    required this.relation,
    required this.gender,
    required this.age,
    required this.bond,
    this.traitId,
    this.netCash = 0,
    this.debt = 0,
    this.propertyName,
    this.propertyValue = 0,
    this.isSoulmate = false,
    this.geneHealth,
    this.geneIntelligence,
    this.geneWealth,
    this.geneSkills,
    this.genePowers,
    this.childDream,
    this.childStatus,
    this.childAcademyId,
    this.childJobId,
    this.childJobRank = 0,
    this.childGuildRank,
  });

  final String name;
  String relation;
  final CharacterGender gender;
  int age;
  int bond;
  final String? traitId;
  int netCash;
  int debt;
  String? propertyName;
  int propertyValue;
  bool isSoulmate;
  int? geneHealth;
  int? geneIntelligence;
  int? geneWealth;
  int? geneSkills;
  int? genePowers;
  String? childDream; // 'adventurer' | 'career' | 'scholar' | 'royal_heir'
  String? childStatus;
  String? childAcademyId;
  String? childJobId;
  int childJobRank;
  String? childGuildRank;
  bool isAlive = true;
  bool talkedThisYear = false;

  int get totalNetWorth => netCash + propertyValue - debt;

  String get dreamLabel => switch (childDream) {
        'adventurer' => 'Dungeon Adventurer',
        'career' => 'Career & Work',
        'scholar' => 'Academy Scholar',
        'royal_heir' => 'Royal Statecraft',
        _ => 'Finding Their Path',
      };

  IconData get dreamIcon => switch (childDream) {
        'adventurer' => Icons.local_fire_department_rounded,
        'career' => Icons.work_rounded,
        'scholar' => Icons.school_rounded,
        'royal_heir' => Icons.workspace_premium_rounded,
        _ => Icons.auto_awesome_rounded,
      };

  Color get dreamColor => switch (childDream) {
        'adventurer' => AppTheme.exitCoral,
        'career' => const Color(0xFF5CF2C7),
        'scholar' => AppTheme.accentCyan,
        'royal_heir' => const Color(0xFFFFD166),
        _ => AppTheme.accentLavender,
      };

  bool get hasGenes =>
      geneHealth != null &&
      geneIntelligence != null &&
      geneWealth != null &&
      geneSkills != null &&
      genePowers != null;

  ParentGenes toParentGenes() => ParentGenes(
        name: name,
        health: geneHealth ?? 55,
        intelligence: geneIntelligence ?? 50,
        wealth: geneWealth ?? 40,
        skills: geneSkills ?? 50,
        powers: genePowers ?? 14,
      );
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
    this.requiresHigherEd = false,
    this.requiredAcademyId,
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
  final bool requiresHigherEd;
  final String? requiredAcademyId;
}

class _ConqueredKingdom {
  _ConqueredKingdom({
    required this.name,
    required this.rulerTitle,
    required this.isSelfRuled,
    required this.baseTribute,
    this.level = 1,
    this.stability = 70,
  });

  final String name;
  String rulerTitle;
  bool isSelfRuled;
  final int baseTribute;
  int level;
  int stability;
  bool taxedThisYear = false;

  int get yearlyTribute =>
      (baseTribute * level * (isSelfRuled ? 1.2 : 0.9)).round();
}

class _InventoryItem {
  _InventoryItem({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.iconKey,
    required this.sellValue,
    required this.consumable,
    this.sellable = true,
    this.quantity = 1,
    this.healthDelta = 0,
    this.intelligenceDelta = 0,
    this.wealthDelta = 0,
    this.skillsDelta = 0,
    this.powersDelta = 0,
    this.lifespanYears,
    this.maxLifespanYears,
  });

  final String id;
  final String name;
  final String description;
  final String category;
  final String iconKey;
  final int sellValue;
  final bool consumable;
  final bool sellable;
  int quantity;
  final int healthDelta;
  final int intelligenceDelta;
  final int wealthDelta;
  final int skillsDelta;
  final int powersDelta;
  int? lifespanYears;
  int? maxLifespanYears;

  IconData get icon => switch (iconKey) {
        'healing' => Icons.healing_rounded,
        'book' => Icons.auto_stories_rounded,
        'bolt' => Icons.bolt_rounded,
        'diamond' => Icons.diamond_rounded,
        'watch' => Icons.watch_rounded,
        'loot' => Icons.local_fire_department_rounded,
        'castle' => Icons.castle_rounded,
        'house' => Icons.home_rounded,
        'villa' => Icons.villa_rounded,
        'apartment' => Icons.apartment_rounded,
        'bike' => Icons.two_wheeler_rounded,
        'car' => Icons.directions_car_rounded,
        'boat' => Icons.directions_boat_rounded,
        'helicopter' => Icons.flight_takeoff_rounded,
        'jet' => Icons.airplanemode_active_rounded,
        'wand' => Icons.auto_fix_high_rounded,
        'crown' => Icons.workspace_premium_rounded,
        'blade' => Icons.shield_rounded,
        _ => Icons.inventory_2_rounded,
      };

  Color get categoryColor => switch (category) {
        'Land' => const Color(0xFF5CF2C7),
        'Vehicle' => AppTheme.accentCyan,
        'Treasure' => const Color(0xFFFFD166),
        'Stolen' => AppTheme.exitCoral,
        'Dungeon' => AppTheme.accentLavender,
        _ => const Color(0xFFFFD166),
      };
}

class _StoreItem {
  const _StoreItem({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.price,
    required this.minAge,
    required this.iconKey,
    required this.icon,
    required this.healthDelta,
    required this.intelligenceDelta,
    required this.wealthDelta,
    required this.skillsDelta,
    required this.powersDelta,
  });

  final String id;
  final String name;
  final String subtitle;
  final int price;
  final int minAge;
  final String iconKey;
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
  late List<_FamilyMember> _schoolPeople;
  late List<_InventoryItem> _inventory;
  late List<_ConqueredKingdom> _conqueredKingdoms;
  bool _powerUsedThisYear = false;
  bool _restedThisYear = false;
  bool _parentsDivorced = false;
  int _actionsLeftThisYear = 5;
  int _jailYearsRemaining = 0;
  String? _jailCrime;
  int _elementaryYearsDone = 0;
  int _highSchoolYearsDone = 0;
  bool _blockedFromHigherEd = false;
  bool _isDethroned = false;
  int _royalApproval = 75;
  int _stress = 0;
  int _kingdomDefense = 25;
  int _cityCount = 1;
  int _cityProsperity = 55;
  int _taxRate = 2; // 1: Low, 2: Normal, 3: Heavy, 4: Ruthless
  int? _hairStyle;
  int? _hairColorIndex;
  int? _outfitStyle;
  int? _accessoryStyle;
  List<String> _ownedSkillIds = [];
  List<String> _equippedSkillIds = [];
  List<String> _ownedEquipmentIds = [];
  String? _equippedWeaponId;
  String? _equippedArmorId;
  String? _equippedRelicId;
  int _jobRankLevel = 0; // 0=Staff, 1=Senior, 2=Team Lead, 3=Supervisor, 4=Director
  int _jobShiftsWorked = 0;
  List<_FamilyMember> _workPeople = [];
  List<_FamilyMember> _neighbors = [];
  List<_FamilyMember> _prisonStaff = [];
  List<_FamilyMember> _prisonInmates = [];
  String? _prisonGangName;
  int _prisonRespect = 20;
  Map<String, int> _allyHpMap = {};
  Map<String, int> _allyManaMap = {};
  Map<String, Map<String, String>> _allyEquipmentMap = {};
  Map<String, List<String>> _allySkillsMap = {};

  static const List<String> _jobRankTitles = [
    'Staff',
    'Senior',
    'Team Lead',
    'Supervisor',
    'Director',
  ];

  int get _gearHpCapBonus =>
      (findEquipmentById(_equippedWeaponId)?.hpBonus ?? 0) +
      (findEquipmentById(_equippedArmorId)?.hpBonus ?? 0) +
      (findEquipmentById(_equippedRelicId)?.hpBonus ?? 0);

  int get _gearMpCapBonus =>
      (findEquipmentById(_equippedWeaponId)?.mpBonus ?? 0) +
      (findEquipmentById(_equippedArmorId)?.mpBonus ?? 0) +
      (findEquipmentById(_equippedRelicId)?.mpBonus ?? 0);

  int get _gearSkillCapBonus =>
      (findEquipmentById(_equippedWeaponId)?.atkBonus ?? 0) +
      (findEquipmentById(_equippedArmorId)?.atkBonus ?? 0) +
      (findEquipmentById(_equippedRelicId)?.atkBonus ?? 0);

  int get _gearIntCapBonus => _gearMpCapBonus ~/ 2;

  RolePowerTotals get _powerScaleTotals =>
      powerScaleTotalsFor(_origin.id, _age);

  int get _maxHealthCap => 100 + _gearHpCapBonus + _powerScaleTotals.maxHealth;
  int get _maxPowersCap => 100 + _gearMpCapBonus + _powerScaleTotals.maxMana;
  int get _maxSkillsCap =>
      100 + _gearSkillCapBonus + _powerScaleTotals.maxSkills;
  int get _maxIntelligenceCap =>
      100 + _gearIntCapBonus + _powerScaleTotals.maxIntelligence;
  int get _maxWealthCap =>
      100 +
      _powerScaleTotals.maxWealth +
      (_inventory
              .where((i) => i.category == 'Land' || i.category == 'Vehicle')
              .length *
          10);

  void _syncEquipmentStatChange({
    required int oldMaxHp,
    required int oldMaxMp,
    required int oldMaxSkills,
    required int oldMaxInt,
  }) {
    final int hpDelta = _maxHealthCap - oldMaxHp;
    final int mpDelta = _maxPowersCap - oldMaxMp;
    final int skillDelta = _maxSkillsCap - oldMaxSkills;
    final int intDelta = _maxIntelligenceCap - oldMaxInt;

    _stats = LifeStats(
      health: (_stats.health + (hpDelta > 0 ? hpDelta : 0))
          .clamp(1, _maxHealthCap),
      intelligence: (_stats.intelligence + (intDelta > 0 ? intDelta : 0))
          .clamp(0, _maxIntelligenceCap),
      wealth: _stats.wealth.clamp(0, _maxWealthCap),
      skills: (_stats.skills + (skillDelta > 0 ? skillDelta : 0))
          .clamp(0, _maxSkillsCap),
      powers: (_stats.powers + (mpDelta > 0 ? mpDelta : 0))
          .clamp(0, _maxPowersCap),
    );
  }

  String get _currentJobRankTitle =>
      _jobRankTitles[_jobRankLevel.clamp(0, _jobRankTitles.length - 1)];

  String get _characterTitle {
    if (_isActiveRoyal) {
      if (_conqueredKingdoms.length >= 2) {
        return widget.destiny.gender == CharacterGender.girl
            ? 'Empress'
            : 'Emperor';
      }
      if (_age >= 18) {
        return widget.destiny.gender == CharacterGender.girl ? 'Queen' : 'King';
      }
      return widget.destiny.gender == CharacterGender.girl
          ? 'Crown Princess'
          : 'Crown Prince';
    }
    if (_currentJob != null) {
      return _jobRankLevel > 0
          ? '$_currentJobRankTitle • ${_currentJob!.title}'
          : _currentJob!.title;
    }
    if (_isGuildMember) {
      return 'Rank ${_guildRank.replaceAll('-Rank', '')} Adventurer';
    }
    if (_currentAcademy != null && _isCurrentlyEnrolledInSchool) {
      return switch (_currentAcademy!.id) {
        'tech_academy' => 'Cyber Tech Student',
        'arcane_academy' => 'Arcane Academy Apprentice',
        'knight_academy' => 'Vanguard Combat Cadet',
        'royal_academy' => 'Royal Governance Scholar',
        'high_school' => 'High School Student',
        _ => 'Elementary Student',
      };
    }
    if (_isDethroned) return 'Exiled Royal';
    if (_age < 5) return 'Young ${_origin.name}';
    return _age >= 18 ? 'Freelancer' : '${_origin.name} Youth';
  }

  double get _jobRankMultiplier => switch (_jobRankLevel) {
        0 => 1.0,
        1 => 1.3,
        2 => 1.65,
        3 => 2.1,
        _ => 2.7,
      };

  List<CombatSkill> get _resolvedEquippedSkills {
    final List<CombatSkill> defaults = defaultSkillsForOrigin(_origin.id);
    if (_equippedSkillIds.isEmpty) return defaults;
    final List<CombatSkill> resolved = [];
    for (final id in _equippedSkillIds) {
      final CombatSkill? s = findCombatSkillById(id, _origin.id);
      if (s != null) resolved.add(s);
    }
    return resolved.isNotEmpty ? resolved : defaults;
  }

  List<CombatSkill> get _allOwnedSkills {
    final List<CombatSkill> defaults = defaultSkillsForOrigin(_origin.id);
    final Set<String> seen = {for (final s in defaults) s.id};
    final List<CombatSkill> list = List<CombatSkill>.of(defaults);
    for (final id in _ownedSkillIds) {
      if (seen.add(id)) {
        final CombatSkill? s = findCombatSkillById(id, _origin.id);
        if (s != null) list.add(s);
      }
    }
    return list;
  }
  String? _lastActivityTitle;
  IconData? _lastActivityIcon;
  Color? _lastActivityColor;
  VoidCallback? _lastActivityAction;

  void _rememberActivity({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback action,
  }) {
    if (!mounted) {
      _lastActivityTitle = title;
      _lastActivityIcon = icon;
      _lastActivityColor = color;
      _lastActivityAction = action;
      return;
    }
    setState(() {
      _lastActivityTitle = title;
      _lastActivityIcon = icon;
      _lastActivityColor = color;
      _lastActivityAction = action;
    });
  }

  String get _cityStatusLabel {
    if (_cityProsperity >= 75) return 'Blooming';
    if (_cityProsperity >= 40) return 'Stable';
    return 'Suffering';
  }

  String get _taxRateLabel => switch (_taxRate) {
        1 => 'Low (10%)',
        2 => 'Normal (20%)',
        3 => 'Heavy (35%)',
        _ => 'Ruthless (50%)',
      };

  int get _yearlyCityTaxIncome {
    if (!_isActiveRoyal || _isInJail) return 0;
    final double taxMult = switch (_taxRate) {
      1 => 0.65,
      2 => 1.0,
      3 => 1.45,
      _ => 1.9,
    };
    final double prosperityMult = 0.5 + (_cityProsperity / 100.0) * 1.1;
    return (_cityCount * 1400 * taxMult * prosperityMult).round();
  }
  bool _isGuildMember = false;
  String _guildRank = 'F-Rank';
  List<String> _guildParty = [];

  static const List<String> _hunterRanks = [
    'F-Rank',
    'E-Rank',
    'D-Rank',
    'C-Rank',
    'B-Rank',
    'A-Rank',
    'S-Rank',
    'SS-Rank',
    'SSS-Rank',
  ];

  int get _hunterRankIndex {
    final int idx = _hunterRanks.indexOf(_guildRank);
    return idx < 0 ? 0 : idx;
  }
  _JobRole? _currentJob;
  _AcademyOption? _currentAcademy;

  static const int _maxActionsPerYear = 5;
  static const int _elementaryRequiredYears = 7;
  static const int _highSchoolRequiredYears = 6;

  bool get _isActiveRoyal => _origin.id == 'royalty' && !_isDethroned;

  bool get _hasGraduatedHighSchool =>
      _elementaryYearsDone >= _elementaryRequiredYears &&
      _highSchoolYearsDone >= _highSchoolRequiredYears;

  bool get _isCurrentlyEnrolledInSchool {
    if (_age < 5 || _currentAcademy == null) return false;
    final String id = _currentAcademy!.id;
    if (_hasGraduatedHighSchool &&
        (id == 'elementary_school' || id == 'high_school')) {
      return false;
    }
    return true;
  }

  bool get _isInJail => _jailYearsRemaining > 0;
  String get _jailFacilityName {
    if (_jailCrime != null && _jailCrime!.startsWith('War Prisoner')) {
      return 'Foreign Labor Prison';
    }
    return _age < 18 ? 'Juvenile Detention' : 'State Prison';
  }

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
      _jailYearsRemaining = save.jailYearsRemaining;
      _jailCrime = save.jailCrime;
      _elementaryYearsDone = save.elementaryYearsDone;
      _highSchoolYearsDone = save.highSchoolYearsDone;
      _blockedFromHigherEd = save.blockedFromHigherEd;
      _isDethroned = save.isDethroned;
      _royalApproval = save.royalApproval;
      _stress = save.stress.clamp(0, 100);
      _kingdomDefense = save.kingdomDefense;
      _cityCount = save.cityCount;
      _cityProsperity = save.cityProsperity;
      _taxRate = save.taxRate;
      _hairStyle = save.hairStyle;
      _hairColorIndex = save.hairColorIndex;
      _outfitStyle = save.outfitStyle;
      _accessoryStyle = save.accessoryStyle;
      _ownedSkillIds = List<String>.of(save.ownedSkillIds);
      _equippedSkillIds = save.equippedSkillIds.isNotEmpty
          ? List<String>.of(save.equippedSkillIds)
          : defaultSkillsForOrigin(_origin.id).map((s) => s.id).toList();
      _ownedEquipmentIds = List<String>.of(save.ownedEquipmentIds);
      _equippedWeaponId = save.equippedWeaponId;
      _equippedArmorId = save.equippedArmorId;
      _equippedRelicId = save.equippedRelicId;
      _jobRankLevel = save.jobRankLevel;
      _jobShiftsWorked = save.jobShiftsWorked;
      _workPeople = save.workPeople.map((m) {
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
      }).toList();
      if (_currentJob != null && _workPeople.isEmpty) {
        _workPeople = _generateWorkPeople();
      }
      _neighbors = save.neighbors.map((m) {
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
      }).toList();
      if (_neighbors.isEmpty) {
        _neighbors = _generateNeighbors();
      }
      _allyHpMap = Map<String, int>.of(save.allyHpMap);
      _allyManaMap = Map<String, int>.of(save.allyManaMap);
      _allyEquipmentMap = save.allyEquipmentMap.map(
        (k, v) => MapEntry(k, Map<String, String>.of(v)),
      );
      _allySkillsMap = save.allySkillsMap.map(
        (k, v) => MapEntry(k, List<String>.of(v)),
      );
      _isGuildMember = save.isGuildMember;
      _guildRank = save.guildRank;
      _guildParty = List<String>.of(save.guildParty);
      _currentJob = save.currentJobId == null
          ? null
          : _availableJobs
              .where((j) => j.id == save.currentJobId)
              .cast<_JobRole?>()
              .firstOrNull;
      _currentAcademy = save.enrolledAcademyId == null
          ? null
          : _availableAcademies
              .where((a) => a.id == save.enrolledAcademyId)
              .cast<_AcademyOption?>()
              .firstOrNull;
      _schoolPeople = save.schoolPeople.map((m) {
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
      }).toList();
      if (!_isCurrentlyEnrolledInSchool) {
        _schoolPeople.removeWhere((p) => p.isAlive);
      }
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
                traitId: m.traitId,
                netCash: m.netCash,
                debt: m.debt,
                propertyName: m.propertyName,
                propertyValue: m.propertyValue,
                isSoulmate: m.isSoulmate,
                geneHealth: m.geneHealth,
                geneIntelligence: m.geneIntelligence,
                geneWealth: m.geneWealth,
                geneSkills: m.geneSkills,
                genePowers: m.genePowers,
                childDream: m.childDream,
                childStatus: m.childStatus,
                childAcademyId: m.childAcademyId,
                childJobId: m.childJobId,
                childJobRank: m.childJobRank,
                childGuildRank: m.childGuildRank,
              );
              member.isAlive = m.isAlive;
              member.talkedThisYear = m.talkedThisYear;
              if (member.age >= 18 &&
                  member.netCash == 0 &&
                  member.debt == 0 &&
                  member.propertyName == null) {
                _assignRandomFinances(member);
              }
              if (!member.hasGenes) {
                _assignRandomGenes(member);
              }
              if (_isChildRelation(member.relation) &&
                  member.childDream == null) {
                member.childDream = _rollChildDream(member);
                member.childStatus ??=
                    member.age < 5 ? 'Toddler' : 'Growing Up';
              }
              return member;
            }).toList()
          : _generateRandomFamily();
      _inventory = save.inventory.map((i) {
        final int? defaultLife = i.category == 'Vehicle'
            ? _defaultVehicleLifespan(i.name, i.iconKey)
            : null;
        final int? maxLife = i.maxLifespanYears ?? defaultLife;
        final int? curLife = i.lifespanYears ?? maxLife;
        return _InventoryItem(
          id: i.id,
          name: i.name,
          description: i.description,
          category: i.category,
          iconKey: i.iconKey,
          quantity: i.quantity,
          sellValue: i.sellValue,
          consumable: i.consumable,
          sellable: i.sellable,
          healthDelta: i.healthDelta,
          intelligenceDelta: i.intelligenceDelta,
          wealthDelta: i.wealthDelta,
          skillsDelta: i.skillsDelta,
          powersDelta: i.powersDelta,
          lifespanYears: curLife,
          maxLifespanYears: maxLife,
        );
      }).toList();
      _conqueredKingdoms = save.conqueredKingdoms
          .map(
            (k) => _ConqueredKingdom(
              name: k.name,
              rulerTitle: k.rulerTitle,
              isSelfRuled: k.isSelfRuled,
              baseTribute: k.baseTribute,
              level: k.level,
              stability: k.stability,
            ),
          )
          .toList();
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
      // Jump straight to the latest log entry after resuming a saved game
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_logScrollController.hasClients) return;
        _logScrollController.jumpTo(
          _logScrollController.position.maxScrollExtent,
        );
        // Second pass for lazy ListView.builder height settlement
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || !_logScrollController.hasClients) return;
          _logScrollController.jumpTo(
            _logScrollController.position.maxScrollExtent,
          );
        });
      });
    } else {
      _age = 0;
      _stats = widget.destiny.finalStats;
      _cash = _startingCashForOrigin(_origin.id);
      _family = _generateRandomFamily();
      for (final m in _family) {
        if (m.age >= 18) {
          _assignRandomFinances(m, richBias: _origin.id == 'royalty');
        }
        if (!m.hasGenes) {
          _assignRandomGenes(m, originId: _origin.id);
        }
      }
      _schoolPeople = [];
      _neighbors = _generateNeighbors();
      _inventory = [_startingLandForOrigin(_origin.id)];
      _conqueredKingdoms = [];
      _equippedSkillIds =
          defaultSkillsForOrigin(_origin.id).map((s) => s.id).toList();
      _ownedSkillIds = List<String>.of(_equippedSkillIds);
      _ownedEquipmentIds = [];
      final String familySummary =
          _family.map((m) => '${m.relation} (${m.name})').join(', ');
      final String genesNote =
          widget.destiny.momGenes != null && widget.destiny.dadGenes != null
              ? '\nInherited Genes — HP ${_stats.health} • INT ${_stats.intelligence} • WLT ${_stats.wealth} • SKL ${_stats.skills} • MP ${_stats.powers} (from Mom & Dad).'
              : '';
      _logs = [
        _LifeLogEntry(
          age: 0,
          title:
              'Born as ${widget.destiny.fullName} (${widget.destiny.gender.label})',
          detail:
              'You opened your eyes as a ${_origin.name} (${_origin.subtitle}). Blessed with ${_trait.name} and a spark of ${_origin.signaturePower.name} (${_stats.powers} Mana).$genesNote\nFamily: $familySummary.',
          accentColor: _origin.accentColor,
        ),
      ];
      _persistSave(showToast: false);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncAchievements(addLives: save == null ? 1 : 0, showToast: false);
    });
  }

  void _syncAchievements({
    Iterable<String> extraIds = const <String>[],
    int addLives = 0,
    int addDungeons = 0,
    int addRacesWon = 0,
    int addHeists = 0,
    bool showToast = true,
  }) {
    final List<String> ids = <String>[...extraIds, 'first_life'];

    if (_stats.health > 100 ||
        _stats.intelligence > 100 ||
        _stats.wealth > 100 ||
        _stats.skills > 100 ||
        _stats.powers > 100) {
      ids.add('stat_transcend');
    }
    if (_inventory.any(
          (i) =>
              i.category == 'Land' && i.description.startsWith('Property •'),
        ) ||
        _inventory.where((i) => i.category == 'Land').length >= 2) {
      ids.add('first_property');
    }
    if (_inventory.any((i) => i.category == 'Vehicle')) {
      ids.add('first_vehicle');
    }
    if (_hasGraduatedHighSchool) {
      ids.add('grad_highschool');
    }
    if (_currentAcademy != null &&
        _currentAcademy!.id != 'elementary_school' &&
        _currentAcademy!.id != 'high_school') {
      ids.add('grad_academy');
    }
    if (_currentJob != null) {
      ids.add('first_job');
    }
    if (_jobRankLevel >= 1) {
      ids.add('supervisor_promo');
    }
    if (_isActiveRoyal && _age >= 18) {
      ids.add('royal_ruler');
    }
    if (_family.any(
      (m) =>
          m.isAlive &&
          const {
            'Girlfriend',
            'Boyfriend',
            'Fiancee',
            'Fiance',
            'Wife',
            'Husband',
            'Royal Wife',
            'Royal Husband',
            'Concubine',
          }.contains(m.relation),
    )) {
      ids.add('first_romance');
    }
    if (_family.any(
      (m) =>
          m.isAlive &&
          const {
            'Wife',
            'Husband',
            'Royal Wife',
            'Royal Husband',
          }.contains(m.relation),
    )) {
      ids.add('get_married');
    }
    if (_family.any((m) => _isChildRelation(m.relation))) {
      ids.add('have_child');
    }
    if (_isGuildMember) {
      ids.add('join_guild');
      if (const {'S-Rank', 'SS-Rank', 'SSS-Rank'}.contains(_guildRank)) {
        ids.add('dungeon_s_rank');
      }
    }
    final bool hasHighTierGear = _ownedEquipmentIds.any((id) {
          final eq = findEquipmentById(id);
          return eq != null &&
              const {'EPIC', 'LEGENDARY', 'MYTHIC'}.contains(eq.rarityLabel);
        }) ||
        _ownedSkillIds.any((id) {
          final sk = findCombatSkillById(id, _origin.id);
          return sk != null &&
              const {'EPIC', 'LEGENDARY', 'MYTHIC'}.contains(sk.rarityLabel);
        });
    if (hasHighTierGear) {
      ids.add('rare_loot');
    }
    if (_isInJail) {
      ids.add('jailbreak_survivor');
    }

    final List<AchievementDef> newlyUnlocked =
        AchievementService.instance.recordProgress(
      triggerIds: ids,
      currentAge: _age,
      currentCash: _cash,
      addLives: addLives,
      addDungeons: addDungeons,
      addRacesWon: addRacesWon,
      addHeists: addHeists,
    );

    if (showToast && newlyUnlocked.isNotEmpty && mounted) {
      _showAchievementBanner(newlyUnlocked);
    }
  }

  void _showAchievementBanner(List<AchievementDef> newlyUnlocked) {
    _playTap(ButtonSoundType.chest);
    final AchievementDef first = newlyUnlocked.first;
    final int extraCount = newlyUnlocked.length - 1;
    final String subtitle = extraCount > 0
        ? '${AppStrings.t(first.title)} (+$extraCount ${AppStrings.t('more')})'
        : AppStrings.t(first.title);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final ScaffoldMessengerState? messenger =
          ScaffoldMessenger.maybeOf(context);
      if (messenger == null) return;
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          backgroundColor: AppTheme.midnightIndigo,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: first.tierColor.withValues(alpha: 0.8),
              width: 1.3,
            ),
          ),
          content: Row(
            children: [
              Icon(
                Icons.emoji_events_rounded,
                color: first.tierColor,
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.t('Achievement Unlocked!'),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: first.tierColor,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.softWhite,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  void _openSettingsScreen() {
    _playTap(ButtonSoundType.click);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsScreen(settings: widget.settings),
      ),
    );
  }

  void _persistSave({bool showToast = true}) {
    if (_stats.health <= 0) return;
    _syncAchievements(showToast: showToast);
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
                  traitId: m.traitId,
                  netCash: m.netCash,
                  debt: m.debt,
                  propertyName: m.propertyName,
                  propertyValue: m.propertyValue,
                  isSoulmate: m.isSoulmate,
                  geneHealth: m.geneHealth,
                  geneIntelligence: m.geneIntelligence,
                  geneWealth: m.geneWealth,
                  geneSkills: m.geneSkills,
                  genePowers: m.genePowers,
                  childDream: m.childDream,
                  childStatus: m.childStatus,
                  childAcademyId: m.childAcademyId,
                  childJobId: m.childJobId,
                  childJobRank: m.childJobRank,
                  childGuildRank: m.childGuildRank,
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
          inventory: _inventory
              .map(
                (i) => SavedInventoryItem(
                  id: i.id,
                  name: i.name,
                  description: i.description,
                  category: i.category,
                  iconKey: i.iconKey,
                  quantity: i.quantity,
                  sellValue: i.sellValue,
                  consumable: i.consumable,
                  sellable: i.sellable,
                  healthDelta: i.healthDelta,
                  intelligenceDelta: i.intelligenceDelta,
                  wealthDelta: i.wealthDelta,
                  skillsDelta: i.skillsDelta,
                  powersDelta: i.powersDelta,
                  lifespanYears: i.lifespanYears,
                  maxLifespanYears: i.maxLifespanYears,
                ),
              )
              .toList(),
          enrolledAcademyId: _currentAcademy?.id,
          schoolPeople: _schoolPeople
              .map(
                (m) => SavedFamilyMember(
                  name: m.name,
                  relation: m.relation,
                  genderName: m.gender.name,
                  age: m.age,
                  bond: m.bond,
                  isAlive: m.isAlive,
                  talkedThisYear: m.talkedThisYear,
                  traitId: m.traitId,
                ),
              )
              .toList(),
          jailYearsRemaining: _jailYearsRemaining,
          jailCrime: _jailCrime,
          elementaryYearsDone: _elementaryYearsDone,
          highSchoolYearsDone: _highSchoolYearsDone,
          blockedFromHigherEd: _blockedFromHigherEd,
          isDethroned: _isDethroned,
          royalApproval: _royalApproval,
          conqueredKingdoms: _conqueredKingdoms
              .map(
                (k) => SavedConqueredKingdom(
                  name: k.name,
                  rulerTitle: k.isSelfRuled
                      ? k.rulerTitle
                      : k.rulerTitle,
                  isSelfRuled: k.isSelfRuled,
                  level: k.level,
                  stability: k.stability,
                  baseTribute: k.baseTribute,
                ),
              )
              .toList(),
          isGuildMember: _isGuildMember,
          guildRank: _guildRank,
          guildParty: _guildParty,
          kingdomDefense: _kingdomDefense,
          cityCount: _cityCount,
          cityProsperity: _cityProsperity,
          taxRate: _taxRate,
          hairStyle: _hairStyle,
          hairColorIndex: _hairColorIndex,
          outfitStyle: _outfitStyle,
          accessoryStyle: _accessoryStyle,
          ownedSkillIds: _ownedSkillIds,
          equippedSkillIds: _equippedSkillIds,
          ownedEquipmentIds: _ownedEquipmentIds,
          equippedWeaponId: _equippedWeaponId,
          equippedArmorId: _equippedArmorId,
          equippedRelicId: _equippedRelicId,
          jobRankLevel: _jobRankLevel,
          jobShiftsWorked: _jobShiftsWorked,
          stress: _stress,
          workPeople: _workPeople
              .map(
                (m) => SavedFamilyMember(
                  name: m.name,
                  relation: m.relation,
                  genderName: m.gender.name,
                  age: m.age,
                  bond: m.bond,
                  isAlive: m.isAlive,
                  talkedThisYear: m.talkedThisYear,
                  traitId: m.traitId,
                ),
              )
              .toList(),
          neighbors: _neighbors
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
          allyHpMap: _allyHpMap,
          allyManaMap: _allyManaMap,
          allyEquipmentMap: _allyEquipmentMap,
          allySkillsMap: _allySkillsMap,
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

    final ParentGenes momGenes = widget.destiny.momGenes ??
        generateRandomParentGenes(
          name: pickName(femaleNames),
          originId: _origin.id,
          random: _random,
        );
    final ParentGenes dadGenes = widget.destiny.dadGenes ??
        generateRandomParentGenes(
          name: pickName(maleNames),
          originId: _origin.id,
          random: _random,
        );
    usedFirstNames.add(momGenes.name.split(' ').first);
    usedFirstNames.add(dadGenes.name.split(' ').first);

    members.add(
      _FamilyMember(
        name: momGenes.name,
        relation: 'Mother',
        gender: CharacterGender.girl,
        age: 22 + _random.nextInt(18),
        bond: 65 + _random.nextInt(30),
        geneHealth: momGenes.health,
        geneIntelligence: momGenes.intelligence,
        geneWealth: momGenes.wealth,
        geneSkills: momGenes.skills,
        genePowers: momGenes.powers,
      ),
    );
    members.add(
      _FamilyMember(
        name: dadGenes.name,
        relation: 'Father',
        gender: CharacterGender.boy,
        age: 24 + _random.nextInt(19),
        bond: 55 + _random.nextInt(35),
        geneHealth: dadGenes.health,
        geneIntelligence: dadGenes.intelligence,
        geneWealth: dadGenes.wealth,
        geneSkills: dadGenes.skills,
        genePowers: dadGenes.powers,
      ),
    );
    if (_random.nextInt(100) < 48) {
      final LifeStats broStats = inheritStatsFromParents(
        mom: momGenes,
        dad: dadGenes,
        traitBonus: const LifeStats(
          health: 0,
          intelligence: 0,
          wealth: 0,
          skills: 0,
          powers: 0,
        ),
        random: _random,
      );
      members.add(
        _FamilyMember(
          name: pickName(maleNames),
          relation: 'Brother',
          gender: CharacterGender.boy,
          age: 1 + _random.nextInt(11),
          bond: 50 + _random.nextInt(35),
          geneHealth: broStats.health,
          geneIntelligence: broStats.intelligence,
          geneWealth: broStats.wealth,
          geneSkills: broStats.skills,
          genePowers: broStats.powers,
        ),
      );
    }
    if (_random.nextInt(100) < 48) {
      final LifeStats sisStats = inheritStatsFromParents(
        mom: momGenes,
        dad: dadGenes,
        traitBonus: const LifeStats(
          health: 0,
          intelligence: 0,
          wealth: 0,
          skills: 0,
          powers: 0,
        ),
        random: _random,
      );
      members.add(
        _FamilyMember(
          name: pickName(femaleNames),
          relation: 'Sister',
          gender: CharacterGender.girl,
          age: 1 + _random.nextInt(11),
          bond: 50 + _random.nextInt(35),
          geneHealth: sisStats.health,
          geneIntelligence: sisStats.intelligence,
          geneWealth: sisStats.wealth,
          geneSkills: sisStats.skills,
          genePowers: sisStats.powers,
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

  int get _ownedGrimoireCount =>
      kGrimoireStoreSkills.where((s) => _ownedSkillIds.contains(s.id)).length;

  int get _totalInventoryCount =>
      _inventory.fold<int>(0, (sum, item) => sum + item.quantity) +
      _ownedEquipmentIds.length +
      _ownedGrimoireCount;

  void _addInventoryItem(_InventoryItem newItem) {
    final int existingIdx = _inventory.indexWhere((i) => i.id == newItem.id);
    if (existingIdx >= 0) {
      _inventory[existingIdx].quantity += newItem.quantity;
    } else {
      _inventory.add(newItem);
    }
  }

  void _removeOneInventoryItem(_InventoryItem item) {
    if (item.quantity > 1) {
      item.quantity--;
    } else {
      _inventory.remove(item);
    }
  }

  void _applyChanges({
    int health = 0,
    int intelligence = 0,
    int wealth = 0,
    int skills = 0,
    int powers = 0,
    int cash = 0,
    int stress = 0,
    required String title,
    required String detail,
    Color? accentColor,
  }) {
    setState(() {
      _stress = (_stress + stress).clamp(0, 100);
      _stats = LifeStats(
        health: (_stats.health + health).clamp(0, _maxHealthCap),
        intelligence:
            (_stats.intelligence + intelligence).clamp(0, _maxIntelligenceCap),
        wealth: (_stats.wealth + wealth).clamp(0, _maxWealthCap),
        skills: (_stats.skills + skills).clamp(0, _maxSkillsCap),
        powers: (_stats.powers + powers).clamp(0, _maxPowersCap),
      );
      _cash = (_cash + cash).clamp(-999999999, 999999999);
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

  void _adjustRoyalApproval(int delta, {required String reason}) {
    if (!_isActiveRoyal) return;
    setState(() {
      _royalApproval = (_royalApproval + delta).clamp(0, 100);
    });
    if (_royalApproval <= 15) {
      setState(() {
        _isDethroned = true;
      });
      _applyChanges(
        health: -10,
        wealth: -25,
        title: 'DETHRONED BY REBELLION!',
        detail:
            'After $reason, noble rivals and furious citizens stormed the palace and stripped your family of the crown! You lost Royal Immunity and Government access.',
        accentColor: AppTheme.exitCoral,
      );
    }
  }

  void _sentenceToJail({
    required String crime,
    required int juvenileYears,
    required int adultYears,
    required String extraDetail,
  }) {
    // Active Royalty cannot be arrested — instead, crimes tank Approval and risk Dethronement!
    if (_isActiveRoyal) {
      final int approvalPenalty = crime == 'Murder' ? -35 : -20;
      _applyChanges(
        title: 'Royal Immunity Shielded You ($crime)',
        detail:
            'As Royalty, police cannot arrest you for $crime! However, word spread across the kingdom. ($approvalPenalty% Royal Approval)',
        accentColor: const Color(0xFFFFD166),
      );
      _adjustRoyalApproval(approvalPenalty, reason: 'your $crime scandal');
      return;
    }

    final int sentence = _age < 18 ? juvenileYears : adultYears;
    final String facility = _age < 18 ? 'Juvenile Detention' : 'State Prison';
    setState(() {
      _jailYearsRemaining += sentence;
      _jailCrime = crime;
      _currentJob = null;
      _ensurePrisonPopulated();
    });
    _applyChanges(
      health: -5,
      title: 'Sentenced to $facility ($sentence yr${sentence == 1 ? '' : 's'})',
      detail:
          'Convicted of $crime! Sent to $facility for $sentence year${sentence == 1 ? '' : 's'}. $extraDetail',
      accentColor: AppTheme.exitCoral,
    );
  }

  Future<void> _ageUp() async {
    _playTap(ButtonSoundType.primary);
    bool justReleased = false;
    bool transferredToAdultPrison = false;
    final List<({String title, String detail, IconData icon, Color color})>
        yearModals = [];

    setState(() {
      _age++;
      _powerUsedThisYear = false;
      _restedThisYear = false;
      _actionsLeftThisYear = _maxActionsPerYear;
      for (final member in _family) {
        member.talkedThisYear = false;
        if (!member.isAlive) continue;
        member.age++;
        // Children make their own independent decisions as they grow up!
        if (_isChildRelation(member.relation)) {
          final int beforeChildLogs = _logs.length;
          _advanceChildAutonomousLife(member);
          for (int i = beforeChildLogs; i < _logs.length; i++) {
            final _LifeLogEntry childLog = _logs[i];
            yearModals.add((
              title: childLog.title,
              detail: childLog.detail,
              icon: member.dreamIcon,
              color: childLog.accentColor,
            ));
          }
        }
        // Elderly family members have a small natural chance to pass away
        if (member.age >= 82 && _random.nextInt(100) < 12) {
          member.isAlive = false;
          final String deathTitle = '${member.relation} Passed Away';
          final String deathDetail =
              'Your ${member.relation.toLowerCase()}, ${member.name}, passed away peacefully at age ${member.age}.';
          _logs.add(
            _LifeLogEntry(
              age: _age,
              title: deathTitle,
              detail: deathDetail,
              accentColor: AppTheme.exitCoral,
            ),
          );
          yearModals.add((
            title: deathTitle,
            detail: deathDetail,
            icon: Icons.church_rounded,
            color: AppTheme.exitCoral,
          ));
        }
      }
      for (final person in _schoolPeople) {
        if (!person.isAlive) continue;
        person.age++;
        person.talkedThisYear = false;
      }
      for (final coworker in _workPeople) {
        if (!coworker.isAlive) continue;
        coworker.age++;
        coworker.talkedThisYear = false;
      }
      for (final neighbor in _neighbors) {
        if (!neighbor.isAlive) continue;
        neighbor.age++;
        neighbor.talkedThisYear = false;
      }

      // Annual Transportation Lifespan aging — vehicles wear out over time!
      final List<_InventoryItem> scrappedVehicles = [];
      for (final item in _inventory) {
        if (item.category != 'Vehicle') continue;
        final int maxLife =
            item.maxLifespanYears ?? _defaultVehicleLifespan(item.name, item.iconKey);
        item.maxLifespanYears ??= maxLife;
        final int nextLife = ((item.lifespanYears ?? maxLife) - 1).clamp(0, maxLife);
        item.lifespanYears = nextLife;
        if (nextLife <= 0) {
          scrappedVehicles.add(item);
        }
      }
      for (final worn in scrappedVehicles) {
        final int scrapCash = (worn.sellValue * 0.15).round().clamp(50, 25000);
        _cash += scrapCash;
        if (worn.quantity > 1) {
          worn.quantity--;
          worn.lifespanYears = worn.maxLifespanYears;
        } else {
          _inventory.remove(worn);
        }
        final String retiredTitle = 'Vehicle Retired: ${worn.name}';
        final String retiredDetail =
            'Your ${worn.name} reached the end of its lifespan and broke down permanently! Salvage scrap paid +${_formatCash(scrapCash)}. (Repair vehicles in Inventory before lifespan hits 0!)';
        _logs.add(
          _LifeLogEntry(
            age: _age,
            title: retiredTitle,
            detail: retiredDetail,
            accentColor: const Color(0xFFFF9F68),
          ),
        );
        yearModals.add((
          title: retiredTitle,
          detail: retiredDetail,
          icon: worn.icon,
          color: const Color(0xFFFF9F68),
        ));
      }

      if (_isInJail) {
        _ensurePrisonPopulated();
        for (final s in _prisonStaff) {
          s.talkedThisYear = false;
          if (s.isAlive) s.age++;
        }
        for (final m in _prisonInmates) {
          m.talkedThisYear = false;
          if (m.isAlive) m.age++;
        }
        _jailYearsRemaining--;
        if (_jailYearsRemaining <= 0) {
          _clearPrisonState();
          justReleased = true;
          if (_age >= 18) {
            _blockedFromHigherEd = true;
          }
        } else if (_age == 18) {
          transferredToAdultPrison = true;
          // Fresh adult prison staff & cellmates on transfer!
          _prisonStaff = [];
          _prisonInmates = [];
          _prisonGangName = null;
          _ensurePrisonPopulated();
        }
      }

      // Extended school progression: jail pauses school years!
      // Released at legal age (18+) bars you from Higher Education Academies.
      String? schoolProgressNote;
      if (!_isInJail && _age >= 5) {
        if (_elementaryYearsDone < _elementaryRequiredYears) {
          if (_currentAcademy == null) {
            _enrollInAcademy(_availableAcademies[0], logEnrollment: false);
          }
          _elementaryYearsDone++;
          if (_elementaryYearsDone == _elementaryRequiredYears) {
            _enrollInAcademy(_availableAcademies[1], logEnrollment: false);
            schoolProgressNote =
                'Completed Elementary! Promoted to City High School.';
            yearModals.add((
              title: '🎓 Graduated from Elementary School!',
              detail:
                  'Congratulations! You graduated from Starlight Elementary and have been promoted to City High School! Meet your new teachers & classmates in School.',
              icon: Icons.school_rounded,
              color: AppTheme.accentCyan,
            ));
          }
        } else if (_highSchoolYearsDone < _highSchoolRequiredYears &&
            !_blockedFromHigherEd) {
          if (_currentAcademy == null ||
              _currentAcademy!.id == 'elementary_school') {
            _enrollInAcademy(_availableAcademies[1], logEnrollment: false);
          }
          _highSchoolYearsDone++;
          if (_highSchoolYearsDone == _highSchoolRequiredYears) {
            _schoolPeople.removeWhere((p) => p.isAlive);
            schoolProgressNote =
                'Graduated High School! Open School to choose your Final Academy for Skills & Future Work.';
            yearModals.add((
              title: '🎓 Graduated from High School!',
              detail:
                  'You graduated from City High School! Open School to enroll in a Final Academy (Cyber Tech, Magician, Vanguard Combat, or Royal Governance) for degree careers and combat bonuses.',
              icon: Icons.workspace_premium_rounded,
              color: const Color(0xFFFFD166),
            ));
          }
        }
      }

      final int yearlyAllowance = (_isInJail || _age >= 18)
          ? 0
          : switch (_origin.id) {
              'royalty' => _isDethroned ? 120 : 1200,
              'hacker' => 300,
              'alien' => 250,
              'priest' => 180,
              'poor' => 80,
              _ => 150,
            };
      for (final kingdom in _conqueredKingdoms) {
        kingdom.taxedThisYear = false;
      }
      final int empireTribute = (_isInJail || !_isActiveRoyal)
          ? 0
          : _conqueredKingdoms.fold<int>(
              0,
              (sum, k) => sum + k.yearlyTribute,
            );
      final int cityTaxIncome = _yearlyCityTaxIncome;
      if (_isActiveRoyal && !_isInJail && _age >= 14) {
        final int prosperityDelta = switch (_taxRate) {
          1 => 5,
          2 => 1,
          3 => -4,
          _ => -9,
        };
        final int approvalTaxDelta = switch (_taxRate) {
          1 => 2,
          2 => 0,
          3 => -3,
          _ => -6,
        };
        _cityProsperity = (_cityProsperity + prosperityDelta).clamp(0, 100);
        if (approvalTaxDelta != 0) {
          _royalApproval = (_royalApproval + approvalTaxDelta).clamp(0, 100);
        }
      }
      final int jobSalary =
          (_isInJail || _currentJob == null) ? 0 : _effectiveJobSalary(_currentJob!);
      final int landCount = _inventory
          .where((i) => i.category == 'Land')
          .fold<int>(0, (sum, i) => sum + i.quantity);
      final int vehicleCount = _inventory
          .where((i) => i.category == 'Vehicle')
          .fold<int>(0, (sum, i) => sum + i.quantity);
      final int yearlyTaxes = (_isInJail || _age < 18)
          ? 0
          : _isActiveRoyal
              ? 600 + (landCount * 120) + (vehicleCount * 80)
              : 350 +
                  (jobSalary * 0.15).round() +
                  (landCount * 100) +
                  (vehicleCount * 70);
      final int grossIncome =
          yearlyAllowance + jobSalary + empireTribute + cityTaxIncome;
      final int netCashDelta = grossIncome - yearlyTaxes;
      _cash += netCashDelta;
      // Natural Mana growth & regeneration as you mature
      final int manaRegen = _age < 8 ? 3 : (_age < 18 ? 5 : 7);
      final bool isForeignLabor =
          _jailCrime != null && _jailCrime!.startsWith('War Prisoner');
      final int prisonHealthDrain = _isInJail
          ? (isForeignLabor
              ? -6
              : (_prisonGangName != null ? -1 : -3))
          : 0;
      final int ageHealthDrain = _age >= 45 ? -2 : 0;

      // Stress accumulation from debt, poor health/sickness, jail & unrest
      int stressDelta = 0;
      final List<String> stressReasons = [];
      if (_cash < 0) {
        final int debtStress = _cash <= -1500 ? 18 : 12;
        stressDelta += debtStress;
        stressReasons.add('Debt (+$debtStress Stress)');
      }
      if (_stats.health < 40) {
        stressDelta += 8;
        stressReasons.add('Poor Health (+8 Stress)');
      }
      if (_isInJail) {
        stressDelta += isForeignLabor
            ? 14
            : (_prisonGangName != null ? 4 : 8);
      }
      if (_isActiveRoyal && _royalApproval < 35) {
        stressDelta += 8;
        stressReasons.add('Kingdom Unrest (+8 Stress)');
      }
      if (!_isInJail &&
          _cash >= 0 &&
          _stats.health >= 50 &&
          (!_isActiveRoyal || _royalApproval >= 50)) {
        stressDelta -= 5;
      }
      _stress = (_stress + stressDelta).clamp(0, 100);

      // High Stress directly drains Health; low stress aids recovery
      final int stressHealthDelta = _stress >= 85
          ? -10
          : _stress >= 65
              ? -5
              : _stress >= 45
                  ? -2
                  : _stress <= 15
                      ? 1
                      : 0;

      // Situational yearly natural stat fluctuations (-1 to +1)
      int natHealth = 0;
      int natInt = 0;
      int natSkills = 0;
      int natWealth = 0;
      if (!_isInJail) {
        if (_age < 30 && _random.nextInt(100) < 40) {
          natHealth = 1;
        } else if (_age >= 30 && _random.nextInt(100) < 20) {
          natHealth = -1;
        }
        if ((_currentAcademy != null || _age < 18) &&
            _random.nextInt(100) < 40) {
          natInt = 1;
        } else if (_age >= 35 &&
            _currentJob == null &&
            _random.nextInt(100) < 15) {
          natInt = -1;
        }
        if ((_currentJob != null || _isGuildMember) &&
            _random.nextInt(100) < 40) {
          natSkills = 1;
        } else if (_age >= 25 &&
            _currentJob == null &&
            _random.nextInt(100) < 15) {
          natSkills = -1;
        }
        if (_cash >= 5000 && _random.nextInt(100) < 35) {
          natWealth = 1;
        } else if (_cash < 200 && _age >= 18 && _random.nextInt(100) < 25) {
          natWealth = -1;
        }
      }

      _stats = LifeStats(
        health: (_stats.health +
                ageHealthDrain +
                prisonHealthDrain +
                stressHealthDelta +
                natHealth)
            .clamp(0, _maxHealthCap),
        intelligence:
            (_stats.intelligence + natInt).clamp(0, _maxIntelligenceCap),
        wealth: (_stats.wealth + natWealth).clamp(0, _maxWealthCap),
        skills: (_stats.skills + natSkills).clamp(0, _maxSkillsCap),
        powers: (_stats.powers + manaRegen).clamp(0, _maxPowersCap),
      );

      // Check Role Power Scale passive awakening at milestone ages (0 Mana cost!)
      for (final RolePowerStage stage in powerScaleForOrigin(_origin.id)) {
        if (stage.unlockAge == _age && _stats.health > 0) {
          _stats = LifeStats(
            health: (_stats.health + stage.maxHealthBonus)
                .clamp(1, _maxHealthCap),
            intelligence: (_stats.intelligence + stage.maxIntelligenceBonus)
                .clamp(0, _maxIntelligenceCap),
            wealth:
                (_stats.wealth + stage.maxWealthBonus).clamp(0, _maxWealthCap),
            skills:
                (_stats.skills + stage.maxSkillsBonus).clamp(0, _maxSkillsCap),
            powers:
                (_stats.powers + stage.maxManaBonus).clamp(0, _maxPowersCap),
          );
          final String stageTitle =
              '⚡ Power Scale Stage ${stage.romanStage}: ${stage.title}';
          final String stageDetail =
              'Your ${_origin.name} passive power (${_origin.signaturePower.name}) evolved at Age $_age — NO Mana cost! Permanent bonuses unlocked: ${stage.bonusSummary}.';
          _logs.add(
            _LifeLogEntry(
              age: _age,
              title: stageTitle,
              detail: stageDetail,
              accentColor: _origin.accentColor,
            ),
          );
          yearModals.add((
            title: stageTitle,
            detail: stageDetail,
            icon: _origin.signaturePower.icon,
            color: _origin.accentColor,
          ));
        }
      }

      final List<String> driftParts = [];
      if (stressHealthDelta < 0) {
        driftParts.add('Stress $stressHealthDelta Health');
      }
      if (stressReasons.isNotEmpty) {
        driftParts.add(stressReasons.join(', '));
      }
      if (natHealth != 0) {
        driftParts.add('${natHealth > 0 ? '+' : ''}$natHealth Health');
      }
      if (natInt != 0) {
        driftParts.add('${natInt > 0 ? '+' : ''}$natInt Intelligence');
      }
      if (natSkills != 0) {
        driftParts.add('${natSkills > 0 ? '+' : ''}$natSkills Skills');
      }
      if (natWealth != 0) {
        driftParts.add('${natWealth > 0 ? '+' : ''}$natWealth Wealth');
      }
      final String driftNote =
          driftParts.isEmpty ? '' : ' • ${driftParts.join(', ')}';

      if (justReleased) {
        final String relDetail = _blockedFromHigherEd
            ? 'You finished your sentence at legal age ($_age). Due to your record, Higher Education Academies are closed to you — only non-academic work remains. (+$manaRegen Mana)'
            : 'You finished your sentence and walked out free. Your school timeline will resume from where you left off. (+$manaRegen Mana)';
        final Color relColor = _blockedFromHigherEd
            ? const Color(0xFFFF9F68)
            : const Color(0xFF5CF2C7);
        _logs.add(
          _LifeLogEntry(
            age: _age,
            title: 'Released at Age $_age!',
            detail: relDetail,
            accentColor: relColor,
          ),
        );
        yearModals.add((
          title: 'Released from Custody!',
          detail: relDetail,
          icon: Icons.lock_open_rounded,
          color: relColor,
        ));
      } else if (_isInJail) {
        final String jailDetail = transferredToAdultPrison
            ? 'You turned 18 and were transferred to State Prison. $_jailYearsRemaining yr${_jailYearsRemaining == 1 ? '' : 's'} remaining. (-3 Health, +$manaRegen Mana)'
            : 'Served another year for ${_jailCrime ?? 'crime'}. $_jailYearsRemaining yr${_jailYearsRemaining == 1 ? '' : 's'} left. (-3 Health, +$manaRegen Mana)';
        _logs.add(
          _LifeLogEntry(
            age: _age,
            title: 'Turned Age $_age in $_jailFacilityName',
            detail: jailDetail,
            accentColor: AppTheme.exitCoral,
          ),
        );
        if (transferredToAdultPrison) {
          yearModals.add((
            title: 'Transferred to State Prison (Age 18)',
            detail: jailDetail,
            icon: Icons.gavel_rounded,
            color: AppTheme.exitCoral,
          ));
        }
      } else {
        final String? ageMilestone = _milestoneMessageForAge(_age);
        final String? milestone = schoolProgressNote ?? ageMilestone;
        if (ageMilestone != null && schoolProgressNote == null) {
          final ({String title, IconData icon, Color color}) meta = switch (_age) {
            5 => (
                title: '🎒 Started Elementary School!',
                icon: Icons.school_rounded,
                color: AppTheme.accentCyan,
              ),
            6 => (
                title: '🛒 Store & Training Unlocked!',
                icon: Icons.storefront_rounded,
                color: const Color(0xFFFFD166),
              ),
            8 => (
                title: '✨ Signature Power Awakened!',
                icon: _origin.signaturePower.icon,
                color: _origin.accentColor,
              ),
            10 => (
                title: '⚔️ Dungeons & Guild Unlocked!',
                icon: Icons.local_fire_department_rounded,
                color: AppTheme.exitCoral,
              ),
            12 => (
                title: '🏫 Entered City High School!',
                icon: Icons.account_balance_rounded,
                color: AppTheme.accentCyan,
              ),
            14 => (
                title: '⚡ Tier 2 Power & Royal Affairs Unlocked!',
                icon: Icons.bolt_rounded,
                color: AppTheme.accentLavender,
              ),
            16 => (
                title: '💼 Careers, Racing & Dating Unlocked!',
                icon: Icons.work_rounded,
                color: const Color(0xFF5CF2C7),
              ),
            18 => (
                title: '🎉 Welcome to Adulthood (Age 18)!',
                icon: Icons.celebration_rounded,
                color: const Color(0xFFFFD166),
              ),
            _ => (
                title: 'Life Milestone (Age $_age)',
                icon: Icons.auto_awesome_rounded,
                color: AppTheme.accentCyan,
              ),
          };
          yearModals.add((
            title: meta.title,
            detail: ageMilestone,
            icon: meta.icon,
            color: meta.color,
          ));
        }
        final String worldNews =
            _worldNewsEvents[_random.nextInt(_worldNewsEvents.length)];
        final String incomeNote = _age >= 18
            ? grossIncome > 0
                ? '${_currentJob != null ? '+${_formatCash(grossIncome)} (${_currentJob!.title} salary)' : '+${_formatCash(grossIncome)} revenue'}, -${_formatCash(yearlyTaxes)} taxes (Net ${netCashDelta >= 0 ? '+' : ''}${_formatCash(netCashDelta)}), +$manaRegen Mana$driftNote'
                : '-${_formatCash(yearlyTaxes)} annual taxes & living costs (No job!), +$manaRegen Mana$driftNote'
            : _currentJob != null
                ? '+${_formatCash(grossIncome)} income (incl. ${_currentJob!.title} salary), +$manaRegen Mana$driftNote'
                : '+${_formatCash(grossIncome)} yearly allowance, +$manaRegen Mana$driftNote';
        _logs.add(
          _LifeLogEntry(
            age: _age,
            title: 'Turned Age $_age',
            detail: milestone != null
                ? '$milestone\n$worldNews ($incomeNote)'
                : '$worldNews ($incomeNote)',
            accentColor:
                milestone != null ? AppTheme.accentCyan : AppTheme.accentLavender,
          ),
        );

        if (_stress >= 85) {
          final String burnoutDetail =
              'Your stress reached $_stress%! Extreme exhaustion is damaging your health (-10 Health/yr). Rest, visit Therapy & Spa, clear debt, or spend time with loved ones!';
          _logs.add(
            _LifeLogEntry(
              age: _age,
              title: 'Severe Stress Burnout!',
              detail: burnoutDetail,
              accentColor: AppTheme.exitCoral,
            ),
          );
          yearModals.add((
            title: '⚠️ Severe Stress Burnout!',
            detail: burnoutDetail,
            icon: Icons.warning_amber_rounded,
            color: AppTheme.exitCoral,
          ));
        }

        // Ultra-low-percent yearly random mishaps (~1% each)
        if (_age >= 3) {
          final int mishapRoll = _random.nextInt(100);
          if (mishapRoll == 0) {
            // 1% Sudden Illness
            final int bill = _cash >= 150 ? 150 : 0;
            _cash -= bill;
            _stress = (_stress + 14).clamp(0, 100);
            _stats = LifeStats(
              health: (_stats.health - 10).clamp(0, _maxHealthCap),
              intelligence: _stats.intelligence,
              wealth: _stats.wealth,
              skills: _stats.skills,
              powers: _stats.powers,
            );
            final String illDetail = bill > 0
                ? 'You caught a severe fever and had to visit the clinic. (-10 Health, +14 Stress, -\$150)'
                : 'You caught a severe fever this year and struggled to recover. (-10 Health, +14 Stress)';
            _logs.add(
              _LifeLogEntry(
                age: _age,
                title: 'Sudden Illness!',
                detail: illDetail,
                accentColor: AppTheme.exitCoral,
              ),
            );
            yearModals.add((
              title: '🤒 Sudden Illness!',
              detail: illDetail,
              icon: Icons.local_hospital_rounded,
              color: AppTheme.exitCoral,
            ));
          } else if (mishapRoll == 1) {
            // 1% Unexpected Accident
            _stress = (_stress + 15).clamp(0, 100);
            _stats = LifeStats(
              health: (_stats.health - 15).clamp(0, _maxHealthCap),
              intelligence: _stats.intelligence,
              wealth: _stats.wealth,
              skills: _stats.skills,
              powers: _stats.powers,
            );
            const String accDetail =
                'You were caught in a sudden street accident and suffered injuries. (-15 Health, +15 Stress)';
            _logs.add(
              _LifeLogEntry(
                age: _age,
                title: 'Unexpected Accident!',
                detail: accDetail,
                accentColor: AppTheme.exitCoral,
              ),
            );
            yearModals.add((
              title: '🚑 Unexpected Accident!',
              detail: accDetail,
              icon: Icons.car_crash_rounded,
              color: AppTheme.exitCoral,
            ));
          } else if (mishapRoll == 2 && _cash >= 60) {
            // 1% Pickpocketed
            final int stolen = (_cash * 0.06).round().clamp(40, 1500);
            _cash = (_cash - stolen).clamp(-999999999, 999999999);
            _stress = (_stress + 10).clamp(0, 100);
            final String pickDetail =
                'Someone stole ${_formatCash(stolen)} from you in a crowded square before vanishing! (+10 Stress)';
            _logs.add(
              _LifeLogEntry(
                age: _age,
                title: 'Pickpocketed!',
                detail: pickDetail,
                accentColor: const Color(0xFFFF9F68),
              ),
            );
            yearModals.add((
              title: '💸 Pickpocketed!',
              detail: pickDetail,
              icon: Icons.money_off_rounded,
              color: const Color(0xFFFF9F68),
            ));
          } else if (mishapRoll == 3) {
            // 1% Lucky Windfall
            _cash += 350;
            _stats = LifeStats(
              health: _stats.health,
              intelligence: _stats.intelligence,
              wealth: (_stats.wealth + 1).clamp(0, _maxWealthCap),
              skills: _stats.skills,
              powers: _stats.powers,
            );
            const String windfallDetail =
                'You stumbled upon a lost pouch of silver coins with no owner in sight! (+\$350, +1 Wealth)';
            _logs.add(
              _LifeLogEntry(
                age: _age,
                title: 'Lucky Windfall!',
                detail: windfallDetail,
                accentColor: const Color(0xFF5CF2C7),
              ),
            );
            yearModals.add((
              title: '🍀 Lucky Windfall!',
              detail: windfallDetail,
              icon: Icons.savings_rounded,
              color: const Color(0xFF5CF2C7),
            ));
          }
        }
      }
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

    // Show clean Life Events modal whenever milestones/events happened this year!
    if (yearModals.isNotEmpty) {
      await _showYearEventsModal(yearModals);
      if (!mounted) return;
    }

    // Risk of Enemy Kingdom Invasion (Active Royalty only, Age 16+)
    if (!_isInJail && _isActiveRoyal && _age >= 16) {
      final int invasionChance =
          _kingdomDefense < 35 ? 20 : (_kingdomDefense >= 70 ? 8 : 13);
      if (_random.nextInt(100) < invasionChance) {
        await _showEnemyInvasionEvent();
        return;
      }
    }

    // Rare random encounters only when free:
    // ~16% normal life events (Age 6+) OR ~8% high-stakes danger/robbery events (Age 13+)
    if (!_isInJail && _age >= 6) {
      final int eventRoll = _random.nextInt(100);
      if (_age >= 13 && eventRoll < 8) {
        await _showRareDangerEvent();
      } else if (eventRoll >= 8 && eventRoll < 24) {
        await _showRandomLifeEvent();
      }
    }
  }

  Future<void> _showYearEventsModal(
    List<({String title, String detail, IconData icon, Color color})> events,
  ) async {
    if (!mounted || events.isEmpty) return;
    final Color primaryAccent = events.first.color;
    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.midnightIndigo,
          insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: BorderSide(
              color: primaryAccent.withValues(alpha: 0.65),
              width: 1.4,
            ),
          ),
          titlePadding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
          contentPadding: const EdgeInsets.fromLTRB(18, 4, 18, 12),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: primaryAccent.withValues(alpha: 0.18),
                  border: Border.all(
                    color: primaryAccent.withValues(alpha: 0.55),
                  ),
                ),
                child: Icon(
                  events.first.icon,
                  color: primaryAccent,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      AppStrings.t(
                        events.length == 1
                            ? 'AGE $_age • LIFE EVENT'
                            : 'AGE $_age • LIFE EVENTS (${events.length})',
                      ),
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: primaryAccent,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppStrings.t(events.first.title),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.softWhite,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 340, maxWidth: 420),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (events.length == 1)
                    Text(
                      AppStrings.t(events.first.detail),
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: AppTheme.mutedText,
                        height: 1.48,
                      ),
                    )
                  else
                    ...events.map((ev) {
                      return Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          color: AppTheme.deepNight.withValues(alpha: 0.65),
                          border: Border.all(
                            color: ev.color.withValues(alpha: 0.42),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(ev.icon, size: 16, color: ev.color),
                                const SizedBox(width: 7),
                                Expanded(
                                  child: Text(
                                    AppStrings.t(ev.title),
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                      color: ev.color,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 5),
                            Text(
                              AppStrings.t(ev.detail),
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppTheme.mutedText,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                ],
              ),
            ),
          ),
          actions: [
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: primaryAccent,
                foregroundColor: AppTheme.deepNight,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                _playTap(ButtonSoundType.primary);
                Navigator.of(dialogContext).pop();
              },
              child: Text(
                AppStrings.t('Continue'),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showEnemyInvasionEvent() async {
    const List<String> invaders = [
      'Iron Empire',
      'Crimson Duchy',
      'Obsidian Republic',
      'Azure Dominion',
    ];
    final String enemy = invaders[_random.nextInt(invaders.length)];
    final int defendChance = (20 + (_kingdomDefense * 0.72)).round().clamp(20, 92);

    await _showEventDialog(
      title: 'INVASION! $enemy Attacks Your Kingdom!',
      description:
          '$enemy has marched on your borders to seize your crown!\n\n'
          'Your Kingdom Defense: $_kingdomDefense/100 ($defendChance% auto-defend chance).\n'
          'How will you respond?',
      icon: Icons.shield_rounded,
      accentColor: AppTheme.exitCoral,
      actionsBuilder: (dialogContext) => [
        if (_cash >= 3500)
          TextButton(
            onPressed: () {
              _playTap();
              Navigator.of(dialogContext).pop();
              _applyChanges(
                cash: -3500,
                title: 'Paid War Tribute to $enemy',
                detail:
                    'You paid \$3,500 to buy off $enemy\'s invading army and avoid bloodshed. (-10% Approval)',
                accentColor: AppTheme.mutedText,
              );
              _adjustRoyalApproval(-10, reason: 'paying tribute to $enemy');
            },
            child: const Text(
              'Pay \$3,500 Tribute',
              style: TextStyle(color: AppTheme.mutedText),
            ),
          ),
        TextButton(
          onPressed: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(dialogContext).pop();
            final bool held = _random.nextInt(100) < defendChance;
            if (held) {
              setState(() {
                _kingdomDefense = (_kingdomDefense - 8).clamp(0, 100);
              });
              _applyChanges(
                cash: 2500,
                wealth: 3,
                title: 'Defenses Repelled $enemy!',
                detail:
                    'Your fortified walls and garrison crushed $enemy\'s siege! Captured \$2,500 in spoils. (-8 Defense wear, +8% Approval)',
                accentColor: const Color(0xFF5CF2C7),
              );
              _adjustRoyalApproval(8, reason: 'defending the kingdom');
            } else {
              setState(() {
                _kingdomDefense = (_kingdomDefense - 15).clamp(0, 100);
              });
              _applyChanges(
                cash: -2000,
                health: -15,
                title: 'Defenses Breached by $enemy!',
                detail:
                    '$enemy broke through your outer walls and plundered \$2,000 before retreating! (-15 Health, -15 Defense, -18% Approval)',
                accentColor: AppTheme.exitCoral,
              );
              _adjustRoyalApproval(-18, reason: 'failing to defend the realm');
            }
          },
          child: Text(
            'Hold Defenses ($defendChance%)',
            style: const TextStyle(color: AppTheme.accentCyan),
          ),
        ),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFFFD166),
            foregroundColor: AppTheme.deepNight,
          ),
          onPressed: () async {
            _playTap(ButtonSoundType.primary);
            Navigator.of(dialogContext).pop();
            final bool? won = await showDialog<bool>(
              context: context,
              barrierDismissible: false,
              builder: (_) => RoyalWarChessDialog(
                enemyCountry: enemy,
                difficulty: ChessWarDifficulty.hard,
              ),
            );
            if (!mounted || won == null) return;
            if (won) {
              _applyChanges(
                cash: 4500,
                wealth: 5,
                skills: 4,
                title: 'Crushed $enemy\'s Invasion!',
                detail:
                    'You personally led your royal army to victory against $enemy\'s invasion and claimed \$4,500! (+12% Approval)',
                accentColor: const Color(0xFF5CF2C7),
              );
              _adjustRoyalApproval(12, reason: 'crushing an enemy invasion');
            } else {
              _applyWarDefeatPunishment(
                enemy: enemy,
                difficulty: ChessWarDifficulty.hard,
              );
            }
          },
          icon: const Icon(Icons.military_tech_rounded, size: 17),
          label: const Text('Fight Chess War'),
        ),
      ],
    );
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
      case 'resurrected_soul':
        await _showResurrectedSoulEvent();
      case 'architect_glitch':
        await _showArchitectGlitchEvent();
      default:
        await _showSuddenCrisisEvent();
    }
  }

  /// Low-percentage (~8%/yr) high-stakes street crime & lethal threat encounters
  /// (holdup, robbery, ambush, gang shakedown, kidnapping ransom, hired assassin).
  Future<void> _showRareDangerEvent() async {
    final List<String> dangerPool = ['armed_holdup'];
    if (_age >= 14) {
      dangerPool.add('deadly_ambush');
      dangerPool.add('home_robbery');
    }
    if (_age >= 15) {
      dangerPool.add('gang_shakedown');
    }
    if (_age >= 16) {
      dangerPool.add('kidnap_ransom');
    }
    if (_age >= 18) {
      dangerPool.add('hired_assassin');
    }

    final String picked = dangerPool[_random.nextInt(dangerPool.length)];
    switch (picked) {
      case 'armed_holdup':
        await _showArmedHoldupEvent();
      case 'home_robbery':
        await _showHomeRobberyEvent();
      case 'gang_shakedown':
        await _showGangShakedownEvent();
      case 'kidnap_ransom':
        await _showKidnapRansomEvent();
      case 'hired_assassin':
        await _showHiredAssassinEvent();
      default:
        await _showDeadlyAmbushEvent();
    }
  }

  /// Resolves killing an attacker/criminal: percentage chance of getting jailed
  /// (lowered by Intelligence) vs escaping clean / ruled self-defense.
  void _resolveLethalKillOutcome({
    required int baseJailChance,
    required String crimeLabel,
    required int juvenileYears,
    required int adultYears,
    required int healthDelta,
    required int skillsGain,
    required int cashGain,
    required String escapedTitle,
    required String escapedDetail,
    required String jailedExtraDetail,
    Color? escapedColor,
  }) {
    final int effectiveJailChance =
        (baseJailChance - (_stats.intelligence ~/ 12)).clamp(10, 58);
    final bool arrested = _random.nextInt(100) < effectiveJailChance;
    if (arrested) {
      setState(() {
        _stats = LifeStats(
          health: (_stats.health + healthDelta).clamp(1, _maxHealthCap),
          intelligence: _stats.intelligence,
          wealth: _stats.wealth,
          skills: (_stats.skills + skillsGain).clamp(0, _maxSkillsCap),
          powers: _stats.powers,
        );
      });
      _sentenceToJail(
        crime: crimeLabel,
        juvenileYears: juvenileYears,
        adultYears: adultYears,
        extraDetail:
            '$jailedExtraDetail ($effectiveJailChance% arrest chance triggered)',
      );
    } else {
      _applyChanges(
        cash: cashGain,
        health: healthDelta,
        skills: skillsGain,
        stress: 6,
        title: escapedTitle,
        detail: '$escapedDetail (Cleared / Escaped arrest!)',
        accentColor: escapedColor ?? const Color(0xFFFF9F68),
      );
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
          actionsOverflowButtonSpacing: 6,
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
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
                  AppStrings.t(title),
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
            AppStrings.t(description),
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
              setState(() {
                _addInventoryItem(
                  _InventoryItem(
                    id: 'stolen_luxury_watch',
                    name: 'Luxury Watch',
                    description: 'Stolen timepiece • Sell for cash or claim +2 Wealth',
                    category: 'Stolen',
                    iconKey: 'watch',
                    sellValue: 550,
                    consumable: true,
                    wealthDelta: 2,
                  ),
                );
              });
              _applyChanges(
                cash: 250,
                skills: 3,
                title: 'Pulled Off a Theft',
                detail:
                    'You snatched \$250 cash and a Luxury Watch (added to Inventory)! (+3 Skills)',
                accentColor: const Color(0xFFFFD166),
              );
            } else {
              _sentenceToJail(
                crime: 'Theft',
                juvenileYears: 1 + _random.nextInt(2),
                adultYears: 2 + _random.nextInt(2),
                extraDetail: 'Police caught you with the stolen case and fined you \$350.',
              );
              setState(() => _cash = (_cash - 350).clamp(0, 999999999));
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
              setState(() {
                _addInventoryItem(
                  _InventoryItem(
                    id: 'stolen_luxury_watch',
                    name: 'Luxury Watch',
                    description: 'Stolen timepiece • Sell for cash or claim +2 Wealth',
                    category: 'Stolen',
                    iconKey: 'watch',
                    sellValue: 550,
                    consumable: true,
                    wealthDelta: 2,
                  ),
                );
              });
              _applyChanges(
                cash: 350,
                health: -4,
                powers: -10,
                title: 'Heist with ${_origin.signaturePower.name}',
                detail:
                    'You used ${_origin.signaturePower.name} to bypass security and stole \$350 + a Luxury Watch (added to Inventory)! (-4 Health, -10 Mana)',
                accentColor: _origin.accentColor,
              );
            } else {
              _sentenceToJail(
                crime: 'Grand Theft',
                juvenileYears: 1 + _random.nextInt(2),
                adultYears: 2 + _random.nextInt(3),
                extraDetail: 'A silent alarm tripped and police arrested you on the spot!',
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
    final int demand = (_cash * 0.16).round().clamp(180, 4500);
    return _showEventDialog(
      title: 'Deadly Alley Ambush',
      description:
          'A ruthless armed attacker corners you in a dark alley demanding ${_formatCash(demand)} — and raises a blade to kill you!',
      icon: Icons.dangerous_rounded,
      accentColor: AppTheme.exitCoral,
      actionsBuilder: (dialogContext) => [
        TextButton(
          onPressed: () {
            _playTap();
            Navigator.of(dialogContext).pop();
            final int paid = _cash > 0 ? demand.clamp(0, _cash) : demand;
            _applyChanges(
              cash: -paid,
              stress: 6,
              title: 'Paid Off Alley Attacker',
              detail:
                  'You handed over ${_formatCash(paid)} calmly and backed away with your life intact. (-${_formatCash(paid)}, +6 Stress)',
              accentColor: AppTheme.mutedText,
            );
          },
          child: Text(
            '${AppStrings.t('Pay')} ${_formatCash(demand)}',
            style: const TextStyle(color: Color(0xFFFFD166)),
          ),
        ),
        TextButton(
          onPressed: () {
            _playTap();
            Navigator.of(dialogContext).pop();
            final bool escapedClean =
                _random.nextInt(100) < (52 + (_stats.skills * 0.35)).round();
            if (escapedClean) {
              _applyChanges(
                skills: 2,
                stress: 4,
                title: 'Outran Alley Ambush',
                detail:
                    'You bolted down a side street and lost the attacker completely! (+2 Skills, +4 Stress)',
                accentColor: AppTheme.accentCyan,
              );
            } else if (_random.nextInt(100) < 6) {
              _applyChanges(
                health: -_maxHealthCap,
                title: 'Fatally Stabbed While Fleeing!',
                detail:
                    'As you turned to sprint away, the attacker lunged and dealt a fatal strike in the dark alley.',
                accentColor: AppTheme.exitCoral,
              );
            } else {
              _applyChanges(
                cash: -250,
                health: -14,
                stress: 8,
                title: 'Escaped Ambush Wounded',
                detail:
                    'You threw your wallet and sprinted away with a deep cut on your shoulder. (-\$250, -14 Health)',
                accentColor: AppTheme.mutedText,
              );
            }
          },
          child: Text(
            AppStrings.t('Run Away'),
            style: const TextStyle(color: AppTheme.mutedText),
          ),
        ),
        TextButton(
          onPressed: () {
            _playTap(ButtonSoundType.danger);
            Navigator.of(dialogContext).pop();
            final int winChance =
                (32 + (_stats.skills * 0.5) + (_powerScaleTotals.dungeonAtk * 0.8))
                    .round()
                    .clamp(22, 85);
            if (_random.nextInt(100) < winChance) {
              _resolveLethalKillOutcome(
                baseJailChance: 32,
                crimeLabel: 'Homicide (Alley Fight)',
                juvenileYears: 2 + _random.nextInt(2),
                adultYears: 5 + _random.nextInt(5),
                healthDelta: -9,
                skillsGain: 4,
                cashGain: 550,
                escapedTitle: 'Survived Lethal Fight',
                escapedDetail:
                    'In self-defense, you disarmed and fatally struck the attacker before vanishing into the night. (-9 Health, +\$550, +4 Skills)',
                jailedExtraDetail:
                    'You killed the alley attacker, but nearby security cameras caught the fatal blow and police arrested you!',
              );
            } else if (_random.nextInt(100) < 10) {
              _applyChanges(
                health: -_maxHealthCap,
                title: 'Killed in Deadly Alley Ambush!',
                detail:
                    'You fought desperately against the armed attacker, but their blade found a fatal mark.',
                accentColor: AppTheme.exitCoral,
              );
            } else {
              _applyChanges(
                health: -24,
                cash: -300,
                stress: 10,
                title: 'Severely Wounded in Ambush',
                detail:
                    'The attacker overpowered you and left you bleeding in the alley! (-24 Health, -\$300)',
                accentColor: AppTheme.exitCoral,
              );
            }
          },
          child: Text(
            AppStrings.t('Fight to Kill'),
            style: const TextStyle(color: AppTheme.exitCoral),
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
            final int winChance =
                (48 + (_stats.powers * 0.45) + (_powerScaleTotals.dungeonAtk * 0.8))
                    .round()
                    .clamp(35, 92);
            if (_random.nextInt(100) < winChance) {
              _resolveLethalKillOutcome(
                baseJailChance: 20,
                crimeLabel: 'Lethal Force Incident',
                juvenileYears: 2,
                adultYears: 4 + _random.nextInt(4),
                healthDelta: -6,
                skillsGain: 3,
                cashGain: 650,
                escapedTitle:
                    'Eliminated Threat with ${_origin.signaturePower.name}',
                escapedDetail:
                    'You unleashed ${_origin.signaturePower.name} at full force, eliminating the attacker instantly. (-6 Health, +3 Skills, +\$650)',
                jailedExtraDetail:
                    'Your lethal ${_origin.signaturePower.name} strike drew witnesses and investigators arrested you for excessive force!',
                escapedColor: _origin.accentColor,
              );
            } else if (_random.nextInt(100) < 6) {
              _applyChanges(
                health: -_maxHealthCap,
                title: 'Overwhelmed & Killed in Ambush!',
                detail:
                    'Your counterattack faltered under pressure and the ambush ended fatally.',
                accentColor: AppTheme.exitCoral,
              );
            } else {
              _applyChanges(
                health: -18,
                stress: 8,
                title: 'Ambush Overwhelmed You',
                detail:
                    'Your counter faltered under pressure and the attacker slashed you before fleeing! (-18 Health)',
                accentColor: AppTheme.exitCoral,
              );
            }
          },
          icon: Icon(_origin.signaturePower.icon, size: 17),
          label: Text(AppStrings.t('Use ${_origin.signaturePower.name}')),
        ),
      ],
    );
  }

  Future<void> _showArmedHoldupEvent() {
    final int demand = (_cash * 0.20).round().clamp(150, 7500);
    return _showEventDialog(
      title: 'Armed Street Holdup!',
      description:
          'A masked gunman blocks your path in a quiet street, aiming a pistol straight at your chest and shouting: "Empty your pockets — ${_formatCash(demand)} right now or die!"',
      icon: Icons.warning_amber_rounded,
      accentColor: AppTheme.exitCoral,
      actionsBuilder: (dialogContext) => [
        TextButton(
          onPressed: () {
            _playTap();
            Navigator.of(dialogContext).pop();
            final int paid = _cash > 0 ? demand.clamp(0, _cash) : demand;
            _applyChanges(
              cash: -paid,
              stress: 7,
              title: 'Complied with Street Holdup',
              detail:
                  'You kept your hands raised and handed over ${_formatCash(paid)}. The gunman snatched the cash and vanished. (-${_formatCash(paid)}, +7 Stress)',
              accentColor: AppTheme.mutedText,
            );
          },
          child: Text(
            '${AppStrings.t('Hand Over')} ${_formatCash(demand)}',
            style: const TextStyle(color: Color(0xFFFFD166)),
          ),
        ),
        TextButton(
          onPressed: () {
            _playTap();
            Navigator.of(dialogContext).pop();
            final bool escaped =
                _random.nextInt(100) < (46 + (_stats.skills * 0.35)).round();
            if (escaped) {
              _applyChanges(
                skills: 3,
                stress: 5,
                title: 'Escaped Armed Holdup',
                detail:
                    'You ducked behind a parked van and sprinted out of sight before they could fire! (+3 Skills, +5 Stress)',
                accentColor: AppTheme.accentCyan,
              );
            } else if (_random.nextInt(100) < 8) {
              _applyChanges(
                health: -_maxHealthCap,
                title: 'Shot Dead During Holdup!',
                detail:
                    'As you ran, the gunman opened fire and struck a vital spot. You did not survive the street holdup.',
                accentColor: AppTheme.exitCoral,
              );
            } else {
              _applyChanges(
                health: -22,
                cash: -(demand ~/ 2),
                stress: 10,
                title: 'Grazed by Gunfire!',
                detail:
                    'A bullet grazed your arm while running and you dropped ${_formatCash(demand ~/ 2)}! (-22 Health, -${_formatCash(demand ~/ 2)})',
                accentColor: AppTheme.exitCoral,
              );
            }
          },
          child: Text(
            AppStrings.t('Run for Cover'),
            style: const TextStyle(color: AppTheme.mutedText),
          ),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppTheme.exitCoral,
            foregroundColor: Colors.white,
          ),
          onPressed: () {
            _playTap(ButtonSoundType.danger);
            Navigator.of(dialogContext).pop();
            final int winChance =
                (30 + (_stats.skills * 0.5) + (_powerScaleTotals.dungeonAtk * 0.8))
                    .round()
                    .clamp(22, 84);
            if (_random.nextInt(100) < winChance) {
              _resolveLethalKillOutcome(
                baseJailChance: 35,
                crimeLabel: 'Manslaughter (Street Holdup)',
                juvenileYears: 2 + _random.nextInt(2),
                adultYears: 4 + _random.nextInt(5),
                healthDelta: -10,
                skillsGain: 5,
                cashGain: 850,
                escapedTitle: 'Disarmed & Killed Holdup Gunman',
                escapedDetail:
                    'You wrestled the weapon away and fatally stopped the holdup robber, seizing +\$850 from their bag! (-10 Health, +5 Skills, +\$850)',
                jailedExtraDetail:
                    'The holdup robber died in the struggle and prosecutors charged you after witnesses reported the shooting!',
              );
            } else if (_random.nextInt(100) < 13) {
              _applyChanges(
                health: -_maxHealthCap,
                title: 'Killed Fighting Off Gunman!',
                detail:
                    'You lunged at the armed robber, but they pulled the trigger at point-blank range.',
                accentColor: AppTheme.exitCoral,
              );
            } else {
              _applyChanges(
                health: -28,
                cash: -demand,
                stress: 14,
                title: 'Shot & Robbed in Holdup',
                detail:
                    'Your tackle missed! The gunman shot you in the shoulder and took ${_formatCash(demand)}! (-28 Health, -${_formatCash(demand)})',
                accentColor: AppTheme.exitCoral,
              );
            }
          },
          child: Text(AppStrings.t('Fight Back')),
        ),
      ],
    );
  }

  Future<void> _showHomeRobberyEvent() {
    final int stolenLoss = (_cash * 0.15).round().clamp(250, 6000);
    return _showEventDialog(
      title: 'Midnight Home Robbery!',
      description:
          'Glass shatters downstairs at 2 AM! Masked armed burglars have broken into your home ransacking rooms for cash and valuables.',
      icon: Icons.home_outlined,
      accentColor: const Color(0xFFFF9F43),
      actionsBuilder: (dialogContext) => [
        TextButton(
          onPressed: () {
            _playTap();
            Navigator.of(dialogContext).pop();
            final int loss = _cash > 0 ? stolenLoss.clamp(0, _cash) : stolenLoss;
            _applyChanges(
              cash: -loss,
              stress: 8,
              title: 'Hid During Home Robbery',
              detail:
                  'You stayed hidden until the burglars fled with ${_formatCash(loss)} in cash and belongings. You stayed safe. (-${_formatCash(loss)}, +8 Stress)',
              accentColor: AppTheme.mutedText,
            );
          },
          child: Text(
            AppStrings.t('Hide & Let Them Rob'),
            style: const TextStyle(color: Color(0xFFFFD166)),
          ),
        ),
        TextButton(
          onPressed: () {
            _playTap();
            Navigator.of(dialogContext).pop();
            final bool escaped =
                _random.nextInt(100) < (62 + (_stats.skills * 0.25)).round();
            if (escaped) {
              _applyChanges(
                cash: -(stolenLoss ~/ 2),
                stress: 6,
                title: 'Escaped Home Break-In',
                detail:
                    'You slipped out the back door and alerted neighbors! The burglars fled early with only ${_formatCash(stolenLoss ~/ 2)}.',
                accentColor: AppTheme.accentCyan,
              );
            } else if (_random.nextInt(100) < 5) {
              _applyChanges(
                health: -_maxHealthCap,
                title: 'Killed During Home Break-In!',
                detail:
                    'A lookout caught you at the back door and delivered a fatal blow before fleeing.',
                accentColor: AppTheme.exitCoral,
              );
            } else {
              _applyChanges(
                health: -16,
                cash: -stolenLoss,
                stress: 10,
                title: 'Injured Escaping Burglars',
                detail:
                    'A burglar spotted you fleeing and struck you before making off with ${_formatCash(stolenLoss)}. (-16 Health)',
                accentColor: AppTheme.exitCoral,
              );
            }
          },
          child: Text(
            AppStrings.t('Run Out Back'),
            style: const TextStyle(color: AppTheme.mutedText),
          ),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFFF9F43),
            foregroundColor: AppTheme.deepNight,
          ),
          onPressed: () {
            _playTap(ButtonSoundType.danger);
            Navigator.of(dialogContext).pop();
            final int winChance =
                (38 + (_stats.skills * 0.48) + (_powerScaleTotals.dungeonAtk * 0.8))
                    .round()
                    .clamp(28, 88);
            if (_random.nextInt(100) < winChance) {
              _resolveLethalKillOutcome(
                baseJailChance: 22,
                crimeLabel: 'Homicide (Home Defense)',
                juvenileYears: 1 + _random.nextInt(2),
                adultYears: 3 + _random.nextInt(4),
                healthDelta: -8,
                skillsGain: 4,
                cashGain: 1100,
                escapedTitle: 'Defended Home Against Burglars',
                escapedDetail:
                    'You ambushed the armed intruders in the dark and fatally stopped their leader! Their crew fled leaving +\$1,100 in stolen loot. (-8 Health, +4 Skills, +\$1,100)',
                jailedExtraDetail:
                    'You killed an intruder during the break-in, and the court ruled your lethal force went beyond legal self-defense!',
              );
            } else if (_random.nextInt(100) < 9) {
              _applyChanges(
                health: -_maxHealthCap,
                title: 'Murdered by Home Invaders!',
                detail:
                    'Outnumbered in the dark hallway, the armed burglars overwhelmed you fatally.',
                accentColor: AppTheme.exitCoral,
              );
            } else {
              _applyChanges(
                health: -25,
                cash: -stolenLoss,
                stress: 12,
                title: 'Beaten & Robbed at Home',
                detail:
                    'The burglars overpowered you, leaving you injured and stealing ${_formatCash(stolenLoss)}! (-25 Health)',
                accentColor: AppTheme.exitCoral,
              );
            }
          },
          child: Text(AppStrings.t('Fight Intruder')),
        ),
      ],
    );
  }

  Future<void> _showKidnapRansomEvent() {
    final int ransom = (_cash * 0.28).round().clamp(600, 32000);
    return _showEventDialog(
      title: 'Syndicate Kidnapping & Ransom!',
      description:
          'A black van screeches beside you and armed syndicate thugs drag you inside! Their boss demands a ${_formatCash(ransom)} ransom — or they will execute you tonight.',
      icon: Icons.lock_person_rounded,
      accentColor: AppTheme.exitCoral,
      actionsBuilder: (dialogContext) => [
        TextButton(
          onPressed: () {
            _playTap();
            Navigator.of(dialogContext).pop();
            _applyChanges(
              cash: -ransom,
              stress: 12,
              title: 'Paid Kidnapping Ransom',
              detail:
                  'You wired ${_formatCash(ransom)} to the syndicate. They blindfolded you and dumped you alive on the highway edge. (-${_formatCash(ransom)}, +12 Stress)',
              accentColor: const Color(0xFFFFD166),
            );
          },
          child: Text(
            '${AppStrings.t('Give Ransom')} (${_formatCash(ransom)})',
            style: const TextStyle(color: Color(0xFFFFD166)),
          ),
        ),
        TextButton(
          onPressed: () {
            _playTap();
            Navigator.of(dialogContext).pop();
            final int escapeChance =
                (38 + (_stats.skills * 0.3) + (_stats.intelligence * 0.25))
                    .round()
                    .clamp(25, 82);
            if (_random.nextInt(100) < escapeChance) {
              _applyChanges(
                skills: 5,
                intelligence: 3,
                stress: 8,
                title: 'Escaped Syndicate Kidnappers!',
                detail:
                    'You slipped your zip-ties, leaped out at a red light, and vanished without paying a dime! (+5 Skills, +3 Intelligence)',
                accentColor: const Color(0xFF5CF2C7),
              );
            } else if (_random.nextInt(100) < 10) {
              _applyChanges(
                health: -_maxHealthCap,
                title: 'Executed by Kidnappers!',
                detail:
                    'Your escape attempt failed and the ruthless syndicate boss made an example of you.',
                accentColor: AppTheme.exitCoral,
              );
            } else {
              final int halfRansom = ransom ~/ 2;
              _applyChanges(
                health: -26,
                cash: -halfRansom,
                stress: 15,
                title: 'Beaten & Forced to Pay Ransom',
                detail:
                    'The thugs caught you mid-escape, beat you mercilessly, and forced ${_formatCash(halfRansom)} out of your accounts! (-26 Health, -${_formatCash(halfRansom)})',
                accentColor: AppTheme.exitCoral,
              );
            }
          },
          child: Text(
            AppStrings.t('Try to Escape'),
            style: const TextStyle(color: AppTheme.mutedText),
          ),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppTheme.exitCoral,
            foregroundColor: Colors.white,
          ),
          onPressed: () {
            _playTap(ButtonSoundType.danger);
            Navigator.of(dialogContext).pop();
            final int winChance =
                (26 + (_stats.skills * 0.48) + (_powerScaleTotals.dungeonAtk * 0.85))
                    .round()
                    .clamp(20, 84);
            if (_random.nextInt(100) < winChance) {
              _resolveLethalKillOutcome(
                baseJailChance: 38,
                crimeLabel: 'Multiple Homicides (Syndicate Raid)',
                juvenileYears: 3 + _random.nextInt(2),
                adultYears: 6 + _random.nextInt(6),
                healthDelta: -14,
                skillsGain: 6,
                cashGain: 2800,
                escapedTitle: 'Wiped Out Kidnapping Crew!',
                escapedDetail:
                    'You broke free, hijacked a guard\'s weapon, and eliminated the syndicate crew — escaping with their +\$2,800 cash briefcase! (-14 Health, +6 Skills, +\$2,800)',
                jailedExtraDetail:
                    'You killed your syndicate captors during the breakout, and police arrested you at the chaotic warehouse scene!',
              );
            } else if (_random.nextInt(100) < 14) {
              _applyChanges(
                health: -_maxHealthCap,
                title: 'Killed in Syndicate Shootout!',
                detail:
                    'You fought like a lion against the kidnappers, but were gunned down in the hideout.',
                accentColor: AppTheme.exitCoral,
              );
            } else {
              _applyChanges(
                health: -32,
                cash: -ransom,
                stress: 16,
                title: 'Brutalized by Syndicate',
                detail:
                    'The guards overwhelmed you, drained ${_formatCash(ransom)}, and left you barely breathing! (-32 Health, -${_formatCash(ransom)})',
                accentColor: AppTheme.exitCoral,
              );
            }
          },
          child: Text(AppStrings.t('Fight to Kill')),
        ),
      ],
    );
  }

  Future<void> _showHiredAssassinEvent() {
    final int buyout = (_cash * 0.24).round().clamp(900, 36000);
    return _showEventDialog(
      title: 'Hired Assassin Contract!',
      description:
          'A hooded contract killer steps out of the shadows with poisoned twin daggers — someone placed a lethal bounty on your head!',
      icon: Icons.gpp_bad_rounded,
      accentColor: const Color(0xFFFF6B9D),
      actionsBuilder: (dialogContext) => [
        TextButton(
          onPressed: () {
            _playTap();
            Navigator.of(dialogContext).pop();
            _applyChanges(
              cash: -buyout,
              stress: 10,
              title: 'Bought Off the Assassin',
              detail:
                  'You doubled the contractor\'s offer with ${_formatCash(buyout)}. The assassin sheathed their daggers and vanished into the mist. (-${_formatCash(buyout)}, +10 Stress)',
              accentColor: const Color(0xFFFFD166),
            );
          },
          child: Text(
            '${AppStrings.t('Pay Bounty')} (${_formatCash(buyout)})',
            style: const TextStyle(color: Color(0xFFFFD166)),
          ),
        ),
        TextButton(
          onPressed: () {
            _playTap();
            Navigator.of(dialogContext).pop();
            final bool escaped =
                _random.nextInt(100) < (44 + (_stats.skills * 0.35)).round();
            if (escaped) {
              _applyChanges(
                skills: 4,
                stress: 7,
                title: 'Evaded Hired Assassin',
                detail:
                    'You sprinted into a crowded plaza where the assassin couldn\'t strike cleanly! (+4 Skills)',
                accentColor: AppTheme.accentCyan,
              );
            } else if (_random.nextInt(100) < 9) {
              _applyChanges(
                health: -_maxHealthCap,
                title: 'Assassinated by Poison Blade!',
                detail:
                    'The hooded killer caught up in seconds and slipped a poisoned dagger into your back.',
                accentColor: AppTheme.exitCoral,
              );
            } else {
              _applyChanges(
                health: -24,
                stress: 12,
                title: 'Poisoned While Fleeing Assassin',
                detail:
                    'A poisoned throwing knife clipped your side before bystanders scared the killer away! (-24 Health)',
                accentColor: AppTheme.exitCoral,
              );
            }
          },
          child: Text(
            AppStrings.t('Run to Crowd'),
            style: const TextStyle(color: AppTheme.mutedText),
          ),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFFF6B9D),
            foregroundColor: AppTheme.deepNight,
          ),
          onPressed: () {
            _playTap(ButtonSoundType.danger);
            Navigator.of(dialogContext).pop();
            final int winChance =
                (28 + (_stats.skills * 0.5) + (_powerScaleTotals.dungeonAtk * 0.85))
                    .round()
                    .clamp(22, 86);
            if (_random.nextInt(100) < winChance) {
              _resolveLethalKillOutcome(
                baseJailChance: 28,
                crimeLabel: 'Homicide (Assassin Duel)',
                juvenileYears: 2,
                adultYears: 4 + _random.nextInt(5),
                healthDelta: -12,
                skillsGain: 6,
                cashGain: 2400,
                escapedTitle: 'Slain the Hired Assassin!',
                escapedDetail:
                    'In a razor-close duel, you countered their poisoned strike and fatally defeated the assassin, taking their +\$2,400 contract pouch! (-12 Health, +6 Skills, +\$2,400)',
                jailedExtraDetail:
                    'You killed the assassin in a public district and detectives detained you pending murder investigation!',
                escapedColor: const Color(0xFF5CF2C7),
              );
            } else if (_random.nextInt(100) < 13) {
              _applyChanges(
                health: -_maxHealthCap,
                title: 'Executed by Hired Assassin!',
                detail:
                    'The contract killer outmatched your defenses and fulfilled the deadly bounty on your life.',
                accentColor: AppTheme.exitCoral,
              );
            } else {
              _applyChanges(
                health: -30,
                stress: 14,
                title: 'Barely Survived Assassin Duel',
                detail:
                    'You took severe poison slashes before police sirens forced the assassin to retreat! (-30 Health)',
                accentColor: AppTheme.exitCoral,
              );
            }
          },
          child: Text(AppStrings.t('Fight to Kill')),
        ),
      ],
    );
  }

  Future<void> _showGangShakedownEvent() {
    final int demand = (_cash * 0.15).round().clamp(220, 5500);
    return _showEventDialog(
      title: 'Street Gang Shakedown!',
      description:
          'A ruthless street gang corners you on the block demanding ${_formatCash(demand)} in "protection money" — or things will get bloody fast!',
      icon: Icons.groups_rounded,
      accentColor: const Color(0xFFFF9F68),
      actionsBuilder: (dialogContext) => [
        TextButton(
          onPressed: () {
            _playTap();
            Navigator.of(dialogContext).pop();
            final int paid = _cash > 0 ? demand.clamp(0, _cash) : demand;
            _applyChanges(
              cash: -paid,
              stress: 5,
              title: 'Paid Gang Protection Money',
              detail:
                  'You paid ${_formatCash(paid)} to keep the peace and walked away without a scratch. (-${_formatCash(paid)}, +5 Stress)',
              accentColor: AppTheme.mutedText,
            );
          },
          child: Text(
            '${AppStrings.t('Pay')} ${_formatCash(demand)}',
            style: const TextStyle(color: Color(0xFFFFD166)),
          ),
        ),
        TextButton(
          onPressed: () {
            _playTap();
            Navigator.of(dialogContext).pop();
            final bool escaped =
                _random.nextInt(100) < (54 + (_stats.skills * 0.35)).round();
            if (escaped) {
              _applyChanges(
                skills: 2,
                stress: 4,
                title: 'Outran Street Gang',
                detail:
                    'You vaulted a fence and escaped the gang before they could surround you! (+2 Skills)',
                accentColor: AppTheme.accentCyan,
              );
            } else if (_random.nextInt(100) < 6) {
              _applyChanges(
                health: -_maxHealthCap,
                title: 'Beaten to Death by Gang!',
                detail:
                    'The gang cornered you at a dead end and the brutal assault proved fatal.',
                accentColor: AppTheme.exitCoral,
              );
            } else {
              _applyChanges(
                health: -18,
                cash: -(demand ~/ 2),
                stress: 9,
                title: 'Roughly Beaten While Fleeing',
                detail:
                    'The gang caught up, roughed you up, and snatched ${_formatCash(demand ~/ 2)}! (-18 Health)',
                accentColor: AppTheme.exitCoral,
              );
            }
          },
          child: Text(
            AppStrings.t('Run Away'),
            style: const TextStyle(color: AppTheme.mutedText),
          ),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFFF9F68),
            foregroundColor: AppTheme.deepNight,
          ),
          onPressed: () {
            _playTap(ButtonSoundType.danger);
            Navigator.of(dialogContext).pop();
            final int winChance =
                (32 + (_stats.skills * 0.48) + (_powerScaleTotals.dungeonAtk * 0.8))
                    .round()
                    .clamp(24, 86);
            if (_random.nextInt(100) < winChance) {
              _resolveLethalKillOutcome(
                baseJailChance: 40,
                crimeLabel: 'Homicide (Gang Brawl)',
                juvenileYears: 2 + _random.nextInt(2),
                adultYears: 5 + _random.nextInt(5),
                healthDelta: -11,
                skillsGain: 5,
                cashGain: 1300,
                escapedTitle: 'Defeated Street Gang Leader',
                escapedDetail:
                    'You took down the gang leader in a brutal street brawl! The rest scattered leaving +\$1,300 behind. (-11 Health, +5 Skills, +\$1,300)',
                jailedExtraDetail:
                    'The gang leader died from the street fight, and multiple witnesses gave your description to police!',
              );
            } else if (_random.nextInt(100) < 10) {
              _applyChanges(
                health: -_maxHealthCap,
                title: 'Killed in Gang Shakedown!',
                detail:
                    'Overwhelmed by the armed gang members, you did not survive the street brawl.',
                accentColor: AppTheme.exitCoral,
              );
            } else {
              _applyChanges(
                health: -26,
                cash: -demand,
                stress: 12,
                title: 'Jumped & Robbed by Gang',
                detail:
                    'The gang overpowered you, left you bruised on the curb, and stole ${_formatCash(demand)}! (-26 Health)',
                accentColor: AppTheme.exitCoral,
              );
            }
          },
          child: Text(AppStrings.t('Fight Back')),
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

  static const List<_JobRole> _availableJobs = [
    // ===== CYBER TECH INSTITUTE CAREERS =====
    _JobRole(
      id: 'computer_systems',
      title: 'Computer Systems Analyst',
      sector: 'Cyber Tech Degree',
      minAge: 18,
      yearlySalary: 48000,
      shiftPay: 5200,
      synergyOriginId: 'hacker',
      schemeTitle: 'Hack Company System & Demand Ransom',
      schemeSuccessLog:
          'You locked down the company servers and demanded an untraceable ransom payout!',
      schemeFailLog:
          'Cybersecurity traced the breach straight to your terminal. You were fired and fined!',
      schemeReward: 24000,
      icon: Icons.computer_rounded,
      requiresHigherEd: true,
      requiredAcademyId: 'cyber_institute',
    ),
    _JobRole(
      id: 'cybersecurity_engineer',
      title: 'Cybersecurity Engineer',
      sector: 'Cyber Tech Degree',
      minAge: 18,
      yearlySalary: 72000,
      shiftPay: 7800,
      synergyOriginId: 'hacker',
      schemeTitle: 'Sell Zero-Day Exploit on Darknet',
      schemeSuccessLog:
          'You quietly copied a classified firewall flaw and sold it to an anonymous broker!',
      schemeFailLog:
          'Security logs exposed your download. You were terminated and fined!',
      schemeReward: 36000,
      icon: Icons.security_rounded,
      requiresHigherEd: true,
      requiredAcademyId: 'cyber_institute',
    ),
    _JobRole(
      id: 'ai_architect',
      title: 'AI & Robotics Architect',
      sector: 'Cyber Tech Degree',
      minAge: 18,
      yearlySalary: 105000,
      shiftPay: 11500,
      synergyOriginId: 'alien',
      schemeTitle: 'Divert Automated Trading Bot',
      schemeSuccessLog:
          'Your custom algorithm skimmed high-frequency trades straight into your vault!',
      schemeFailLog:
          'Regulators flagged the rogue algorithm and terminated your contract!',
      schemeReward: 52000,
      icon: Icons.memory_rounded,
      requiresHigherEd: true,
      requiredAcademyId: 'cyber_institute',
    ),

    // ===== ARCANE MAGICIAN ACADEMY CAREERS =====
    _JobRole(
      id: 'arcane_alchemist',
      title: 'Arcane Alchemist',
      sector: 'Magician Academy Degree',
      minAge: 18,
      yearlySalary: 54000,
      shiftPay: 5800,
      synergyOriginId: 'priest',
      schemeTitle: 'Brew Secret Forbidden Elixir',
      schemeSuccessLog:
          'Nobles paid top dollar in secret for your luminous rare elixir!',
      schemeFailLog:
          'The Alchemy Guild caught your unauthorized batch and revoked your lab pass!',
      schemeReward: 28000,
      icon: Icons.science_rounded,
      requiresHigherEd: true,
      requiredAcademyId: 'magician_academy',
    ),
    _JobRole(
      id: 'rune_researcher',
      title: 'Rune Enchantment Researcher',
      sector: 'Magician Academy Degree',
      minAge: 18,
      yearlySalary: 78000,
      shiftPay: 8400,
      synergyOriginId: 'alien',
      schemeTitle: 'Smuggle Ancient Mana Crystals',
      schemeSuccessLog:
          'You siphoned pure research crystals without tripping a single ward!',
      schemeFailLog:
          'Ward alarms caught you red-handed — dismissed and fined!',
      schemeReward: 40000,
      icon: Icons.auto_fix_high_rounded,
      requiresHigherEd: true,
      requiredAcademyId: 'magician_academy',
    ),
    _JobRole(
      id: 'spellcraft_scholar',
      title: 'Arcane Guild Archmage Aide',
      sector: 'Magician Academy Degree',
      minAge: 18,
      yearlySalary: 102000,
      shiftPay: 11000,
      synergyOriginId: 'priest',
      schemeTitle: 'Auction Sealed Grimoire Copies',
      schemeSuccessLog:
          'Collectors fought over your hand-copied forbidden spells!',
      schemeFailLog:
          'The High Archmage traced your mana signature and dismissed you!',
      schemeReward: 50000,
      icon: Icons.auto_stories_rounded,
      requiresHigherEd: true,
      requiredAcademyId: 'magician_academy',
    ),

    // ===== VANGUARD COMBAT ACADEMY CAREERS =====
    _JobRole(
      id: 'elite_security',
      title: 'Elite Security Specialist',
      sector: 'Combat Academy Degree',
      minAge: 18,
      yearlySalary: 52000,
      shiftPay: 5600,
      synergyOriginId: 'poor',
      schemeTitle: 'Collect Secret Protection Fee',
      schemeSuccessLog:
          'Wealthy merchants gladly paid extra under the table for your protection!',
      schemeFailLog:
          'A client reported your side arrangement to headquarters — fired!',
      schemeReward: 26000,
      icon: Icons.shield_rounded,
      requiresHigherEd: true,
      requiredAcademyId: 'knight_academy',
    ),
    _JobRole(
      id: 'expedition_captain',
      title: 'Dungeon Expedition Captain',
      sector: 'Combat Academy Degree',
      minAge: 18,
      yearlySalary: 76000,
      shiftPay: 8200,
      synergyOriginId: 'poor',
      schemeTitle: 'Pocket Unlisted Boss Relic',
      schemeSuccessLog:
          'You quietly secured a rare monster relic before the guild ledger recorded it!',
      schemeFailLog:
          'Guild inspectors discovered the missing relic and suspended your rank!',
      schemeReward: 38000,
      icon: Icons.local_fire_department_rounded,
      requiresHigherEd: true,
      requiredAcademyId: 'knight_academy',
    ),
    _JobRole(
      id: 'tactical_contractor',
      title: 'Tactical Defense Contractor',
      sector: 'Combat Academy Degree',
      minAge: 18,
      yearlySalary: 98000,
      shiftPay: 10500,
      synergyOriginId: 'royalty',
      schemeTitle: 'Broker High-Risk Mercenary Deal',
      schemeSuccessLog:
          'You negotiated a massive confidential defense contract with huge commission!',
      schemeFailLog:
          'The deal collapsed under scrutiny and you were fined and dismissed!',
      schemeReward: 48000,
      icon: Icons.military_tech_rounded,
      requiresHigherEd: true,
      requiredAcademyId: 'knight_academy',
    ),

    // ===== ROYAL GOVERNANCE ACADEMY CAREERS =====
    _JobRole(
      id: 'corporate_aide',
      title: 'Corporate Executive Aide',
      sector: 'Governance Academy Degree',
      minAge: 18,
      yearlySalary: 58000,
      shiftPay: 6200,
      synergyOriginId: 'alien',
      schemeTitle: 'Sway Boardroom for Secret Bonus',
      schemeSuccessLog:
          'You subtly influenced the executives to sign off on a confidential bonus wired straight to you!',
      schemeFailLog:
          'An internal auditor noticed the unauthorized transfer. You lost your job and paid a heavy fine!',
      schemeReward: 30000,
      icon: Icons.apartment_rounded,
      requiresHigherEd: true,
      requiredAcademyId: 'royal_governance',
    ),
    _JobRole(
      id: 'court_advisor',
      title: 'Royal Court Advisor',
      sector: 'Governance Academy Degree',
      minAge: 18,
      yearlySalary: 84000,
      shiftPay: 9000,
      synergyOriginId: 'royalty',
      schemeTitle: 'Issue Decree for Noble Levy',
      schemeSuccessLog:
          'Backed by commanding authority, rival nobles paid your treasury levy without protest!',
      schemeFailLog:
          'A rival faction exposed your decree and had you dismissed from court with a fine!',
      schemeReward: 44000,
      icon: Icons.account_balance_rounded,
      requiresHigherEd: true,
      requiredAcademyId: 'royal_governance',
    ),
    _JobRole(
      id: 'diplomatic_minister',
      title: 'Diplomatic Trade Minister',
      sector: 'Governance Academy Degree',
      minAge: 18,
      yearlySalary: 115000,
      shiftPay: 12500,
      synergyOriginId: 'royalty',
      schemeTitle: 'Skim Foreign Tariff Commission',
      schemeSuccessLog:
          'Your silver tongue secured a lucrative private cut from a cross-border trade pact!',
      schemeFailLog:
          'Foreign envoys leaked the arrangement — you were recalled and fined!',
      schemeReward: 60000,
      icon: Icons.public_rounded,
      requiresHigherEd: true,
      requiredAcademyId: 'royal_governance',
    ),

    // ===== NON-DEGREE CAREERS (Open to Age 16+, No Academy Required) =====
    _JobRole(
      id: 'cafe_barista',
      title: 'Cafe Barista & Server',
      sector: 'Service (Non-Degree)',
      minAge: 16,
      yearlySalary: 16500,
      shiftPay: 1800,
      synergyOriginId: 'poor',
      schemeTitle: 'Run VIP After-Hours Espresso Bar',
      schemeSuccessLog:
          'Night-owl patrons tipped generously for your secret after-hours lounge!',
      schemeFailLog:
          'The cafe owner walked in unexpectedly and fired you on the spot!',
      schemeReward: 6500,
      icon: Icons.local_cafe_rounded,
    ),
    _JobRole(
      id: 'retail_cashier',
      title: 'Retail Store Associate',
      sector: 'Retail (Non-Degree)',
      minAge: 16,
      yearlySalary: 19000,
      shiftPay: 2100,
      synergyOriginId: 'poor',
      schemeTitle: 'Flip Limited Edition Backroom Stock',
      schemeSuccessLog:
          'Collectors paid triple for the rare stock you set aside!',
      schemeFailLog:
          'Inventory cameras caught the missing stock — fired and fined!',
      schemeReward: 7800,
      icon: Icons.store_rounded,
    ),
    _JobRole(
      id: 'dock_laborer',
      title: 'Warehouse & Dock Worker',
      sector: 'Manual Labor (Non-Degree)',
      minAge: 16,
      yearlySalary: 23000,
      shiftPay: 2500,
      synergyOriginId: 'poor',
      schemeTitle: 'Skim Unmarked Cargo Crate',
      schemeSuccessLog:
          'You slipped an untracked crate of high-end parts off the dock for a quick payout!',
      schemeFailLog:
          'The dock foreman caught you tampering with inventory and fired you on the spot!',
      schemeReward: 9500,
      icon: Icons.local_shipping_rounded,
    ),
    _JobRole(
      id: 'delivery_driver',
      title: 'Express Delivery Driver',
      sector: 'Logistics (Non-Degree)',
      minAge: 16,
      yearlySalary: 26500,
      shiftPay: 2900,
      synergyOriginId: 'poor',
      schemeTitle: 'Deliver High-Paying Mystery Parcel',
      schemeSuccessLog:
          'You made a lightning-fast midnight drop for a wealthy client who paid in crisp bills!',
      schemeFailLog:
          'A checkpoint inspection derailed the drop and cost you your route!',
      schemeReward: 11500,
      icon: Icons.delivery_dining_rounded,
    ),
    _JobRole(
      id: 'sanctuary_director',
      title: 'Sanctuary & Charity Worker',
      sector: 'Community (Non-Degree)',
      minAge: 16,
      yearlySalary: 28000,
      shiftPay: 3100,
      synergyOriginId: 'priest',
      schemeTitle: 'Channel Blessing for Grand Donation Drive',
      schemeSuccessLog:
          'Your radiant aura moved wealthy patrons to pour generous offerings into your cause!',
      schemeFailLog:
          'Skeptics questioned your methods and suspended your position pending review.',
      schemeReward: 13000,
      icon: Icons.volunteer_activism_rounded,
    ),
    _JobRole(
      id: 'underground_broker',
      title: 'Night Courier & Street Broker',
      sector: 'Underground (Non-Degree)',
      minAge: 16,
      yearlySalary: 34000,
      shiftPay: 3800,
      synergyOriginId: 'poor',
      schemeTitle: 'Hijack Rival Syndicate Drop',
      schemeSuccessLog:
          'Your instincts led you to the drop first — you vanished with the entire cash briefcase!',
      schemeFailLog:
          'It was a setup! You took a beating escaping and lost your broker contacts.',
      schemeReward: 18000,
      icon: Icons.nightlight_round,
    ),
  ];

  bool _academyBoostsJob(_JobRole job) {
    if (job.requiredAcademyId != null &&
        _currentAcademy?.id == job.requiredAcademyId) {
      return true;
    }
    return _currentAcademy?.boostedJobIds.contains(job.id) ?? false;
  }

  int _effectiveJobSalary(_JobRole job) {
    final double base = _academyBoostsJob(job)
        ? job.yearlySalary * 1.25
        : job.yearlySalary.toDouble();
    return (base * _jobRankMultiplier).round();
  }

  int _effectiveShiftPay(_JobRole job) {
    final double base = _academyBoostsJob(job)
        ? job.shiftPay * 1.25
        : job.shiftPay.toDouble();
    return (base * _jobRankMultiplier).round();
  }

  /// Picks an independent dream for a child influenced by their inherited genes.
  String _rollChildDream(_FamilyMember child) {
    final int hp = child.geneHealth ?? 55;
    final int intel = child.geneIntelligence ?? 50;
    final int wlt = child.geneWealth ?? 40;
    final int skl = child.geneSkills ?? 50;
    final int mp = child.genePowers ?? 15;

    final int advWeight = (25 + ((hp + skl) ~/ 5) + (mp ~/ 2)).clamp(20, 70);
    final int scholarWeight = (20 + (intel ~/ 2) + (mp ~/ 2)).clamp(20, 65);
    final int careerWeight = _isActiveRoyal
        ? 0
        : (25 + ((intel + wlt) ~/ 4)).clamp(20, 65);
    final int royalWeight = _isActiveRoyal ? (32 + (wlt ~/ 3)) : 0;

    final int total = advWeight + scholarWeight + careerWeight + royalWeight;
    int roll = _random.nextInt(total);
    if (roll < advWeight) return 'adventurer';
    roll -= advWeight;
    if (roll < scholarWeight) return 'scholar';
    roll -= scholarWeight;
    if (roll < careerWeight) return 'career';
    return 'royal_heir';
  }

  String _pickAcademyIdForChild(_FamilyMember child) {
    final int intel = child.geneIntelligence ?? 50;
    final int skl = child.geneSkills ?? 50;
    final int mp = child.genePowers ?? 15;
    if (_isActiveRoyal && child.childDream == 'royal_heir') {
      return 'royal_governance';
    }
    if (child.childDream == 'adventurer') {
      return _random.nextBool() ? 'knight_academy' : 'magician_academy';
    }
    final List<String> pool = [];
    if (intel >= skl && intel >= 55) pool.add('cyber_institute');
    if (mp >= 18) pool.add('magician_academy');
    if (skl >= 55) pool.add('knight_academy');
    if (_isActiveRoyal || (child.geneWealth ?? 40) >= 55) {
      pool.add('royal_governance');
    }
    if (pool.isEmpty) {
      pool.addAll(const [
        'cyber_institute',
        'magician_academy',
        'knight_academy',
        'royal_governance',
      ]);
    }
    return pool[_random.nextInt(pool.length)];
  }

  _JobRole _pickJobForChild({String? academyId, bool nonDegreeOnly = false}) {
    final List<_JobRole> matching = nonDegreeOnly
        ? _availableJobs.where((j) => j.requiredAcademyId == null).toList()
        : academyId != null
            ? _availableJobs
                .where((j) => j.requiredAcademyId == academyId)
                .toList()
            : _availableJobs;
    final List<_JobRole> pool = matching.isNotEmpty ? matching : _availableJobs;
    return pool[_random.nextInt(pool.length)];
  }

  /// Advances a child's own independent life decisions, studies, career, or
  /// Dungeon Adventurer progression each year so the player can step right into
  /// their developed life upon death/rebirth!
  void _advanceChildAutonomousLife(_FamilyMember child) {
    if (!child.hasGenes) {
      _assignRandomGenes(child, originId: _origin.id);
    }
    child.childDream ??= _rollChildDream(child);

    // 1. Age 5: Start Elementary School
    if (child.age == 5) {
      child.childAcademyId = 'elementary_school';
      child.childStatus = 'Starlight Elementary';
      _logs.add(
        _LifeLogEntry(
          age: _age,
          title: '${child.name} Started School!',
          detail:
              'Your ${child.relation.toLowerCase()} ${child.name} (Age 5) started Starlight Elementary and already dreams of becoming a ${child.dreamLabel}!',
          accentColor: child.dreamColor,
        ),
      );
      return;
    }

    // 2. Age 10: Adventurer-hearted children join the Adventurers Guild on their own!
    if (child.age == 10 &&
        (child.childDream == 'adventurer' || _random.nextInt(100) < 18)) {
      child.childDream = 'adventurer';
      child.childGuildRank = 'F-Rank';
      child.childJobId = null;
      child.childStatus = 'F-Rank Dungeon Adventurer';
      _logs.add(
        _LifeLogEntry(
          age: _age,
          title: '${child.name} Became a Dungeon Adventurer!',
          detail:
              '${child.name} (Age 10) made their own choice and registered at the Adventurers Guild as an F-Rank Dungeon Adventurer!',
          accentColor: AppTheme.exitCoral,
        ),
      );
    }

    // 3. Age 12: Start High School
    if (child.age == 12) {
      child.childAcademyId = 'high_school';
      if (child.childGuildRank == null) {
        child.childStatus = 'City High School';
      }
    }

    // 4. Age 16: Some career-minded non-royal teens take a non-degree job early
    if (child.age == 16 &&
        !_isActiveRoyal &&
        child.childDream == 'career' &&
        child.childGuildRank == null &&
        child.childJobId == null &&
        _random.nextInt(100) < 45) {
      final _JobRole job = _pickJobForChild(nonDegreeOnly: true);
      child.childJobId = job.id;
      child.childJobRank = 0;
      child.childStatus = '${_jobRankTitles[0]} • ${job.title}';
      _logs.add(
        _LifeLogEntry(
          age: _age,
          title: '${child.name} Started Working!',
          detail:
              '${child.name} (Age 16) decided to earn their own money and got hired as a ${job.title}!',
          accentColor: const Color(0xFF5CF2C7),
        ),
      );
    }

    // 5. Age 18: Major independent adult life choice!
    if (child.age == 18) {
      if (child.childDream == 'adventurer' || child.childGuildRank != null) {
        child.childDream = 'adventurer';
        child.childGuildRank ??= 'F-Rank';
        child.childJobId = null;
        child.childAcademyId = 'knight_academy';
        child.childStatus = '${child.childGuildRank} Dungeon Adventurer';
        _logs.add(
          _LifeLogEntry(
            age: _age,
            title: '${child.name} Chose the Dungeon Adventurer Path!',
            detail:
                'At Age 18, ${child.name} committed full-time to Dungeon Raiding (${child.childGuildRank}) and combat mastery at Vanguard Combat Academy!',
            accentColor: AppTheme.exitCoral,
          ),
        );
      } else if (child.childDream == 'career' && !_isActiveRoyal) {
        final String acadId = _pickAcademyIdForChild(child);
        child.childAcademyId = acadId;
        final _AcademyOption acad = _availableAcademies.firstWhere(
          (a) => a.id == acadId,
          orElse: () => _availableAcademies[2],
        );
        if (child.childJobId == null) {
          final _JobRole job = _pickJobForChild(academyId: acadId);
          child.childJobId = job.id;
          child.childJobRank = 0;
          child.childStatus = '${_jobRankTitles[0]} • ${job.title}';
          _logs.add(
            _LifeLogEntry(
              age: _age,
              title: '${child.name} Launched Their Career!',
              detail:
                  'At Age 18, ${child.name} chose ${acad.name} and landed a career as a ${job.title}!',
              accentColor: const Color(0xFF5CF2C7),
            ),
          );
        }
      } else {
        // Scholar or Royal Heir path: enroll in Final Academy
        final String acadId = _pickAcademyIdForChild(child);
        child.childAcademyId = acadId;
        final _AcademyOption acad = _availableAcademies.firstWhere(
          (a) => a.id == acadId,
          orElse: () => _availableAcademies[2],
        );
        child.childStatus = 'Studying at ${acad.name}';
        _logs.add(
          _LifeLogEntry(
            age: _age,
            title: '${child.name} Enrolled in ${acad.name}!',
            detail:
                'At Age 18, ${child.name} independently chose to study at ${acad.name} (${acad.specialty})!',
            accentColor: acad.accentColor,
          ),
        );
      }
    }

    // 6. Yearly autonomous growth & progression!
    if (child.age >= 5 && child.age <= 17) {
      child.geneIntelligence =
          ((child.geneIntelligence ?? 50) + 1 + _random.nextInt(2))
              .clamp(15, 98);
      child.geneSkills =
          ((child.geneSkills ?? 50) + 1 + _random.nextInt(2)).clamp(15, 98);
    }

    if (child.childGuildRank != null) {
      // Autonomous Dungeon Adventurer progression
      final int rankIdx =
          _hunterRanks.indexOf(child.childGuildRank!).clamp(0, _hunterRanks.length - 1);
      final int raidEarnings =
          (rankIdx + 1) * (1200 + _random.nextInt(1800));
      child.netCash += raidEarnings;
      child.geneSkills =
          ((child.geneSkills ?? 50) + 1 + _random.nextInt(2)).clamp(15, 100);
      child.genePowers =
          ((child.genePowers ?? 15) + 1 + _random.nextInt(2)).clamp(5, 95);
      child.geneHealth =
          ((child.geneHealth ?? 60) + _random.nextInt(2)).clamp(25, 100);

      if (rankIdx < _hunterRanks.length - 1 && _random.nextInt(100) < 24) {
        final String nextRank = _hunterRanks[rankIdx + 1];
        child.childGuildRank = nextRank;
        child.childStatus = '$nextRank Dungeon Adventurer';
        _logs.add(
          _LifeLogEntry(
            age: _age,
            title: '${child.name} Promoted to $nextRank!',
            detail:
                'Your ${child.relation.toLowerCase()} ${child.name} cleared a dangerous dungeon on their own and rose to $nextRank Adventurer! (Personal Cash: ${_formatCash(child.netCash)})',
            accentColor: AppTheme.exitCoral,
          ),
        );
      } else {
        child.childStatus = '${child.childGuildRank} Dungeon Adventurer';
      }
    } else if (child.childJobId != null) {
      // Autonomous Career progression
      final _JobRole job = _availableJobs.firstWhere(
        (j) => j.id == child.childJobId,
        orElse: () => _availableJobs.first,
      );
      final int annualPay =
          (job.yearlySalary * (1.0 + child.childJobRank * 0.35)).round();
      child.netCash += annualPay;
      child.geneIntelligence =
          ((child.geneIntelligence ?? 50) + _random.nextInt(2)).clamp(15, 100);
      child.geneSkills =
          ((child.geneSkills ?? 50) + 1).clamp(15, 100);
      child.geneWealth =
          ((child.geneWealth ?? 40) + _random.nextInt(2)).clamp(10, 100);

      if (child.childJobRank < _jobRankTitles.length - 1 &&
          _random.nextInt(100) < 20) {
        child.childJobRank++;
        final String rankTitle = _jobRankTitles[child.childJobRank];
        child.childStatus = '$rankTitle • ${job.title}';
        _logs.add(
          _LifeLogEntry(
            age: _age,
            title: '${child.name} Promoted to $rankTitle!',
            detail:
                '${child.name} was promoted to $rankTitle (${job.title}) through hard work! (Personal Cash: ${_formatCash(child.netCash)})',
            accentColor: const Color(0xFF5CF2C7),
          ),
        );
      } else {
        child.childStatus =
            '${_jobRankTitles[child.childJobRank]} • ${job.title}';
      }
    } else if (child.age >= 18) {
      // Autonomous Academy Scholar progression
      child.geneIntelligence =
          ((child.geneIntelligence ?? 50) + 2 + _random.nextInt(2))
              .clamp(15, 100);
      child.genePowers =
          ((child.genePowers ?? 15) + 1 + _random.nextInt(3)).clamp(5, 95);
      child.geneSkills =
          ((child.geneSkills ?? 50) + 1 + _random.nextInt(2)).clamp(15, 100);

      // At Age 21+, non-royal scholars graduate into their chosen Degree Job or Guild!
      if (child.age >= 21 && !_isActiveRoyal) {
        if (_random.nextInt(100) < 68) {
          final _JobRole job = _pickJobForChild(academyId: child.childAcademyId);
          child.childJobId = job.id;
          child.childJobRank = 1; // Starts at Staff with degree!
          child.childStatus = '${_jobRankTitles[1]} • ${job.title}';
          _logs.add(
            _LifeLogEntry(
              age: _age,
              title: '${child.name} Graduated & Got Hired!',
              detail:
                  'After finishing their Academy studies, ${child.name} independently joined as a ${_jobRankTitles[1]} ${job.title}!',
              accentColor: const Color(0xFF5CF2C7),
            ),
          );
        } else {
          child.childDream = 'adventurer';
          child.childGuildRank = 'E-Rank';
          child.childStatus = 'E-Rank Dungeon Adventurer';
          _logs.add(
            _LifeLogEntry(
              age: _age,
              title: '${child.name} Graduated into Dungeon Raiding!',
              detail:
                  'After graduating from the Academy, ${child.name} chose adventure and entered the Guild at E-Rank!',
              accentColor: AppTheme.exitCoral,
            ),
          );
        }
      }
    }
  }

  /// Assign randomized genetic stats to any NPC (parents, partners, relatives).
  void _assignRandomGenes(_FamilyMember person, {String? originId}) {
    final ParentGenes rolled = generateRandomParentGenes(
      name: person.name,
      originId: originId ?? 'general',
      random: _random,
      isSoulmate: person.isSoulmate,
    );
    // Align wealth gene loosely with actual NPC wealth if adult
    int wealthGene = rolled.wealth;
    if (person.age >= 18) {
      if (person.totalNetWorth >= 120000) {
        wealthGene = (75 + _random.nextInt(21)).clamp(10, 96);
      } else if (person.totalNetWorth >= 40000) {
        wealthGene = (52 + _random.nextInt(26)).clamp(10, 95);
      } else if (person.totalNetWorth < 0) {
        wealthGene = (10 + _random.nextInt(22)).clamp(5, 45);
      }
    }
    person.geneHealth = rolled.health;
    person.geneIntelligence = rolled.intelligence;
    person.geneWealth = wealthGene;
    person.geneSkills = rolled.skills;
    person.genePowers = rolled.powers;
  }

  /// Assign realistic randomized cash, debt, and property to any adult NPC.
  void _assignRandomFinances(_FamilyMember person, {bool richBias = false}) {
    if (person.age < 18) {
      person.netCash = 0;
      person.debt = 0;
      person.propertyName = null;
      person.propertyValue = 0;
      return;
    }
    final int tierRoll = _random.nextInt(100) + (richBias ? 25 : 0);
    if (tierRoll >= 92) {
      person.netCash = 35000 + _random.nextInt(115000);
      person.debt = _random.nextInt(100) < 25 ? (2000 + _random.nextInt(12000)) : 0;
      person.propertyName = _random.nextBool()
          ? 'Luxury Penthouse'
          : 'Lakefront Villa';
      person.propertyValue = 110000 + _random.nextInt(110000);
    } else if (tierRoll >= 65) {
      person.netCash = 8000 + _random.nextInt(28000);
      person.debt = _random.nextInt(100) < 45 ? (1500 + _random.nextInt(16000)) : 0;
      person.propertyName =
          _random.nextBool() ? 'Suburban House' : 'Townhouse';
      person.propertyValue = 45000 + _random.nextInt(45000);
    } else if (tierRoll >= 32) {
      person.netCash = 1200 + _random.nextInt(8500);
      person.debt = _random.nextInt(100) < 60 ? (1000 + _random.nextInt(18000)) : 0;
      if (_random.nextInt(100) < 40) {
        person.propertyName = 'City Studio';
        person.propertyValue = 22000 + _random.nextInt(15000);
      } else {
        person.propertyName = null;
        person.propertyValue = 0;
      }
    } else {
      person.netCash = 150 + _random.nextInt(1400);
      person.debt = 4000 + _random.nextInt(38000);
      person.propertyName = null;
      person.propertyValue = 0;
    }
  }

  _FamilyMember? get _currentSpouse {
    for (final m in _family) {
      if (m.isAlive &&
          (m.relation == 'Wife' ||
              m.relation == 'Husband' ||
              m.relation == 'Royal Wife' ||
              m.relation == 'Royal Husband')) {
        return m;
      }
    }
    return null;
  }

  /// Checks illegal adultery risk if currently married.
  /// Returns `true` if CAUGHT (triggers automatic divorce, 50/50 split of BOTH
  /// spouses' money, and arrest/jail for Adultery!).
  bool _checkAndTriggerAdultery({
    required String loverName,
    required int caughtChancePercent,
  }) {
    final _FamilyMember? spouse = _currentSpouse;
    if (spouse == null) return false;
    if (_random.nextInt(100) >= caughtChancePercent) return false;

    final int oldCash = _cash;
    final int spouseNet = spouse.totalNetWorth;
    final int combinedPool = oldCash + spouseNet;
    final int eachShare = (combinedPool / 2).round();
    final int cashDelta = eachShare - oldCash;

    setState(() {
      _family.remove(spouse);
      _cash = eachShare.clamp(-999999999, 999999999);
      _stress = (_stress + 22).clamp(0, 100);
    });

    final String splitDetail =
        'Combined assets (Your ${_formatCash(oldCash)} + ${spouse.name}\'s ${_formatCash(spouseNet)}) were split 50/50 → you kept ${_formatCash(eachShare)} (${cashDelta >= 0 ? '+' : ''}${_formatCash(cashDelta)}).';

    _applyChanges(
      health: -6,
      title: 'CAUGHT COMMITTING ADULTERY!',
      detail:
          '${spouse.name} caught you cheating with $loverName and immediately divorced you! $splitDetail (+22 Stress, -6 Health)',
      accentColor: AppTheme.exitCoral,
    );

    _sentenceToJail(
      crime: 'Adultery',
      juvenileYears: 1,
      adultYears: 1 + _random.nextInt(3),
      extraDetail:
          'Adultery is illegal! Police arrested you following ${spouse.name}\'s report.',
    );
    return true;
  }

  List<_FamilyMember> _generateNeighbors() {
    const List<String> maleNames = [
      'Marcus',
      'Julian',
      'Ronan',
      'Elias',
      'Damian',
      'Tobias',
      'Gideon',
      'Sterling',
    ];
    const List<String> femaleNames = [
      'Evelyn',
      'Celeste',
      'Mona',
      'Valerie',
      'Camille',
      'Iris',
      'Vivienne',
      'Selena',
    ];
    const List<String> lastNames = [
      'Mercer',
      'Sterling',
      'Kensington',
      'Vega',
      'Sinclair',
      'Halloway',
      'Takahashi',
      'Delgado',
    ];
    const List<String> titles = [
      'Neighbor',
      'Neighbor',
      'Wealthy Neighbor',
      'Antique Collector',
      'Car Enthusiast Neighbor',
      'Tech Tycoon Neighbor',
    ];
    final Set<String> used = {};
    String pickName(CharacterGender g) {
      for (int i = 0; i < 20; i++) {
        final f = g == CharacterGender.boy
            ? maleNames[_random.nextInt(maleNames.length)]
            : femaleNames[_random.nextInt(femaleNames.length)];
        final l = lastNames[_random.nextInt(lastNames.length)];
        final full = '$f $l';
        if (used.add(full)) return full;
      }
      return 'Alex Mercer';
    }

    return List.generate(titles.length, (i) {
      final CharacterGender g =
          _random.nextBool() ? CharacterGender.boy : CharacterGender.girl;
      return _FamilyMember(
        name: pickName(g),
        relation: titles[i],
        gender: g,
        age: 24 + _random.nextInt(38),
        bond: 28 + _random.nextInt(34),
      );
    });
  }

  List<_FamilyMember> _generateWorkPeople() {
    const List<String> maleNames = [
      'Victor',
      'Arthur',
      'Kenji',
      'Daniel',
      'Roman',
      'Owen',
      'Hector',
      'Leon',
    ];
    const List<String> femaleNames = [
      'Claire',
      'Sophia',
      'Mei',
      'Hannah',
      'Rachel',
      'Nadia',
      'Tessa',
      'Yuki',
    ];
    const List<String> lastNames = [
      'Chen',
      'Bennett',
      'Park',
      'Alvarez',
      'Grant',
      'Kovacs',
      'Lin',
      'Hayes',
      'Okafor',
      'Vega',
    ];
    final Set<String> used = {};
    String nextName(CharacterGender g) {
      final pool = g == CharacterGender.boy ? maleNames : femaleNames;
      for (int i = 0; i < 20; i++) {
        final c =
            '${pool[_random.nextInt(pool.length)]} ${lastNames[_random.nextInt(lastNames.length)]}';
        if (used.add(c)) return c;
      }
      return '${pool[_random.nextInt(pool.length)]} ${lastNames[_random.nextInt(lastNames.length)]}';
    }

    final CharacterGender supGender =
        _random.nextBool() ? CharacterGender.boy : CharacterGender.girl;
    final List<_FamilyMember> staff = [
      _FamilyMember(
        name: nextName(supGender),
        relation: 'Supervisor',
        gender: supGender,
        age: 32 + _random.nextInt(20),
        bond: 40 + _random.nextInt(25),
      ),
    ];
    for (int i = 0; i < 5; i++) {
      final g = i.isEven ? CharacterGender.girl : CharacterGender.boy;
      staff.add(
        _FamilyMember(
          name: nextName(g),
          relation: 'Colleague',
          gender: g,
          age: 20 + _random.nextInt(24),
          bond: 38 + _random.nextInt(32),
        ),
      );
    }
    return staff;
  }

  int _jobSchemeSuccessChance(_JobRole job) {
    final bool hasSynergy = _origin.id == job.synergyOriginId;
    final bool hasAcademyBonus = _academyBoostsJob(job);
    final int base = (hasSynergy ? 45 : 15) + (hasAcademyBonus ? 12 : 0);
    final int statBoost = (_stats.powers * 0.45 + _stats.intelligence * 0.1).round();
    return (base + statBoost).clamp(15, 95);
  }

  String? _milestoneMessageForAge(int age) {
    return switch (age) {
      5 => 'Stage 1 — Starlight Elementary unlocked! Meet your Principal, Teacher & Classmates in School.',
      6 => 'Store (Vitality Elixir) & Skill Training in Activities are now unlocked!',
      8 => 'Your Role Power Scale (${_origin.signaturePower.name}) awakened! Permanent passive stat caps (0 Mana) now scale as you age — view in Powers.',
      10 => 'Dungeon unlocked in Activities! Tactics Club, Ancient Grimoire & Stage II Power Scale are now available.',
      12 => 'Stage 2 — Promoted to City High School! Meet your new High School Bonds & unlock Secret Mana Training.',
      14 => 'Royal Affairs & Neighborhood Garage Heists are now available!',
      16 => 'Careers & Jobs unlocked in Activities! You can now get a job and use your power at work.',
      18 => 'You are now an adult (Age 18)! Yearly allowance has ended and annual taxes now apply — get a job, raid dungeons, or manage your finances! Open School to choose your Final Academy for career degrees.',
      _ => null,
    };
  }

  static const List<String> _worldNewsEvents = [
    'A massive typhoon swept across the coastal provinces this year.',
    'Word spread that a distant rival kingdom was destroyed in a civil war.',
    'A notorious phantom thief stole a priceless heirloom from the Grand Vault.',
    'A dazzling meteor shower lit up the night sky, inspiring scholars and mages.',
    'A booming merchant guild sent market prices soaring across the capital.',
    'A mysterious dungeon rift briefly opened near the border before sealing shut.',
    'A grand lantern festival filled the city streets with music and celebration.',
    'A harsh summer drought drove food prices up across nearby towns.',
    'A legendary S-Rank adventurer retired after clearing an Abyssal Spire.',
    'Rumors whispered of a secret Black Market auction held at the midnight docks.',
    'Two neighboring empires signed a fragile peace treaty after years of skirmishes.',
    'A rare solar eclipse darkened the sky at noon, startling travelers everywhere.',
    'Town guards launched a citywide crackdown on underground smuggling rings.',
    'A famous alchemist unveiled a new mana-refining technique at the Academy.',
    'An ancient sunken ruin was discovered off the southern cliffs.',
    'Heavy winter blizzards snowed in the northern trade routes for weeks.',
  ];

  static const List<_StoreItem> _normalStoreItems = [
    // Everyday Healing & Vitality
    _StoreItem(
      id: 'store_herbal_tea',
      name: 'Fresh Herbal Tea',
      subtitle: '+2 Health',
      price: 250,
      minAge: 6,
      iconKey: 'healing',
      icon: Icons.local_cafe_rounded,
      healthDelta: 2,
      intelligenceDelta: 0,
      wealthDelta: 0,
      skillsDelta: 0,
      powersDelta: 0,
    ),
    _StoreItem(
      id: 'store_herb_kit',
      name: 'Bandage & Herb Kit',
      subtitle: '+4 Health',
      price: 650,
      minAge: 6,
      iconKey: 'healing',
      icon: Icons.medical_services_rounded,
      healthDelta: 4,
      intelligenceDelta: 0,
      wealthDelta: 0,
      skillsDelta: 0,
      powersDelta: 0,
    ),
    _StoreItem(
      id: 'store_vitamin_tonic',
      name: 'Vitamin & Tonic Pack',
      subtitle: '+6 Health • +2 Mana',
      price: 1400,
      minAge: 6,
      iconKey: 'healing',
      icon: Icons.vaccines_rounded,
      healthDelta: 6,
      intelligenceDelta: 0,
      wealthDelta: 0,
      skillsDelta: 0,
      powersDelta: 2,
    ),
    _StoreItem(
      id: 'store_vitality_elixir',
      name: 'Vitality Elixir',
      subtitle: '+8 Health',
      price: 2200,
      minAge: 6,
      iconKey: 'healing',
      icon: Icons.healing_rounded,
      healthDelta: 8,
      intelligenceDelta: 0,
      wealthDelta: 0,
      skillsDelta: 0,
      powersDelta: 0,
    ),
    _StoreItem(
      id: 'store_apothecary_salve',
      name: 'Royal Apothecary Salve',
      subtitle: '+14 Health',
      price: 4800,
      minAge: 10,
      iconKey: 'healing',
      icon: Icons.health_and_safety_rounded,
      healthDelta: 14,
      intelligenceDelta: 0,
      wealthDelta: 0,
      skillsDelta: 0,
      powersDelta: 0,
    ),

    // Mana Supplies
    _StoreItem(
      id: 'store_mana_dust',
      name: 'Mana Dust Pouch',
      subtitle: '+10 Mana (Powers)',
      price: 1800,
      minAge: 8,
      iconKey: 'bolt',
      icon: Icons.auto_awesome_rounded,
      healthDelta: 0,
      intelligenceDelta: 0,
      wealthDelta: 0,
      skillsDelta: 0,
      powersDelta: 10,
    ),
    _StoreItem(
      id: 'store_runic_crystal',
      name: 'Runic Mana Crystal',
      subtitle: '+15 Mana (Powers)',
      price: 3800,
      minAge: 10,
      iconKey: 'bolt',
      icon: Icons.diamond_outlined,
      healthDelta: 0,
      intelligenceDelta: 0,
      wealthDelta: 0,
      skillsDelta: 0,
      powersDelta: 15,
    ),
    _StoreItem(
      id: 'store_aether_core',
      name: 'Aether Power Core',
      subtitle: '+18 Mana (Powers)',
      price: 6500,
      minAge: 12,
      iconKey: 'bolt',
      icon: Icons.bolt_rounded,
      healthDelta: 0,
      intelligenceDelta: 0,
      wealthDelta: 0,
      skillsDelta: 0,
      powersDelta: 18,
    ),

    // Books & Training Gear
    _StoreItem(
      id: 'store_study_guide',
      name: 'Pocket Study Guide',
      subtitle: '+3 Intelligence',
      price: 950,
      minAge: 6,
      iconKey: 'book',
      icon: Icons.book_rounded,
      healthDelta: 0,
      intelligenceDelta: 3,
      wealthDelta: 0,
      skillsDelta: 0,
      powersDelta: 0,
    ),
    _StoreItem(
      id: 'store_survival_manual',
      name: 'Street Survival Manual',
      subtitle: '+4 Skills',
      price: 1400,
      minAge: 6,
      iconKey: 'book',
      icon: Icons.hiking_rounded,
      healthDelta: 0,
      intelligenceDelta: 0,
      wealthDelta: 0,
      skillsDelta: 4,
      powersDelta: 0,
    ),
    _StoreItem(
      id: 'store_training_bracers',
      name: 'Weighted Training Bracers',
      subtitle: '+6 Skills • +2 Health',
      price: 3500,
      minAge: 10,
      iconKey: 'blade',
      icon: Icons.fitness_center_rounded,
      healthDelta: 2,
      intelligenceDelta: 0,
      wealthDelta: 0,
      skillsDelta: 6,
      powersDelta: 0,
    ),
    _StoreItem(
      id: 'store_encyclopedia',
      name: 'Scholar\'s Encyclopedia',
      subtitle: '+7 Intelligence • +2 Skills',
      price: 4800,
      minAge: 10,
      iconKey: 'book',
      icon: Icons.library_books_rounded,
      healthDelta: 0,
      intelligenceDelta: 7,
      wealthDelta: 0,
      skillsDelta: 2,
      powersDelta: 0,
    ),
    _StoreItem(
      id: 'store_ancient_grimoire',
      name: 'Ancient Grimoire',
      subtitle: '+6 Intelligence • +3 Skills • +4 Mana',
      price: 9500,
      minAge: 12,
      iconKey: 'book',
      icon: Icons.auto_stories_rounded,
      healthDelta: 0,
      intelligenceDelta: 6,
      wealthDelta: 0,
      skillsDelta: 3,
      powersDelta: 4,
    ),

    // Everyday Goods & Investments
    _StoreItem(
      id: 'store_silver_watch',
      name: 'Silver Pocket Watch',
      subtitle: '+4 Wealth',
      price: 3200,
      minAge: 10,
      iconKey: 'watch',
      icon: Icons.watch_rounded,
      healthDelta: 0,
      intelligenceDelta: 0,
      wealthDelta: 4,
      skillsDelta: 0,
      powersDelta: 0,
    ),
    _StoreItem(
      id: 'store_designer_suit',
      name: 'Tailored Designer Suit',
      subtitle: '+6 Wealth • +3 Skills',
      price: 11000,
      minAge: 14,
      iconKey: 'watch',
      icon: Icons.checkroom_rounded,
      healthDelta: 0,
      intelligenceDelta: 0,
      wealthDelta: 6,
      skillsDelta: 3,
      powersDelta: 0,
    ),
    _StoreItem(
      id: 'store_investment_deed',
      name: 'Rare Investment Deed',
      subtitle: '+10 Wealth',
      price: 28000,
      minAge: 18,
      iconKey: 'diamond',
      icon: Icons.diamond_rounded,
      healthDelta: 0,
      intelligenceDelta: 0,
      wealthDelta: 10,
      skillsDelta: 0,
      powersDelta: 0,
    ),
  ];

  static const List<_StoreItem> _blackMarketItems = [
    _StoreItem(
      id: 'bm_shadow_daggers',
      name: 'Shadow Dagger Set',
      subtitle: '+9 Skills • +2 Health',
      price: 25000,
      minAge: 12,
      iconKey: 'blade',
      icon: Icons.sports_martial_arts_rounded,
      healthDelta: 2,
      intelligenceDelta: 0,
      wealthDelta: 0,
      skillsDelta: 9,
      powersDelta: 0,
    ),
    _StoreItem(
      id: 'bm_phoenix_tear',
      name: 'Phoenix Tear Vial',
      subtitle: '+18 Health • +5 Mana',
      price: 38000,
      minAge: 12,
      iconKey: 'healing',
      icon: Icons.local_fire_department_rounded,
      healthDelta: 18,
      intelligenceDelta: 0,
      wealthDelta: 0,
      skillsDelta: 0,
      powersDelta: 5,
    ),
    _StoreItem(
      id: 'bm_crypto_ledger',
      name: 'Encrypted Crypto Ledger',
      subtitle: '+7 Wealth • +4 Intelligence',
      price: 52000,
      minAge: 14,
      iconKey: 'diamond',
      icon: Icons.currency_bitcoin_rounded,
      healthDelta: 0,
      intelligenceDelta: 4,
      wealthDelta: 7,
      skillsDelta: 0,
      powersDelta: 0,
    ),
    _StoreItem(
      id: 'bm_crystal_staff',
      name: 'Crystal Staff Fragment',
      subtitle: '+22 Mana • +4 Intelligence',
      price: 68000,
      minAge: 14,
      iconKey: 'wand',
      icon: Icons.auto_fix_high_rounded,
      healthDelta: 0,
      intelligenceDelta: 4,
      wealthDelta: 0,
      skillsDelta: 0,
      powersDelta: 22,
    ),
    _StoreItem(
      id: 'bm_neural_chip',
      name: 'Quantum Neural Chip',
      subtitle: '+12 Intelligence • +5 Skills',
      price: 88000,
      minAge: 14,
      iconKey: 'bolt',
      icon: Icons.memory_rounded,
      healthDelta: 0,
      intelligenceDelta: 12,
      wealthDelta: 0,
      skillsDelta: 5,
      powersDelta: 0,
    ),
    _StoreItem(
      id: 'bm_void_orb',
      name: 'Void Resonator Orb',
      subtitle: '+30 Mana • +6 Skills',
      price: 115000,
      minAge: 16,
      iconKey: 'bolt',
      icon: Icons.blur_on_rounded,
      healthDelta: 0,
      intelligenceDelta: 0,
      wealthDelta: 0,
      skillsDelta: 6,
      powersDelta: 30,
    ),
    _StoreItem(
      id: 'bm_tactician_codex',
      name: 'Master Tactician\'s Codex',
      subtitle: '+10 Intelligence • +12 Skills',
      price: 140000,
      minAge: 16,
      iconKey: 'book',
      icon: Icons.psychology_rounded,
      healthDelta: 0,
      intelligenceDelta: 10,
      wealthDelta: 0,
      skillsDelta: 12,
      powersDelta: 0,
    ),
    _StoreItem(
      id: 'bm_immortal_nectar',
      name: 'Immortal Nectar',
      subtitle: '+30 Health • +10 Mana',
      price: 175000,
      minAge: 18,
      iconKey: 'healing',
      icon: Icons.favorite_rounded,
      healthDelta: 30,
      intelligenceDelta: 0,
      wealthDelta: 0,
      skillsDelta: 0,
      powersDelta: 10,
    ),
    _StoreItem(
      id: 'bm_blood_ruby',
      name: 'Royal Blood Ruby',
      subtitle: '+14 Wealth • +8 Mana',
      price: 210000,
      minAge: 18,
      iconKey: 'diamond',
      icon: Icons.hexagon_rounded,
      healthDelta: 0,
      intelligenceDelta: 0,
      wealthDelta: 14,
      skillsDelta: 0,
      powersDelta: 8,
    ),
    _StoreItem(
      id: 'bm_archmage_grimoire',
      name: 'Archmage\'s Grimoire',
      subtitle: '+35 Mana • +10 Intelligence',
      price: 265000,
      minAge: 18,
      iconKey: 'book',
      icon: Icons.menu_book_rounded,
      healthDelta: 0,
      intelligenceDelta: 10,
      wealthDelta: 0,
      skillsDelta: 0,
      powersDelta: 35,
    ),
    _StoreItem(
      id: 'bm_phantom_cloak',
      name: 'Phantom Assassin\'s Cloak',
      subtitle: '+16 Skills • +15 Mana • +6 Health',
      price: 330000,
      minAge: 18,
      iconKey: 'blade',
      icon: Icons.visibility_off_rounded,
      healthDelta: 6,
      intelligenceDelta: 0,
      wealthDelta: 0,
      skillsDelta: 16,
      powersDelta: 15,
    ),
    _StoreItem(
      id: 'bm_black_crown',
      name: 'Forbidden Black Market Crown',
      subtitle: '+18 Wealth • +10 Skills • +15 Mana',
      price: 450000,
      minAge: 18,
      iconKey: 'crown',
      icon: Icons.workspace_premium_rounded,
      healthDelta: 0,
      intelligenceDelta: 0,
      wealthDelta: 18,
      skillsDelta: 10,
      powersDelta: 15,
    ),
  ];

  static const List<_StoreItem> _realEstateItems = [
    _StoreItem(
      id: 'house_studio_apt',
      name: 'Studio Apartment',
      subtitle: '+4 Wealth • +2 Health',
      price: 15000,
      minAge: 18,
      iconKey: 'apartment',
      icon: Icons.apartment_rounded,
      healthDelta: 2,
      intelligenceDelta: 0,
      wealthDelta: 4,
      skillsDelta: 0,
      powersDelta: 0,
    ),
    _StoreItem(
      id: 'house_suburban',
      name: 'Suburban Family House',
      subtitle: '+8 Wealth • +4 Health',
      price: 42000,
      minAge: 18,
      iconKey: 'house',
      icon: Icons.home_rounded,
      healthDelta: 4,
      intelligenceDelta: 0,
      wealthDelta: 8,
      skillsDelta: 0,
      powersDelta: 0,
    ),
    _StoreItem(
      id: 'house_penthouse',
      name: 'City Penthouse Loft',
      subtitle: '+14 Wealth • +6 Health',
      price: 95000,
      minAge: 18,
      iconKey: 'apartment',
      icon: Icons.location_city_rounded,
      healthDelta: 6,
      intelligenceDelta: 0,
      wealthDelta: 14,
      skillsDelta: 0,
      powersDelta: 0,
    ),
    _StoreItem(
      id: 'house_beach_villa',
      name: 'Beachfront Villa',
      subtitle: '+20 Wealth • +8 Health • +4 Mana',
      price: 180000,
      minAge: 18,
      iconKey: 'villa',
      icon: Icons.villa_rounded,
      healthDelta: 8,
      intelligenceDelta: 0,
      wealthDelta: 20,
      skillsDelta: 0,
      powersDelta: 4,
    ),
    _StoreItem(
      id: 'house_noble_mansion',
      name: 'Grand Noble Mansion',
      subtitle: '+28 Wealth • +10 Health • +6 Skills',
      price: 350000,
      minAge: 18,
      iconKey: 'villa',
      icon: Icons.account_balance_rounded,
      healthDelta: 10,
      intelligenceDelta: 0,
      wealthDelta: 28,
      skillsDelta: 6,
      powersDelta: 0,
    ),
    _StoreItem(
      id: 'house_island_fortress',
      name: 'Private Island Fortress',
      subtitle: '+40 Wealth • +12 Health • +12 Mana',
      price: 750000,
      minAge: 18,
      iconKey: 'castle',
      icon: Icons.castle_rounded,
      healthDelta: 12,
      intelligenceDelta: 0,
      wealthDelta: 40,
      skillsDelta: 0,
      powersDelta: 12,
    ),
  ];

  static const List<_StoreItem> _transportItems = [
    // --- MOTORCYCLES ---
    _StoreItem(
      id: 'veh_commuter_bike',
      name: 'Urban Commuter Bike',
      subtitle: 'SPD 66 • HDL 82 • NTR 70 • +2 Wealth • +2 Skills',
      price: 2800,
      minAge: 16,
      iconKey: 'bike',
      icon: Icons.two_wheeler_rounded,
      healthDelta: 0,
      intelligenceDelta: 0,
      wealthDelta: 2,
      skillsDelta: 2,
      powersDelta: 0,
    ),
    _StoreItem(
      id: 'veh_motorcycle',
      name: 'Street Motorcycle',
      subtitle: 'SPD 76 • HDL 86 • NTR 76 • +4 Wealth • +3 Skills',
      price: 6500,
      minAge: 16,
      iconKey: 'bike',
      icon: Icons.two_wheeler_rounded,
      healthDelta: 0,
      intelligenceDelta: 0,
      wealthDelta: 4,
      skillsDelta: 3,
      powersDelta: 0,
    ),
    _StoreItem(
      id: 'veh_superbike',
      name: 'Carbon Superbike R1',
      subtitle: 'SPD 88 • HDL 92 • NTR 88 • +9 Wealth • +5 Skills',
      price: 24000,
      minAge: 18,
      iconKey: 'bike',
      icon: Icons.two_wheeler_rounded,
      healthDelta: 0,
      intelligenceDelta: 0,
      wealthDelta: 9,
      skillsDelta: 5,
      powersDelta: 0,
    ),
    _StoreItem(
      id: 'veh_hypermoto',
      name: 'Phantom Hyper-Moto X',
      subtitle: 'SPD 96 • HDL 95 • NTR 96 • +16 Wealth • +8 Skills',
      price: 68000,
      minAge: 18,
      iconKey: 'bike',
      icon: Icons.two_wheeler_rounded,
      healthDelta: 0,
      intelligenceDelta: 0,
      wealthDelta: 16,
      skillsDelta: 8,
      powersDelta: 0,
    ),
    // --- CARS ---
    _StoreItem(
      id: 'veh_sedan',
      name: 'City Sedan Car',
      subtitle: 'SPD 72 • HDL 78 • NTR 70 • +6 Wealth • +2 Health',
      price: 12000,
      minAge: 16,
      iconKey: 'car',
      icon: Icons.directions_car_rounded,
      healthDelta: 2,
      intelligenceDelta: 0,
      wealthDelta: 6,
      skillsDelta: 0,
      powersDelta: 0,
    ),
    _StoreItem(
      id: 'veh_drift_coupe',
      name: 'Turbo Drift Coupe',
      subtitle: 'SPD 82 • HDL 88 • NTR 82 • +10 Wealth • +4 Skills',
      price: 28000,
      minAge: 16,
      iconKey: 'car',
      icon: Icons.directions_car_rounded,
      healthDelta: 0,
      intelligenceDelta: 0,
      wealthDelta: 10,
      skillsDelta: 4,
      powersDelta: 0,
    ),
    _StoreItem(
      id: 'veh_sports_car',
      name: 'Luxury Sports Car',
      subtitle: 'SPD 89 • HDL 86 • NTR 88 • +14 Wealth • +5 Skills',
      price: 58000,
      minAge: 18,
      iconKey: 'car',
      icon: Icons.sports_score_rounded,
      healthDelta: 0,
      intelligenceDelta: 0,
      wealthDelta: 14,
      skillsDelta: 5,
      powersDelta: 0,
    ),
    _StoreItem(
      id: 'veh_apex_gt',
      name: 'Apex GT Supercar',
      subtitle: 'SPD 95 • HDL 92 • NTR 94 • +22 Wealth • +7 Skills',
      price: 135000,
      minAge: 18,
      iconKey: 'car',
      icon: Icons.sports_score_rounded,
      healthDelta: 0,
      intelligenceDelta: 0,
      wealthDelta: 22,
      skillsDelta: 7,
      powersDelta: 0,
    ),
    _StoreItem(
      id: 'veh_valkyrie_v12',
      name: 'Valkyrie Hypercar V12',
      subtitle: 'SPD 99 • HDL 96 • NTR 99 • +32 Wealth • +10 Skills',
      price: 280000,
      minAge: 18,
      iconKey: 'car',
      icon: Icons.sports_score_rounded,
      healthDelta: 0,
      intelligenceDelta: 0,
      wealthDelta: 32,
      skillsDelta: 10,
      powersDelta: 0,
    ),
    // --- BOATS & YACHTS ---
    _StoreItem(
      id: 'veh_jetski',
      name: 'Coastal Jet Ski',
      subtitle: 'SPD 78 • HDL 90 • NTR 76 • +7 Wealth • +3 Health',
      price: 14000,
      minAge: 16,
      iconKey: 'boat',
      icon: Icons.directions_boat_rounded,
      healthDelta: 3,
      intelligenceDelta: 0,
      wealthDelta: 7,
      skillsDelta: 2,
      powersDelta: 0,
    ),
    _StoreItem(
      id: 'veh_speedboat',
      name: 'Ocean Speedboat',
      subtitle: 'SPD 88 • HDL 84 • NTR 86 • +14 Wealth • +4 Health',
      price: 65000,
      minAge: 18,
      iconKey: 'boat',
      icon: Icons.directions_boat_rounded,
      healthDelta: 4,
      intelligenceDelta: 0,
      wealthDelta: 14,
      skillsDelta: 3,
      powersDelta: 0,
    ),
    _StoreItem(
      id: 'veh_hydrofoil',
      name: 'Hydrofoil Racing Boat',
      subtitle: 'SPD 95 • HDL 92 • NTR 95 • +22 Wealth • +6 Skills',
      price: 150000,
      minAge: 18,
      iconKey: 'boat',
      icon: Icons.sailing_rounded,
      healthDelta: 4,
      intelligenceDelta: 0,
      wealthDelta: 22,
      skillsDelta: 6,
      powersDelta: 0,
    ),
    _StoreItem(
      id: 'veh_luxury_yacht',
      name: 'Mega Luxury Yacht',
      subtitle: 'SPD 98 • HDL 88 • NTR 96 • +30 Wealth • +8 Health',
      price: 340000,
      minAge: 18,
      iconKey: 'boat',
      icon: Icons.sailing_rounded,
      healthDelta: 8,
      intelligenceDelta: 0,
      wealthDelta: 30,
      skillsDelta: 4,
      powersDelta: 0,
    ),
    // --- HELICOPTERS & JETS ---
    _StoreItem(
      id: 'veh_helicopter',
      name: 'Private Helicopter',
      subtitle: 'SPD 90 • HDL 94 • NTR 88 • +22 Wealth • +6 Skills',
      price: 180000,
      minAge: 18,
      iconKey: 'helicopter',
      icon: Icons.flight_takeoff_rounded,
      healthDelta: 0,
      intelligenceDelta: 0,
      wealthDelta: 22,
      skillsDelta: 6,
      powersDelta: 0,
    ),
    _StoreItem(
      id: 'veh_supersonic_jet',
      name: 'Supersonic Business Jet',
      subtitle: 'SPD 96 • HDL 90 • NTR 95 • +32 Wealth • +8 Skills',
      price: 420000,
      minAge: 18,
      iconKey: 'jet',
      icon: Icons.airplanemode_active_rounded,
      healthDelta: 0,
      intelligenceDelta: 0,
      wealthDelta: 32,
      skillsDelta: 8,
      powersDelta: 4,
    ),
    _StoreItem(
      id: 'veh_private_jet',
      name: 'Private Jet Plane (Mach-2)',
      subtitle: 'SPD 100 • HDL 95 • NTR 100 • +42 Wealth • +10 Skills • +8 Mana',
      price: 720000,
      minAge: 18,
      iconKey: 'jet',
      icon: Icons.airplanemode_active_rounded,
      healthDelta: 0,
      intelligenceDelta: 0,
      wealthDelta: 42,
      skillsDelta: 10,
      powersDelta: 8,
    ),
  ];

  static const List<_AcademyOption> _availableAcademies = [
    _AcademyOption(
      id: 'elementary_school',
      name: 'Starlight Elementary',
      levelLabel: 'Stage 1 • Elementary (Age 5–11)',
      specialty: 'Early Foundations',
      careerBonusSummary: 'Prepares you for High School',
      boostedJobIds: [],
      minAge: 5,
      tuition: 0,
      principalTitle: 'Principal',
      teacherTitle: 'Teacher',
      studentTitle: 'Classmate',
      studyManaBonus: 0,
      studyIntBonus: 3,
      studySkillBonus: 2,
      accentColor: AppTheme.accentCyan,
      icon: Icons.school_rounded,
    ),
    _AcademyOption(
      id: 'high_school',
      name: 'City High School',
      levelLabel: 'Stage 2 • High School (Age 12–17)',
      specialty: 'Secondary Studies',
      careerBonusSummary: 'Prepares you for Final Academy at Age 18',
      boostedJobIds: [],
      minAge: 12,
      tuition: 0,
      principalTitle: 'HS Principal',
      teacherTitle: 'Senior Teacher',
      studentTitle: 'Student',
      studyManaBonus: 2,
      studyIntBonus: 4,
      studySkillBonus: 3,
      accentColor: AppTheme.accentCyan,
      icon: Icons.account_balance_rounded,
    ),
    _AcademyOption(
      id: 'magician_academy',
      name: 'Arcane Magician Academy',
      levelLabel: 'Final Academy (Age 18+)',
      specialty: 'Magic & Mana Mastery',
      careerBonusSummary: '+25% pay & +12% scheme on Sanctuary & Corporate jobs',
      boostedJobIds: ['sanctuary_director', 'corporate_aide'],
      minAge: 18,
      tuition: 4500,
      principalTitle: 'Archmage Principal',
      teacherTitle: 'Spellcraft Master',
      studentTitle: 'Apprentice Mage',
      studyManaBonus: 8,
      studyIntBonus: 4,
      studySkillBonus: 2,
      accentColor: AppTheme.accentLavender,
      icon: Icons.auto_fix_high_rounded,
    ),
    _AcademyOption(
      id: 'cyber_institute',
      name: 'Cyber Tech Institute',
      levelLabel: 'Final Academy (Age 18+)',
      specialty: 'Coding & Systems Engineering',
      careerBonusSummary: '+25% pay & +12% scheme on Computer Systems job',
      boostedJobIds: ['computer_systems'],
      minAge: 18,
      tuition: 4500,
      principalTitle: 'Tech Dean',
      teacherTitle: 'Cyber Professor',
      studentTitle: 'Tech Prodigy',
      studyManaBonus: 3,
      studyIntBonus: 6,
      studySkillBonus: 4,
      accentColor: Color(0xFF5CF2C7),
      icon: Icons.memory_rounded,
    ),
    _AcademyOption(
      id: 'knight_academy',
      name: 'Vanguard Combat Academy',
      levelLabel: 'Final Academy (Age 18+)',
      specialty: 'Dungeon & Combat Arts',
      careerBonusSummary: '+25% pay on Underground Broker & +10 Dungeon combat',
      boostedJobIds: ['underground_broker'],
      minAge: 18,
      tuition: 4500,
      principalTitle: 'Grandmaster',
      teacherTitle: 'Combat Instructor',
      studentTitle: 'Combat Cadet',
      studyManaBonus: 3,
      studyIntBonus: 2,
      studySkillBonus: 6,
      accentColor: AppTheme.exitCoral,
      icon: Icons.shield_rounded,
    ),
    _AcademyOption(
      id: 'royal_governance',
      name: 'Royal Governance Academy',
      levelLabel: 'Final Academy (Age 18+)',
      specialty: 'Leadership & Statecraft',
      careerBonusSummary: '+25% pay & +12% scheme on Royal Court & Executive jobs',
      boostedJobIds: ['court_advisor', 'corporate_aide'],
      minAge: 18,
      tuition: 4500,
      principalTitle: 'Chancellor',
      teacherTitle: 'Court Mentor',
      studentTitle: 'Noble Scholar',
      studyManaBonus: 2,
      studyIntBonus: 5,
      studySkillBonus: 5,
      accentColor: Color(0xFFFFD166),
      icon: Icons.workspace_premium_rounded,
    ),
  ];

  void _enrollInAcademy(_AcademyOption academy, {bool logEnrollment = true}) {
    const List<String> maleNames = [
      'Marcus',
      'Kael',
      'Soren',
      'Damian',
      'Cedric',
      'Tobias',
      'Orion',
      'Gideon',
      'Devon',
      'Haruto',
      'Felix',
      'Zane',
    ];
    const List<String> femaleNames = [
      'Lyra',
      'Seraphina',
      'Tessa',
      'Yuki',
      'Freya',
      'Celeste',
      'Ayla',
      'Nora',
      'Kira',
      'Naomi',
      'Valerie',
      'Mila',
    ];
    const List<String> lastNames = [
      'Sterling',
      'Ashford',
      'Takahashi',
      'Vane',
      'Thorne',
      'Bellamy',
      'Kestrel',
      'Mori',
      'Cruz',
      'Halloway',
      'Sato',
      'Mercer',
    ];

    final Set<String> usedNames = {};
    String randomNpcName(CharacterGender gender) {
      final List<String> firsts =
          gender == CharacterGender.boy ? maleNames : femaleNames;
      for (int attempt = 0; attempt < 20; attempt++) {
        final String candidate =
            '${firsts[_random.nextInt(firsts.length)]} ${lastNames[_random.nextInt(lastNames.length)]}';
        if (usedNames.add(candidate)) return candidate;
      }
      return '${firsts[_random.nextInt(firsts.length)]} ${lastNames[_random.nextInt(lastNames.length)]}';
    }

    final CharacterGender principalGender =
        _random.nextBool() ? CharacterGender.boy : CharacterGender.girl;
    final int studentBaseAge = _age < academy.minAge ? academy.minAge : _age;

    _currentAcademy = academy;
    final List<_FamilyMember> roster = [
      _FamilyMember(
        name: randomNpcName(principalGender),
        relation: academy.principalTitle,
        gender: principalGender,
        age: 42 + _random.nextInt(22),
        bond: 40 + _random.nextInt(25),
      ),
      _FamilyMember(
        name: randomNpcName(CharacterGender.girl),
        relation: academy.teacherTitle,
        gender: CharacterGender.girl,
        age: 26 + _random.nextInt(20),
        bond: 45 + _random.nextInt(30),
      ),
      _FamilyMember(
        name: randomNpcName(CharacterGender.boy),
        relation: academy.teacherTitle,
        gender: CharacterGender.boy,
        age: 28 + _random.nextInt(22),
        bond: 45 + _random.nextInt(30),
      ),
    ];

    // Generate 8 classmates (mix of boys and girls) so it feels like a real school
    for (int i = 0; i < 8; i++) {
      final CharacterGender g =
          i.isEven ? CharacterGender.boy : CharacterGender.girl;
      roster.add(
        _FamilyMember(
          name: randomNpcName(g),
          relation: academy.studentTitle,
          gender: g,
          age: studentBaseAge,
          bond: 35 + _random.nextInt(45),
        ),
      );
    }

    _schoolPeople = roster;

    if (logEnrollment) {
      _applyChanges(
        cash: -academy.tuition,
        title: 'Enrolled in ${academy.name}',
        detail:
            'Paid ${_formatCash(academy.tuition)} tuition to join ${academy.name} (${academy.specialty}). Meet your ${academy.principalTitle}, 2 ${academy.teacherTitle}s, and 8 ${academy.studentTitle}s in School Bonds!',
        accentColor: academy.accentColor,
      );
    }
  }

  void _openSchoolSheet() {
    _playTap();
    if (_isInJail) {
      _showLockedByJailNotice('School');
      return;
    }
    _rememberActivity(
      title: 'School',
      icon: Icons.school_rounded,
      color: AppTheme.accentCyan,
      action: _openSchoolSheet,
    );
    final _AcademyOption? academy = _currentAcademy;

    Widget stageChip({
      required String label,
      required bool done,
      required bool active,
      required Color color,
    }) {
      final Color chipColor = done
          ? const Color(0xFF5CF2C7)
          : active
              ? color
              : AppTheme.mutedText;
      return Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: chipColor.withValues(alpha: done || active ? 0.14 : 0.06),
            border: Border.all(
              color: chipColor.withValues(alpha: done || active ? 0.55 : 0.18),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                done
                    ? Icons.check_circle_rounded
                    : active
                        ? Icons.radio_button_checked_rounded
                        : Icons.lock_outline_rounded,
                size: 13,
                color: chipColor,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: done || active
                        ? AppTheme.softWhite
                        : AppTheme.mutedText,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final bool elemDone = _elementaryYearsDone >= _elementaryRequiredYears;
    final bool hsDone = _hasGraduatedHighSchool;
    final bool inFinalAcademy =
        academy != null && academy.minAge >= 18;

    _showActionSheet(
      title: academy?.name ?? 'School & Academy',
      subtitle: _age < 5
          ? 'Elementary begins at Age 5 • High School at 12 • Final Academy at 18'
          : '${academy?.levelLabel ?? 'Education'} • Actions left: $_actionsLeftThisYear/$_maxActionsPerYear',
      icon: academy?.icon ?? Icons.school_rounded,
      accentColor: academy?.accentColor ?? AppTheme.accentCyan,
      children: [
        // 3-Stage Academic Progress Bar
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              stageChip(
                label: 'Elem $_elementaryYearsDone/$_elementaryRequiredYears',
                done: elemDone,
                active: _age >= 5 && !elemDone,
                color: AppTheme.accentCyan,
              ),
              const SizedBox(width: 6),
              stageChip(
                label: 'HS $_highSchoolYearsDone/$_highSchoolRequiredYears',
                done: hsDone,
                active: elemDone && !hsDone && !_blockedFromHigherEd,
                color: AppTheme.accentLavender,
              ),
              const SizedBox(width: 6),
              stageChip(
                label: 'Academy',
                done: inFinalAcademy,
                active: hsDone && !inFinalAcademy && !_blockedFromHigherEd,
                color: const Color(0xFFFFD166),
              ),
            ],
          ),
        ),
        _SheetActionTile(
          icon: Icons.school_rounded,
          color: AppTheme.accentLavender,
          title: 'Education & Campus',
          subtitle: _age < 5
              ? 'Unlocks at Age 5 • School Bonds & Final Academy selection'
              : _isCurrentlyEnrolledInSchool
                  ? 'School Bonds (${_schoolPeople.where((p) => p.isAlive).length}) & Choose Final Academy'
                  : 'Graduated High School • Choose your Final Academy!',
          enabled: _age >= 5,
          lockLabel: _age < 5 ? 'Age 5+' : null,
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openSchoolCampusCategorySheet();
          },
        ),
        _SheetActionTile(
          icon: Icons.menu_book_rounded,
          color: AppTheme.accentCyan,
          title: 'Classes & Training',
          subtitle: _age < 5
              ? 'Unlocks at Age 5 • Study Hard, Tactics Club & Secret Mana Training'
              : 'Study Hard, Tactics & Debate Club, and Secret Mana Training',
          enabled: _age >= 5,
          lockLabel: _age < 5 ? 'Age 5+' : null,
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openSchoolClassesCategorySheet();
          },
        ),
      ],
    );
  }

  void _openSchoolCampusCategorySheet() {
    final _AcademyOption? academy = _currentAcademy;
    _showActionSheet(
      title: 'Education & Campus',
      subtitle: academy?.name ?? 'School & Academy',
      icon: Icons.school_rounded,
      accentColor: AppTheme.accentLavender,
      onBack: _openSchoolSheet,
      children: [
        if (_isCurrentlyEnrolledInSchool &&
            _schoolPeople.any((p) => p.isAlive))
          _SheetActionTile(
            icon: Icons.groups_2_rounded,
            color: academy?.accentColor ?? AppTheme.accentCyan,
            title:
                'School Bonds (${_schoolPeople.where((p) => p.isAlive).length})',
            subtitle:
                'Talk to your ${academy?.principalTitle ?? 'Principal'}, ${academy?.teacherTitle ?? 'Teacher'} & ${academy?.studentTitle ?? 'Students'}',
            onTap: () {
              _playTap();
              Navigator.of(context).pop();
              _openSchoolBondsSheet(fromSchool: true);
            },
          ),
        _SheetActionTile(
          icon: Icons.auto_fix_high_rounded,
          color: _blockedFromHigherEd
              ? AppTheme.exitCoral
              : AppTheme.accentLavender,
          title: 'Choose Final Academy (Skills & Future Work)',
          subtitle: _blockedFromHigherEd
              ? 'Barred from Higher Education after legal-age jail release — only non-academic work available.'
              : !_hasGraduatedHighSchool
                  ? 'Finish Elementary ($_elementaryYearsDone/$_elementaryRequiredYears yrs) & High School ($_highSchoolYearsDone/$_highSchoolRequiredYears yrs) first'
                  : 'Pick Magician, Cyber Tech, Combat, or Royal Governance Academy',
          enabled: !_blockedFromHigherEd && _hasGraduatedHighSchool,
          lockLabel: _blockedFromHigherEd
              ? 'Barred'
              : !_hasGraduatedHighSchool
                  ? 'Graduate HS'
                  : null,
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openAcademyPickerSheet();
          },
        ),
      ],
    );
  }

  void _openSchoolClassesCategorySheet() {
    final bool hasActions = _actionsLeftThisYear > 0;
    final bool canStudy = _age >= 5 && hasActions && _cash >= 350;
    final bool canClub = _age >= 10 && hasActions && _cash >= 900;
    final bool canTrainPower = _age >= 12 && hasActions && _cash >= 2200;
    final _AcademyOption? academy = _currentAcademy;

    final int intGain = academy?.studyIntBonus ?? 3;
    final int skillGain = academy?.studySkillBonus ?? 2;
    final int manaGain = academy?.studyManaBonus ?? 0;
    final String studyEffectText = manaGain > 0
        ? '+$intGain Intelligence • +$skillGain Skills • +$manaGain Mana'
        : '+$intGain Intelligence • +$skillGain Skills';
    final String studyBonusText = '-3 Health • $studyEffectText';

    _showActionSheet(
      title: 'Classes & Training',
      subtitle:
          '${academy?.name ?? 'School'} • Actions left: $_actionsLeftThisYear/$_maxActionsPerYear',
      icon: Icons.menu_book_rounded,
      accentColor: AppTheme.accentCyan,
      onBack: _openSchoolSheet,
      children: [
        _SheetActionTile(
          icon: Icons.menu_book_rounded,
          color: AppTheme.accentCyan,
          title: 'Study Hard',
          costText: '\$350 • 3 Health',
          effectText: studyEffectText,
          subtitle: !hasActions
              ? 'No actions left this year — tap + Age'
              : _age >= 5 && _cash < 350
                  ? 'Not enough cash'
                  : '',
          enabled: canStudy,
          lockLabel: _age < 5 ? 'Age 5+' : null,
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            setState(() => _actionsLeftThisYear--);
            _applyChanges(
              cash: -350,
              health: -3,
              intelligence: intGain,
              skills: skillGain,
              powers: manaGain,
              title: 'Studied at ${academy?.name ?? 'School'}',
              detail:
                  'Paid \$350 for materials and studied hard at ${academy?.name ?? 'School'}. ($studyBonusText)',
              accentColor: academy?.accentColor ?? AppTheme.accentCyan,
            );
          },
        ),
        _SheetActionTile(
          icon: Icons.groups_rounded,
          color: AppTheme.accentLavender,
          title: 'Join Tactics & Debate Club',
          costText: '\$900 • 4 Health',
          effectText: '+4 Skills • +2 Intelligence',
          subtitle: !hasActions
              ? 'No actions left this year — tap + Age'
              : _age >= 10 && _cash < 900
                  ? 'Not enough cash'
                  : '',
          enabled: canClub,
          lockLabel: _age < 10 ? 'Age 10+' : null,
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            setState(() => _actionsLeftThisYear--);
            _applyChanges(
              cash: -900,
              health: -4,
              skills: 4,
              intelligence: 2,
              title: 'Joined Tactics Club',
              detail:
                  'Paid \$900 dues and sharpened your strategy against tough rivals. (-4 Health, +4 Skills, +2 Intelligence)',
              accentColor: AppTheme.accentLavender,
            );
          },
        ),
        _SheetActionTile(
          icon: Icons.bolt_rounded,
          color: _origin.accentColor,
          title: 'Secret Mana Training',
          costText: '\$2,200 • 5 Health',
          effectText: '+12 Mana • +2 Intelligence',
          subtitle: !hasActions
              ? 'No actions left this year — tap + Age'
              : _age >= 12 && _cash < 2200
                  ? 'Not enough cash'
                  : '',
          enabled: canTrainPower,
          lockLabel: _age < 12 ? 'Age 12+' : null,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            setState(() => _actionsLeftThisYear--);
            _applyChanges(
              cash: -2200,
              health: -5,
              powers: 12,
              intelligence: 2,
              title: 'Trained ${_origin.signaturePower.name} Mana',
              detail:
                  'Spent \$2,200 on training supplies and expanded your Mana pool. (-5 Health, +12 Mana, +2 Intelligence)',
              accentColor: _origin.accentColor,
            );
          },
        ),
      ],
    );
  }

  void _openAcademyPickerSheet() {
    final List<_AcademyOption> options =
        _availableAcademies.where((a) => a.minAge >= 18).toList();
    _showActionSheet(
      title: 'Choose Your Final Academy',
      subtitle:
          'Your chosen academy boosts specialized Skills & unlocks +25% salary and scheme bonuses for matching future jobs!',
      icon: Icons.auto_fix_high_rounded,
      accentColor: AppTheme.accentLavender,
      onBack: _openSchoolSheet,
      children: options.map((academy) {
        final bool isCurrent = _currentAcademy?.id == academy.id;
        final bool canAfford = _cash >= academy.tuition;
        final bool enabled = !isCurrent && canAfford;
        return _SheetActionTile(
          icon: academy.icon,
          color: academy.accentColor,
          title: isCurrent
              ? '${academy.name} (Enrolled)'
              : '${academy.name}  •  ${_formatCash(academy.tuition)}',
          subtitle: !canAfford && !isCurrent
              ? '${academy.careerBonusSummary} (Need ${_formatCash(academy.tuition)})'
              : '${academy.specialty} • ${academy.careerBonusSummary}',
          enabled: enabled,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            setState(() => _enrollInAcademy(academy));
          },
        );
      }).toList(),
    );
  }

  bool _isSchoolStudent(_FamilyMember person) {
    final _AcademyOption? academy = _currentAcademy;
    if (academy != null) {
      return person.relation == academy.studentTitle;
    }
    return person.relation == 'Classmate' || person.relation == 'Student';
  }

  void _openSchoolBondsSheet({required bool fromSchool}) {
    final _AcademyOption? academy = _currentAcademy;
    final List<_FamilyMember> faculty =
        _schoolPeople.where((p) => !_isSchoolStudent(p)).toList();
    final List<_FamilyMember> students =
        _schoolPeople.where(_isSchoolStudent).toList();

    _showActionSheet(
      title: '${academy?.name ?? 'School'} Bonds',
      subtitle:
          'Choose a group to interact with your ${academy?.principalTitle ?? 'Principal'}, ${academy?.teacherTitle ?? 'Teachers'}, or ${academy?.studentTitle ?? 'Students'}.',
      icon: academy?.icon ?? Icons.school_rounded,
      accentColor: academy?.accentColor ?? AppTheme.accentCyan,
      onBack: fromSchool ? _openSchoolCampusCategorySheet : _openBondSheet,
      children: [
        _SheetActionTile(
          icon: Icons.badge_rounded,
          color: const Color(0xFFFFD166),
          title: 'Principal & Faculty (${faculty.length})',
          subtitle:
              '${academy?.principalTitle ?? 'Principal'} & ${academy?.teacherTitle ?? 'Teachers'}',
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openSchoolGroupListSheet(
              title: 'Principal & Faculty (${faculty.length})',
              subtitle:
                  '${academy?.principalTitle ?? 'Principal'} & ${academy?.teacherTitle ?? 'Teachers'} at ${academy?.name ?? 'School'}',
              icon: Icons.badge_rounded,
              color: const Color(0xFFFFD166),
              people: faculty,
              fromSchool: fromSchool,
            );
          },
        ),
        _SheetActionTile(
          icon: Icons.groups_rounded,
          color: academy?.accentColor ?? AppTheme.accentCyan,
          title: 'Students & Classmates (${students.length})',
          subtitle:
              '${students.where((s) => s.isAlive).length} ${academy?.studentTitle ?? 'Students'} — hang out, gift, or fight',
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openSchoolGroupListSheet(
              title: 'Students & Classmates (${students.length})',
              subtitle:
                  'Your fellow ${academy?.studentTitle ?? 'Students'} at ${academy?.name ?? 'School'}',
              icon: Icons.groups_rounded,
              color: academy?.accentColor ?? AppTheme.accentCyan,
              people: students,
              fromSchool: fromSchool,
            );
          },
        ),
      ],
    );
  }

  void _openSchoolGroupListSheet({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required List<_FamilyMember> people,
    required bool fromSchool,
  }) {
    final _AcademyOption? academy = _currentAcademy;
    _showActionSheet(
      title: title,
      subtitle: subtitle,
      icon: icon,
      accentColor: color,
      onBack: () => _openSchoolBondsSheet(fromSchool: fromSchool),
      children: people.map((person) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Material(
            color: AppTheme.deepNight.withValues(alpha: 0.68),
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: person.isAlive
                  ? () {
                      _playTap();
                      Navigator.of(context).pop();
                      _openSchoolPersonActions(person, fromSchool: fromSchool);
                    }
                  : null,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: person.isAlive
                        ? (academy?.accentColor ?? AppTheme.accentCyan)
                            .withValues(alpha: 0.35)
                        : Colors.white12,
                  ),
                ),
                child: Row(
                  children: [
                    CharacterAvatar(
                      gender: person.gender,
                      age: person.age,
                      size: 46,
                      isAlive: person.isAlive,
                      seed: person.name.hashCode,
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
                                  person.name,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    color: person.isAlive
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
                                  color: (person.isAlive
                                          ? (academy?.accentColor ??
                                              AppTheme.accentCyan)
                                          : AppTheme.exitCoral)
                                      .withValues(alpha: 0.16),
                                ),
                                child: Text(
                                  person.isAlive
                                      ? person.relation.toUpperCase()
                                      : 'DECEASED',
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                    color: person.isAlive
                                        ? (academy?.accentColor ??
                                            AppTheme.accentCyan)
                                        : AppTheme.exitCoral,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            person.isAlive
                                ? 'Age ${person.age} • Bond ${person.bond}%'
                                : 'Deceased at Age ${person.age}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.mutedText,
                            ),
                          ),
                          if (person.isAlive) ...[
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: person.bond / 100,
                                minHeight: 5,
                                backgroundColor: Colors.white10,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  academy?.accentColor ?? AppTheme.accentCyan,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (person.isAlive)
                      Icon(
                        Icons.chevron_right_rounded,
                        color: academy?.accentColor ?? AppTheme.accentCyan,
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

  void _openSchoolPersonActions(
    _FamilyMember person, {
    required bool fromSchool,
  }) {
    final _AcademyOption? academy = _currentAcademy;
    final bool isStudent = person.relation == (academy?.studentTitle ?? 'Classmate');
    final bool canInteract = !person.talkedThisYear;
    final bool canGift = _age >= 8 && _cash >= 80 && canInteract;
    final bool canSpecialLesson = canInteract && person.bond >= 50;

    _showActionSheet(
      title: '${person.name} (${person.relation})',
      subtitle:
          '${person.gender.label} • Age ${person.age} • Bond: ${person.bond}%',
      icon: person.gender.icon,
      leadingWidget: CharacterAvatar(
        gender: person.gender,
        age: person.age,
        size: 38,
        seed: person.name.hashCode,
      ),
      accentColor: academy?.accentColor ?? person.gender.color,
      onBack: () => _openSchoolBondsSheet(fromSchool: fromSchool),
      children: [
        _SheetActionTile(
          icon: Icons.chat_bubble_outline_rounded,
          color: AppTheme.accentCyan,
          title: isStudent ? 'Hang Out & Study Together' : 'Talk & Show Respect',
          subtitle: !canInteract
              ? 'Already interacted this year — tap + Age'
              : isStudent
                  ? '+9 Bond • +1 Skills'
                  : '+8 Bond • +1 Intelligence',
          enabled: canInteract,
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            setState(() {
              person.talkedThisYear = true;
              person.bond = (person.bond + (isStudent ? 9 : 8)).clamp(0, 100);
            });
            _applyChanges(
              intelligence: isStudent ? 0 : 1,
              skills: isStudent ? 1 : 0,
              title: 'Bonded with ${person.relation}',
              detail:
                  'Spent time with ${person.name} (${person.relation}) at ${academy?.name ?? 'School'}. Bond rose to ${person.bond}%.',
              accentColor: academy?.accentColor ?? AppTheme.accentCyan,
            );
          },
        ),
        _SheetActionTile(
          icon: Icons.auto_awesome_rounded,
          color: academy?.accentColor ?? AppTheme.accentLavender,
          title: isStudent
              ? 'Practice Together'
              : 'Ask for Private Mentorship',
          subtitle: !canInteract
              ? 'Already interacted this year — tap + Age'
              : person.bond < 50
                  ? 'Requires 50%+ Bond (Current: ${person.bond}%)'
                  : (academy?.id == 'magician_academy'
                      ? '+6 Mana • +2 Intelligence • +5 Bond'
                      : '+3 Intelligence • +2 Skills • +5 Bond'),
          enabled: canSpecialLesson,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            setState(() {
              person.talkedThisYear = true;
              person.bond = (person.bond + 5).clamp(0, 100);
            });
            final bool isMagic = academy?.id == 'magician_academy';
            _applyChanges(
              powers: isMagic ? 6 : 0,
              intelligence: isMagic ? 2 : 3,
              skills: isMagic ? 0 : 2,
              title: '${person.relation} Mentorship',
              detail: isMagic
                  ? '${person.name} shared arcane mana channeling secrets with you! (+6 Mana, +2 Intelligence)'
                  : '${person.name} gave you personal coaching at ${academy?.name ?? 'School'}! (+3 Intelligence, +2 Skills)',
              accentColor: academy?.accentColor ?? AppTheme.accentLavender,
            );
          },
        ),
        _SheetActionTile(
          icon: Icons.card_giftcard_rounded,
          color: const Color(0xFFFFD166),
          title: 'Give a Gift  •  \$80',
          subtitle: !canInteract
              ? 'Already interacted this year — tap + Age'
              : _age < 8
                  ? 'Unlocks at Age 8'
                  : _cash < 80
                      ? 'Need \$80 (+15 Bond)'
                      : '+15 Bond with ${person.relation}',
          enabled: canGift,
          lockLabel: _age < 8 ? 'Age 8+' : null,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            setState(() {
              person.talkedThisYear = true;
              person.bond = (person.bond + 15).clamp(0, 100);
            });
            _applyChanges(
              cash: -80,
              title: 'Gifted ${person.relation}',
              detail:
                  'You gave a \$80 gift to ${person.name} (${person.relation}). Bond rose to ${person.bond}%!',
              accentColor: const Color(0xFFFFD166),
            );
          },
        ),
        _SheetActionTile(
          icon: Icons.sports_martial_arts_rounded,
          color: AppTheme.exitCoral,
          title: 'Attack / Fight ${person.name}',
          subtitle: !canInteract
              ? 'Already interacted this year — tap + Age'
              : _age < 6
                  ? 'Unlocks at Age 6'
                  : 'Punch, Kick, or use ${_origin.signaturePower.name} (Risk of Killing & Jail!)',
          enabled: _age >= 6 && canInteract,
          lockLabel: _age < 6 ? 'Age 6+' : null,
          onTap: () {
            _playTap(ButtonSoundType.danger);
            Navigator.of(context).pop();
            _openAttackSheet(person, fromSchool: fromSchool);
          },
        ),
      ],
    );
  }

  void _openAttackSheet(
    _FamilyMember target, {
    required bool fromSchool,
    bool fromBond = false,
    bool fromWork = false,
    bool fromWorkBond = false,
    bool fromNeighbor = false,
  }) {
    final bool canPowerStrike = _age >= 8 && _stats.powers >= 15;
    _showActionSheet(
      title: 'Attack ${target.name} (${target.relation})',
      subtitle:
          'Choose your move — lethal strikes can kill and send you to $_jailFacilityName!',
      icon: Icons.sports_martial_arts_rounded,
      accentColor: AppTheme.exitCoral,
      onBack: fromBond
          ? () => _openFamilyMemberActions(target)
          : fromWork
              ? () => _openWorkPersonActions(target, fromBond: fromWorkBond)
              : fromNeighbor
                  ? () => _openNeighborActions(target)
                  : () => _openSchoolPersonActions(target, fromSchool: fromSchool),
      children: [
        _SheetActionTile(
          icon: Icons.front_hand_rounded,
          color: const Color(0xFFFF9F68),
          title: 'Punch',
          subtitle: 'Moderate hit • 8% lethal risk • Chance of Juvenile/Prison',
          onTap: () {
            _playTap(ButtonSoundType.danger);
            Navigator.of(context).pop();
            _resolveAttack(
              target: target,
              moveName: 'Punch',
              lethalChance: 8,
              arrestChance: 35,
              manaCost: 0,
              selfDamage: 4,
              fromWork: fromWork,
            );
          },
        ),
        _SheetActionTile(
          icon: Icons.sports_kabaddi_rounded,
          color: AppTheme.exitCoral,
          title: 'Kick',
          subtitle: 'Heavy hit • 15% lethal risk • Higher arrest risk',
          onTap: () {
            _playTap(ButtonSoundType.danger);
            Navigator.of(context).pop();
            _resolveAttack(
              target: target,
              moveName: 'Kick',
              lethalChance: 15,
              arrestChance: 50,
              manaCost: 0,
              selfDamage: 6,
              fromWork: fromWork,
            );
          },
        ),
        _SheetActionTile(
          icon: _origin.signaturePower.icon,
          color: _origin.accentColor,
          title: 'Power Strike: ${_origin.signaturePower.name} (15 Mana)',
          subtitle: _age < 8
              ? 'Unlocks at Age 8'
              : _stats.powers < 15
                  ? 'Need 15 Mana (You have ${_stats.powers})'
                  : 'Devastating strike • 32% lethal risk!',
          enabled: canPowerStrike,
          lockLabel: _age < 8 ? 'Age 8+' : null,
          onTap: () {
            _playTap(ButtonSoundType.danger);
            Navigator.of(context).pop();
            _resolveAttack(
              target: target,
              moveName: _origin.signaturePower.name,
              lethalChance: 32,
              arrestChance: 65,
              manaCost: 15,
              selfDamage: 5,
              fromWork: fromWork,
            );
          },
        ),
      ],
    );
  }

  void _resolveAttack({
    required _FamilyMember target,
    required String moveName,
    required int lethalChance,
    required int arrestChance,
    required int manaCost,
    required int selfDamage,
    bool fromWork = false,
  }) {
    setState(() {
      target.talkedThisYear = true;
      target.bond = (target.bond - 45).clamp(0, 100);
    });

    final bool killed = _random.nextInt(100) < lethalChance;
    if (killed) {
      setState(() {
        target.isAlive = false;
        if (fromWork) {
          _currentJob = null;
          _jobRankLevel = 0;
          _jobShiftsWorked = 0;
          _workPeople.clear();
        }
      });
      final bool arrested = _random.nextInt(100) < 82;
      _applyChanges(
        health: -selfDamage,
        powers: -manaCost,
        skills: 2,
        title: 'Killed ${target.name} (${target.relation})!',
        detail:
            'Your $moveName proved fatal! ${target.name} collapsed and died on the spot.${fromWork ? ' You were immediately fired!' : ''}',
        accentColor: AppTheme.exitCoral,
      );
      if (arrested) {
        _sentenceToJail(
          crime: 'Murder',
          juvenileYears: 4 + _random.nextInt(3),
          adultYears: 8 + _random.nextInt(7),
          extraDetail: 'Witnesses identified you after killing ${target.name}.',
        );
      }
      return;
    }

    final bool arrested = _random.nextInt(100) < arrestChance;
    final bool fired = fromWork && _random.nextInt(100) < 75;
    if (fired) {
      setState(() {
        _currentJob = null;
        _jobRankLevel = 0;
        _jobShiftsWorked = 0;
        _workPeople.clear();
      });
    }
    _applyChanges(
      health: -selfDamage,
      powers: -manaCost,
      skills: 1,
      title: 'Attacked ${target.name} with $moveName',
      detail:
          'You landed a brutal $moveName on ${target.name} (${target.relation})! They fought back briefly. (-$selfDamage Health, Bond ${target.bond}%)${fired ? ' HR immediately fired you!' : ''}',
      accentColor: const Color(0xFFFF9F68),
    );
    if (arrested) {
      _sentenceToJail(
        crime: 'Assault',
        juvenileYears: 1 + _random.nextInt(2),
        adultYears: 2 + _random.nextInt(3),
        extraDetail: fromWork
            ? 'Workplace security called the police after your attack on ${target.name}.'
            : 'School security called the police after your attack on ${target.name}.',
      );
    }
  }

  void _ensurePrisonPopulated() {
    final List<String> firstNames = [
      'Marcus', 'Viktor', 'Dante', 'Hector', 'Elena', 'Rico', 'Sasha',
      'Brutus', 'Nadia', 'Kieran', 'Tyson', 'Mina', 'Gavin', 'Lucia',
      'Omar', 'Jaxon', 'Vera', 'Cole',
    ];
    final List<String> lastNames = [
      'Vance', 'Graves', 'Morales', 'Kovacs', 'Thorne', 'Cruz', 'Mercer',
      'Steele', 'Vega', 'Reyes', 'Hayes', 'Drago', 'Keller', 'Rook',
    ];
    String pickName() =>
        '${firstNames[_random.nextInt(firstNames.length)]} ${lastNames[_random.nextInt(lastNames.length)]}';

    if (_prisonStaff.isEmpty) {
      _prisonStaff = [
        _FamilyMember(
          name: pickName(),
          relation: 'Warden',
          gender: _random.nextBool() ? CharacterGender.boy : CharacterGender.girl,
          age: 44 + _random.nextInt(15),
          bond: 22 + _random.nextInt(12),
        ),
        _FamilyMember(
          name: pickName(),
          relation: 'Head Guard',
          gender: _random.nextBool() ? CharacterGender.boy : CharacterGender.girl,
          age: 32 + _random.nextInt(16),
          bond: 18 + _random.nextInt(14),
        ),
        _FamilyMember(
          name: pickName(),
          relation: 'Prison Medic',
          gender: _random.nextBool() ? CharacterGender.boy : CharacterGender.girl,
          age: 30 + _random.nextInt(18),
          bond: 38 + _random.nextInt(15),
        ),
        _FamilyMember(
          name: pickName(),
          relation: 'Prison Counselor',
          gender: _random.nextBool() ? CharacterGender.boy : CharacterGender.girl,
          age: 34 + _random.nextInt(18),
          bond: 42 + _random.nextInt(15),
        ),
      ];
    }
    if (_prisonInmates.isEmpty) {
      final bool isJuvenile = _age < 18;
      final List<String> roles = [
        'Cellmate',
        'Yard Tough',
        'Veteran Inmate',
        'Smuggler Inmate',
        'Gang Enforcer',
      ];
      _prisonInmates = roles.map((role) {
        return _FamilyMember(
          name: pickName(),
          relation: role,
          gender: _random.nextBool() ? CharacterGender.boy : CharacterGender.girl,
          age: isJuvenile
              ? (13 + _random.nextInt(5))
              : (20 + _random.nextInt(32)),
          bond: 20 + _random.nextInt(26),
        );
      }).toList();
      _prisonRespect = 20 + (_stats.skills ~/ 5).clamp(0, 20);
    }
  }

  void _clearPrisonState() {
    _jailYearsRemaining = 0;
    _jailCrime = null;
    _prisonStaff = [];
    _prisonInmates = [];
    _prisonGangName = null;
    _prisonRespect = 20;
  }

  void _showLockedByJailNotice(String featureName) {
    _ensurePrisonPopulated();
    final int manaCost = (25 + (_jailYearsRemaining * 2)).clamp(25, 45);
    final int manaEscapeChance =
        (16 + (_stats.powers ~/ 6) - _jailYearsRemaining).clamp(6, 28);
    final int lockCount =
        _jailYearsRemaining >= 8 ? 5 : (_jailYearsRemaining >= 4 ? 4 : 3);
    final bool hasActions = _actionsLeftThisYear > 0;
    final int livingInmates = _prisonInmates.where((m) => m.isAlive).length;

    _showActionSheet(
      title: 'Locked in $_jailFacilityName',
      subtitle:
          '$_jailYearsRemaining yr${_jailYearsRemaining == 1 ? '' : 's'} left (${_jailCrime ?? 'crime'}) • Respect: $_prisonRespect%${_prisonGangName != null ? ' • Gang: $_prisonGangName' : ''} • Actions: $_actionsLeftThisYear/$_maxActionsPerYear',
      icon: Icons.gavel_rounded,
      accentColor: AppTheme.exitCoral,
      children: [
        _SheetActionTile(
          icon: Icons.restaurant_rounded,
          color: const Color(0xFF5CF2C7),
          title: 'Prison Canteen & Commissary',
          subtitle:
              'Buy hot meals, snacks, books, first-aid or contraband • Work kitchen shifts • ${_formatCash(_cash)}',
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openPrisonCanteenSheet();
          },
        ),
        _SheetActionTile(
          icon: Icons.admin_panel_settings_rounded,
          color: AppTheme.accentCyan,
          title: 'Warden & Prison Staff (${_prisonStaff.length})',
          subtitle:
              'Interact with the Warden (Parole / Bribe), Head Guard, Medic & Counselor',
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openPrisonStaffSheet();
          },
        ),
        _SheetActionTile(
          icon: Icons.people_alt_rounded,
          color: const Color(0xFFFF9F68),
          title: 'Jailmates & Cellblock ($livingInmates)',
          subtitle:
              'Befriend cellmates, share snacks, trade tips, or start a yard fight',
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openPrisonInmatesSheet();
          },
        ),
        _SheetActionTile(
          icon: Icons.groups_rounded,
          color: const Color(0xFFFF6B9D),
          title: _prisonGangName != null
              ? 'Prison Gang ($_prisonGangName)'
              : 'Prison Gangs (Join for Protection)',
          subtitle: _prisonGangName != null
              ? 'Protection active! Run hustles, raid rivals, or plan a Gang Breakout'
              : 'Join Iron Fist, Shadow Vipers, Crimson Kings or Neon Syndicate',
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openPrisonGangsSheet();
          },
        ),
        _SheetActionTile(
          icon: Icons.balance_rounded,
          color: const Color(0xFFFFD166),
          title: 'Hire Defense Lawyer',
          subtitle: !hasActions
              ? 'No actions left this year — tap + Age'
              : 'Choose Free Public Defender, Mid Attorney, or Luxury Law Firm',
          enabled: hasActions,
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openLawyerSheet();
          },
        ),
        _SheetActionTile(
          icon: _origin.signaturePower.icon,
          color: _stats.powers >= manaCost
              ? _origin.accentColor
              : AppTheme.mutedText,
          title:
              'Mana Breakout: ${_origin.signaturePower.name} ($manaCost Mana • $manaEscapeChance%)',
          subtitle: !hasActions
              ? 'No actions left this year — tap + Age'
              : _stats.powers < manaCost
                  ? 'Need $manaCost Mana (You have ${_stats.powers})'
                  : 'Harder on longer sentences — capture adds +2 to +4 years!',
          enabled: hasActions && _stats.powers >= manaCost,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            setState(() => _actionsLeftThisYear--);
            if (_random.nextInt(100) < manaEscapeChance) {
              setState(() => _clearPrisonState());
              _applyChanges(
                health: -6,
                powers: -manaCost,
                skills: 4,
                title: 'Mana Breakout Succeeded!',
                detail:
                    'Against all odds, you burned $manaCost Mana unleashing ${_origin.signaturePower.name} and escaped $_jailFacilityName!',
                accentColor: const Color(0xFF5CF2C7),
              );
            } else {
              final int addedYears = 2 + _random.nextInt(3);
              setState(() => _jailYearsRemaining += addedYears);
              _applyChanges(
                health: -10,
                powers: -manaCost,
                title: 'Mana Breakout Failed! (+$addedYears Years)',
                detail:
                    'Guards suppressed your ${_origin.signaturePower.name} and recaptured you! +$addedYears years added to your sentence. (-10 Health, -$manaCost Mana)',
                accentColor: AppTheme.exitCoral,
              );
            }
          },
        ),
        _SheetActionTile(
          icon: Icons.lock_open_rounded,
          color: AppTheme.exitCoral,
          title: 'Play Lock-Breach Escape Game ($lockCount Locks)',
          subtitle: !hasActions
              ? 'No actions left this year — tap + Age'
              : 'Crack $lockCount timing locks (faster on longer sentences)! No cancel once started.',
          enabled: hasActions,
          onTap: () async {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            final bool? escaped = await showDialog<bool>(
              context: context,
              barrierDismissible: false,
              builder: (_) => PrisonEscapeMiniGameDialog(
                facilityName: _jailFacilityName,
                sentenceYears: _jailYearsRemaining,
              ),
            );
            if (!mounted || escaped == null) return;
            setState(() => _actionsLeftThisYear--);
            if (escaped) {
              setState(() => _clearPrisonState());
              _applyChanges(
                health: -4,
                skills: 5,
                title: 'Escaped $_jailFacilityName!',
                detail:
                    'You outsmarted the guards in the cellblock and slipped out into freedom! (+5 Skills)',
                accentColor: const Color(0xFF5CF2C7),
              );
            } else {
              final int addedYears = 2 + _random.nextInt(2);
              setState(() => _jailYearsRemaining += addedYears);
              _applyChanges(
                health: -10,
                title: 'Captured Escaping! (+$addedYears Years)',
                detail:
                    'A guard cornered you in the corridor and dragged you back to your cell! +$addedYears years added to your sentence. (-10 Health)',
                accentColor: AppTheme.exitCoral,
              );
            }
          },
        ),
        _SheetActionTile(
          icon: Icons.fitness_center_rounded,
          color: AppTheme.accentLavender,
          title: 'Yard Workout',
          subtitle: !hasActions
              ? 'No actions left this year — tap + Age'
              : '-4 Health • +3 Skills • +6 Respect',
          enabled: hasActions,
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            setState(() {
              _actionsLeftThisYear--;
              _prisonRespect = (_prisonRespect + 6).clamp(0, 100);
            });
            _applyChanges(
              health: -4,
              skills: 3,
              stress: -4,
              title: '$_jailFacilityName Workout',
              detail:
                  'You trained hard in the yard to build respect and stay sharp behind bars. (-4 Health, +3 Skills, +6% Respect)',
              accentColor: AppTheme.accentLavender,
            );
          },
        ),
      ],
    );
  }

  void _openPrisonCanteenSheet() {
    final bool hasActions = _actionsLeftThisYear > 0;
    final List<
        ({
          String name,
          int price,
          IconData icon,
          Color color,
          String effectText,
          int hp,
          int mp,
          int intel,
          int skills,
          int stress,
          bool risky,
        })> items = [
      (
        name: 'Cafeteria Hot Meal',
        price: 180,
        icon: Icons.lunch_dining_rounded,
        color: const Color(0xFF5CF2C7),
        effectText: '+6 Health • -4 Stress',
        hp: 6,
        mp: 0,
        intel: 0,
        skills: 0,
        stress: -4,
        risky: false,
      ),
      (
        name: 'Energy Noodles & Coffee',
        price: 420,
        icon: Icons.local_cafe_rounded,
        color: AppTheme.accentCyan,
        effectText: '+8 Health • +6 Mana • -6 Stress',
        hp: 8,
        mp: 6,
        intel: 0,
        skills: 0,
        stress: -6,
        risky: false,
      ),
      (
        name: 'Prison Library Textbook',
        price: 850,
        icon: Icons.menu_book_rounded,
        color: AppTheme.accentLavender,
        effectText: '+4 Intelligence • -4 Stress',
        hp: 0,
        mp: 0,
        intel: 4,
        skills: 0,
        stress: -4,
        risky: false,
      ),
      (
        name: 'Protein Shake & Weights Pass',
        price: 1200,
        icon: Icons.fitness_center_rounded,
        color: const Color(0xFFFFD166),
        effectText: '+8 Health • +4 Skills • +4% Respect',
        hp: 8,
        mp: 0,
        intel: 0,
        skills: 4,
        stress: -3,
        risky: false,
      ),
      (
        name: 'Infirmary First-Aid Kit',
        price: 2400,
        icon: Icons.medical_services_rounded,
        color: const Color(0xFF4ADE80),
        effectText: '+18 Health • -8 Stress',
        hp: 18,
        mp: 0,
        intel: 0,
        skills: 0,
        stress: -8,
        risky: false,
      ),
      (
        name: 'Smuggled Contraband Tonic',
        price: 4800,
        icon: Icons.science_rounded,
        color: AppTheme.exitCoral,
        effectText: '+14 Health • +12 Mana • +4 Skills (18% guard bust risk!)',
        hp: 14,
        mp: 12,
        intel: 0,
        skills: 4,
        stress: -6,
        risky: true,
      ),
    ];

    _showActionSheet(
      title: 'Prison Canteen & Commissary',
      subtitle:
          'Balance: ${_formatCash(_cash)} • Actions left: $_actionsLeftThisYear/$_maxActionsPerYear',
      icon: Icons.restaurant_rounded,
      accentColor: const Color(0xFF5CF2C7),
      onBack: () => _showLockedByJailNotice(_jailFacilityName),
      children: [
        _SheetActionTile(
          icon: Icons.cleaning_services_rounded,
          color: const Color(0xFFFFD166),
          title: 'Work Canteen Kitchen Shift',
          costText: '1 Action • 4 Health',
          effectText: '+\$220 Cash • +1 Skills • +3% Respect',
          subtitle: !hasActions ? 'No actions left this year — tap + Age' : '',
          enabled: hasActions,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            setState(() {
              _actionsLeftThisYear--;
              _prisonRespect = (_prisonRespect + 3).clamp(0, 100);
            });
            _applyChanges(
              cash: 220,
              health: -4,
              skills: 1,
              title: 'Prison Kitchen Shift',
              detail:
                  'You worked the hot stove in the $_jailFacilityName canteen and earned +\$220 commissary pay! (-4 Health, +1 Skills)',
              accentColor: const Color(0xFFFFD166),
            );
          },
        ),
        ...items.map((item) {
          final bool canAfford = _cash >= item.price;
          final bool enabled = hasActions && canAfford;
          return _SheetActionTile(
            icon: item.icon,
            color: enabled ? item.color : AppTheme.mutedText,
            title: item.name,
            costText: _formatCash(item.price),
            effectText: item.effectText,
            subtitle: !hasActions
                ? 'No actions left this year — tap + Age'
                : !canAfford
                    ? 'Need ${_formatCash(item.price)} (Work Kitchen Shift to earn cash!)'
                    : '',
            enabled: enabled,
            onTap: () {
              _playTap(ButtonSoundType.primary);
              Navigator.of(context).pop();
              setState(() {
                _actionsLeftThisYear--;
                if (item.name.contains('Protein')) {
                  _prisonRespect = (_prisonRespect + 4).clamp(0, 100);
                }
              });
              if (item.risky && _random.nextInt(100) < 18) {
                setState(() => _jailYearsRemaining += 1);
                _applyChanges(
                  cash: -item.price,
                  health: -6,
                  stress: 10,
                  title: 'Contraband Confiscated! (+1 Year)',
                  detail:
                      'Guards raided your bunk and seized the ${item.name}! Lost ${_formatCash(item.price)} and +1 year added to your sentence.',
                  accentColor: AppTheme.exitCoral,
                );
              } else {
                _applyChanges(
                  cash: -item.price,
                  health: item.hp,
                  powers: item.mp,
                  intelligence: item.intel,
                  skills: item.skills,
                  stress: item.stress,
                  title: 'Canteen: ${item.name}',
                  detail:
                      'Purchased ${item.name} from the $_jailFacilityName canteen for ${_formatCash(item.price)}. (${item.effectText})',
                  accentColor: item.color,
                );
              }
            },
          );
        }),
      ],
    );
  }

  void _openPrisonStaffSheet() {
    _ensurePrisonPopulated();
    _showActionSheet(
      title: 'Warden & Prison Staff',
      subtitle:
          'Build goodwill for Early Parole, request medical aid, or risk bribing staff',
      icon: Icons.admin_panel_settings_rounded,
      accentColor: AppTheme.accentCyan,
      onBack: () => _showLockedByJailNotice(_jailFacilityName),
      children: _prisonStaff.map((staff) {
        final Color roleColor = switch (staff.relation) {
          'Warden' => const Color(0xFFFFD166),
          'Head Guard' => AppTheme.exitCoral,
          'Prison Medic' => const Color(0xFF4ADE80),
          _ => AppTheme.accentCyan,
        };
        final IconData roleIcon = switch (staff.relation) {
          'Warden' => Icons.shield_rounded,
          'Head Guard' => Icons.local_police_rounded,
          'Prison Medic' => Icons.medical_services_rounded,
          _ => Icons.psychology_rounded,
        };
        return _SheetActionTile(
          icon: roleIcon,
          color: roleColor,
          title: '${staff.name} (${staff.relation})',
          subtitle:
              'Age ${staff.age} • Bond ${staff.bond}%${staff.talkedThisYear ? ' • Interacted this year' : ''}',
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openPrisonStaffActionSheet(staff);
          },
        );
      }).toList(),
    );
  }

  void _openPrisonStaffActionSheet(_FamilyMember staff) {
    final bool hasActions = _actionsLeftThisYear > 0;
    final bool isWarden = staff.relation == 'Warden';
    final bool isGuard = staff.relation == 'Head Guard';
    final bool isMedic = staff.relation == 'Prison Medic';
    final int wardenBribe = (2500 + (_jailYearsRemaining * 1400)).clamp(2500, 22000);

    _showActionSheet(
      title: '${staff.name} • ${staff.relation}',
      subtitle:
          'Bond: ${staff.bond}% • Sentence left: $_jailYearsRemaining yr${_jailYearsRemaining == 1 ? '' : 's'}',
      icon: Icons.admin_panel_settings_rounded,
      accentColor: AppTheme.accentCyan,
      onBack: _openPrisonStaffSheet,
      children: [
        _SheetActionTile(
          icon: Icons.handshake_rounded,
          color: AppTheme.accentCyan,
          title: isWarden ? 'Show Good Behavior & Respect' : 'Chat & Cooperate',
          subtitle: staff.talkedThisYear
              ? 'Already interacted with ${staff.name} this year'
              : !hasActions
                  ? 'No actions left this year — tap + Age'
                  : '+14% Bond • -5 Stress',
          enabled: hasActions && !staff.talkedThisYear,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            setState(() {
              _actionsLeftThisYear--;
              staff.talkedThisYear = true;
              staff.bond = (staff.bond + 14).clamp(0, 100);
            });
            _applyChanges(
              stress: -5,
              intelligence: 1,
              title: 'Good Conduct with ${staff.relation}',
              detail:
                  '${staff.name} (${staff.relation}) noted your respectful behavior! Bond rose to ${staff.bond}%. (-5 Stress, +1 Intelligence)',
              accentColor: AppTheme.accentCyan,
            );
          },
        ),
        if (isWarden) ...[
          _SheetActionTile(
            icon: Icons.verified_rounded,
            color: const Color(0xFF5CF2C7),
            title: 'Petition Warden for Early Parole',
            subtitle: staff.bond < 60
                ? 'Requires 60%+ Bond with the Warden (Current: ${staff.bond}%)'
                : !hasActions
                    ? 'No actions left this year — tap + Age'
                    : 'High chance to cut 1–2 years off your sentence (or free you early!)',
            enabled: hasActions && staff.bond >= 60,
            lockLabel: staff.bond < 60 ? 'Bond 60%+' : null,
            onTap: () {
              _playTap(ButtonSoundType.primary);
              Navigator.of(context).pop();
              setState(() => _actionsLeftThisYear--);
              final int paroleChance =
                  (35 + (staff.bond ~/ 2) + (_stats.intelligence ~/ 10))
                      .clamp(40, 88);
              if (_random.nextInt(100) < paroleChance) {
                final int cut = _jailYearsRemaining <= 2 ? _jailYearsRemaining : (1 + _random.nextInt(2));
                if (_jailYearsRemaining - cut <= 0) {
                  setState(() => _clearPrisonState());
                  _applyChanges(
                    stress: -15,
                    title: 'Granted Early Parole by Warden!',
                    detail:
                        'Warden ${staff.name} approved your Early Parole petition — you walked out of $_jailFacilityName a free person!',
                    accentColor: const Color(0xFF5CF2C7),
                  );
                } else {
                  setState(() {
                    _jailYearsRemaining -= cut;
                    staff.bond = (staff.bond - 15).clamp(0, 100);
                  });
                  _applyChanges(
                    stress: -10,
                    title: 'Sentence Reduced by $cut Yr${cut == 1 ? '' : 's'}!',
                    detail:
                        'Warden ${staff.name} rewarded your conduct and shaved $cut year${cut == 1 ? '' : 's'} off your sentence! ($_jailYearsRemaining yrs left)',
                    accentColor: const Color(0xFF5CF2C7),
                  );
                }
              } else {
                _applyChanges(
                  stress: 5,
                  title: 'Parole Petition Denied',
                  detail:
                      'Warden ${staff.name} rejected your early parole request for now. Keep up good behavior and try again.',
                  accentColor: AppTheme.mutedText,
                );
              }
            },
          ),
          _SheetActionTile(
            icon: Icons.payments_rounded,
            color: const Color(0xFFFFD166),
            title: 'Bribe Warden (${_formatCash(wardenBribe)})',
            costText: _formatCash(wardenBribe),
            effectText: 'Chance to cut 2–3 yrs or release early (Risk: +2 yrs!)',
            subtitle: !hasActions
                ? 'No actions left this year — tap + Age'
                : _cash < wardenBribe
                    ? 'Not enough cash'
                    : '',
            enabled: hasActions && _cash >= wardenBribe,
            onTap: () {
              _playTap(ButtonSoundType.danger);
              Navigator.of(context).pop();
              setState(() => _actionsLeftThisYear--);
              final int bribeChance =
                  (32 + (staff.bond ~/ 3) + (_stats.intelligence ~/ 12))
                      .clamp(25, 76);
              if (_random.nextInt(100) < bribeChance) {
                final int cut = 2 + _random.nextInt(2);
                if (_jailYearsRemaining <= cut) {
                  setState(() => _clearPrisonState());
                  _applyChanges(
                    cash: -wardenBribe,
                    stress: -14,
                    title: 'Bribed Warden — Quiet Release!',
                    detail:
                        'Warden ${staff.name} pocketed ${_formatCash(wardenBribe)} and signed an immediate release order!',
                    accentColor: const Color(0xFF5CF2C7),
                  );
                } else {
                  setState(() => _jailYearsRemaining -= cut);
                  _applyChanges(
                    cash: -wardenBribe,
                    stress: -8,
                    title: 'Warden Accepted Bribe (-$cut Years)!',
                    detail:
                        'Warden ${staff.name} took ${_formatCash(wardenBribe)} and quietly erased $cut years from your file!',
                    accentColor: const Color(0xFFFFD166),
                  );
                }
              } else {
                setState(() {
                  _jailYearsRemaining += 2;
                  staff.bond = (staff.bond - 30).clamp(0, 100);
                });
                _applyChanges(
                  cash: -(wardenBribe ~/ 2),
                  stress: 12,
                  title: 'Bribe Rejected! (+2 Years)',
                  detail:
                      'Warden ${staff.name} reported your bribery attempt! Confiscated ${_formatCash(wardenBribe ~/ 2)} and added +2 years!',
                  accentColor: AppTheme.exitCoral,
                );
              }
            },
          ),
        ],
        if (isGuard) ...[
          _SheetActionTile(
            icon: Icons.monetization_on_rounded,
            color: const Color(0xFFFFD166),
            title: 'Bribe Guard for Smuggled Goods (\$400)',
            costText: '\$400',
            effectText: '+10 Health • -10 Stress • +3 Skills (20% double-cross risk)',
            subtitle: !hasActions
                ? 'No actions left this year — tap + Age'
                : _cash < 400
                    ? 'Need \$400'
                    : '',
            enabled: hasActions && _cash >= 400,
            onTap: () {
              _playTap(ButtonSoundType.primary);
              Navigator.of(context).pop();
              setState(() => _actionsLeftThisYear--);
              if (_random.nextInt(100) < 20) {
                setState(() => _jailYearsRemaining += 1);
                _applyChanges(
                  cash: -400,
                  health: -8,
                  stress: 10,
                  title: 'Guard Double-Crossed You! (+1 Year)',
                  detail:
                      '${staff.name} took your \$400 and still wrote you up for contraband! (+1 year, -8 Health)',
                  accentColor: AppTheme.exitCoral,
                );
              } else {
                setState(() => staff.bond = (staff.bond + 10).clamp(0, 100));
                _applyChanges(
                  cash: -400,
                  health: 10,
                  stress: -10,
                  skills: 3,
                  title: 'Guard Delivered Smuggled Package',
                  detail:
                      '${staff.name} slipped quality food, painkillers, and training gear into your cell. (+10 Health, -10 Stress, +3 Skills)',
                  accentColor: const Color(0xFF5CF2C7),
                );
              }
            },
          ),
          _SheetActionTile(
            icon: Icons.sports_mma_rounded,
            color: AppTheme.exitCoral,
            title: 'Fight Head Guard',
            subtitle: !hasActions
                ? 'No actions left this year — tap + Age'
                : 'High risk (+2–3 yrs if overpowered), massive +20% Respect if you win!',
            enabled: hasActions,
            onTap: () {
              _playTap(ButtonSoundType.danger);
              Navigator.of(context).pop();
              setState(() => _actionsLeftThisYear--);
              final int winChance =
                  (22 + (_stats.skills * 0.45) + (_powerScaleTotals.dungeonAtk * 0.7))
                      .round()
                      .clamp(18, 72);
              if (_random.nextInt(100) < winChance) {
                setState(() {
                  _prisonRespect = (_prisonRespect + 20).clamp(0, 100);
                  _jailYearsRemaining += 1;
                  staff.bond = 0;
                });
                _applyChanges(
                  health: -12,
                  skills: 5,
                  title: 'Knocked Out Head Guard! (+20% Respect)',
                  detail:
                      'You floored ${staff.name} in front of the entire cellblock! Inmates cheer your name (+20% Respect, +5 Skills), though solitary added +1 year.',
                  accentColor: const Color(0xFFFF9F68),
                );
              } else {
                setState(() {
                  _jailYearsRemaining += 2;
                  staff.bond = 0;
                });
                _applyChanges(
                  health: -24,
                  stress: 12,
                  title: 'Beaten by Riot Guards! (+2 Years)',
                  detail:
                      'Backup guards rushed in and subdued you! (-24 Health, +2 years added to sentence)',
                  accentColor: AppTheme.exitCoral,
                );
              }
            },
          ),
        ],
        if (isMedic)
          _SheetActionTile(
            icon: Icons.healing_rounded,
            color: const Color(0xFF4ADE80),
            title: 'Request Infirmary Checkup (Free)',
            subtitle: !hasActions
                ? 'No actions left this year — tap + Age'
                : '+14 Health • -6 Stress',
            enabled: hasActions,
            onTap: () {
              _playTap(ButtonSoundType.heal);
              Navigator.of(context).pop();
              setState(() {
                _actionsLeftThisYear--;
                staff.bond = (staff.bond + 8).clamp(0, 100);
              });
              _applyChanges(
                health: 14,
                stress: -6,
                title: 'Prison Infirmary Checkup',
                detail:
                    '${staff.name} treated your bruises and patched you up at the infirmary. (+14 Health, -6 Stress)',
                accentColor: const Color(0xFF4ADE80),
              );
            },
          ),
        if (!isWarden && !isGuard && !isMedic)
          _SheetActionTile(
            icon: Icons.psychology_rounded,
            color: AppTheme.accentLavender,
            title: 'Rehabilitation Counseling Session',
            subtitle: !hasActions
                ? 'No actions left this year — tap + Age'
                : '-14 Stress • +3 Intelligence • Chance for -1 yr recommendation!',
            enabled: hasActions,
            onTap: () {
              _playTap(ButtonSoundType.primary);
              Navigator.of(context).pop();
              setState(() {
                _actionsLeftThisYear--;
                staff.bond = (staff.bond + 12).clamp(0, 100);
              });
              final bool shavedYear =
                  staff.bond >= 70 && _jailYearsRemaining > 1 && _random.nextInt(100) < 35;
              if (shavedYear) {
                setState(() => _jailYearsRemaining -= 1);
              }
              _applyChanges(
                stress: -14,
                intelligence: 3,
                title: shavedYear
                    ? 'Counselor Recommended Early Credit (-1 Yr)!'
                    : 'Prison Counseling Session',
                detail: shavedYear
                    ? '${staff.name} was impressed by your reform and filed a good-behavior credit shaving 1 year off your sentence! (-14 Stress, +3 Intelligence)'
                    : 'You worked through prison trauma with ${staff.name}. (-14 Stress, +3 Intelligence)',
                accentColor: AppTheme.accentLavender,
              );
            },
          ),
      ],
    );
  }

  void _openPrisonInmatesSheet() {
    _ensurePrisonPopulated();
    final List<_FamilyMember> alive =
        _prisonInmates.where((m) => m.isAlive).toList();
    _showActionSheet(
      title: 'Jailmates & Cellblock (${alive.length})',
      subtitle:
          'Respect: $_prisonRespect% • Make allies, share canteen snacks, or fight for yard dominance',
      icon: Icons.people_alt_rounded,
      accentColor: const Color(0xFFFF9F68),
      onBack: () => _showLockedByJailNotice(_jailFacilityName),
      children: alive.isEmpty
          ? [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'The cellblock is quiet — no active jailmates left.',
                  style: TextStyle(color: AppTheme.mutedText),
                ),
              ),
            ]
          : alive.map((inmate) {
              return _SheetActionTile(
                icon: Icons.person_rounded,
                color: const Color(0xFFFF9F68),
                title: '${inmate.name} (${inmate.relation})',
                subtitle:
                    'Age ${inmate.age} • Bond ${inmate.bond}%${inmate.talkedThisYear ? ' • Talked this year' : ''}',
                onTap: () {
                  _playTap();
                  Navigator.of(context).pop();
                  _openPrisonInmateActionSheet(inmate);
                },
              );
            }).toList(),
    );
  }

  void _openPrisonInmateActionSheet(_FamilyMember inmate) {
    final bool hasActions = _actionsLeftThisYear > 0;
    _showActionSheet(
      title: '${inmate.name} • ${inmate.relation}',
      subtitle: 'Age ${inmate.age} • Bond: ${inmate.bond}% • Your Respect: $_prisonRespect%',
      icon: Icons.person_rounded,
      accentColor: const Color(0xFFFF9F68),
      onBack: _openPrisonInmatesSheet,
      children: [
        _SheetActionTile(
          icon: Icons.chat_bubble_outline_rounded,
          color: AppTheme.accentCyan,
          title: 'Talk & Hang Out in the Yard',
          subtitle: inmate.talkedThisYear
              ? 'Already hung out with ${inmate.name} this year'
              : !hasActions
                  ? 'No actions left this year — tap + Age'
                  : '+12% Bond • -4 Stress • +3% Respect',
          enabled: hasActions && !inmate.talkedThisYear,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            setState(() {
              _actionsLeftThisYear--;
              inmate.talkedThisYear = true;
              inmate.bond = (inmate.bond + 12).clamp(0, 100);
              _prisonRespect = (_prisonRespect + 3).clamp(0, 100);
            });
            _applyChanges(
              stress: -4,
              title: 'Bonded with ${inmate.name}',
              detail:
                  'You swapped stories with ${inmate.name} (${inmate.relation}) in the prison yard. Bond rose to ${inmate.bond}%. (-4 Stress, +3% Respect)',
              accentColor: AppTheme.accentCyan,
            );
          },
        ),
        _SheetActionTile(
          icon: Icons.fastfood_rounded,
          color: const Color(0xFF5CF2C7),
          title: 'Share Canteen Snacks (\$40)',
          costText: '\$40',
          effectText: '+18% Bond • -5 Stress • +5% Respect',
          subtitle: !hasActions
              ? 'No actions left this year — tap + Age'
              : _cash < 40
                  ? 'Need \$40'
                  : '',
          enabled: hasActions && _cash >= 40,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            setState(() {
              _actionsLeftThisYear--;
              inmate.bond = (inmate.bond + 18).clamp(0, 100);
              _prisonRespect = (_prisonRespect + 5).clamp(0, 100);
            });
            _applyChanges(
              cash: -40,
              stress: -5,
              title: 'Shared Canteen Snacks with ${inmate.name}',
              detail:
                  '${inmate.name} appreciated the snacks and promised to watch your back! Bond: ${inmate.bond}% (+5% Respect).',
              accentColor: const Color(0xFF5CF2C7),
            );
          },
        ),
        _SheetActionTile(
          icon: Icons.auto_stories_rounded,
          color: AppTheme.accentLavender,
          title: 'Trade Street & Prison Skills',
          subtitle: inmate.bond < 40
              ? 'Requires 40%+ Bond with ${inmate.name}'
              : !hasActions
                  ? 'No actions left this year — tap + Age'
                  : '+4 Skills • +2 Intelligence',
          enabled: hasActions && inmate.bond >= 40,
          lockLabel: inmate.bond < 40 ? 'Bond 40%+' : null,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            setState(() {
              _actionsLeftThisYear--;
              _prisonRespect = (_prisonRespect + 4).clamp(0, 100);
            });
            _applyChanges(
              skills: 4,
              intelligence: 2,
              title: 'Trained with ${inmate.name}',
              detail:
                  '${inmate.name} taught you streetwise tactics and self-defense tricks! (+4 Skills, +2 Intelligence, +4% Respect)',
              accentColor: AppTheme.accentLavender,
            );
          },
        ),
        _SheetActionTile(
          icon: Icons.sports_mma_rounded,
          color: AppTheme.exitCoral,
          title: 'Attack ${inmate.name} (Yard Fight)',
          subtitle: !hasActions
              ? 'No actions left this year — tap + Age'
              : 'Win for +15% Respect & loot cash (Risk: guards add years or lethal brawl!)',
          enabled: hasActions,
          onTap: () {
            _playTap(ButtonSoundType.danger);
            Navigator.of(context).pop();
            setState(() => _actionsLeftThisYear--);
            final int winChance =
                (36 + (_stats.skills * 0.45) + (_powerScaleTotals.dungeonAtk * 0.8))
                    .round()
                    .clamp(25, 86);
            if (_random.nextInt(100) < winChance) {
              final int loot = 180 + _random.nextInt(320);
              final bool lethal = _random.nextInt(100) < 28;
              setState(() {
                _prisonRespect = (_prisonRespect + 15).clamp(0, 100);
                inmate.bond = 0;
                if (lethal) inmate.isAlive = false;
              });
              if (lethal) {
                final bool caughtByGuards = _random.nextInt(100) < 55;
                if (caughtByGuards) {
                  final int extra = 3 + _random.nextInt(3);
                  setState(() => _jailYearsRemaining += extra);
                  _applyChanges(
                    cash: loot,
                    health: -10,
                    skills: 4,
                    stress: 10,
                    title: 'Killed ${inmate.name} in Yard Brawl! (+$extra Yrs)',
                    detail:
                        'Your strike proved fatal! Guards caught you on camera and added +$extra years to your sentence. (+15% Respect, +${_formatCash(loot)}, +4 Skills)',
                    accentColor: AppTheme.exitCoral,
                  );
                } else {
                  _applyChanges(
                    cash: loot,
                    health: -10,
                    skills: 4,
                    stress: 8,
                    title: 'Fatally Defeated ${inmate.name} (No Witnesses!)',
                    detail:
                        'You defeated ${inmate.name} in a blind spot — nobody snitched to the guards! (+15% Respect, +${_formatCash(loot)}, +4 Skills)',
                    accentColor: const Color(0xFFFF9F68),
                  );
                }
              } else {
                _applyChanges(
                  cash: loot,
                  health: -8,
                  skills: 4,
                  title: 'Won Yard Fight vs ${inmate.name}!',
                  detail:
                      'You dominated ${inmate.name} in the yard and claimed ${_formatCash(loot)}! (+15% Respect, +4 Skills, -8 Health)',
                  accentColor: const Color(0xFFFF9F68),
                );
              }
            } else if (_random.nextInt(100) < 6) {
              _applyChanges(
                health: -_maxHealthCap,
                title: 'Killed in Prison Yard Brawl!',
                detail:
                    '${inmate.name} pulled a hidden shiv during the fight and dealt a fatal wound.',
                accentColor: AppTheme.exitCoral,
              );
            } else {
              setState(() {
                _prisonRespect = (_prisonRespect - 8).clamp(0, 100);
                inmate.bond = 0;
              });
              _applyChanges(
                health: -22,
                stress: 10,
                title: 'Lost Yard Fight to ${inmate.name}',
                detail:
                    '${inmate.name} overpowered you before guards broke it up! (-22 Health, -8% Respect)',
                accentColor: AppTheme.exitCoral,
              );
            }
          },
        ),
      ],
    );
  }

  void _openPrisonGangsSheet() {
    _ensurePrisonPopulated();
    final bool hasActions = _actionsLeftThisYear > 0;
    final List<({String name, String perk, Color color, IconData icon})> gangs =
        const [
      (
        name: 'Iron Fist Brotherhood',
        perk: 'Heavy yard protection & strength training bonus',
        color: Color(0xFFFF9F43),
        icon: Icons.fitness_center_rounded,
      ),
      (
        name: 'Shadow Vipers',
        perk: 'Expert tunnel & lock-breach breakout specialists',
        color: Color(0xFF5CF2C7),
        icon: Icons.visibility_off_rounded,
      ),
      (
        name: 'Crimson Kings',
        perk: 'High-stakes rival gang raids & lucrative hustles',
        color: AppTheme.exitCoral,
        icon: Icons.whatshot_rounded,
      ),
      (
        name: 'Neon Syndicate',
        perk: 'Smuggled tech contraband & underground cash flow',
        color: AppTheme.accentLavender,
        icon: Icons.memory_rounded,
      ),
    ];

    if (_prisonGangName == null) {
      _showActionSheet(
        title: 'Prison Gangs',
        subtitle:
            'Your Respect: $_prisonRespect% • Joining a gang cuts yearly prison Health/Stress drain & unlocks hustles + Gang Breakout!',
        icon: Icons.groups_rounded,
        accentColor: const Color(0xFFFF6B9D),
        onBack: () => _showLockedByJailNotice(_jailFacilityName),
        children: gangs.map((g) {
          final bool freeRecruit = _prisonRespect >= 40 || _stats.skills >= 55;
          final bool canJoin = hasActions && (freeRecruit || _cash >= 300);
          return _SheetActionTile(
            icon: g.icon,
            color: canJoin ? g.color : AppTheme.mutedText,
            title: 'Join ${g.name}',
            costText: freeRecruit ? 'Free (High Respect/Skills)' : '\$300 Tribute',
            effectText: g.perk,
            subtitle: !hasActions
                ? 'No actions left this year — tap + Age'
                : !canJoin
                    ? 'Need \$300 tribute or 40%+ Respect (Work out / Fight / Kitchen Shift)'
                    : '',
            enabled: canJoin,
            onTap: () {
              _playTap(ButtonSoundType.primary);
              Navigator.of(context).pop();
              setState(() {
                _actionsLeftThisYear--;
                _prisonGangName = g.name;
                _prisonRespect = (_prisonRespect + 15).clamp(0, 100);
              });
              _applyChanges(
                cash: freeRecruit ? 0 : -300,
                health: -6,
                skills: 3,
                stress: -8,
                title: 'Joined ${g.name}!',
                detail:
                    'You survived initiation and earned your colors in ${g.name}! Yearly prison drain is reduced and gang operations are now unlocked. (+15% Respect, +3 Skills)',
                accentColor: g.color,
              );
            },
          );
        }).toList(),
      );
      return;
    }

    final int gangBreakoutChance =
        (28 + (_stats.skills ~/ 4) + (_prisonRespect ~/ 5) + (_prisonGangName == 'Shadow Vipers' ? 12 : 0))
            .clamp(25, 68);

    _showActionSheet(
      title: 'Gang: $_prisonGangName',
      subtitle:
          'Respect: $_prisonRespect% • Gang Protection Active (reduced yearly Health & Stress drain!)',
      icon: Icons.groups_rounded,
      accentColor: const Color(0xFFFF6B9D),
      onBack: () => _showLockedByJailNotice(_jailFacilityName),
      children: [
        _SheetActionTile(
          icon: Icons.attach_money_rounded,
          color: const Color(0xFFFFD166),
          title: 'Run Contraband Hustle',
          costText: '1 Action',
          effectText: '+\$450–\$1,450 • +3 Skills • +8% Respect (20% bust risk)',
          subtitle: !hasActions ? 'No actions left this year — tap + Age' : '',
          enabled: hasActions,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            setState(() => _actionsLeftThisYear--);
            if (_random.nextInt(100) < 20) {
              final int added = 1 + _random.nextInt(2);
              setState(() => _jailYearsRemaining += added);
              _applyChanges(
                health: -8,
                stress: 10,
                title: 'Contraband Hustle Busted! (+$added Yr${added == 1 ? '' : 's'})',
                detail:
                    'Guards intercepted your $_prisonGangName smuggling run! Added +$added year${added == 1 ? '' : 's'} to your sentence.',
                accentColor: AppTheme.exitCoral,
              );
            } else {
              final int bonus = _prisonGangName == 'Neon Syndicate' ? 350 : 0;
              final int payout = 450 + _random.nextInt(1000) + bonus;
              setState(() => _prisonRespect = (_prisonRespect + 8).clamp(0, 100));
              _applyChanges(
                cash: payout,
                skills: 3,
                stress: -4,
                title: 'Gang Hustle Paid Off!',
                detail:
                    'Your $_prisonGangName contraband drop went smoothly — pocketed ${_formatCash(payout)}! (+3 Skills, +8% Respect)',
                accentColor: const Color(0xFF5CF2C7),
              );
            }
          },
        ),
        _SheetActionTile(
          icon: Icons.whatshot_rounded,
          color: const Color(0xFFFF9F43),
          title: 'Raid Rival Prison Gang',
          costText: '1 Action • High Risk',
          effectText: '+\$1,200–\$2,800 • +6 Skills • +18% Respect',
          subtitle: !hasActions ? 'No actions left this year — tap + Age' : '',
          enabled: hasActions,
          onTap: () {
            _playTap(ButtonSoundType.danger);
            Navigator.of(context).pop();
            setState(() => _actionsLeftThisYear--);
            final int winChance =
                (38 + (_stats.skills * 0.4) + (_prisonRespect * 0.25))
                    .round()
                    .clamp(30, 86);
            if (_random.nextInt(100) < winChance) {
              final int bonus = _prisonGangName == 'Crimson Kings' ? 500 : 0;
              final int loot = 1200 + _random.nextInt(1600) + bonus;
              setState(() => _prisonRespect = (_prisonRespect + 18).clamp(0, 100));
              _applyChanges(
                cash: loot,
                health: -12,
                skills: 6,
                title: 'Crushed Rival Gang Turf!',
                detail:
                    '$_prisonGangName ambushed a rival faction in the laundry block and seized ${_formatCash(loot)}! (-12 Health, +6 Skills, +18% Respect)',
                accentColor: const Color(0xFFFF9F43),
              );
            } else {
              final int added = 2;
              setState(() {
                _jailYearsRemaining += added;
                _prisonRespect = (_prisonRespect - 10).clamp(0, 100);
              });
              _applyChanges(
                health: -24,
                stress: 14,
                title: 'Gang Raid Backfired! (+$added Years)',
                detail:
                    'Rival enforcers countered and guards threw you in solitary! (-24 Health, +$added years, -10% Respect)',
                accentColor: AppTheme.exitCoral,
              );
            }
          },
        ),
        _SheetActionTile(
          icon: Icons.directions_run_rounded,
          color: const Color(0xFF5CF2C7),
          title: 'Gang-Assisted Breakout ($gangBreakoutChance%)',
          costText: '\$500 Gang Fee',
          effectText: 'Escape $_jailFacilityName with inside help (Fail: +2–3 yrs)',
          subtitle: !hasActions
              ? 'No actions left this year — tap + Age'
              : _cash < 500
                  ? 'Need \$500'
                  : '',
          enabled: hasActions && _cash >= 500,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            setState(() => _actionsLeftThisYear--);
            if (_random.nextInt(100) < gangBreakoutChance) {
              final String gang = _prisonGangName!;
              setState(() => _clearPrisonState());
              _applyChanges(
                cash: -500,
                health: -6,
                skills: 6,
                title: '$gang Breakout Succeeded!',
                detail:
                    '$gang staged a yard distraction and smuggled you out of $_jailFacilityName in a laundry truck! You are FREE! (+6 Skills)',
                accentColor: const Color(0xFF5CF2C7),
              );
            } else {
              final int added = 2 + _random.nextInt(2);
              setState(() => _jailYearsRemaining += added);
              _applyChanges(
                cash: -500,
                health: -14,
                stress: 12,
                title: 'Gang Breakout Intercepted! (+$added Years)',
                detail:
                    'Searchlights caught you near the perimeter wall! Lost \$500 and +$added years added to your sentence.',
                accentColor: AppTheme.exitCoral,
              );
            }
          },
        ),
        _SheetActionTile(
          icon: Icons.exit_to_app_rounded,
          color: AppTheme.exitCoral,
          title: 'Leave $_prisonGangName',
          subtitle: !hasActions
              ? 'No actions left this year — tap + Age'
              : _prisonRespect >= 65
                  ? 'High Respect — they will let you walk away cleanly'
                  : 'Risky! Gang members may jump you on the way out (-18 Health)',
          enabled: hasActions,
          onTap: () {
            _playTap(ButtonSoundType.danger);
            Navigator.of(context).pop();
            final String oldGang = _prisonGangName!;
            final bool cleanExit = _prisonRespect >= 65 || _random.nextInt(100) < 40;
            setState(() {
              _actionsLeftThisYear--;
              _prisonGangName = null;
            });
            _applyChanges(
              health: cleanExit ? 0 : -18,
              stress: cleanExit ? 0 : 10,
              title: cleanExit
                  ? 'Left $oldGang Peacefully'
                  : 'Jumped Leaving $oldGang!',
              detail: cleanExit
                  ? 'Out of respect for your reputation, $oldGang let you step away without bloodshed.'
                  : '$oldGang didn\'t take kindly to you quitting and beat you in the showers! (-18 Health)',
              accentColor: cleanExit ? AppTheme.mutedText : AppTheme.exitCoral,
            );
          },
        ),
      ],
    );
  }

  void _openStoreSheet() {
    _playTap();
    _showActionSheet(
      title: 'Normal Store',
      subtitle: _age < 6
          ? 'First items unlock at Age 6 • Balance: ${_formatCash(_cash)}'
          : 'Everyday supplies, books & gear • Balance: ${_formatCash(_cash)}',
      icon: Icons.storefront_rounded,
      accentColor: const Color(0xFFFFD166),
      onBack: _openActivitiesSheet,
      children: _normalStoreItems.map((item) {
        final bool meetsAge = _age >= item.minAge;
        final bool canAfford = _cash >= item.price;
        final bool enabled = meetsAge && canAfford;

        return _SheetActionTile(
          icon: item.icon,
          color: enabled ? const Color(0xFFFFD166) : AppTheme.mutedText,
          title: item.name,
          costText: _formatCash(item.price),
          effectText: item.subtitle,
          subtitle: !meetsAge
              ? 'Unlocks at Age ${item.minAge}'
              : canAfford
                  ? 'Tap for Bulk Buy'
                  : 'Not enough cash',
          enabled: enabled,
          lockLabel: meetsAge ? null : 'Age ${item.minAge}+',
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _showBulkBuyDialog(item, isBlackMarket: false);
          },
        );
      }).toList(),
    );
  }

  void _openBlackMarketSheet() {
    _playTap();
    _showActionSheet(
      title: 'Black Market',
      subtitle: _age < 12
          ? 'Underground relics unlock at Age 12 • Balance: ${_formatCash(_cash)}'
          : 'Rare & forbidden underground items • Balance: ${_formatCash(_cash)}',
      icon: Icons.visibility_off_rounded,
      accentColor: const Color(0xFFC084FC),
      onBack: _openActivitiesSheet,
      children: _blackMarketItems.map((item) {
        final bool meetsAge = _age >= item.minAge;
        final bool canAfford = _cash >= item.price;
        final bool enabled = meetsAge && canAfford;

        return _SheetActionTile(
          icon: item.icon,
          color: enabled ? const Color(0xFFC084FC) : AppTheme.mutedText,
          title: item.name,
          costText: _formatCash(item.price),
          effectText: item.subtitle,
          subtitle: !meetsAge
              ? 'Unlocks at Age ${item.minAge}'
              : canAfford
                  ? 'Tap for Bulk Buy'
                  : 'Not enough cash',
          enabled: enabled,
          lockLabel: meetsAge ? null : 'Age ${item.minAge}+',
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _showBulkBuyDialog(item, isBlackMarket: true);
          },
        );
      }).toList(),
    );
  }

  void _showBulkBuyDialog(_StoreItem item, {required bool isBlackMarket}) {
    final int maxAffordable = (_cash ~/ item.price).clamp(1, 99);
    int quantity = 1;
    final TextEditingController qtyController = TextEditingController(text: '1');
    final Color accent =
        isBlackMarket ? const Color(0xFFC084FC) : const Color(0xFFFFD166);

    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (BuildContext ctx, StateSetter setModalState) {
            final int totalCost = item.price * quantity;
            final bool canBuy = quantity >= 1 && totalCost <= _cash;

            void setQty(int next) {
              final int clamped = next.clamp(1, maxAffordable);
              setModalState(() {
                quantity = clamped;
                qtyController.text = '$clamped';
                qtyController.selection = TextSelection.fromPosition(
                  TextPosition(offset: qtyController.text.length),
                );
              });
            }

            return AlertDialog(
              backgroundColor: const Color(0xFF161332),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: accent.withValues(alpha: 0.45)),
              ),
              title: Row(
                children: [
                  Icon(item.icon, color: accent, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      AppStrings.t(item.name),
                      style: const TextStyle(
                        color: AppTheme.softWhite,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.t(
                      '${item.subtitle}  •  ${_formatCash(item.price)} each',
                    ),
                    style: const TextStyle(
                      color: AppTheme.mutedText,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    AppStrings.t(
                      'Balance: ${_formatCash(_cash)} (Max: $maxAffordable)',
                    ),
                    style: const TextStyle(
                      color: AppTheme.mutedText,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      IconButton(
                        onPressed: quantity > 1
                            ? () {
                                _playTap();
                                setQty(quantity - 1);
                              }
                            : null,
                        icon: const Icon(Icons.remove_circle_outline_rounded),
                        color: accent,
                      ),
                      Expanded(
                        child: TextField(
                          controller: qtyController,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppTheme.softWhite,
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                          ),
                          decoration: InputDecoration(
                            labelText: AppStrings.t('Quantity'),
                            labelStyle: const TextStyle(
                              color: AppTheme.mutedText,
                              fontSize: 12,
                            ),
                            isDense: true,
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: accent.withValues(alpha: 0.4),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: accent),
                            ),
                          ),
                          onChanged: (String value) {
                            final int? parsed = int.tryParse(value.trim());
                            if (parsed != null && parsed >= 1) {
                              setModalState(() {
                                quantity = parsed.clamp(1, maxAffordable);
                              });
                            }
                          },
                        ),
                      ),
                      IconButton(
                        onPressed: quantity < maxAffordable
                            ? () {
                                _playTap();
                                setQty(quantity + 1);
                              }
                            : null,
                        icon: const Icon(Icons.add_circle_outline_rounded),
                        color: accent,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final int preset in [1, 5, 10])
                        if (preset <= maxAffordable)
                          ActionChip(
                            label: Text('×$preset'),
                            backgroundColor: quantity == preset
                                ? accent.withValues(alpha: 0.25)
                                : const Color(0xFF221D47),
                            labelStyle: TextStyle(
                              color: quantity == preset
                                  ? accent
                                  : AppTheme.mutedText,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                            side: BorderSide(
                              color: quantity == preset
                                  ? accent
                                  : Colors.white24,
                            ),
                            onPressed: () {
                              _playTap();
                              setQty(preset);
                            },
                          ),
                      ActionChip(
                        label: Text(AppStrings.t('Max (×$maxAffordable)')),
                        backgroundColor: quantity == maxAffordable
                            ? accent.withValues(alpha: 0.25)
                            : const Color(0xFF221D47),
                        labelStyle: TextStyle(
                          color: quantity == maxAffordable
                              ? accent
                              : AppTheme.mutedText,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                        side: BorderSide(
                          color: quantity == maxAffordable
                              ? accent
                              : Colors.white24,
                        ),
                        onPressed: () {
                          _playTap();
                          setQty(maxAffordable);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: accent.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          AppStrings.t('Total Cost'),
                          style: const TextStyle(
                            color: AppTheme.mutedText,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          _formatCash(totalCost),
                          style: TextStyle(
                            color: accent,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    _playTap();
                    Navigator.of(dialogContext).pop();
                    if (isBlackMarket) {
                      _openBlackMarketSheet();
                    } else {
                      _openStoreSheet();
                    }
                  },
                  child: Text(
                    AppStrings.t('Cancel'),
                    style: const TextStyle(color: AppTheme.mutedText),
                  ),
                ),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: const Color(0xFF0B0A1A),
                  ),
                  onPressed: canBuy
                      ? () {
                          _playTap(ButtonSoundType.primary);
                          Navigator.of(dialogContext).pop();
                          setState(() {
                            _addInventoryItem(
                              _InventoryItem(
                                id: item.id,
                                name: item.name,
                                description: item.subtitle,
                                category:
                                    isBlackMarket ? 'Black Market' : 'Store',
                                iconKey: item.iconKey,
                                sellValue: (item.price * 0.65).round(),
                                consumable: true,
                                quantity: quantity,
                                healthDelta: item.healthDelta,
                                intelligenceDelta: item.intelligenceDelta,
                                wealthDelta: item.wealthDelta,
                                skillsDelta: item.skillsDelta,
                                powersDelta: item.powersDelta,
                              ),
                            );
                          });
                          _applyChanges(
                            cash: -totalCost,
                            title: quantity > 1
                                ? 'Purchased ${item.name} ×$quantity'
                                : 'Purchased ${item.name}',
                            detail:
                                'Bought $quantity× ${item.name} for ${_formatCash(totalCost)} and stored it in your Inventory!',
                            accentColor: accent,
                          );
                        }
                      : null,
                  icon: const Icon(Icons.shopping_cart_checkout_rounded,
                      size: 18),
                  label: Text(AppStrings.t('Buy ×$quantity')),
                ),
              ],
            );
          },
        );
      },
    ).then((_) => qtyController.dispose());
  }

  void _openRealEstateSheet() {
    _playTap();
    _showActionSheet(
      title: 'Real Estate & Houses',
      subtitle: _age < 18
          ? 'Buy houses & estates starting at Age 18 • Balance: ${_formatCash(_cash)}'
          : 'Own houses, villas & fortresses • Balance: ${_formatCash(_cash)}',
      icon: Icons.home_work_rounded,
      accentColor: const Color(0xFF5CF2C7),
      onBack: _openActivitiesSheet,
      children: _realEstateItems.map((item) {
        final bool meetsAge = _age >= item.minAge;
        final bool canAfford = _cash >= item.price;
        final bool enabled = meetsAge && canAfford;

        return _SheetActionTile(
          icon: item.icon,
          color: enabled ? const Color(0xFF5CF2C7) : AppTheme.mutedText,
          title: item.name,
          costText: _formatCash(item.price),
          effectText: item.subtitle,
          subtitle: !meetsAge
              ? 'Unlocks at Age ${item.minAge}'
              : canAfford
                  ? 'Stored in Land & Properties (Resale 80%)'
                  : 'Not enough cash',
          enabled: enabled,
          lockLabel: meetsAge ? null : 'Age ${item.minAge}+',
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            setState(() {
              _addInventoryItem(
                _InventoryItem(
                  id: item.id,
                  name: item.name,
                  description: 'Property • ${item.subtitle}',
                  category: 'Land',
                  iconKey: item.iconKey,
                  sellValue: (item.price * 0.80).round(),
                  consumable: false,
                  sellable: true,
                ),
              );
            });
            _applyChanges(
              cash: -item.price,
              health: item.healthDelta,
              wealth: item.wealthDelta,
              skills: item.skillsDelta,
              powers: item.powersDelta,
              title: 'Purchased ${item.name}',
              detail:
                  'Bought ${item.name} for ${_formatCash(item.price)} and added it to Land & Properties! (${item.subtitle})',
              accentColor: const Color(0xFF5CF2C7),
            );
          },
        );
      }).toList(),
    );
  }

  void _openTransportSheet() {
    _playTap();
    _showActionSheet(
      title: 'Dealership & Transport',
      subtitle: _age < 16
          ? 'Vehicles unlock at Age 16 • Balance: ${_formatCash(_cash)}'
          : 'Choose a Showroom — each vehicle has Speed, Handling & Nitro for Racing! • ${_formatCash(_cash)}',
      icon: Icons.directions_car_rounded,
      accentColor: AppTheme.accentCyan,
      onBack: _openGearMarketCategorySheet,
      children: [
        _SheetActionTile(
          icon: Icons.sports_score_rounded,
          color: const Color(0xFFFFD166),
          title: '🏁 Grand Prix Racing League (Car • Moto • Water • Air)',
          subtitle: _age < 16
              ? 'Unlocks at Age 16 — race owned or stolen vehicles!'
              : 'Enter matching vehicles into Car, Moto, Water & Air races for up to \$260,000!',
          enabled: _age >= 16,
          lockLabel: _age < 16 ? 'Age 16+' : null,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            _openRacingLeagueSheet(fromTransport: true);
          },
        ),
        _SheetActionTile(
          icon: Icons.directions_car_rounded,
          color: const Color(0xFFFFD166),
          title: 'Car Showroom (5 Models)',
          subtitle: 'City Sedan, Drift Coupe, Sports Car, Apex GT & Valkyrie Hypercar V12',
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openTransportCategoryShowroom(RaceDomain.car);
          },
        ),
        _SheetActionTile(
          icon: Icons.two_wheeler_rounded,
          color: const Color(0xFFFF9F68),
          title: 'Motorcycle Showroom (4 Models)',
          subtitle: 'Commuter Bike, Street Motorcycle, Carbon Superbike R1 & Hyper-Moto X',
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openTransportCategoryShowroom(RaceDomain.moto);
          },
        ),
        _SheetActionTile(
          icon: Icons.sailing_rounded,
          color: AppTheme.accentCyan,
          title: 'Boats & Yachts Marina (4 Models)',
          subtitle: 'Coastal Jet Ski, Ocean Speedboat, Hydrofoil Racer & Mega Luxury Yacht',
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openTransportCategoryShowroom(RaceDomain.water);
          },
        ),
        _SheetActionTile(
          icon: Icons.airplanemode_active_rounded,
          color: const Color(0xFFFF6EC7),
          title: 'Aviation Hangar: Helicopters & Jets (3 Models)',
          subtitle: 'Private Helicopter, Supersonic Business Jet & Private Jet Plane (Mach-2)',
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openTransportCategoryShowroom(RaceDomain.air);
          },
        ),
      ],
    );
  }

  void _openTransportCategoryShowroom(
    RaceDomain domain, {
    bool fromRacing = false,
  }) {
    final List<_StoreItem> items = _transportItems.where((item) {
      return switch (domain) {
        RaceDomain.moto => item.iconKey == 'bike',
        RaceDomain.car => item.iconKey == 'car',
        RaceDomain.water => item.iconKey == 'boat',
        RaceDomain.air =>
          item.iconKey == 'helicopter' || item.iconKey == 'jet',
      };
    }).toList();

    final String title = switch (domain) {
      RaceDomain.car => 'Car Showroom',
      RaceDomain.moto => 'Motorcycle Showroom',
      RaceDomain.water => 'Boats & Yachts Marina',
      RaceDomain.air => 'Aviation Hangar (Air)',
    };

    _showActionSheet(
      title: title,
      subtitle:
          'Eligible for ${domain.title} • Balance: ${_formatCash(_cash)}',
      icon: domain.icon,
      accentColor: domain.color,
      onBack: fromRacing ? _openRacingLeagueSheet : _openTransportSheet,
      children: items.map((item) {
        final bool meetsAge = _age >= item.minAge;
        final bool canAfford = _cash >= item.price;
        final bool enabled = meetsAge && canAfford;
        final int lifeYrs = _defaultVehicleLifespan(item.name, item.iconKey);

        return _SheetActionTile(
          icon: item.icon,
          color: enabled ? domain.color : AppTheme.mutedText,
          title: item.name,
          costText: _formatCash(item.price),
          effectText: '${item.subtitle} • Lifespan: $lifeYrs yrs',
          subtitle: !meetsAge
              ? 'Unlocks at Age ${item.minAge}'
              : canAfford
                  ? 'Raceable in ${domain.shortLabel} Leagues • Resale 72%'
                  : 'Not enough cash',
          enabled: enabled,
          lockLabel: meetsAge ? null : 'Age ${item.minAge}+',
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            setState(() {
              _addInventoryItem(
                _InventoryItem(
                  id: item.id,
                  name: item.name,
                  description: '${domain.shortLabel} Vehicle • ${item.subtitle}',
                  category: 'Vehicle',
                  iconKey: item.iconKey,
                  sellValue: (item.price * 0.72).round(),
                  consumable: false,
                  sellable: true,
                  lifespanYears: lifeYrs,
                  maxLifespanYears: lifeYrs,
                ),
              );
            });
            _applyChanges(
              cash: -item.price,
              health: item.healthDelta,
              wealth: item.wealthDelta,
              skills: item.skillsDelta,
              powers: item.powersDelta,
              title: 'Purchased ${item.name}',
              detail:
                  'Bought ${item.name} for ${_formatCash(item.price)} (Lifespan: $lifeYrs yrs) and parked it in Vehicles & Transport! (${item.subtitle})',
              accentColor: domain.color,
            );
          },
        );
      }).toList(),
    );
  }

  int _defaultVehicleLifespan(String name, String iconKey) {
    final String lower = name.toLowerCase();
    if (lower.contains('mach-2') ||
        lower.contains('private jet') ||
        lower.contains('supersonic') ||
        lower.contains('mega luxury yacht')) {
      return 25;
    }
    if (lower.contains('helicopter') ||
        lower.contains('valkyrie') ||
        lower.contains('hyperion') ||
        lower.contains('apex gt') ||
        lower.contains('hydrofoil')) {
      return 20;
    }
    if (lower.contains('sports car') ||
        lower.contains('superbike') ||
        lower.contains('hyper-moto') ||
        lower.contains('speedboat') ||
        lower.contains('twin-turbo') ||
        lower.contains('executive suv')) {
      return 16;
    }
    if (lower.contains('drift coupe') ||
        lower.contains('street motorcycle') ||
        lower.contains('jet ski')) {
      return 14;
    }
    if (iconKey == 'jet' || iconKey == 'helicopter') return 22;
    if (iconKey == 'boat') return 16;
    return 12;
  }

  int _vehicleRepairCost(_InventoryItem v) {
    final int maxLife =
        v.maxLifespanYears ?? _defaultVehicleLifespan(v.name, v.iconKey);
    final int curLife = (v.lifespanYears ?? maxLife).clamp(1, maxLife);
    final int missing = (maxLife - curLife).clamp(0, maxLife);
    if (missing <= 0) return 0;
    return ((v.sellValue * 0.04 * missing).round()).clamp(250, 45000);
  }

  RaceDomain _raceDomainForVehicle(_InventoryItem item) {
    final String lower = item.name.toLowerCase();
    if (item.iconKey == 'boat' ||
        lower.contains('boat') ||
        lower.contains('yacht') ||
        lower.contains('jet ski') ||
        lower.contains('hydrofoil')) {
      return RaceDomain.water;
    }
    if (item.iconKey == 'helicopter' ||
        item.iconKey == 'jet' ||
        lower.contains('helicopter') ||
        lower.contains('jet') ||
        lower.contains('plane')) {
      return RaceDomain.air;
    }
    if (item.iconKey == 'bike' ||
        lower.contains('motorcycle') ||
        lower.contains('moped') ||
        lower.contains('bike') ||
        lower.contains('moto') ||
        lower.contains('scooter')) {
      return RaceDomain.moto;
    }
    return RaceDomain.car;
  }

  ({int speed, int handling, int nitro}) _vehiclePerformance(_InventoryItem item) {
    final String lower = item.name.toLowerCase();
    if (lower.contains('mach-2') || lower.contains('private jet')) {
      return (speed: 100, handling: 95, nitro: 100);
    }
    if (lower.contains('valkyrie')) return (speed: 99, handling: 96, nitro: 99);
    if (lower.contains('hyperion')) return (speed: 97, handling: 93, nitro: 96);
    if (lower.contains('mega luxury yacht')) {
      return (speed: 98, handling: 88, nitro: 96);
    }
    if (lower.contains('supersonic')) return (speed: 96, handling: 90, nitro: 95);
    if (lower.contains('hyper-moto')) return (speed: 96, handling: 95, nitro: 96);
    if (lower.contains('apex gt')) return (speed: 95, handling: 92, nitro: 94);
    if (lower.contains('hydrofoil')) return (speed: 95, handling: 92, nitro: 95);
    if (lower.contains('twin-turbo')) return (speed: 92, handling: 90, nitro: 91);
    if (lower.contains('helicopter')) return (speed: 90, handling: 94, nitro: 88);
    if (lower.contains('sports car')) return (speed: 89, handling: 86, nitro: 88);
    if (lower.contains('superbike')) return (speed: 88, handling: 92, nitro: 88);
    if (lower.contains('speedboat')) return (speed: 88, handling: 84, nitro: 86);
    if (lower.contains('executive suv')) {
      return (speed: 83, handling: 80, nitro: 82);
    }
    if (lower.contains('drift coupe')) return (speed: 82, handling: 88, nitro: 82);
    if (lower.contains('custom street motorcycle')) {
      return (speed: 84, handling: 90, nitro: 84);
    }
    if (lower.contains('jet ski')) return (speed: 78, handling: 90, nitro: 76);
    if (lower.contains('street motorcycle')) {
      return (speed: 76, handling: 86, nitro: 76);
    }
    if (lower.contains('sedan')) return (speed: 72, handling: 78, nitro: 70);
    if (lower.contains('commuter bike')) {
      return (speed: 66, handling: 82, nitro: 70);
    }
    if (lower.contains('moped')) return (speed: 62, handling: 84, nitro: 64);
    // Fallback scaling by sellValue
    if (item.sellValue >= 200000) return (speed: 97, handling: 92, nitro: 95);
    if (item.sellValue >= 60000) return (speed: 90, handling: 88, nitro: 88);
    if (item.sellValue >= 15000) return (speed: 82, handling: 84, nitro: 80);
    return (speed: 72, handling: 78, nitro: 72);
  }

  int _speedRatingForVehicle(_InventoryItem item) =>
      _vehiclePerformance(item).speed;

  int _raceEntryFee(RaceDomain domain) => switch (domain) {
        RaceDomain.moto => 500,
        RaceDomain.car => 800,
        RaceDomain.water => 2500,
        RaceDomain.air => 6000,
      };

  int _raceFirstPrize(RaceDomain domain, _InventoryItem vehicle) {
    final int spd = _speedRatingForVehicle(vehicle);
    return switch (domain) {
      RaceDomain.moto => spd >= 94
          ? 45000
          : spd >= 84
              ? 22000
              : spd >= 74
                  ? 11000
                  : 6000,
      RaceDomain.car => spd >= 96
          ? 85000
          : spd >= 90
              ? 48000
              : spd >= 82
                  ? 24000
                  : 9000,
      RaceDomain.water => spd >= 96
          ? 140000
          : spd >= 92
              ? 82000
              : spd >= 85
                  ? 48000
                  : 28000,
      RaceDomain.air => spd >= 98
          ? 260000
          : spd >= 94
              ? 165000
              : 85000,
    };
  }

  int _effectiveRaceFee(
    RaceEventConfig event,
    RaceDifficulty difficulty,
  ) {
    return (_raceEntryFee(event.domain) *
            event.feeMultiplier *
            difficulty.feeMultiplier)
        .round();
  }

  int _effectiveRacePrize(
    RaceEventConfig event,
    RaceDifficulty difficulty,
    _InventoryItem vehicle,
  ) {
    return (_raceFirstPrize(event.domain, vehicle) *
            event.prizeMultiplier *
            difficulty.prizeMultiplier)
        .round();
  }

  void _openRacingLeagueSheet({bool fromTransport = false}) {
    final List<_InventoryItem> allVehicles =
        _inventory.where((i) => i.category == 'Vehicle').toList();
    final List<_InventoryItem> carVehs = allVehicles
        .where((v) => _raceDomainForVehicle(v) == RaceDomain.car)
        .toList();
    final List<_InventoryItem> motoVehs = allVehicles
        .where((v) => _raceDomainForVehicle(v) == RaceDomain.moto)
        .toList();
    final List<_InventoryItem> waterVehs = allVehicles
        .where((v) => _raceDomainForVehicle(v) == RaceDomain.water)
        .toList();
    final List<_InventoryItem> airVehs = allVehicles
        .where((v) => _raceDomainForVehicle(v) == RaceDomain.air)
        .toList();

    Widget buildDomainTile({
      required RaceDomain domain,
      required List<_InventoryItem> matching,
      required String requiredLabel,
      required String eventsSummary,
    }) {
      return _SheetActionTile(
        icon: domain.icon,
        color: domain.color,
        title: '${domain.shortLabel} Racing Circuits (2 Events)',
        costText: '4 Difficulties: Rookie → Extreme (Up to 3.6× Prize!)',
        effectText: eventsSummary,
        subtitle: matching.isEmpty
            ? 'Requires $requiredLabel — tap to browse ${domain.shortLabel} Showroom!'
            : 'Eligible ${domain.shortLabel}s (${matching.length}): ${matching.map((v) => v.name).join(', ')}',
        onTap: () {
          _playTap(ButtonSoundType.primary);
          Navigator.of(context).pop();
          if (matching.isEmpty) {
            _openTransportCategoryShowroom(domain, fromRacing: true);
          } else {
            _openRaceEventPicker(
              domain: domain,
              vehicles: matching,
              fromTransport: fromTransport,
            );
          }
        },
      );
    }

    _showActionSheet(
      title: 'Grand Prix Racing League (8 Events)',
      subtitle:
          'Choose a Racing Class • Higher Difficulties = Faster AI, Stricter Barriers & Up to 3.6× Prizes! • Actions: $_actionsLeftThisYear/$_maxActionsPerYear',
      icon: Icons.sports_score_rounded,
      accentColor: const Color(0xFFFFD166),
      onBack: fromTransport
          ? _openTransportSheet
          : _openBetGamesCategorySheet,
      children: [
        buildDomainTile(
          domain: RaceDomain.car,
          matching: carVehs,
          requiredLabel: 'Car / Coupe / Supercar (Bought or Stolen)',
          eventsSummary: 'Neon Street Sprint & Apex Circuit Grand Prix',
        ),
        buildDomainTile(
          domain: RaceDomain.moto,
          matching: motoVehs,
          requiredLabel: 'Motorcycle / Superbike / Moped',
          eventsSummary: 'Midnight Highway Run & Isle of Thunder TT',
        ),
        buildDomainTile(
          domain: RaceDomain.water,
          matching: waterVehs,
          requiredLabel: 'Jet Ski / Speedboat / Hydrofoil / Yacht',
          eventsSummary: 'Azure Wave Regatta & Deep Sea Offshore Cup',
        ),
        buildDomainTile(
          domain: RaceDomain.air,
          matching: airVehs,
          requiredLabel: 'Helicopter or Private Jet',
          eventsSummary: 'Canyon Air Slalom & Stratosphere Mach-2 Rally',
        ),
      ],
    );
  }

  void _openRaceEventPicker({
    required RaceDomain domain,
    required List<_InventoryItem> vehicles,
    required bool fromTransport,
    _InventoryItem? preselectedVehicle,
  }) {
    final List<RaceEventConfig> events =
        kRaceEvents.where((e) => e.domain == domain).toList();

    _showActionSheet(
      title: 'Choose Race Circuit (${domain.shortLabel})',
      subtitle: preselectedVehicle != null
          ? 'Vehicle: ${preselectedVehicle.name} • Pick Sprint or Endurance Circuit!'
          : 'Pick a Sprint or Endurance Championship circuit',
      icon: domain.icon,
      accentColor: domain.color,
      onBack: () => _openRacingLeagueSheet(fromTransport: fromTransport),
      children: events.map((ev) {
        final int baseFee = _effectiveRaceFee(ev, RaceDifficulty.rookie);
        return _SheetActionTile(
          icon: ev.icon,
          color: domain.color,
          title: ev.name,
          costText: 'Base Entry ${_formatCash(baseFee)} • ${ev.distanceScale > 1.1 ? 'Endurance Track' : 'Sprint Track'}',
          effectText: ev.prizeMultiplier > 1.0
              ? '+${((ev.prizeMultiplier - 1) * 100).round()}% Circuit Bonus Prize • 4 Difficulties'
              : 'Standard Circuit • 4 Difficulties (Rookie → Extreme)',
          subtitle: ev.subtitle,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            _openRaceDifficultyPicker(
              event: ev,
              vehicles: vehicles,
              fromTransport: fromTransport,
              preselectedVehicle: preselectedVehicle,
            );
          },
        );
      }).toList(),
    );
  }

  void _openRaceDifficultyPicker({
    required RaceEventConfig event,
    required List<_InventoryItem> vehicles,
    required bool fromTransport,
    _InventoryItem? preselectedVehicle,
  }) {
    final bool hasActions = _actionsLeftThisYear > 0;

    _showActionSheet(
      title: 'Select Race Difficulty',
      subtitle:
          '${event.name} • Harder difficulties have faster rivals & harsher barrier hits!',
      icon: Icons.speed_rounded,
      accentColor: event.domain.color,
      onBack: () => _openRaceEventPicker(
        domain: event.domain,
        vehicles: vehicles,
        fromTransport: fromTransport,
        preselectedVehicle: preselectedVehicle,
      ),
      children: RaceDifficulty.values.map((diff) {
        final int fee = _effectiveRaceFee(event, diff);
        final int samplePrize = preselectedVehicle != null
            ? _effectiveRacePrize(event, diff, preselectedVehicle)
            : _effectiveRacePrize(event, diff, vehicles.first);
        final bool canEnter = hasActions && _cash >= fee;
        return _SheetActionTile(
          icon: diff == RaceDifficulty.extreme
              ? Icons.local_fire_department_rounded
              : Icons.flag_rounded,
          color: diff.color,
          title: '${diff.label}  (${diff.prizeMultiplier}× Prize)',
          costText: 'Entry ${_formatCash(fee)} • ${diff.maxHits} Max Hull Hits',
          effectText: preselectedVehicle != null
              ? '1st Place: ${_formatCash(samplePrize)} • +${4 + diff.index} Skills'
              : 'Up to ${_formatCash(samplePrize)}+ for 1st • +${4 + diff.index} Skills',
          subtitle: !hasActions
              ? 'No actions left this year — tap + Age'
              : _cash < fee
                  ? 'Need ${_formatCash(fee)} entry fee'
                  : diff.subtitle,
          enabled: canEnter,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            if (preselectedVehicle != null) {
              _launchVehicleRace(
                preselectedVehicle,
                event: event,
                difficulty: diff,
              );
            } else {
              _openRaceVehiclePicker(
                event: event,
                difficulty: diff,
                vehicles: vehicles,
                fromTransport: fromTransport,
              );
            }
          },
        );
      }).toList(),
    );
  }

  void _openRaceVehiclePicker({
    required RaceEventConfig event,
    required RaceDifficulty difficulty,
    required List<_InventoryItem> vehicles,
    required bool fromTransport,
  }) {
    final RaceDomain domain = event.domain;
    final int fee = _effectiveRaceFee(event, difficulty);
    final bool hasActions = _actionsLeftThisYear > 0;

    _showActionSheet(
      title: 'Select ${domain.shortLabel} • ${difficulty.label}',
      subtitle:
          '${event.name} • Racing wears -1 yr vehicle lifespan (-2 on crash!)',
      icon: domain.icon,
      accentColor: difficulty.color,
      onBack: () => _openRaceDifficultyPicker(
        event: event,
        vehicles: vehicles,
        fromTransport: fromTransport,
      ),
      children: [
        ...vehicles.map((v) {
          final perf = _vehiclePerformance(v);
          final int prize = _effectiveRacePrize(event, difficulty, v);
          final int maxLife =
              v.maxLifespanYears ?? _defaultVehicleLifespan(v.name, v.iconKey);
          final int curLife = (v.lifespanYears ?? maxLife).clamp(1, maxLife);
          final bool canRace = hasActions && _cash >= fee;
          return _SheetActionTile(
            icon: v.icon,
            color: curLife <= 2 ? AppTheme.exitCoral : domain.color,
            title:
                '${v.name}  [SPD ${perf.speed} • HDL ${perf.handling} • NTR ${perf.nitro}]',
            costText: 'Entry ${_formatCash(fee)} • Lifespan: $curLife/$maxLife yrs',
            effectText:
                '1st: ${_formatCash(prize)} • 2nd: ${_formatCash((prize * 0.45).round())} • 3rd: ${_formatCash((prize * 0.20).round())}',
            subtitle: !hasActions
                ? 'No actions left this year — tap + Age'
                : _cash < fee
                    ? 'Not enough cash for entry fee'
                    : curLife <= 2
                        ? '⚠️ Low Lifespan! Repair in Inventory soon or risk totaling it!'
                        : 'Avoid barriers — hits slow you sharply & let rivals overtake!',
            enabled: canRace,
            onTap: () {
              _playTap(ButtonSoundType.primary);
              Navigator.of(context).pop();
              _launchVehicleRace(v, event: event, difficulty: difficulty);
            },
          );
        }),
        _SheetActionTile(
          icon: Icons.storefront_rounded,
          color: AppTheme.accentLavender,
          title: 'Buy Faster ${domain.shortLabel} in Showroom',
          subtitle: 'Upgrade Speed, Handling & Nitro for higher race prizes!',
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openTransportCategoryShowroom(domain, fromRacing: true);
          },
        ),
      ],
    );
  }

  Future<void> _launchVehicleRace(
    _InventoryItem vehicle, {
    required RaceEventConfig event,
    required RaceDifficulty difficulty,
  }) async {
    final RaceDomain domain = event.domain;
    final int fee = _effectiveRaceFee(event, difficulty);
    if (_actionsLeftThisYear <= 0 || _cash < fee) return;
    final perf = _vehiclePerformance(vehicle);
    final int firstPrize = _effectiveRacePrize(event, difficulty, vehicle);

    setState(() {
      _cash -= fee;
      _actionsLeftThisYear--;
    });

    final RaceResult? result = await showDialog<RaceResult>(
      context: context,
      barrierDismissible: false,
      builder: (_) => RacingGameDialog(
        domain: domain,
        vehicleName: vehicle.name,
        vehicleIcon: vehicle.icon,
        vehicleSpeedRating: perf.speed,
        vehicleHandlingRating: perf.handling,
        vehicleNitroRating: perf.nitro,
        playerSkills: _stats.skills,
        firstPrize: firstPrize,
        soundEnabled: widget.settings.soundEnabled,
        difficulty: difficulty,
        eventName: event.name,
        distanceScale: event.distanceScale,
      ),
    );
    if (!mounted || result == null) return;

    // Apply racing lifespan wear & tear to the vehicle!
    final int wearYears = result.crashed
        ? (difficulty == RaceDifficulty.extreme ? 3 : 2)
        : (result.hitsTaken >= 2 ? 2 : 1);
    final int maxLife = vehicle.maxLifespanYears ??
        _defaultVehicleLifespan(vehicle.name, vehicle.iconKey);
    vehicle.maxLifespanYears ??= maxLife;
    final int remainingLife =
        ((vehicle.lifespanYears ?? maxLife) - wearYears).clamp(0, maxLife);
    bool vehicleTotaled = false;
    int scrapCash = 0;
    setState(() {
      vehicle.lifespanYears = remainingLife;
      if (remainingLife <= 0) {
        vehicleTotaled = true;
        scrapCash = (vehicle.sellValue * 0.12).round().clamp(50, 20000);
        if (vehicle.quantity > 1) {
          vehicle.quantity--;
          vehicle.lifespanYears = vehicle.maxLifespanYears;
        } else {
          _inventory.remove(vehicle);
        }
      }
    });
    final String wearNote = vehicleTotaled
        ? ' • 🔧 TOTALED: ${vehicle.name} reached 0 lifespan and was scrapped (+${_formatCash(scrapCash)})!'
        : ' • ${vehicle.name} Lifespan: $remainingLife/$maxLife yrs (-$wearYears yr wear)';

    if (result.crashed) {
      final double baseFatal = switch (domain) {
        RaceDomain.air => 14,
        RaceDomain.moto || RaceDomain.water => 10,
        RaceDomain.car => 8,
      };
      final int fatalChance =
          (baseFatal * difficulty.fatalMultiplier).round().clamp(5, 35);
      final bool isFatal = _random.nextInt(100) < fatalChance;
      if (isFatal) {
        _applyChanges(
          health: -100,
          stress: 25,
          title: 'FATAL CRASH in ${event.name} (${difficulty.label})!',
          detail:
              'Catastrophic impact! After colliding with red hazards at top speed, your ${result.vehicleName} exploded on impact. You did not survive the crash.',
          accentColor: AppTheme.exitCoral,
        );
        return;
      }
      final int crashDmg = 18 + _random.nextInt(11) + (difficulty.index * 3);
      _applyChanges(
        cash: scrapCash,
        health: -crashDmg,
        stress: 16,
        title: 'Violent Crash in ${event.name} (${difficulty.label})!',
        detail:
            'Your ${result.vehicleName} slammed into hazards and wrecked! Lost ${_formatCash(fee)} entry fee.$wearNote (-$crashDmg Health, +16 Stress)',
        accentColor: AppTheme.exitCoral,
      );
    } else if (result.placement == 1) {
      _syncAchievements(addRacesWon: 1);
      final int roughHitDmg = result.hitsTaken >= 2 ? -(result.hitsTaken * 3) : 0;
      final int skillGain = 4 + difficulty.index;
      _applyChanges(
        cash: result.prizeMoney + scrapCash,
        health: roughHitDmg,
        skills: skillGain,
        wealth: 2,
        stress: -10,
        title: '🏆 1st Place in ${event.name} (${difficulty.label})!',
        detail:
            'You piloted your ${result.vehicleName} to VICTORY and won ${_formatCash(result.prizeMoney)}!$wearNote (+$skillGain Skills, +2 Wealth, -10 Stress${roughHitDmg < 0 ? ', $roughHitDmg Health from collisions' : ''})',
        accentColor: const Color(0xFF5CF2C7),
      );
    } else if (result.placement == 2) {
      final int roughHitDmg = result.hitsTaken >= 2 ? -(result.hitsTaken * 3) : 0;
      _applyChanges(
        cash: result.prizeMoney + scrapCash,
        health: roughHitDmg,
        skills: 2 + (difficulty.index ~/ 2),
        stress: -4,
        title: '🥈 2nd Place in ${event.name} (${difficulty.label})!',
        detail:
            'Strong finish in your ${result.vehicleName}! Earned ${_formatCash(result.prizeMoney)} runner-up prize.$wearNote (-4 Stress${roughHitDmg < 0 ? ', $roughHitDmg Health from collisions' : ''})',
        accentColor: const Color(0xFFFFD166),
      );
    } else if (result.placement == 3) {
      final int roughHitDmg = result.hitsTaken >= 2 ? -(result.hitsTaken * 3) : 0;
      _applyChanges(
        cash: result.prizeMoney + scrapCash,
        health: roughHitDmg,
        skills: 1,
        title: '🥉 3rd Place in ${event.name} (${difficulty.label})',
        detail:
            'You claimed podium 3rd in your ${result.vehicleName} and won ${_formatCash(result.prizeMoney)}.$wearNote (+1 Skills${roughHitDmg < 0 ? ', $roughHitDmg Health from collisions' : ''})',
        accentColor: AppTheme.accentCyan,
      );
    } else {
      final int roughHitDmg = result.hitsTaken >= 2 ? -(result.hitsTaken * 3) : 0;
      _applyChanges(
        cash: scrapCash,
        health: roughHitDmg,
        stress: 6,
        title: '4th Place in ${event.name} (${difficulty.label})',
        detail:
            'Finished 4th in your ${result.vehicleName} — rivals pulled ahead after your barrier hits! No prize money this time.$wearNote (+6 Stress${roughHitDmg < 0 ? ', $roughHitDmg Health from collisions' : ''})',
        accentColor: AppTheme.mutedText,
      );
    }
  }

  void _openPowersSheet() {
    _playTap();
    _rememberActivity(
      title: 'Powers',
      icon: _origin.signaturePower.icon,
      color: _origin.accentColor,
      action: _openPowersSheet,
    );
    final RolePowerTotals totals = _powerScaleTotals;
    _showActionSheet(
      title: 'Powers & Grimoires (${_stats.powers}/$_maxPowersCap Mana)',
      subtitle: _age < 8
          ? 'Your Role Power Scale awakens at Age 8 — permanent passive stat caps with 0 Mana cost!'
          : '${_origin.signaturePower.name} • Stage ${totals.unlockedStages}/${totals.totalStages} Active (Passive • 0 Mana)',
      icon: _origin.signaturePower.icon,
      accentColor: _origin.accentColor,
      children: [
        _SheetActionTile(
          icon: _origin.signaturePower.icon,
          color: _origin.accentColor,
          title: '${_origin.signaturePower.name} Power Scale',
          subtitle: _age < 8
              ? 'Unlocks at Age 8 • Permanent age-scaled Max Stat Caps & combat power (0 Mana)'
              : 'Stage ${totals.unlockedStages}/${totals.totalStages} Active (0 Mana) • ${totals.compactSummary}',
          enabled: _age >= 8,
          lockLabel: _age < 8 ? 'Age 8+' : null,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            _openSignaturePowerScaleSheet();
          },
        ),
        _SheetActionTile(
          icon: Icons.military_tech_rounded,
          color: const Color(0xFFFFD166),
          title: 'Skill Set & Equipment Loadout',
          subtitle: _age < 10
              ? 'Unlocks at Age 10 • Equip your 4 Dungeon Skills & Sword/Armor/Relic'
              : 'Skills: ${_resolvedEquippedSkills.length}/4 • Gear: ${[
                  _equippedWeaponId,
                  _equippedArmorId,
                  _equippedRelicId,
                ].where((e) => e != null).length}/3 equipped',
          enabled: _age >= 10,
          lockLabel: _age < 10 ? 'Age 10+' : null,
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openLoadoutSheet();
          },
        ),
        _SheetActionTile(
          icon: Icons.auto_stories_rounded,
          color: AppTheme.accentLavender,
          title: 'Grimoire & Armory Store',
          subtitle: _age < 10
              ? 'Unlocks at Age 10 • Learn new Isekai Grimoire fighting skills & gear'
              : 'Buy new Grimoire spells, swords, armor & relics • ${_formatCash(_cash)}',
          enabled: _age >= 10,
          lockLabel: _age < 10 ? 'Age 10+' : null,
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openGrimoireArmorySheet();
          },
        ),
      ],
    );
  }

  void _openSignaturePowerScaleSheet() {
    final List<RolePowerStage> stages = powerScaleForOrigin(_origin.id);
    final RolePowerTotals totals = _powerScaleTotals;

    Widget statPill(String label, int val, Color color) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(9),
          color: color.withValues(alpha: 0.14),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Text(
          '+$val $label',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
      );
    }

    final List<Widget> activeBonusPills = [
      if (totals.maxHealth > 0)
        statPill(AppStrings.t('Max HP'), totals.maxHealth, const Color(0xFF5CF2C7)),
      if (totals.maxSkills > 0)
        statPill(AppStrings.t('Max Skills'), totals.maxSkills, AppTheme.accentLavender),
      if (totals.maxIntelligence > 0)
        statPill(AppStrings.t('Max INT'), totals.maxIntelligence, AppTheme.accentCyan),
      if (totals.maxWealth > 0)
        statPill(AppStrings.t('Max Wealth'), totals.maxWealth, const Color(0xFFFFD166)),
      if (totals.maxMana > 0)
        statPill(AppStrings.t('Max Mana'), totals.maxMana, const Color(0xFFFF6EC7)),
      if (totals.dungeonAtk > 0)
        statPill(AppStrings.t('Dungeon ATK'), totals.dungeonAtk, const Color(0xFFFF9F43)),
      if (totals.dungeonDef > 0)
        statPill(AppStrings.t('Dungeon DEF'), totals.dungeonDef, const Color(0xFF8BE9FD)),
    ];

    _showActionSheet(
      title: '${_origin.signaturePower.name} Power Scale',
      subtitle:
          '${_origin.name} Role • Stage ${totals.unlockedStages}/${totals.totalStages} Awakened • Always-On Passive (0 Mana)',
      icon: _origin.signaturePower.icon,
      accentColor: _origin.accentColor,
      onBack: _openPowersSheet,
      children: [
        // Active Total Passive Summary Card
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: _origin.accentColor.withValues(alpha: 0.12),
            border: Border.all(
              color: _origin.accentColor.withValues(alpha: 0.5),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    _origin.signaturePower.icon,
                    size: 18,
                    color: _origin.accentColor,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      AppStrings.t('Active Passive Power Scale'),
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.softWhite,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: const Color(0xFF5CF2C7).withValues(alpha: 0.18),
                      border: Border.all(
                        color: const Color(0xFF5CF2C7).withValues(alpha: 0.5),
                      ),
                    ),
                    child: Text(
                      AppStrings.t('0 MANA • PASSIVE'),
                      style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF5CF2C7),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                AppStrings.t(
                  'Your Role power scales automatically as you age, permanently raising your Stat Max Caps and Dungeon ATK/DEF without consuming Mana.',
                ),
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.mutedText,
                  height: 1.35,
                ),
              ),
              if (activeBonusPills.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: activeBonusPills,
                ),
              ],
            ],
          ),
        ),
        // 6-Stage Age Progression Roadmap
        ...stages.map((stage) {
          final bool unlocked = _age >= stage.unlockAge;
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: unlocked
                  ? AppTheme.midnightIndigo.withValues(alpha: 0.88)
                  : AppTheme.deepNight.withValues(alpha: 0.52),
              border: Border.all(
                color: unlocked
                    ? _origin.accentColor.withValues(alpha: 0.55)
                    : Colors.white12,
                width: unlocked ? 1.3 : 1.0,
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
                        vertical: 2.5,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(7),
                        color: unlocked
                            ? _origin.accentColor.withValues(alpha: 0.2)
                            : Colors.white.withValues(alpha: 0.06),
                      ),
                      child: Text(
                        '${AppStrings.t('STAGE')} ${stage.romanStage}',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: unlocked
                              ? _origin.accentColor
                              : Colors.white38,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        AppStrings.t(stage.title),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: unlocked
                              ? AppTheme.softWhite
                              : AppTheme.softWhite.withValues(alpha: 0.58),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: unlocked
                            ? const Color(0xFF5CF2C7).withValues(alpha: 0.16)
                            : Colors.white.withValues(alpha: 0.07),
                        border: Border.all(
                          color: unlocked
                              ? const Color(0xFF5CF2C7).withValues(alpha: 0.5)
                              : Colors.white12,
                        ),
                      ),
                      child: Text(
                        unlocked
                            ? '${AppStrings.t('ACTIVE')} • ${AppStrings.t('Age')} ${stage.unlockAge}'
                            : '${AppStrings.t('Age')} ${stage.unlockAge}+',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: unlocked
                              ? const Color(0xFF5CF2C7)
                              : AppTheme.mutedText,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  AppStrings.t(stage.subtitle),
                  style: TextStyle(
                    fontSize: 12,
                    color: unlocked
                        ? AppTheme.mutedText
                        : AppTheme.mutedText.withValues(alpha: 0.6),
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 7),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      unlocked
                          ? Icons.check_circle_rounded
                          : Icons.lock_clock_rounded,
                      size: 14,
                      color: unlocked
                          ? const Color(0xFF5CF2C7)
                          : AppTheme.mutedText,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        AppStrings.t(stage.bonusSummary),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: unlocked
                              ? const Color(0xFF5CF2C7)
                              : AppTheme.softWhite.withValues(alpha: 0.65),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  void _openLawyerSheet() {
    final int years = _jailYearsRemaining.clamp(1, 30);
    final int midFee = (_age < 18 ? 3500 : 6000) + (years * 1200);
    final int luxuryFee = (_age < 18 ? 9000 : 15000) + (years * 3000);
    final int freeChance =
        (12 + (_stats.intelligence ~/ 10) - (years ~/ 2)).clamp(5, 20);
    final int midChance =
        (42 + (_stats.intelligence ~/ 6) - (years * 2)).clamp(20, 56);
    final int luxuryChance =
        (78 + (_stats.intelligence ~/ 6) - years).clamp(55, 92);

    void runAppeal({
      required String tierName,
      required int fee,
      required int chance,
    }) {
      _playTap(ButtonSoundType.primary);
      Navigator.of(context).pop();
      setState(() => _actionsLeftThisYear--);
      final bool won = _random.nextInt(100) < chance;
      if (won) {
        setState(() => _clearPrisonState());
        _applyChanges(
          cash: -fee,
          title: '$tierName Won Your Appeal!',
          detail: fee == 0
              ? 'Against low odds, your $tierName got your sentence overturned. You walked out free!'
              : 'You paid ${_formatCash(fee)} and your $tierName overturned your conviction. You are free!',
          accentColor: const Color(0xFF5CF2C7),
        );
      } else {
        _applyChanges(
          cash: -fee,
          title: '$tierName Appeal Denied',
          detail: fee == 0
              ? 'Your $tierName failed to sway the judge. Your sentence remains unchanged.'
              : 'You paid ${_formatCash(fee)} for $tierName, but the judge rejected your appeal. No extra years were added.',
          accentColor: AppTheme.mutedText,
        );
      }
    }

    _showActionSheet(
      title: 'Hire Defense Lawyer',
      subtitle:
          'Balance: ${_formatCash(_cash)} • Legal appeals never add extra years if denied.',
      icon: Icons.balance_rounded,
      accentColor: const Color(0xFFFFD166),
      onBack: () => _showLockedByJailNotice(_jailFacilityName),
      children: [
        _SheetActionTile(
          icon: Icons.person_outline_rounded,
          color: AppTheme.mutedText,
          title: 'Public Defender  •  FREE (\$0)',
          subtitle: '$freeChance% appeal chance (Overworked court lawyer)',
          onTap: () => runAppeal(
            tierName: 'Public Defender',
            fee: 0,
            chance: freeChance,
          ),
        ),
        _SheetActionTile(
          icon: Icons.gavel_rounded,
          color: AppTheme.accentCyan,
          title: 'Mid-Tier Attorney  •  ${_formatCash(midFee)}',
          subtitle: _cash < midFee
              ? 'Need ${_formatCash(midFee)} ($midChance% appeal chance)'
              : '$midChance% appeal chance (Experienced private defense)',
          enabled: _cash >= midFee,
          onTap: () => runAppeal(
            tierName: 'Mid-Tier Attorney',
            fee: midFee,
            chance: midChance,
          ),
        ),
        _SheetActionTile(
          icon: Icons.workspace_premium_rounded,
          color: const Color(0xFFFFD166),
          title: 'Luxury Elite Law Firm  •  ${_formatCash(luxuryFee)}',
          subtitle: _cash < luxuryFee
              ? 'Need ${_formatCash(luxuryFee)} ($luxuryChance% appeal chance)'
              : '$luxuryChance% appeal chance (Top celebrity & corporate attorneys)',
          enabled: _cash >= luxuryFee,
          onTap: () => runAppeal(
            tierName: 'Luxury Elite Law Firm',
            fee: luxuryFee,
            chance: luxuryChance,
          ),
        ),
      ],
    );
  }

  void _openActivitiesSheet() {
    _playTap();
    if (_isInJail) {
      _showLockedByJailNotice('Activities');
      return;
    }

    _showActionSheet(
      title: 'Activities & Life',
      subtitle:
          'Age $_age • Actions left this year: $_actionsLeftThisYear/$_maxActionsPerYear',
      icon: Icons.explore_rounded,
      accentColor: AppTheme.accentLavender,
      children: [
        if (_lastActivityTitle != null && _lastActivityAction != null)
          _SheetActionTile(
            icon: _lastActivityIcon ?? Icons.history_rounded,
            color: _lastActivityColor ?? AppTheme.accentCyan,
            title: 'Return to ${_lastActivityTitle!}',
            subtitle: 'Jump straight back to your last visited activity',
            onTap: () {
              _playTap(ButtonSoundType.primary);
              Navigator.of(context).pop();
              _lastActivityAction?.call();
            },
          ),
        if (_isActiveRoyal)
          _SheetActionTile(
            icon: Icons.account_balance_rounded,
            color: const Color(0xFFFFD166),
            title: 'Royalty',
            subtitle: _age < 14
                ? 'Unlocks at Age 14 • Kingdom Defense, Cities, Taxes, Marriage & Chess War'
                : 'Approval $_royalApproval% • Defense $_kingdomDefense • $_cityCount ${_cityCount == 1 ? 'City' : 'Cities'}',
            enabled: _age >= 14,
            lockLabel: _age < 14 ? 'Age 14+' : null,
            onTap: () {
              _playTap(ButtonSoundType.primary);
              _rememberActivity(
                title: 'Royal Government',
                icon: Icons.account_balance_rounded,
                color: const Color(0xFFFFD166),
                action: _openRoyalGovernmentSheet,
              );
              Navigator.of(context).pop();
              _openRoyalGovernmentSheet();
            },
          ),
        _SheetActionTile(
          icon: Icons.storefront_rounded,
          color: AppTheme.accentCyan,
          title: 'Gear & Market',
          subtitle:
              'Inventory ($_totalInventoryCount), Normal Store, Black Market, Real Estate & Transport',
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openGearMarketCategorySheet();
          },
        ),
        _SheetActionTile(
          icon: Icons.local_fire_department_rounded,
          color: AppTheme.exitCoral,
          title: 'Adventure & Combat',
          subtitle: _age < 10
              ? 'Unlocks at Age 10 • Grimoire Store, Equipment Loadout, Guild & Dungeons'
              : _woundedAllyCount > 0
                  ? 'Grimoire & Armory, Guild ($_guildRank), Medical Center ($_woundedAllyCount Hurt!) & Dungeons'
                  : 'Grimoire & Armory, Skill Loadout, Guild ($_guildRank), Medical Center & Dungeons',
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openAdventureCombatCategorySheet();
          },
        ),
        _SheetActionTile(
          icon: Icons.work_rounded,
          color: const Color(0xFF5CF2C7),
          title: 'Career',
          subtitle: _currentJob != null
              ? 'Job: ${_currentJob!.title} • High-Stakes Contracts'
              : 'Jobs & High-Stakes Contracts',
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openCareerCategorySheet();
          },
        ),
        _SheetActionTile(
          icon: Icons.spa_rounded,
          color: AppTheme.accentLavender,
          title: 'Lifestyle',
          subtitle:
              'Train Skills, Rest, Spa Therapy, Dress Up, Love & Dating, Neon Club & Morgue',
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openLifestyleCategorySheet();
          },
        ),
        _SheetActionTile(
          icon: Icons.casino_rounded,
          color: const Color(0xFFFFD166),
          title: 'Bet & Games',
          subtitle:
              'Starlight Casino (Slots, Blackjack, Roulette, Dice) & Grand Prix Racing',
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openBetGamesCategorySheet();
          },
        ),
        _SheetActionTile(
          icon: Icons.flag_rounded,
          color: AppTheme.exitCoral,
          title: 'Surrender',
          subtitle: 'End this life early and start anew (or continue as your heir)',
          onTap: () {
            _playTap(ButtonSoundType.danger);
            Navigator.of(context).pop();
            _confirmSurrenderDialog();
          },
        ),
      ],
    );
  }

  void _openGearMarketCategorySheet() {
    _showActionSheet(
      title: 'Gear & Market',
      subtitle: 'Balance: ${_formatCash(_cash)} • Age $_age',
      icon: Icons.storefront_rounded,
      accentColor: AppTheme.accentCyan,
      onBack: _openActivitiesSheet,
      children: [
        _SheetActionTile(
          icon: Icons.inventory_2_rounded,
          color: AppTheme.accentCyan,
          title: 'Inventory ($_totalInventoryCount)',
          subtitle: _inventory.isEmpty
              ? 'No items yet — buy from Store, loot Dungeons, or steal!'
              : 'Use or sell your Land, Vehicles, bought, stolen, and looted items',
          onTap: () {
            _playTap();
            _rememberActivity(
              title: 'Inventory',
              icon: Icons.inventory_2_rounded,
              color: AppTheme.accentCyan,
              action: () => _openInventorySheet(fromActivities: true),
            );
            Navigator.of(context).pop();
            _openInventorySheet(fromActivities: true);
          },
        ),
        _SheetActionTile(
          icon: Icons.storefront_rounded,
          color: const Color(0xFFFFD166),
          title: 'Normal Store',
          subtitle: _age < 6
              ? 'First items unlock at Age 6 • Balance: ${_formatCash(_cash)}'
              : 'Everyday supplies, potions, books & gear (Bulk Buy) • ${_formatCash(_cash)}',
          onTap: () {
            _playTap();
            _rememberActivity(
              title: 'Normal Store',
              icon: Icons.storefront_rounded,
              color: const Color(0xFFFFD166),
              action: _openStoreSheet,
            );
            Navigator.of(context).pop();
            _openStoreSheet();
          },
        ),
        _SheetActionTile(
          icon: Icons.visibility_off_rounded,
          color: const Color(0xFFC084FC),
          title: 'Black Market',
          subtitle: _age < 12
              ? 'Unlocks at Age 12 — rare & forbidden underground relics'
              : 'Rare, unique & forbidden contraband (Bulk Buy) • ${_formatCash(_cash)}',
          enabled: _age >= 12,
          lockLabel: _age < 12 ? 'Age 12+' : null,
          onTap: () {
            _playTap();
            _rememberActivity(
              title: 'Black Market',
              icon: Icons.visibility_off_rounded,
              color: const Color(0xFFC084FC),
              action: _openBlackMarketSheet,
            );
            Navigator.of(context).pop();
            _openBlackMarketSheet();
          },
        ),
        _SheetActionTile(
          icon: Icons.home_work_rounded,
          color: const Color(0xFF5CF2C7),
          title: 'Real Estate & Houses',
          subtitle: _age < 18
              ? 'Unlocks at Age 18 — buy Apartments, Houses, Villas & Mansions'
              : 'Buy houses, penthouses, villas & fortresses • ${_formatCash(_cash)}',
          enabled: _age >= 18,
          lockLabel: _age < 18 ? 'Age 18+' : null,
          onTap: () {
            _playTap();
            _rememberActivity(
              title: 'Real Estate & Houses',
              icon: Icons.home_work_rounded,
              color: const Color(0xFF5CF2C7),
              action: _openRealEstateSheet,
            );
            Navigator.of(context).pop();
            _openRealEstateSheet();
          },
        ),
        _SheetActionTile(
          icon: Icons.directions_car_rounded,
          color: AppTheme.accentCyan,
          title: 'Dealership & Transport',
          subtitle: _age < 16
              ? 'Unlocks at Age 16 — buy Cars, Boats, Helicopters & Jet Planes'
              : 'Buy Cars, Motorcycles, Boats, Helicopters & Jets • ${_formatCash(_cash)}',
          enabled: _age >= 16,
          lockLabel: _age < 16 ? 'Age 16+' : null,
          onTap: () {
            _playTap();
            _rememberActivity(
              title: 'Dealership & Transport',
              icon: Icons.directions_car_rounded,
              color: AppTheme.accentCyan,
              action: _openTransportSheet,
            );
            Navigator.of(context).pop();
            _openTransportSheet();
          },
        ),
      ],
    );
  }

  void _openAdventureCombatCategorySheet() {
    final bool hasActions = _actionsLeftThisYear > 0;
    _showActionSheet(
      title: 'Adventure & Combat',
      subtitle:
          'Rank: $_guildRank • Actions left: $_actionsLeftThisYear/$_maxActionsPerYear',
      icon: Icons.local_fire_department_rounded,
      accentColor: AppTheme.exitCoral,
      onBack: _openActivitiesSheet,
      children: [
        _SheetActionTile(
          icon: Icons.auto_stories_rounded,
          color: AppTheme.accentLavender,
          title: 'Grimoire & Armory Store',
          subtitle: _age < 10
              ? 'Unlocks at Age 10 — buy Grimoire Fighting Skills, Swords, Armor & Relics!'
              : 'Buy Isekai Grimoire Skills, Weapons, Armor & Relics • ${_formatCash(_cash)}',
          enabled: _age >= 10,
          lockLabel: _age < 10 ? 'Age 10+' : null,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            _rememberActivity(
              title: 'Grimoire & Armory Store',
              icon: Icons.auto_stories_rounded,
              color: AppTheme.accentLavender,
              action: _openGrimoireArmorySheet,
            );
            Navigator.of(context).pop();
            _openGrimoireArmorySheet();
          },
        ),
        _SheetActionTile(
          icon: Icons.military_tech_rounded,
          color: const Color(0xFFFFD166),
          title: 'Skill Set & Equipment Loadout',
          subtitle: _age < 10
              ? 'Unlocks at Age 10 — customize your 4 Dungeon Skills & Sword/Armor/Relic'
              : 'Skills: ${_resolvedEquippedSkills.length}/4 • Gear: ${[
                  _equippedWeaponId,
                  _equippedArmorId,
                  _equippedRelicId,
                ].where((e) => e != null).length}/3 equipped',
          enabled: _age >= 10,
          lockLabel: _age < 10 ? 'Age 10+' : null,
          onTap: () {
            _playTap();
            _rememberActivity(
              title: 'Skill Set & Equipment Loadout',
              icon: Icons.military_tech_rounded,
              color: const Color(0xFFFFD166),
              action: _openLoadoutSheet,
            );
            Navigator.of(context).pop();
            _openLoadoutSheet();
          },
        ),
        _SheetActionTile(
          icon: Icons.shield_rounded,
          color: const Color(0xFF5CF2C7),
          title: _isActiveRoyal
              ? 'Royal Vanguard Squad (Auto-Assigned)'
              : _isGuildMember
                  ? 'Adventurers Guild ($_guildRank • Party ${_guildParty.length}/2)'
                  : _currentJob != null
                      ? 'Adventurers Guild (Resign Job First)'
                      : 'Adventurers Guild (Apply & Join Party)',
          subtitle: _age < 10
              ? 'Unlocks at Age 10 — recruit dungeon party members!'
              : _isActiveRoyal
                  ? 'Royal Captain & Court Mage automatically fight beside you in Dungeons!'
                  : _isGuildMember
                      ? 'Recruit party members, rank up, or Retire to switch to a regular Job!'
                      : _currentJob != null
                          ? 'You hold a Job (${_currentJob!.title}) — Resign first to become an Adventurer!'
                          : 'Apply to the Guild (\$1,500) to become an Adventurer & raid Dungeons',
          enabled: _age >= 10,
          lockLabel: _age < 10
              ? 'Age 10+'
              : (!_isActiveRoyal && !_isGuildMember && _currentJob != null)
                  ? 'Has Job'
                  : null,
          onTap: () {
            _playTap();
            _rememberActivity(
              title: _isActiveRoyal ? 'Royal Vanguard Squad' : 'Adventurers Guild',
              icon: Icons.shield_rounded,
              color: const Color(0xFF5CF2C7),
              action: _openAdventurersGuildSheet,
            );
            Navigator.of(context).pop();
            _openAdventurersGuildSheet();
          },
        ),
        _SheetActionTile(
          icon: Icons.local_hospital_rounded,
          color: _woundedAllyCount > 0 ? AppTheme.exitCoral : AppTheme.accentCyan,
          title: _woundedAllyCount > 0
              ? 'Dungeon Medical Center ($_woundedAllyCount Ally Hurt!)'
              : 'Dungeon Medical Center (Party Allies ONLY)',
          subtitle: _age < 10
              ? 'Unlocks at Age 10 — heal wounded Dungeon party members'
              : _activePartyMembersList.isEmpty
                  ? 'No active party members yet (Join Guild & recruit allies)'
                  : _woundedAllyCount > 0
                      ? '$_woundedAllyCount wounded/fainted ally! Heavy medical fees — does NOT heal YOU'
                      : 'All party members healthy • Treats party allies ONLY (NOT you)',
          enabled: _age >= 10 && _activePartyMembersList.isNotEmpty,
          lockLabel: _age < 10
              ? 'Age 10+'
              : _activePartyMembersList.isEmpty
                  ? 'No Party'
                  : null,
          onTap: () {
            _playTap();
            _rememberActivity(
              title: 'Dungeon Medical Center',
              icon: Icons.local_hospital_rounded,
              color: AppTheme.accentCyan,
              action: _openDungeonMedicalCenterSheet,
            );
            Navigator.of(context).pop();
            _openDungeonMedicalCenterSheet();
          },
        ),
        _SheetActionTile(
          icon: Icons.local_fire_department_rounded,
          color: AppTheme.exitCoral,
          title: 'Enter Dungeon (Multi-Stage Raid)',
          subtitle: !hasActions
              ? 'No actions left this year — tap + Age'
              : _age < 10
                  ? 'Unlocks at Age 10 — battle through 3 stages & Bosses!'
                  : (!_isActiveRoyal && !_isGuildMember)
                      ? (_currentJob != null
                          ? 'Resign from ${_currentJob!.title} & join Adventurers Guild to raid Dungeons!'
                          : 'Apply to the Adventurers Guild first to become an Adventurer & raid Dungeons!')
                      : 'Fight monsters with your Grimoire Skill Set, Equipment & Overdrive!',
          enabled: _age >= 10 && hasActions && (_isActiveRoyal || _isGuildMember),
          lockLabel: _age < 10
              ? 'Age 10+'
              : (!_isActiveRoyal && !_isGuildMember)
                  ? (_currentJob != null ? 'Has Job' : 'Join Guild')
                  : null,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            _rememberActivity(
              title: 'Enter Dungeon (Multi-Stage Raid)',
              icon: Icons.local_fire_department_rounded,
              color: AppTheme.exitCoral,
              action: _openDungeonPickerSheet,
            );
            Navigator.of(context).pop();
            _openDungeonPickerSheet();
          },
        ),
      ],
    );
  }

  void _openCareerCategorySheet() {
    final bool hasActions = _actionsLeftThisYear > 0;
    final bool canContract = _age >= 18 && hasActions && _cash >= 1500;

    _showActionSheet(
      title: 'Career',
      subtitle:
          'Age $_age • Actions left: $_actionsLeftThisYear/$_maxActionsPerYear',
      icon: Icons.work_rounded,
      accentColor: const Color(0xFF5CF2C7),
      onBack: _openActivitiesSheet,
      children: [
        _SheetActionTile(
          icon: Icons.work_rounded,
          color: (_isActiveRoyal || _isGuildMember)
              ? AppTheme.mutedText
              : const Color(0xFF5CF2C7),
          title: _isActiveRoyal
              ? 'Careers & Jobs (Locked for Royalty)'
              : _isGuildMember
                  ? 'Careers & Jobs (Retire Adventurer First)'
                  : _currentJob == null
                      ? 'Careers & Jobs'
                      : 'Job: ${_currentJob!.title}',
          subtitle: _isActiveRoyal
              ? 'Royal family members rule via Royal Government — unlocks only if Dethroned'
              : _isGuildMember
                  ? 'You are a Rank ${_guildRank.replaceAll('-Rank', '')} Adventurer — Retire from the Guild first to get a Job!'
                  : _currentJob == null
                      ? 'Apply for an Academy or Non-Degree job (Exclusive with Adventurer path)'
                      : 'Work shift, manage Workplace Bonds, climb to Supervisor, or Resign',
          enabled: !_isActiveRoyal && _age >= 16,
          lockLabel: _isActiveRoyal
              ? 'Royalty'
              : _age < 16
                  ? 'Age 16+'
                  : _isGuildMember
                      ? 'Adventurer'
                      : null,
          onTap: () {
            _playTap();
            _rememberActivity(
              title: 'Careers & Jobs',
              icon: Icons.work_rounded,
              color: const Color(0xFF5CF2C7),
              action: _openJobsSheet,
            );
            Navigator.of(context).pop();
            _openJobsSheet();
          },
        ),
        _SheetActionTile(
          icon: Icons.business_center_rounded,
          color: const Color(0xFFFFD166),
          title: 'High-Stakes Contract',
          costText: '\$1,500 • 14 Health',
          effectText: '+\$5,500 • +4 Skills • +2 Wealth',
          subtitle: !hasActions
              ? 'No actions left this year — tap + Age'
              : _age >= 18 && _cash < 1500
                  ? 'Not enough cash (Need \$1,500)'
                  : '',
          enabled: canContract,
          lockLabel: _age < 18 ? 'Age 18+' : null,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            setState(() => _actionsLeftThisYear--);
            _applyChanges(
              cash: 4000,
              skills: 4,
              wealth: 2,
              health: -14,
              title: 'Completed High-Stakes Contract',
              detail:
                  'Invested \$1,500 and completed a grueling high-stakes contract for \$5,500 gross payout. (-14 Health, +\$4,000 net, +4 Skills)',
              accentColor: const Color(0xFFFFD166),
            );
          },
        ),
      ],
    );
  }

  void _openLifestyleCategorySheet() {
    final bool hasActions = _actionsLeftThisYear > 0;
    final bool canTrain = _age >= 6 && hasActions && _cash >= 450;
    final bool canRest = !_restedThisYear && hasActions && _cash >= 250;

    _showActionSheet(
      title: 'Lifestyle',
      subtitle:
          'Age $_age • Actions left: $_actionsLeftThisYear/$_maxActionsPerYear',
      icon: Icons.spa_rounded,
      accentColor: AppTheme.accentLavender,
      onBack: _openActivitiesSheet,
      children: [
        _SheetActionTile(
          icon: Icons.fitness_center_rounded,
          color: AppTheme.accentLavender,
          title: 'Train Skills & Reflexes',
          costText: '\$450 • 5 Health',
          effectText: '+4 Skills',
          subtitle: !hasActions
              ? 'No actions left this year — tap + Age'
              : _age >= 6 && _cash < 450
                  ? 'Not enough cash (Need \$450)'
                  : '',
          enabled: canTrain,
          lockLabel: _age < 6 ? 'Age 6+' : null,
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            setState(() => _actionsLeftThisYear--);
            _applyChanges(
              cash: -450,
              health: -5,
              skills: 4,
              title: 'Intense Training',
              detail:
                  'Paid \$450 for elite combat & reflex drills. (-5 Health, +4 Skills)',
              accentColor: AppTheme.accentLavender,
            );
          },
        ),
        _SheetActionTile(
          icon: Icons.self_improvement_rounded,
          color: AppTheme.accentCyan,
          title: 'Rest & Stress Relief',
          costText: '\$250 (Once/year)',
          effectText: '+8 Health • +8 Mana • -25 Stress',
          subtitle: _restedThisYear
              ? 'Already rested this year — tap + Age'
              : !hasActions
                  ? 'No actions left this year — tap + Age'
                  : _cash < 250
                      ? 'Not enough cash (Need \$250)'
                      : '',
          enabled: canRest,
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            setState(() {
              _restedThisYear = true;
              _actionsLeftThisYear--;
            });
            _applyChanges(
              cash: -250,
              health: 8,
              powers: 8,
              stress: -25,
              title: 'Rest & Stress Relief',
              detail:
                  'Spent \$250 on herbal remedies and meditation to recover health, Mana, and calm your mind. (+8 Health, +8 Mana, -25 Stress)',
              accentColor: AppTheme.accentCyan,
            );
          },
        ),
        _SheetActionTile(
          icon: Icons.spa_rounded,
          color: const Color(0xFF5CF2C7),
          title: 'Therapy & Spa Retreat',
          costText: '\$1,200',
          effectText: '-45 Stress • +10 Health',
          subtitle: _age < 12
              ? 'Unlocks at Age 12'
              : !hasActions
                  ? 'No actions left this year — tap + Age'
                  : _cash < 1200
                      ? 'Not enough cash (Need \$1,200)'
                      : 'Deep wellness cure for severe stress & burnout',
          enabled: _age >= 12 && hasActions && _cash >= 1200,
          lockLabel: _age < 12 ? 'Age 12+' : null,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            setState(() => _actionsLeftThisYear--);
            _applyChanges(
              cash: -1200,
              health: 10,
              stress: -45,
              title: 'Therapy & Spa Retreat',
              detail:
                  'You booked a luxury spa & therapy retreat for \$1,200 to wash away anxiety and burnout. (-45 Stress, +10 Health)',
              accentColor: const Color(0xFF5CF2C7),
            );
          },
        ),
        _SheetActionTile(
          icon: Icons.checkroom_rounded,
          color: AppTheme.accentLavender,
          title: 'Dress Up & Hair Salon',
          subtitle: _age < 5
              ? 'Unlocks at Age 5 — customize Hair, Color, Dress/Outfit & Accessories!'
              : 'Change your Hair Style, Hair Color, Outfit/Dress & Accessories!',
          enabled: _age >= 5,
          lockLabel: _age < 5 ? 'Age 5+' : null,
          onTap: () {
            _playTap();
            _rememberActivity(
              title: 'Dress Up & Hair Salon',
              icon: Icons.checkroom_rounded,
              color: AppTheme.accentLavender,
              action: _openDressUpSheet,
            );
            Navigator.of(context).pop();
            _openDressUpSheet();
          },
        ),
        _SheetActionTile(
          icon: Icons.favorite_border_rounded,
          color: const Color(0xFFFF85C0),
          title: 'Love & Dating (Find Your Soulmate)',
          subtitle: _age < 16
              ? 'Unlocks at Age 16 — meet matches, inspect their Cash, Debt & Property, and find your Soulmate!'
              : _currentSpouse != null
                  ? '⚠️ Married to ${_currentSpouse!.name} — Adultery is ILLEGAL (Risk of Divorce, 50/50 Split & Jail!)'
                  : 'Browse matches with randomized Cash, Debt, Property & Soulmate Compatibility!',
          enabled: _age >= 16,
          lockLabel: _age < 16 ? 'Age 16+' : null,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            _rememberActivity(
              title: 'Love & Dating',
              icon: Icons.favorite_border_rounded,
              color: const Color(0xFFFF85C0),
              action: _openDatingSheet,
            );
            Navigator.of(context).pop();
            _openDatingSheet();
          },
        ),
        _SheetActionTile(
          icon: Icons.nightlife_rounded,
          color: const Color(0xFFFF6EC7),
          title: 'Neon Club & Lounge',
          subtitle: _age < 18
              ? 'Unlocks at Age 18 — meet people, make friends, date, hook up & more!'
              : 'Meet a lively crowd, make Friends, Date, Hook Up (Pregnancy chance) & Party!',
          enabled: _age >= 18,
          lockLabel: _age < 18 ? 'Age 18+' : null,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            _rememberActivity(
              title: 'Neon Club & Lounge',
              icon: Icons.nightlife_rounded,
              color: const Color(0xFFFF6EC7),
              action: _openNightclubSheet,
            );
            Navigator.of(context).pop();
            _openNightclubSheet();
          },
        ),
        _SheetActionTile(
          icon: Icons.church_rounded,
          color: AppTheme.mutedText,
          title:
              'Morgue & Memorial (${_family.where((m) => !m.isAlive).length + _schoolPeople.where((p) => !p.isAlive).length})',
          subtitle: 'Visit departed family members & pay respects',
          onTap: () {
            _playTap();
            _rememberActivity(
              title: 'Morgue & Memorial',
              icon: Icons.church_rounded,
              color: AppTheme.mutedText,
              action: () => _openMorgueSheet(fromBond: false),
            );
            Navigator.of(context).pop();
            _openMorgueSheet(fromBond: false);
          },
        ),
      ],
    );
  }

  void _openBetGamesCategorySheet() {
    _showActionSheet(
      title: 'Bet & Games',
      subtitle:
          'Balance: ${_formatCash(_cash)} • Actions left: $_actionsLeftThisYear/$_maxActionsPerYear',
      icon: Icons.casino_rounded,
      accentColor: const Color(0xFFFFD166),
      onBack: _openActivitiesSheet,
      children: [
        _SheetActionTile(
          icon: Icons.casino_rounded,
          color: const Color(0xFFFFD166),
          title: 'Starlight Casino',
          subtitle: _age < 18
              ? 'Unlocks at Age 18 — Slot Machine, Blackjack 21, Neon Roulette & Dice'
              : 'Play Slot Machine, Blackjack 21, Neon Roulette & High-Low Dice • ${_formatCash(_cash)}',
          enabled: _age >= 18,
          lockLabel: _age < 18 ? 'Age 18+' : null,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            _rememberActivity(
              title: 'Starlight Casino',
              icon: Icons.casino_rounded,
              color: const Color(0xFFFFD166),
              action: _openCasinoSheet,
            );
            Navigator.of(context).pop();
            _openCasinoSheet();
          },
        ),
        _SheetActionTile(
          icon: Icons.sports_score_rounded,
          color: AppTheme.accentCyan,
          title: 'Grand Prix Racing (Car • Moto • Water • Air)',
          subtitle: _age < 16
              ? 'Unlocks at Age 16 — race owned or stolen Cars, Motorcycles, Boats, Yachts, Helicopters & Jets!'
              : 'Stake entry fees & race Car, Moto, Water & Air circuits for up to \$260,000!',
          enabled: _age >= 16,
          lockLabel: _age < 16 ? 'Age 16+' : null,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            _rememberActivity(
              title: 'Grand Prix Racing',
              icon: Icons.sports_score_rounded,
              color: AppTheme.accentCyan,
              action: _openRacingLeagueSheet,
            );
            Navigator.of(context).pop();
            _openRacingLeagueSheet();
          },
        ),
      ],
    );
  }

  void _openGrimoireArmorySheet() {
    _playTap();
    final List<CombatSkill> storeGrimoires =
        kGrimoireStoreSkills.where((s) => !s.dungeonDropOnly).toList();
    final int ownedGrimoires = storeGrimoires
        .where((s) => _ownedSkillIds.contains(s.id))
        .length;
    final List<EquipmentItem> weapons = kArmoryEquipment
        .where((e) => e.slot == EquipmentSlot.weapon && !e.dungeonDropOnly)
        .toList();
    final List<EquipmentItem> armors = kArmoryEquipment
        .where((e) => e.slot == EquipmentSlot.armor && !e.dungeonDropOnly)
        .toList();
    final List<EquipmentItem> relics = kArmoryEquipment
        .where((e) => e.slot == EquipmentSlot.relic && !e.dungeonDropOnly)
        .toList();
    final int ownedWeapons =
        weapons.where((e) => _ownedEquipmentIds.contains(e.id)).length;
    final int ownedArmors =
        armors.where((e) => _ownedEquipmentIds.contains(e.id)).length;
    final int ownedRelics =
        relics.where((e) => _ownedEquipmentIds.contains(e.id)).length;

    _showActionSheet(
      title: 'Grimoire & Armory Store',
      subtitle:
          'Choose a department to buy fighting spells or forge gear (Plus rare Boss-Only drops in Dungeons!) • Balance: ${_formatCash(_cash)}',
      icon: Icons.auto_stories_rounded,
      accentColor: AppTheme.accentLavender,
      onBack: _openAdventureCombatCategorySheet,
      children: [
        _SheetActionTile(
          icon: Icons.auto_stories_rounded,
          color: AppTheme.accentLavender,
          title:
              'Grimoire Fighting Skills ($ownedGrimoires/${storeGrimoires.length})',
          subtitle:
              'Buy elemental spells, lifesteal, heals, stuns & ultimate skills for you and your party',
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openGrimoireSkillsStoreSheet();
          },
        ),
        _SheetActionTile(
          icon: EquipmentSlot.weapon.icon,
          color: AppTheme.exitCoral,
          title: 'Weapons Armory ($ownedWeapons/${weapons.length})',
          subtitle:
              'Forge swords & blades that boost ATK, Max MP & Crit chance',
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openArmorySlotStoreSheet(EquipmentSlot.weapon);
          },
        ),
        _SheetActionTile(
          icon: EquipmentSlot.armor.icon,
          color: AppTheme.accentCyan,
          title: 'Armor Forge ($ownedArmors/${armors.length})',
          subtitle:
              'Forge tunics & royal plates that boost DEF & Max HP cap',
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openArmorySlotStoreSheet(EquipmentSlot.armor);
          },
        ),
        _SheetActionTile(
          icon: EquipmentSlot.relic.icon,
          color: const Color(0xFFFFD166),
          title: 'Relics Sanctum ($ownedRelics/${relics.length})',
          subtitle:
              'Acquire rings, amulets & mythic cores for ATK, HP, MP & Crit bonuses',
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openArmorySlotStoreSheet(EquipmentSlot.relic);
          },
        ),
      ],
    );
  }

  void _openGrimoireSkillsStoreSheet() {
    final List<CombatSkill> storeSkills =
        kGrimoireStoreSkills.where((s) => !s.dungeonDropOnly).toList();
    _showActionSheet(
      title: 'Grimoire Fighting Skills',
      subtitle:
          'Learn Isekai spells for you & your party • Balance: ${_formatCash(_cash)}',
      icon: Icons.auto_stories_rounded,
      accentColor: AppTheme.accentLavender,
      onBack: _openGrimoireArmorySheet,
      children: [
        ...storeSkills.map((skill) {
          final bool owned = _ownedSkillIds.contains(skill.id);
          final bool canAfford = _cash >= skill.price;
          return _SheetActionTile(
            icon: Icons.auto_stories_rounded,
            color: owned ? const Color(0xFF5CF2C7) : skill.element.color,
            title: owned
                ? '${skill.name} (Owned)'
                : '${skill.name}  [${skill.rarityLabel}]',
            costText: owned ? 'Learned' : _formatCash(skill.price),
            effectText:
                '${skill.element.label} • ${skill.manaCost} MP • PWR ${skill.power} • ${skill.description}',
            subtitle: owned
                ? 'Equip in Skill Set & Equipment Loadout'
                : !canAfford
                    ? 'Not enough cash'
                    : '',
            enabled: !owned && canAfford,
            onTap: () {
              _playTap(ButtonSoundType.primary);
              Navigator.of(context).pop();
              setState(() {
                _ownedSkillIds.add(skill.id);
                if (_equippedSkillIds.length < 4 &&
                    !_equippedSkillIds.contains(skill.id)) {
                  _equippedSkillIds.add(skill.id);
                }
              });
              _applyChanges(
                cash: -skill.price,
                intelligence: 1,
                title: 'Learned Grimoire: ${skill.name}!',
                detail:
                    'Purchased ${skill.name} (${skill.element.label}) for ${_formatCash(skill.price)}! Open Skill Set & Equipment Loadout to equip it on yourself or any party member.',
                accentColor: skill.element.color,
              );
            },
          );
        }),
      ],
    );
  }

  void _openArmorySlotStoreSheet(EquipmentSlot slot) {
    final List<EquipmentItem> items = kArmoryEquipment
        .where((e) => e.slot == slot && !e.dungeonDropOnly)
        .toList();
    final String shopTitle = switch (slot) {
      EquipmentSlot.weapon => 'Weapons Armory',
      EquipmentSlot.armor => 'Armor Forge',
      EquipmentSlot.relic => 'Relics Sanctum',
    };
    final Color accent = switch (slot) {
      EquipmentSlot.weapon => AppTheme.exitCoral,
      EquipmentSlot.armor => AppTheme.accentCyan,
      EquipmentSlot.relic => const Color(0xFFFFD166),
    };

    _showActionSheet(
      title: shopTitle,
      subtitle:
          'Forge ${slot.label.toLowerCase()}s for you & your party • Balance: ${_formatCash(_cash)}',
      icon: slot.icon,
      accentColor: accent,
      onBack: _openGrimoireArmorySheet,
      children: [
        ...items.map((eq) {
          final bool owned = _ownedEquipmentIds.contains(eq.id);
          final bool canAfford = _cash >= eq.price;
          final String? wearer = owned ? _findEquipmentWearer(eq.id) : null;
          return _SheetActionTile(
            icon: eq.slot.icon,
            color: owned ? const Color(0xFF5CF2C7) : eq.color,
            title: owned
                ? '${eq.name} (${wearer != null ? 'On $wearer' : 'Owned'})'
                : '${eq.name}  [${eq.rarityLabel}]',
            costText: owned ? 'Owned' : _formatCash(eq.price),
            effectText: eq.statsSummary,
            subtitle: owned
                ? 'Manage in Skill Set & Equipment Loadout'
                : !canAfford
                    ? 'Not enough cash'
                    : '',
            enabled: !owned && canAfford,
            onTap: () {
              _playTap(ButtonSoundType.primary);
              Navigator.of(context).pop();
              setState(() {
                final int oldHp = _maxHealthCap;
                final int oldMp = _maxPowersCap;
                final int oldSk = _maxSkillsCap;
                final int oldIn = _maxIntelligenceCap;
                _ownedEquipmentIds.add(eq.id);
                // Auto-equip if player's slot is currently empty!
                if (eq.slot == EquipmentSlot.weapon &&
                    _equippedWeaponId == null) {
                  _equippedWeaponId = eq.id;
                } else if (eq.slot == EquipmentSlot.armor &&
                    _equippedArmorId == null) {
                  _equippedArmorId = eq.id;
                } else if (eq.slot == EquipmentSlot.relic &&
                    _equippedRelicId == null) {
                  _equippedRelicId = eq.id;
                }
                _syncEquipmentStatChange(
                  oldMaxHp: oldHp,
                  oldMaxMp: oldMp,
                  oldMaxSkills: oldSk,
                  oldMaxInt: oldIn,
                );
              });
              _applyChanges(
                cash: -eq.price,
                wealth: eq.price >= 5000 ? 2 : 1,
                title: 'Forged ${eq.name}!',
                detail:
                    'Bought ${eq.name} (${eq.slot.label}) for ${_formatCash(eq.price)}! (${eq.statsSummary})',
                accentColor: eq.color,
              );
            },
          );
        }),
      ],
    );
  }

  EquipmentItem? _allyEquippedForSlot(String allyName, EquipmentSlot slot) {
    final String? eqId = _allyEquipmentMap[allyName]?[slot.name];
    if (eqId == null || !_ownedEquipmentIds.contains(eqId)) return null;
    return findEquipmentById(eqId);
  }

  List<EquipmentItem> _allyEquippedItems(String allyName) {
    final List<EquipmentItem> items = [];
    for (final slot in EquipmentSlot.values) {
      final EquipmentItem? eq = _allyEquippedForSlot(allyName, slot);
      if (eq != null) items.add(eq);
    }
    return items;
  }

  String? _findEquipmentWearer(String eqId) {
    if (_equippedWeaponId == eqId ||
        _equippedArmorId == eqId ||
        _equippedRelicId == eqId) {
      return 'You';
    }
    for (final String ally in _activePartyMembersList) {
      final Map<String, String>? slots = _allyEquipmentMap[ally];
      if (slots != null && slots.values.contains(eqId)) {
        return ally;
      }
    }
    return null;
  }

  void _unequipEquipmentEverywhere(String eqId) {
    if (_equippedWeaponId == eqId) _equippedWeaponId = null;
    if (_equippedArmorId == eqId) _equippedArmorId = null;
    if (_equippedRelicId == eqId) _equippedRelicId = null;
    for (final slots in _allyEquipmentMap.values) {
      slots.removeWhere((_, v) => v == eqId);
    }
  }

  List<CombatSkill> _resolvedAllySkills(String allyName) {
    final GuildAdventurer? adv = findAdventurerByName(allyName);
    final List<CombatSkill> innate =
        adv?.skills ?? kGuildAdventurers.first.skills;
    final List<String>? customIds = _allySkillsMap[allyName];
    if (customIds == null || customIds.isEmpty) {
      return List<CombatSkill>.of(innate);
    }
    final List<CombatSkill> out = [];
    for (final String id in customIds) {
      CombatSkill? match;
      for (final s in innate) {
        if (s.id == id) {
          match = s;
          break;
        }
      }
      if (match == null && _ownedSkillIds.contains(id)) {
        for (final s in kGrimoireStoreSkills) {
          if (s.id == id) {
            match = s;
            break;
          }
        }
      }
      if (match != null) out.add(match);
    }
    return out.isNotEmpty ? out : List<CombatSkill>.of(innate);
  }

  List<CombatSkill> _allSelectableSkillsForAlly(String allyName) {
    final GuildAdventurer? adv = findAdventurerByName(allyName);
    final List<CombatSkill> list = [
      ...(adv?.skills ?? kGuildAdventurers.first.skills),
    ];
    for (final s in kGrimoireStoreSkills) {
      if (_ownedSkillIds.contains(s.id) &&
          !list.any((existing) => existing.id == s.id)) {
        list.add(s);
      }
    }
    return list;
  }

  void _openLoadoutSheet({String? memberName}) {
    _playTap();
    final List<String> activeAllies = _activePartyMembersList;
    final String? selectedAlly =
        (memberName != null && activeAllies.contains(memberName))
            ? memberName
            : null;
    final bool isPlayer = selectedAlly == null;

    final EquipmentItem? weapon = isPlayer
        ? findEquipmentById(_equippedWeaponId)
        : _allyEquippedForSlot(selectedAlly, EquipmentSlot.weapon);
    final EquipmentItem? armor = isPlayer
        ? findEquipmentById(_equippedArmorId)
        : _allyEquippedForSlot(selectedAlly, EquipmentSlot.armor);
    final EquipmentItem? relic = isPlayer
        ? findEquipmentById(_equippedRelicId)
        : _allyEquippedForSlot(selectedAlly, EquipmentSlot.relic);

    final int totalAtk = (weapon?.atkBonus ?? 0) +
        (armor?.atkBonus ?? 0) +
        (relic?.atkBonus ?? 0);
    final int totalDef = (weapon?.defBonus ?? 0) +
        (armor?.defBonus ?? 0) +
        (relic?.defBonus ?? 0);
    final int totalHp = (weapon?.hpBonus ?? 0) +
        (armor?.hpBonus ?? 0) +
        (relic?.hpBonus ?? 0);
    final int totalMp = (weapon?.mpBonus ?? 0) +
        (armor?.mpBonus ?? 0) +
        (relic?.mpBonus ?? 0);
    final int totalCrit = (weapon?.critBonusPercent ?? 0) +
        (armor?.critBonusPercent ?? 0) +
        (relic?.critBonusPercent ?? 0);
    final List<CombatSkill> activeSkills = isPlayer
        ? _resolvedEquippedSkills
        : _resolvedAllySkills(selectedAlly);

    String subtitleText =
        'Gear Bonus: +$totalAtk ATK • +$totalDef DEF • +$totalHp HP • +$totalMp MP${totalCrit > 0 ? ' • +$totalCrit% Crit' : ''}';
    if (!isPlayer) {
      final GuildAdventurer? adv = findAdventurerByName(selectedAlly);
      final int royalScale =
          (adv != null && adv.rankCode == 'ROYAL') ? _hunterRankIndex : 0;
      final int effHp = _allyMaxHp(selectedAlly);
      final int effMp = _allyMaxMana(selectedAlly);
      final int effAtk = (adv?.atkStat ?? 12) + (royalScale * 8) + totalAtk;
      final int effDef = (adv?.defStat ?? 8) + (royalScale * 3) + totalDef;
      subtitleText =
          '$selectedAlly • Total: $effHp HP • $effMp MP • $effAtk ATK • $effDef DEF\nGear Bonus: +$totalAtk ATK • +$totalDef DEF • +$totalHp HP • +$totalMp MP';
    }

    Widget sectionLabel(String text, Color color) {
      return Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 8),
        child: Text(
          AppStrings.t(text),
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: color,
            letterSpacing: 1.4,
          ),
        ),
      );
    }

    Widget memberChip({
      required String label,
      required IconData chipIcon,
      required Color chipColor,
      required bool selected,
      required VoidCallback onTap,
    }) {
      return InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: selected ? null : onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: selected
                ? chipColor.withValues(alpha: 0.24)
                : AppTheme.deepNight.withValues(alpha: 0.65),
            border: Border.all(
              color: selected ? chipColor : Colors.white12,
              width: selected ? 1.5 : 1.0,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                chipIcon,
                size: 15,
                color: selected ? chipColor : AppTheme.mutedText,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: selected ? AppTheme.softWhite : AppTheme.mutedText,
                ),
              ),
            ],
          ),
        ),
      );
    }

    _showActionSheet(
      title: isPlayer
          ? 'Skill Set & Equipment Loadout'
          : 'Loadout: $selectedAlly',
      subtitle: subtitleText,
      icon: Icons.military_tech_rounded,
      accentColor: const Color(0xFFFFD166),
      onBack: _openAdventureCombatCategorySheet,
      children: [
        sectionLabel('SELECT PARTY MEMBER TO EQUIP', AppTheme.accentCyan),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            memberChip(
              label: '${widget.destiny.firstName} (${AppStrings.t('You')})',
              chipIcon: Icons.person_rounded,
              chipColor: const Color(0xFFFFD166),
              selected: isPlayer,
              onTap: () {
                Navigator.of(context).pop();
                _openLoadoutSheet(memberName: null);
              },
            ),
            ...activeAllies.map((ally) {
              final GuildAdventurer? adv = findAdventurerByName(ally);
              return memberChip(
                label: ally,
                chipIcon: adv?.icon ?? Icons.shield_rounded,
                chipColor: adv?.accentColor ?? const Color(0xFF5CF2C7),
                selected: selectedAlly == ally,
                onTap: () {
                  Navigator.of(context).pop();
                  _openLoadoutSheet(memberName: ally);
                },
              );
            }),
          ],
        ),
        if (activeAllies.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              AppStrings.t(
                'Recruit teammates in the Adventurers Guild to equip them with weapons, armor, relics & skills!',
              ),
              style: const TextStyle(fontSize: 11.5, color: AppTheme.mutedText),
            ),
          ),
        const SizedBox(height: 6),
        sectionLabel(
          isPlayer
              ? 'EQUIPPED GEAR — YOU (TAP TO CHANGE)'
              : 'EQUIPPED GEAR — $selectedAlly (TAP TO CHANGE)',
          const Color(0xFFFFD166),
        ),
        for (final EquipmentSlot slot in EquipmentSlot.values) ...[
          Builder(
            builder: (_) {
              final EquipmentItem? current = switch (slot) {
                EquipmentSlot.weapon => weapon,
                EquipmentSlot.armor => armor,
                EquipmentSlot.relic => relic,
              };
              return _SheetActionTile(
                icon: slot.icon,
                color: current?.color ?? AppTheme.mutedText,
                title: '${slot.label}: ${current?.name ?? 'Empty'}',
                subtitle: current != null
                    ? '${current.statsSummary} • Tap to swap or unequip'
                    : 'Tap to equip owned ${slot.label} on ${isPlayer ? 'You' : selectedAlly}',
                onTap: () {
                  _playTap();
                  Navigator.of(context).pop();
                  _openEquipmentSlotPicker(slot, memberName: selectedAlly);
                },
              );
            },
          ),
        ],
        sectionLabel(
          isPlayer
              ? 'ACTIVE DUNGEON SKILL SET (${activeSkills.length}/4)'
              : '$selectedAlly SKILL SET (${activeSkills.length}/4)',
          AppTheme.accentLavender,
        ),
        ...List.generate(4, (slotIdx) {
          final CombatSkill? skill =
              slotIdx < activeSkills.length ? activeSkills[slotIdx] : null;
          return _SheetActionTile(
            icon: Icons.auto_stories_rounded,
            color: skill?.element.color ?? AppTheme.mutedText,
            title: skill != null
                ? 'Slot ${slotIdx + 1}: ${skill.name}'
                : 'Slot ${slotIdx + 1}: Empty',
            subtitle: skill != null
                ? '${skill.element.label} • ${skill.manaCost} MP • PWR ${skill.power} • Tap to replace or remove'
                : 'Tap to equip a learned Grimoire skill',
            onTap: () {
              _playTap();
              Navigator.of(context).pop();
              _openSkillSlotPicker(slotIdx, memberName: selectedAlly);
            },
          );
        }),
      ],
    );
  }

  void _openEquipmentSlotPicker(EquipmentSlot slot, {String? memberName}) {
    final bool isPlayer = memberName == null;
    final String ownerLabel = isPlayer ? 'You' : memberName;
    final List<EquipmentItem> ownedForSlot = kArmoryEquipment
        .where((e) => e.slot == slot && _ownedEquipmentIds.contains(e.id))
        .toList();
    final String? currentId = isPlayer
        ? switch (slot) {
            EquipmentSlot.weapon => _equippedWeaponId,
            EquipmentSlot.armor => _equippedArmorId,
            EquipmentSlot.relic => _equippedRelicId,
          }
        : _allyEquipmentMap[memberName]?[slot.name];

    _showActionSheet(
      title: 'Select ${slot.label} ($ownerLabel)',
      subtitle: ownedForSlot.isEmpty
          ? 'No ${slot.label.toLowerCase()} owned yet — visit Grimoire & Armory Store!'
          : 'Tap an item to equip it on $ownerLabel for Dungeon battles',
      icon: slot.icon,
      accentColor: const Color(0xFFFFD166),
      onBack: () => _openLoadoutSheet(memberName: memberName),
      children: [
        if (currentId != null)
          _SheetActionTile(
            icon: Icons.remove_circle_outline_rounded,
            color: AppTheme.exitCoral,
            title: 'Unequip ${slot.label}',
            subtitle: 'Leave $ownerLabel\'s ${slot.label.toLowerCase()} slot empty',
            onTap: () {
              _playTap();
              Navigator.of(context).pop();
              setState(() {
                if (isPlayer) {
                  final int oldHp = _maxHealthCap;
                  final int oldMp = _maxPowersCap;
                  final int oldSk = _maxSkillsCap;
                  final int oldIn = _maxIntelligenceCap;
                  if (slot == EquipmentSlot.weapon) _equippedWeaponId = null;
                  if (slot == EquipmentSlot.armor) _equippedArmorId = null;
                  if (slot == EquipmentSlot.relic) _equippedRelicId = null;
                  _syncEquipmentStatChange(
                    oldMaxHp: oldHp,
                    oldMaxMp: oldMp,
                    oldMaxSkills: oldSk,
                    oldMaxInt: oldIn,
                  );
                } else {
                  _allyEquipmentMap[memberName]?.remove(slot.name);
                  final int newMaxHp = _allyMaxHp(memberName);
                  final int newMaxMp = _allyMaxMana(memberName);
                  if (_allyHpMap.containsKey(memberName)) {
                    _allyHpMap[memberName] =
                        _allyHpMap[memberName]!.clamp(1, newMaxHp);
                  }
                  if (_allyManaMap.containsKey(memberName)) {
                    _allyManaMap[memberName] =
                        _allyManaMap[memberName]!.clamp(0, newMaxMp);
                  }
                }
              });
              _persistSave();
              _openLoadoutSheet(memberName: memberName);
            },
          ),
        ...ownedForSlot.map((eq) {
          final bool equippedHere = eq.id == currentId;
          final String? wearer = _findEquipmentWearer(eq.id);
          final bool wornByOther = !equippedHere && wearer != null;
          return _SheetActionTile(
            icon: eq.slot.icon,
            color: equippedHere ? const Color(0xFF5CF2C7) : eq.color,
            title: equippedHere
                ? '${eq.name} (Equipped)'
                : wornByOther
                    ? '${eq.name} [On $wearer]'
                    : eq.name,
            subtitle: wornByOther
                ? '${eq.statsSummary} • Currently worn by $wearer (Tap to transfer to $ownerLabel)'
                : eq.statsSummary,
            enabled: !equippedHere,
            onTap: () {
              _playTap(ButtonSoundType.primary);
              Navigator.of(context).pop();
              setState(() {
                final int oldHp = _maxHealthCap;
                final int oldMp = _maxPowersCap;
                final int oldSk = _maxSkillsCap;
                final int oldIn = _maxIntelligenceCap;

                final int? allyOldMaxHp =
                    isPlayer ? null : _allyMaxHp(memberName);
                final int? allyOldMaxMp =
                    isPlayer ? null : _allyMaxMana(memberName);

                // Remove from any previous wearer so each item is worn by one fighter
                _unequipEquipmentEverywhere(eq.id);

                if (isPlayer) {
                  if (slot == EquipmentSlot.weapon) _equippedWeaponId = eq.id;
                  if (slot == EquipmentSlot.armor) _equippedArmorId = eq.id;
                  if (slot == EquipmentSlot.relic) _equippedRelicId = eq.id;
                } else {
                  _allyEquipmentMap
                      .putIfAbsent(memberName, () => <String, String>{});
                  _allyEquipmentMap[memberName]![slot.name] = eq.id;
                  final int newMaxHp = _allyMaxHp(memberName);
                  final int newMaxMp = _allyMaxMana(memberName);
                  final int hpDelta = newMaxHp - (allyOldMaxHp ?? newMaxHp);
                  final int mpDelta = newMaxMp - (allyOldMaxMp ?? newMaxMp);
                  if (_allyHpMap.containsKey(memberName)) {
                    _allyHpMap[memberName] =
                        (_allyHpMap[memberName]! + (hpDelta > 0 ? hpDelta : 0))
                            .clamp(1, newMaxHp);
                  }
                  if (_allyManaMap.containsKey(memberName)) {
                    _allyManaMap[memberName] =
                        (_allyManaMap[memberName]! + (mpDelta > 0 ? mpDelta : 0))
                            .clamp(0, newMaxMp);
                  }
                }

                // Always sync player caps in case item was transferred off the player
                _syncEquipmentStatChange(
                  oldMaxHp: oldHp,
                  oldMaxMp: oldMp,
                  oldMaxSkills: oldSk,
                  oldMaxInt: oldIn,
                );
              });
              _persistSave();
              _openLoadoutSheet(memberName: memberName);
            },
          );
        }),
        _SheetActionTile(
          icon: Icons.storefront_rounded,
          color: AppTheme.accentLavender,
          title: ownedForSlot.isEmpty
              ? 'Go to Grimoire & Armory Store (Buy ${slot.label})'
              : 'Buy More ${slot.label} at Grimoire & Armory Store',
          subtitle:
              'Browse & forge Weapons, Armor, Relics & Grimoires • Balance: ${_formatCash(_cash)}',
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            _openArmorySlotStoreSheet(slot);
          },
        ),
      ],
    );
  }

  void _openSkillSlotPicker(int slotIdx, {String? memberName}) {
    final bool isPlayer = memberName == null;
    final String ownerLabel = isPlayer ? 'You' : memberName;
    final List<CombatSkill> selectable = isPlayer
        ? _allOwnedSkills
        : _allSelectableSkillsForAlly(memberName);
    final List<String> currentIds = (isPlayer
            ? _resolvedEquippedSkills
            : _resolvedAllySkills(memberName))
        .map((s) => s.id)
        .toList();
    final bool hasSkillInSlot = slotIdx < currentIds.length;

    _showActionSheet(
      title: 'Edit Skill Slot ${slotIdx + 1} ($ownerLabel)',
      subtitle: 'Replace with any learned skill or remove from this slot',
      icon: Icons.auto_stories_rounded,
      accentColor: AppTheme.accentLavender,
      onBack: () => _openLoadoutSheet(memberName: memberName),
      children: [
        if (hasSkillInSlot && currentIds.length > 1)
          _SheetActionTile(
            icon: Icons.remove_circle_outline_rounded,
            color: AppTheme.exitCoral,
            title: 'Remove Skill from Slot ${slotIdx + 1}',
            subtitle: 'Free up this slot (must keep at least 1 skill equipped)',
            onTap: () {
              _playTap();
              Navigator.of(context).pop();
              setState(() {
                final List<String> next = List<String>.of(currentIds)
                  ..removeAt(slotIdx);
                if (isPlayer) {
                  _equippedSkillIds = next;
                } else {
                  _allySkillsMap[memberName] = next;
                }
              });
              _persistSave();
              _openLoadoutSheet(memberName: memberName);
            },
          ),
        ...selectable.map((skill) {
          final bool alreadyEquipped = currentIds.contains(skill.id);
          return _SheetActionTile(
            icon: Icons.auto_stories_rounded,
            color: alreadyEquipped
                ? const Color(0xFF5CF2C7)
                : skill.element.color,
            title: alreadyEquipped ? '${skill.name} (Equipped)' : skill.name,
            subtitle:
                '${skill.element.label} • ${skill.manaCost} MP • PWR ${skill.power} • ${skill.description}',
            enabled: !alreadyEquipped,
            onTap: () {
              _playTap(ButtonSoundType.primary);
              Navigator.of(context).pop();
              setState(() {
                final List<String> next = List<String>.of(currentIds);
                if (slotIdx < next.length) {
                  next[slotIdx] = skill.id;
                } else {
                  next.add(skill.id);
                }
                if (isPlayer) {
                  _equippedSkillIds = next;
                } else {
                  _allySkillsMap[memberName] = next;
                }
              });
              _persistSave();
              _openLoadoutSheet(memberName: memberName);
            },
          );
        }),
        _SheetActionTile(
          icon: Icons.storefront_rounded,
          color: AppTheme.accentLavender,
          title: 'Buy More Skills at Grimoire & Armory Store',
          subtitle:
              'Learn new Isekai Grimoire fighting spells • Balance: ${_formatCash(_cash)}',
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            _openGrimoireSkillsStoreSheet();
          },
        ),
      ],
    );
  }

  void _openDressUpSheet() {
    _playTap();
    _showActionSheet(
      title: 'Dress Up & Hair Salon',
      subtitle: 'Customize your look — updates your portrait live!',
      icon: Icons.checkroom_rounded,
      accentColor: AppTheme.accentLavender,
      onBack: _openLifestyleCategorySheet,
      children: [
        StatefulBuilder(
          builder: (BuildContext ctx, StateSetter setSheetState) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Column(
                    children: [
                      CharacterAvatar(
                        gender: widget.destiny.gender,
                        age: _age,
                        size: 92,
                        hasCrown: _isActiveRoyal,
                        seed: widget.destiny.fullName.hashCode,
                        hairStyle: _hairStyle,
                        hairColorIndex: _hairColorIndex,
                        outfitStyle: _outfitStyle,
                        accessoryStyle: _accessoryStyle,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${widget.destiny.fullName} • Age $_age',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.softWhite,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  AppStrings.t('HAIR STYLE'),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.accentCyan,
                    letterSpacing: 1.3,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: List.generate(
                    AvatarStyleOptions.hairStyles.length,
                    (i) {
                      final bool selected = _hairStyle == i;
                      return ChoiceChip(
                        label: Text(
                          AppStrings.t(AvatarStyleOptions.hairStyles[i]),
                        ),
                        selected: selected,
                        onSelected: (_) {
                          _playTap();
                          setState(() => _hairStyle = i);
                          setSheetState(() {});
                          _persistSave();
                        },
                        selectedColor:
                            AppTheme.accentCyan.withValues(alpha: 0.25),
                        backgroundColor: AppTheme.deepNight,
                        labelStyle: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? AppTheme.accentCyan
                              : AppTheme.mutedText,
                        ),
                        side: BorderSide(
                          color:
                              selected ? AppTheme.accentCyan : Colors.white12,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  AppStrings.t('HAIR COLOR'),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFFFD166),
                    letterSpacing: 1.3,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: List.generate(
                    AvatarStyleOptions.hairColors.length,
                    (i) {
                      final item = AvatarStyleOptions.hairColors[i];
                      final bool selected = _hairColorIndex == i;
                      return ChoiceChip(
                        avatar: CircleAvatar(
                          backgroundColor: item.color,
                          radius: 7,
                        ),
                        label: Text(AppStrings.t(item.name)),
                        selected: selected,
                        onSelected: (_) {
                          _playTap();
                          setState(() => _hairColorIndex = i);
                          setSheetState(() {});
                          _persistSave();
                        },
                        selectedColor:
                            const Color(0xFFFFD166).withValues(alpha: 0.24),
                        backgroundColor: AppTheme.deepNight,
                        labelStyle: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? const Color(0xFFFFD166)
                              : AppTheme.mutedText,
                        ),
                        side: BorderSide(
                          color: selected
                              ? const Color(0xFFFFD166)
                              : Colors.white12,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  AppStrings.t('OUTFIT & DRESS'),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFFF85C0),
                    letterSpacing: 1.3,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: List.generate(
                    AvatarStyleOptions.outfits.length,
                    (i) {
                      final item = AvatarStyleOptions.outfits[i];
                      final bool selected = _outfitStyle == i;
                      return ChoiceChip(
                        avatar: CircleAvatar(
                          backgroundColor: item.primary,
                          radius: 7,
                        ),
                        label: Text(AppStrings.t(item.name)),
                        selected: selected,
                        onSelected: (_) {
                          _playTap();
                          setState(() => _outfitStyle = i);
                          setSheetState(() {});
                          _persistSave();
                        },
                        selectedColor:
                            const Color(0xFFFF85C0).withValues(alpha: 0.24),
                        backgroundColor: AppTheme.deepNight,
                        labelStyle: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? const Color(0xFFFF85C0)
                              : AppTheme.mutedText,
                        ),
                        side: BorderSide(
                          color: selected
                              ? const Color(0xFFFF85C0)
                              : Colors.white12,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  AppStrings.t('ACCESSORIES'),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF5CF2C7),
                    letterSpacing: 1.3,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: List.generate(
                    AvatarStyleOptions.accessories.length,
                    (i) {
                      final bool selected = (_accessoryStyle ?? 0) == i;
                      return ChoiceChip(
                        label: Text(
                          AppStrings.t(AvatarStyleOptions.accessories[i]),
                        ),
                        selected: selected,
                        onSelected: (_) {
                          _playTap();
                          setState(() => _accessoryStyle = i);
                          setSheetState(() {});
                          _persistSave();
                        },
                        selectedColor:
                            const Color(0xFF5CF2C7).withValues(alpha: 0.24),
                        backgroundColor: AppTheme.deepNight,
                        labelStyle: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? const Color(0xFF5CF2C7)
                              : AppTheme.mutedText,
                        ),
                        side: BorderSide(
                          color: selected
                              ? const Color(0xFF5CF2C7)
                              : Colors.white12,
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  void _openDatingSheet({bool fromBond = false}) {
    _playTap();
    const List<String> boyNames = [
      'Ethan',
      'Sebastian',
      'Kieran',
      'Gabriel',
      'Caleb',
      'Leo',
      'Xavier',
      'Rafael',
      'Theo',
      'Miles',
    ];
    const List<String> girlNames = [
      'Sophia',
      'Isabella',
      'Clara',
      'Audrey',
      'Maya',
      'Yuki',
      'Serena',
      'Amara',
      'Elena',
      'Nora',
    ];
    const List<String> surnames = [
      'Valen',
      'Kensington',
      'Morales',
      'Lin',
      'Aurelius',
      'Sinclair',
      'Chen',
      'Delgado',
      'Hart',
      'Mercer',
    ];
    const List<String> jobs = [
      'Software Engineer',
      'Doctor',
      'Architect',
      'Cafe Owner',
      'Artist',
      'Guild Adventurer',
      'Lawyer',
      'Entrepreneur',
      'Musician',
      'Financial Analyst',
    ];

    final Set<String> used = {};
    final List<({
      _FamilyMember person,
      String job,
      int compatibility,
    })> matches = [];

    for (int i = 0; i < 6; i++) {
      final CharacterGender g =
          i.isEven ? CharacterGender.girl : CharacterGender.boy;
      final List<String> pool = g == CharacterGender.girl ? girlNames : boyNames;
      String fullName =
          '${pool[_random.nextInt(pool.length)]} ${surnames[_random.nextInt(surnames.length)]}';
      while (!used.add(fullName)) {
        fullName =
            '${pool[_random.nextInt(pool.length)]} ${surnames[_random.nextInt(surnames.length)]}';
      }
      final int candAge = (_age - 3 + _random.nextInt(10)).clamp(16, 55);
      final bool isSoulmate = _random.nextInt(100) < 22;
      final int compat = isSoulmate
          ? (91 + _random.nextInt(9))
          : (48 + _random.nextInt(40));
      final _FamilyMember person = _FamilyMember(
        name: fullName,
        relation: g == CharacterGender.girl ? 'Girlfriend' : 'Boyfriend',
        gender: g,
        age: candAge,
        bond: compat,
        isSoulmate: isSoulmate,
      );
      _assignRandomFinances(person);
      _assignRandomGenes(person);
      matches.add((
        person: person,
        job: jobs[_random.nextInt(jobs.length)],
        compatibility: compat,
      ));
    }

    final _FamilyMember? spouse = _currentSpouse;

    _showActionSheet(
      title: 'Love & Dating',
      subtitle: spouse != null
          ? '⚠️ MARRIED to ${spouse.name} — Adultery is ILLEGAL! Getting caught = Divorce, 50/50 Money Split & Jail!'
          : 'Find your Soulmate! Check each match\'s Cash, Debt & Property before dating!',
      icon: Icons.favorite_rounded,
      accentColor: const Color(0xFFFF85C0),
      onBack: fromBond ? _openBondSheet : _openLifestyleCategorySheet,
      children: [
        _SheetActionTile(
          icon: Icons.refresh_rounded,
          color: AppTheme.accentCyan,
          title: 'Browse New Matches',
          subtitle: 'Refresh dating profiles to look for a Soulmate',
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openDatingSheet(fromBond: fromBond);
          },
        ),
        ...matches.map((m) {
          final _FamilyMember p = m.person;
          final bool alreadyKnown = _family.any((f) => f.name == p.name);
          final Color accent = p.isSoulmate
              ? const Color(0xFFFFD166)
              : const Color(0xFFFF85C0);
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: AppTheme.deepNight.withValues(alpha: 0.68),
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: alreadyKnown
                    ? null
                    : () {
                        _playTap();
                        Navigator.of(context).pop();
                        _openDatingCandidateActions(
                          person: p,
                          job: m.job,
                          compatibility: m.compatibility,
                          fromBond: fromBond,
                        );
                      },
                child: Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: accent.withValues(alpha: p.isSoulmate ? 0.75 : 0.35),
                      width: p.isSoulmate ? 1.5 : 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      CharacterAvatar(
                        gender: p.gender,
                        age: p.age,
                        size: 46,
                        seed: p.name.hashCode,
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
                                    p.name,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.softWhite,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                if (p.isSoulmate)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(6),
                                      color: const Color(0xFFFFD166)
                                          .withValues(alpha: 0.22),
                                      border: Border.all(
                                        color: const Color(0xFFFFD166),
                                      ),
                                    ),
                                    child: Text(
                                      AppStrings.t('✨ SOULMATE'),
                                      style: const TextStyle(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w900,
                                        color: Color(0xFFFFD166),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              AppStrings.t(
                                'Age ${p.age} • ${m.job} • Match ${m.compatibility}%',
                              ),
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppTheme.mutedText,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              AppStrings.t(
                                'Cash ${_formatCash(p.netCash)} • Debt ${p.debt > 0 ? '-${_formatCash(p.debt)}' : '\$0'} • ${p.propertyName != null ? '${p.propertyName} (${_formatCash(p.propertyValue)})' : 'Renting'}',
                              ),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: p.debt > p.netCash
                                    ? AppTheme.exitCoral
                                    : const Color(0xFF5CF2C7),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right_rounded, color: accent),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  void _openDatingCandidateActions({
    required _FamilyMember person,
    required String job,
    required int compatibility,
    required bool fromBond,
  }) {
    final _FamilyMember? spouse = _currentSpouse;
    final String partnerTitle =
        person.gender == CharacterGender.girl ? 'Girlfriend' : 'Boyfriend';

    _showActionSheet(
      title: '${person.name}${person.isSoulmate ? ' ✨' : ''}',
      subtitle:
          'Age ${person.age} • $job • Match $compatibility% • Net Worth: ${_formatCash(person.totalNetWorth)}',
      icon: Icons.favorite_rounded,
      accentColor:
          person.isSoulmate ? const Color(0xFFFFD166) : const Color(0xFFFF85C0),
      leadingWidget: CharacterAvatar(
        gender: person.gender,
        age: person.age,
        size: 38,
        seed: person.name.hashCode,
      ),
      onBack: () => _openDatingSheet(fromBond: fromBond),
      children: [
        Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: AppTheme.deepNight.withValues(alpha: 0.72),
            border: Border.all(color: Colors.white12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.t('FINANCIAL & ASSET PROFILE'),
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.accentCyan,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                AppStrings.t(
                  'Cash: ${_formatCash(person.netCash)}   •   Debt: ${person.debt > 0 ? '-${_formatCash(person.debt)}' : '\$0'}',
                ),
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: person.debt > person.netCash
                      ? AppTheme.exitCoral
                      : const Color(0xFF5CF2C7),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                AppStrings.t(
                  'Property: ${person.propertyName != null ? '${person.propertyName} (${_formatCash(person.propertyValue)})' : 'None (Renting)'}',
                ),
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.softWhite,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                AppStrings.t('GENETIC PROFILE'),
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.accentLavender,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 5),
              _buildGenePillsWrap(person.toParentGenes()),
              if (spouse != null) ...[
                const SizedBox(height: 6),
                Text(
                  AppStrings.t(
                    '⚠️ ADULTERY WARNING: Married to ${spouse.name}! 40% chance of getting caught → Divorce, 50/50 Money Split & Jail!',
                  ),
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.exitCoral,
                  ),
                ),
              ],
            ],
          ),
        ),
        _SheetActionTile(
          icon: Icons.person_add_alt_1_rounded,
          color: person.isSoulmate
              ? const Color(0xFFFFD166)
              : const Color(0xFFFF85C0),
          title: 'Add ${person.name} as a Friend (Meet & Chat)',
          costText: '\$200',
          effectText: person.isSoulmate
              ? '✨ Soulmate Spark! Joins Bonds as Friend — build Bond to 65%+ to date!'
              : 'Joins Bonds as Friend — build Bond to 65%+ to become your $partnerTitle!',
          subtitle: _cash < 200 ? 'Not enough cash (Need \$200)' : '',
          enabled: _cash >= 200,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            setState(() => _cash -= 200);

            final int chance =
                (compatibility + 15 + (_isActiveRoyal ? 8 : 0)).clamp(50, 96);
            if (_random.nextInt(100) < chance) {
              person.relation = 'Friend';
              person.bond = person.isSoulmate
                  ? (52 + _random.nextInt(12))
                  : (34 + _random.nextInt(22));
              setState(() => _family.add(person));
              _applyChanges(
                health: person.isSoulmate ? 4 : 2,
                stress: person.isSoulmate ? -10 : -5,
                title: person.isSoulmate
                    ? '✨ Met Your Soulmate: ${person.name}!'
                    : 'Added Friend: ${person.name}!',
                detail:
                    'You met ${person.name} for coffee and clicked! Added to Bonds as a Friend (Bond ${person.bond}% • Net Worth ${_formatCash(person.totalNetWorth)}). Build your Bond to 65%+ in Bonds to ask them out as your $partnerTitle!',
                accentColor: person.isSoulmate
                    ? const Color(0xFFFFD166)
                    : const Color(0xFFFF85C0),
              );
            } else {
              _applyChanges(
                stress: 4,
                title: '${person.name} Declined',
                detail:
                    '${person.name} politely declined to exchange contacts ($chance% chance). (+4 Stress)',
                accentColor: AppTheme.mutedText,
              );
            }
          },
        ),
      ],
    );
  }

  void _openNightclubSheet() {
    _playTap();
    const List<String> boyNames = [
      'Liam',
      'Noah',
      'Mateo',
      'Lucas',
      'Julian',
      'Adrian',
      'Dante',
      'Ren',
      'Kai',
      'Soren',
      'Devon',
      'Marco',
    ];
    const List<String> girlNames = [
      'Aria',
      'Luna',
      'Chloe',
      'Maya',
      'Elena',
      'Sora',
      'Naomi',
      'Camille',
      'Freya',
      'Valerie',
      'Hana',
      'Zoe',
    ];
    const List<String> surnames = [
      'Sterling',
      'Vance',
      'Moreau',
      'Takahashi',
      'Kestrel',
      'Bellamy',
      'Cruz',
      'Sato',
      'Thorne',
      'Halloway',
      'Mercer',
      'Reyes',
    ];
    const List<String> vibes = [
      'VIP Socialite',
      'Charismatic Dancer',
      'Indie Musician',
      'Mysterious Stranger',
      'Off-Duty Adventurer',
      'Wealthy Heir',
      'Street Artist',
      'Club DJ',
      'Fashion Model',
      'Night Owl Hacker',
    ];

    final Set<String> used = {};
    final List<({String name, CharacterGender gender, int age, String vibe, int chemistry})>
        crowd = [];
    for (int i = 0; i < 8; i++) {
      final CharacterGender g =
          i.isEven ? CharacterGender.girl : CharacterGender.boy;
      final List<String> pool = g == CharacterGender.girl ? girlNames : boyNames;
      String fullName =
          '${pool[_random.nextInt(pool.length)]} ${surnames[_random.nextInt(surnames.length)]}';
      while (!used.add(fullName)) {
        fullName =
            '${pool[_random.nextInt(pool.length)]} ${surnames[_random.nextInt(surnames.length)]}';
      }
      final int guestAge = (_age - 4 + _random.nextInt(12)).clamp(18, 45);
      final String vibe = vibes[_random.nextInt(vibes.length)];
      final int chemistry = 40 + _random.nextInt(45);
      crowd.add((
        name: fullName,
        gender: g,
        age: guestAge,
        vibe: vibe,
        chemistry: chemistry,
      ));
    }

    _showActionSheet(
      title: 'Neon Club & Lounge',
      subtitle:
          '${crowd.length} people on the dance floor • Tap anyone to chat, befriend, date, or hook up!',
      icon: Icons.nightlife_rounded,
      accentColor: const Color(0xFFFF6EC7),
      onBack: _openLifestyleCategorySheet,
      children: [
        _SheetActionTile(
          icon: Icons.refresh_rounded,
          color: AppTheme.accentCyan,
          title: 'Look Around for New People',
          subtitle: 'Refresh the club crowd to meet someone new',
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openNightclubSheet();
          },
        ),
        ...crowd.map((guest) {
          final bool alreadyKnown = _family.any((m) => m.name == guest.name);
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: AppTheme.deepNight.withValues(alpha: 0.68),
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  _playTap();
                  Navigator.of(context).pop();
                  _openClubGuestActions(
                    name: guest.name,
                    gender: guest.gender,
                    age: guest.age,
                    vibe: guest.vibe,
                    chemistry: guest.chemistry,
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFFF6EC7).withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    children: [
                      CharacterAvatar(
                        gender: guest.gender,
                        age: guest.age,
                        size: 44,
                        seed: guest.name.hashCode,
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
                                    guest.name,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.softWhite,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(6),
                                    color: const Color(0xFFFF6EC7)
                                        .withValues(alpha: 0.18),
                                  ),
                                  child: Text(
                                    guest.vibe,
                                    style: const TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFFFF6EC7),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Age ${guest.age} • ${guest.gender.label} • Chemistry ${guest.chemistry}%${alreadyKnown ? ' • In Bonds' : ''}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppTheme.mutedText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: AppTheme.mutedText,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  void _openClubGuestActions({
    required String name,
    required CharacterGender gender,
    required int age,
    required String vibe,
    required int chemistry,
  }) {
    final bool alreadyInBonds = _family.any((m) => m.name == name);
    final String partnerTitle =
        gender == CharacterGender.girl ? 'Girlfriend' : 'Boyfriend';

    _showActionSheet(
      title: name,
      subtitle: 'Age $age • $vibe • Chemistry: $chemistry%',
      icon: Icons.nightlife_rounded,
      accentColor: const Color(0xFFFF6EC7),
      leadingWidget: CharacterAvatar(
        gender: gender,
        age: age,
        size: 38,
        seed: name.hashCode,
      ),
      onBack: _openNightclubSheet,
      children: [
        _SheetActionTile(
          icon: Icons.local_bar_rounded,
          color: AppTheme.accentCyan,
          title: 'Buy a Drink & Flirt',
          costText: '\$180',
          effectText: '+18% Chemistry • +1 Skills • +1 Health',
          subtitle: _cash < 180 ? 'Not enough cash (Need \$180)' : '',
          enabled: _cash >= 180,
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            final int nextChem = (chemistry + 18).clamp(0, 100);
            _applyChanges(
              cash: -180,
              skills: 1,
              health: 1,
              title: 'Shared Drinks with $name',
              detail:
                  'You bought VIP drinks (\$180) at Neon Club and hit it off with $name ($vibe). Chemistry rose to $nextChem%!',
              accentColor: AppTheme.accentCyan,
            );
            _openClubGuestActions(
              name: name,
              gender: gender,
              age: age,
              vibe: vibe,
              chemistry: nextChem,
            );
          },
        ),
        _SheetActionTile(
          icon: Icons.person_add_alt_1_rounded,
          color: const Color(0xFF5CF2C7),
          title: alreadyInBonds ? 'Already in Your Bonds' : 'Become Friends',
          costText: '\$120',
          effectText: 'Add $name as a Friend in Bonds',
          subtitle: alreadyInBonds
              ? 'Open Bond to interact with $name anytime'
              : _cash < 120
                  ? 'Not enough cash (Need \$120)'
                  : '',
          enabled: !alreadyInBonds && _cash >= 120,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            final bool accepted = _random.nextInt(100) < (chemistry + 30);
            if (accepted) {
              final _FamilyMember friend = _FamilyMember(
                name: name,
                relation: 'Friend',
                gender: gender,
                age: age,
                bond: (chemistry - 5).clamp(35, 62),
              );
              _assignRandomFinances(friend);
              _assignRandomGenes(friend);
              setState(() => _family.add(friend));
              _applyChanges(
                cash: -120,
                health: 2,
                title: 'Made a New Friend: $name!',
                detail:
                    'You and $name ($vibe) exchanged numbers at the club and became Friends (Bond ${friend.bond}%)! Build your Bond to 65%+ in Bonds to ask them out!',
                accentColor: const Color(0xFF5CF2C7),
              );
            } else {
              _applyChanges(
                cash: -120,
                title: '$name Declined',
                detail:
                    '$name smiled politely but wasn\'t looking for new friends tonight. Try buying a drink first!',
                accentColor: AppTheme.mutedText,
              );
            }
          },
        ),
        _SheetActionTile(
          icon: Icons.whatshot_rounded,
          color: AppTheme.exitCoral,
          title: _currentSpouse != null
              ? 'Hook Up / Wild Night (Adultery Risk!)'
              : 'Hook Up / Wild Night',
          costText: '\$350${_currentSpouse != null ? ' • 55% Caught Risk!' : ''}',
          effectText: '+3 Health • +2 Mana • 35% Pregnancy Chance!',
          subtitle: _cash < 350 ? 'Not enough cash (Need \$350)' : '',
          enabled: _cash >= 350,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            if (_currentSpouse != null) {
              setState(() => _cash -= 350);
              final bool caught = _checkAndTriggerAdultery(
                loverName: name,
                caughtChancePercent: 55,
              );
              if (caught) return;
              setState(() => _cash += 350);
            }
            final bool agreed = _random.nextInt(100) < (chemistry + 18);
            if (!agreed) {
              _applyChanges(
                cash: -350,
                title: '$name Turned You Down',
                detail:
                    '$name wasn\'t in the mood tonight. Try flirting and raising Chemistry first!',
                accentColor: AppTheme.mutedText,
              );
              return;
            }
            final bool pregnant = _random.nextInt(100) < 35;
            _applyChanges(
              cash: -350,
              health: 3,
              powers: 2,
              title: pregnant
                  ? 'Surprise Pregnancy with $name!'
                  : 'Wild Night with $name',
              detail: pregnant
                  ? 'Your passionate night with $name led to a surprise pregnancy! A baby is on the way!'
                  : 'You and $name had an unforgettable night after leaving Neon Club. (+3 Health, +2 Mana)',
              accentColor:
                  pregnant ? const Color(0xFFFF85C0) : AppTheme.exitCoral,
            );
            if (pregnant) {
              final _FamilyMember partner = _family.firstWhere(
                (m) => m.name == name,
                orElse: () {
                  final _FamilyMember created = _FamilyMember(
                    name: name,
                    relation: partnerTitle,
                    gender: gender,
                    age: age,
                    bond: (chemistry + 10).clamp(55, 95),
                  );
                  _assignRandomFinances(created);
                  _assignRandomGenes(created);
                  setState(() => _family.add(created));
                  return created;
                },
              );
              _showNameBabyDialog(partner: partner);
            }
          },
        ),
      ],
    );
  }

  void _openCasinoSheet() {
    _playTap();
    final bool hasLuckTrait = const {
      'Phantom Luck',
      'Glitch in Reality',
    }.contains(_trait.name);

    Future<void> launchGame(CasinoGameType type) async {
      _playTap(ButtonSoundType.primary);
      Navigator.of(context).pop();
      final CasinoSessionResult? result =
          await showDialog<CasinoSessionResult>(
        context: context,
        barrierDismissible: false,
        builder: (_) => CasinoGameDialog(
          gameType: type,
          startingCash: _cash,
          hasLuckTrait: hasLuckTrait,
          onCashChanged: (int newCash) {
            if (!mounted) return;
            setState(() => _cash = newCash.clamp(0, 999999999));
          },
        ),
      );
      if (!mounted || result == null) return;
      setState(() => _cash = result.finalCash.clamp(0, 999999999));
      if (result.roundsPlayed > 0) {
        final int net = result.netDelta;
        if (net >= 500) {
          _syncAchievements(extraIds: const ['casino_big_win']);
        }
        final int casinoStress = net < 0
            ? (6 + (net.abs() ~/ 300)).clamp(6, 22)
            : (net > 0 ? -6 : 2);
        final int casinoHealth =
            net < 0 ? (casinoStress >= 14 ? -4 : -2) : 0;
        _applyChanges(
          wealth: net >= 5000 ? 2 : (net > 0 ? 1 : 0),
          health: casinoHealth,
          stress: casinoStress,
          title: net >= 0
              ? 'Casino Win: ${result.gameName}'
              : 'Casino Loss: ${result.gameName}',
          detail: net > 0
              ? 'Played ${result.roundsPlayed} round${result.roundsPlayed == 1 ? '' : 's'} of ${result.gameName} and walked away with +${_formatCash(net)} profit! (-6 Stress)'
              : net == 0
                  ? 'Played ${result.roundsPlayed} round${result.roundsPlayed == 1 ? '' : 's'} of ${result.gameName} and broke even. (+2 Stress)'
                  : 'Played ${result.roundsPlayed} round${result.roundsPlayed == 1 ? '' : 's'} of ${result.gameName} and lost ${_formatCash(net.abs())}. (+$casinoStress Stress, $casinoHealth Health from gambling stress!)',
          accentColor: net >= 0 ? const Color(0xFF5CF2C7) : AppTheme.exitCoral,
        );
      } else {
        _persistSave();
      }
    }

    _showActionSheet(
      title: 'Starlight Casino',
      subtitle: hasLuckTrait
          ? 'Balance: ${_formatCash(_cash)} • ${_trait.name} Luck Bonus Active!'
          : 'Balance: ${_formatCash(_cash)} • Minimum bet \$100 — Gamble wisely!',
      icon: Icons.casino_rounded,
      accentColor: const Color(0xFFFFD166),
      onBack: _openBetGamesCategorySheet,
      children: [
        _SheetActionTile(
          icon: Icons.casino_rounded,
          color: const Color(0xFFFFD166),
          title: 'Starlight Slot Machine',
          costText: '\$100 – \$10,000 per spin',
          effectText: 'Up to 20× Royal Crown Jackpot (👑×3)',
          subtitle: _cash < 100 ? 'Not enough cash (Need \$100)' : '',
          enabled: _cash >= 100,
          onTap: () => launchGame(CasinoGameType.slots),
        ),
        _SheetActionTile(
          icon: Icons.style_rounded,
          color: const Color(0xFF5CF2C7),
          title: 'Blackjack 21',
          costText: '\$100 – \$10,000 per hand',
          effectText: 'Hit, Stand & Double Down • 2.5× Natural Blackjack',
          subtitle: _cash < 100 ? 'Not enough cash (Need \$100)' : '',
          enabled: _cash >= 100,
          onTap: () => launchGame(CasinoGameType.blackjack),
        ),
        _SheetActionTile(
          icon: Icons.donut_large_rounded,
          color: AppTheme.exitCoral,
          title: 'Neon Roulette',
          costText: '\$100 – \$10,000 per spin',
          effectText: 'Red/Black/Even/Odd (2×) • Green 0 Jackpot (14×)',
          subtitle: _cash < 100 ? 'Not enough cash (Need \$100)' : '',
          enabled: _cash >= 100,
          onTap: () => launchGame(CasinoGameType.roulette),
        ),
        _SheetActionTile(
          icon: Icons.grid_view_rounded,
          color: AppTheme.accentCyan,
          title: 'High-Low Dice',
          costText: '\$100 – \$10,000 per roll',
          effectText: 'Low 2–6 (2×) • High 8–12 (2×) • Lucky 7 (5×)',
          subtitle: _cash < 100 ? 'Not enough cash (Need \$100)' : '',
          enabled: _cash >= 100,
          onTap: () => launchGame(CasinoGameType.highLowDice),
        ),
      ],
    );
  }

  void _confirmSurrenderDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.midnightIndigo,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: AppTheme.exitCoral.withValues(alpha: 0.6)),
          ),
          title: Row(
            children: [
              const Icon(Icons.flag_rounded, color: AppTheme.exitCoral),
              const SizedBox(width: 8),
              Text(
                AppStrings.t('Surrender?'),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppTheme.softWhite,
                ),
              ),
            ],
          ),
          content: Text(
            AppStrings.t(
              'Are you sure you want to surrender and end ${widget.destiny.fullName}\'s life at Age $_age?',
            ),
            style: const TextStyle(color: AppTheme.mutedText, height: 1.45),
          ),
          actions: [
            TextButton(
              onPressed: () {
                _playTap();
                Navigator.of(dialogContext).pop();
              },
              child: Text(
                AppStrings.t('Cancel'),
                style: const TextStyle(color: AppTheme.mutedText),
              ),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.exitCoral,
                foregroundColor: AppTheme.deepNight,
              ),
              onPressed: () {
                _playTap(ButtonSoundType.danger);
                Navigator.of(dialogContext).pop();
                unawaited(SaveService.instance.clearSave());
                _showGameOverDialog(surrendered: true);
              },
              child: Text(AppStrings.t('Yes, Surrender')),
            ),
          ],
        );
      },
    );
  }

  _InventoryItem _startingLandForOrigin(String id) {
    return switch (id) {
      'royalty' => _InventoryItem(
          id: 'land_royal_castle',
          name: 'Royal Family Castle',
          description:
              'Ancestral Kingdom Seat • Cannot be sold by the Royal Family',
          category: 'Land',
          iconKey: 'castle',
          sellValue: 250000,
          consumable: false,
          sellable: false,
        ),
      'hacker' => _InventoryItem(
          id: 'land_neon_loft',
          name: 'Neon Loft Apartment',
          description: 'Your family home in the tech district',
          category: 'Land',
          iconKey: 'house',
          sellValue: 45000,
          consumable: false,
        ),
      'alien' => _InventoryItem(
          id: 'land_starlight_cabin',
          name: 'Secluded Starlight Cabin',
          description: 'Hidden home far from curious eyes',
          category: 'Land',
          iconKey: 'house',
          sellValue: 35000,
          consumable: false,
        ),
      'priest' => _InventoryItem(
          id: 'land_parish_cottage',
          name: 'Quiet Parish Cottage',
          description: 'Peaceful home beside the sanctuary',
          category: 'Land',
          iconKey: 'house',
          sellValue: 25000,
          consumable: false,
        ),
      _ => _InventoryItem(
          id: 'land_shanty_house',
          name: 'Worn Family House',
          description: 'Humble roof over your family\'s head',
          category: 'Land',
          iconKey: 'house',
          sellValue: 5000,
          consumable: false,
        ),
    };
  }

  void _openInventorySheet({bool fromActivities = false}) {
    _playTap();
    final int landCount = _inventory
        .where((i) => i.category == 'Land')
        .fold<int>(0, (s, i) => s + i.quantity);
    final int vehicleCount = _inventory
        .where((i) => i.category == 'Vehicle')
        .fold<int>(0, (s, i) => s + i.quantity);
    final int gearCount = kArmoryEquipment
        .where((e) => _ownedEquipmentIds.contains(e.id))
        .length;
    final int grimoireCount = kGrimoireStoreSkills
        .where((s) => _ownedSkillIds.contains(s.id))
        .length;
    final int goodsCount = _inventory
        .where((i) => i.category != 'Land' && i.category != 'Vehicle')
        .fold<int>(0, (s, i) => s + i.quantity);

    _showActionSheet(
      title: 'Inventory ($_totalInventoryCount)',
      subtitle: 'Choose a category to view, equip, race, or sell your assets.',
      icon: Icons.inventory_2_rounded,
      accentColor: AppTheme.accentCyan,
      onBack: fromActivities ? _openGearMarketCategorySheet : null,
      children: [
        _SheetActionTile(
          icon: Icons.home_work_rounded,
          color: const Color(0xFF5CF2C7),
          title: 'Land & Properties ($landCount)',
          subtitle: landCount == 0
              ? 'No land owned yet — tap to visit Real Estate & Houses'
              : 'View or sell your Houses, Villas, Castles & Estates',
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openInventoryCategorySheet(
              categoryKey: 'land',
              fromActivities: fromActivities,
            );
          },
        ),
        _SheetActionTile(
          icon: Icons.directions_car_rounded,
          color: AppTheme.accentCyan,
          title: 'Vehicles & Transport ($vehicleCount)',
          subtitle: vehicleCount == 0
              ? 'No vehicles owned yet — tap to visit Dealership & Transport'
              : 'Race or sell your Cars, Motorcycles, Boats, Yachts, Helicopters & Jets',
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openInventoryCategorySheet(
              categoryKey: 'vehicles',
              fromActivities: fromActivities,
            );
          },
        ),
        _SheetActionTile(
          icon: Icons.gavel_rounded,
          color: const Color(0xFFFFD166),
          title: 'Weapons, Armor & Relics ($gearCount)',
          subtitle: gearCount == 0
              ? 'No combat gear yet — tap to visit Grimoire & Armory Store'
              : 'Equip, unequip, or sell your Weapons, Armor & Relics',
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openInventoryCategorySheet(
              categoryKey: 'gear',
              fromActivities: fromActivities,
            );
          },
        ),
        _SheetActionTile(
          icon: Icons.auto_stories_rounded,
          color: AppTheme.accentLavender,
          title: 'Grimoire Skill Books ($grimoireCount)',
          subtitle: grimoireCount == 0
              ? 'No Grimoires owned yet — tap to visit Grimoire & Armory Store'
              : 'Manage or sell your learned Grimoire fighting spells',
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openInventoryCategorySheet(
              categoryKey: 'grimoires',
              fromActivities: fromActivities,
            );
          },
        ),
        _SheetActionTile(
          icon: Icons.diamond_rounded,
          color: const Color(0xFFFF9F68),
          title: 'Items & Loot ($goodsCount)',
          subtitle: goodsCount == 0
              ? 'Bag is empty — tap to visit Normal Store'
              : 'Use or sell Store items, Black Market relics, Stolen goods & Dungeon Cores',
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openInventoryCategorySheet(
              categoryKey: 'goods',
              fromActivities: fromActivities,
            );
          },
        ),
      ],
    );
  }

  void _openInventoryCategorySheet({
    required String categoryKey,
    required bool fromActivities,
  }) {
    if (categoryKey == 'land') {
      final List<_InventoryItem> lands =
          _inventory.where((i) => i.category == 'Land').toList();
      _showActionSheet(
        title: 'Land & Properties (${lands.fold<int>(0, (s, i) => s + i.quantity)})',
        subtitle: 'Tap any property to inspect or sell it.',
        icon: Icons.home_work_rounded,
        accentColor: const Color(0xFF5CF2C7),
        onBack: () => _openInventorySheet(fromActivities: fromActivities),
        children: lands.isEmpty
            ? [
                _SheetActionTile(
                  icon: Icons.home_work_rounded,
                  color: const Color(0xFF5CF2C7),
                  title: 'No Land Owned — Visit Real Estate & Houses',
                  subtitle: _age < 18
                      ? 'Buying houses unlocks at Age 18'
                      : 'Tap to browse Apartments, Houses, Villas & Mansions',
                  enabled: _age >= 18,
                  lockLabel: _age < 18 ? 'Age 18+' : null,
                  onTap: () {
                    _playTap(ButtonSoundType.primary);
                    Navigator.of(context).pop();
                    _openRealEstateSheet();
                  },
                ),
              ]
            : lands.map((item) {
                return _SheetActionTile(
                  icon: item.icon,
                  color: item.sellable
                      ? const Color(0xFF5CF2C7)
                      : const Color(0xFFFFD166),
                  title: item.quantity > 1
                      ? '${item.name} x${item.quantity}'
                      : item.name,
                  subtitle: item.sellable
                      ? '${item.description}  •  Value: ${_formatCash(item.sellValue)}'
                      : '${item.description}  •  Value: ${_formatCash(item.sellValue)} (Unsellable)',
                  onTap: () {
                    _playTap();
                    Navigator.of(context).pop();
                    _openInventoryItemActions(
                      item,
                      fromActivities: fromActivities,
                    );
                  },
                );
              }).toList(),
      );
      return;
    }

    if (categoryKey == 'vehicles') {
      final List<_InventoryItem> vehicles =
          _inventory.where((i) => i.category == 'Vehicle').toList();
      _showActionSheet(
        title:
            'Vehicles & Transport (${vehicles.fold<int>(0, (s, i) => s + i.quantity)})',
        subtitle: 'Tap any vehicle to Race it in Grand Prix or Sell it.',
        icon: Icons.directions_car_rounded,
        accentColor: AppTheme.accentCyan,
        onBack: () => _openInventorySheet(fromActivities: fromActivities),
        children: vehicles.isEmpty
            ? [
                _SheetActionTile(
                  icon: Icons.directions_car_rounded,
                  color: AppTheme.accentCyan,
                  title: 'No Vehicles Owned — Visit Dealership & Transport',
                  subtitle: _age < 16
                      ? 'Unlocks at Age 16 (or steal from a Neighbor\'s Garage at Age 14+!)'
                      : 'Tap to browse Cars, Motorcycles, Boats, Yachts, Helicopters & Jets',
                  enabled: _age >= 16,
                  lockLabel: _age < 16 ? 'Age 16+' : null,
                  onTap: () {
                    _playTap(ButtonSoundType.primary);
                    Navigator.of(context).pop();
                    _openTransportSheet();
                  },
                ),
              ]
            : vehicles.map((item) {
                final int maxLife = item.maxLifespanYears ??
                    _defaultVehicleLifespan(item.name, item.iconKey);
                final int curLife =
                    (item.lifespanYears ?? maxLife).clamp(1, maxLife);
                return _SheetActionTile(
                  icon: item.icon,
                  color: curLife <= 3 ? AppTheme.exitCoral : AppTheme.accentCyan,
                  title: item.quantity > 1
                      ? '${item.name} x${item.quantity}  •  $curLife/$maxLife yrs'
                      : '${item.name}  •  $curLife/$maxLife yrs',
                  subtitle:
                      '${item.description}  •  Value: ${_formatCash(item.sellValue)}${curLife <= 3 ? ' • ⚠️ Needs Repair!' : ''}',
                  onTap: () {
                    _playTap();
                    Navigator.of(context).pop();
                    _openInventoryItemActions(
                      item,
                      fromActivities: fromActivities,
                    );
                  },
                );
              }).toList(),
      );
      return;
    }

    if (categoryKey == 'gear') {
      final List<EquipmentItem> ownedGear = kArmoryEquipment
          .where((e) => _ownedEquipmentIds.contains(e.id))
          .toList();
      _showActionSheet(
        title: 'Weapons, Armor & Relics (${ownedGear.length})',
        subtitle: 'Tap any gear piece to Equip, Unequip, or Sell for 65% value.',
        icon: Icons.gavel_rounded,
        accentColor: const Color(0xFFFFD166),
        onBack: () => _openInventorySheet(fromActivities: fromActivities),
        children: ownedGear.isEmpty
            ? [
                _SheetActionTile(
                  icon: Icons.storefront_rounded,
                  color: AppTheme.accentLavender,
                  title: 'No Weapons, Armor or Relics — Visit Armory Store',
                  subtitle: _age < 10
                      ? 'Unlocks at Age 10 — buy or loot Dungeon equipment!'
                      : 'Tap to browse Grimoire & Armory Store • ${_formatCash(_cash)}',
                  enabled: _age >= 10,
                  lockLabel: _age < 10 ? 'Age 10+' : null,
                  onTap: () {
                    _playTap(ButtonSoundType.primary);
                    Navigator.of(context).pop();
                    _openGrimoireArmorySheet();
                  },
                ),
              ]
            : ownedGear.map((eq) {
                final bool isEquipped = eq.id == _equippedWeaponId ||
                    eq.id == _equippedArmorId ||
                    eq.id == _equippedRelicId;
                final int sellPrice = (eq.price * 0.65).round();
                return _SheetActionTile(
                  icon: eq.slot.icon,
                  color: eq.color,
                  title: isEquipped
                      ? '${eq.name}  [${eq.rarityLabel} • EQUIPPED]'
                      : '${eq.name}  [${eq.rarityLabel}]',
                  subtitle:
                      '${eq.slot.label} • ${eq.statsSummary}  •  Sell: ${_formatCash(sellPrice)}',
                  onTap: () {
                    _playTap();
                    Navigator.of(context).pop();
                    _openOwnedEquipmentInventoryActions(
                      eq,
                      fromActivities: fromActivities,
                    );
                  },
                );
              }).toList(),
      );
      return;
    }

    if (categoryKey == 'grimoires') {
      final List<CombatSkill> ownedGrimoires = kGrimoireStoreSkills
          .where((s) => _ownedSkillIds.contains(s.id))
          .toList();
      _showActionSheet(
        title: 'Grimoire Skill Books (${ownedGrimoires.length})',
        subtitle: 'Tap any Grimoire spell to manage in Loadout or Sell for 65% value.',
        icon: Icons.auto_stories_rounded,
        accentColor: AppTheme.accentLavender,
        onBack: () => _openInventorySheet(fromActivities: fromActivities),
        children: ownedGrimoires.isEmpty
            ? [
                _SheetActionTile(
                  icon: Icons.auto_stories_rounded,
                  color: AppTheme.accentLavender,
                  title: 'No Grimoires Owned — Visit Grimoire & Armory Store',
                  subtitle: _age < 10
                      ? 'Unlocks at Age 10 — buy or loot Grimoire spells in Dungeons!'
                      : 'Tap to browse Grimoire & Armory Store • ${_formatCash(_cash)}',
                  enabled: _age >= 10,
                  lockLabel: _age < 10 ? 'Age 10+' : null,
                  onTap: () {
                    _playTap(ButtonSoundType.primary);
                    Navigator.of(context).pop();
                    _openGrimoireArmorySheet();
                  },
                ),
              ]
            : ownedGrimoires.map((skill) {
                final bool isEquipped = _equippedSkillIds.contains(skill.id);
                final int sellPrice = (skill.price * 0.65).round();
                return _SheetActionTile(
                  icon: Icons.auto_stories_rounded,
                  color: skill.element.color,
                  title: isEquipped
                      ? '${skill.name}  [GRIMOIRE • EQUIPPED]'
                      : '${skill.name}  [${skill.rarityLabel} GRIMOIRE]',
                  subtitle:
                      '${skill.element.label} • ${skill.manaCost} MP • PWR ${skill.power}  •  Sell: ${_formatCash(sellPrice)}',
                  onTap: () {
                    _playTap();
                    Navigator.of(context).pop();
                    _openOwnedGrimoireInventoryActions(
                      skill,
                      fromActivities: fromActivities,
                    );
                  },
                );
              }).toList(),
      );
      return;
    }

    // Default: 'goods' (Items & Loot)
    final List<_InventoryItem> goods = _inventory
        .where((i) => i.category != 'Land' && i.category != 'Vehicle')
        .toList();
    _showActionSheet(
      title: 'Items & Loot (${goods.fold<int>(0, (s, i) => s + i.quantity)})',
      subtitle: 'Tap any item to Use or Sell it.',
      icon: Icons.diamond_rounded,
      accentColor: const Color(0xFFFF9F68),
      onBack: () => _openInventorySheet(fromActivities: fromActivities),
      children: goods.isEmpty
          ? [
              _SheetActionTile(
                icon: Icons.storefront_rounded,
                color: const Color(0xFFFFD166),
                title: 'Bag is Empty — Visit Normal Store',
                subtitle:
                    'Tap to go straight to the Store, or raid Dungeons & Neighbors for loot!',
                onTap: () {
                  _playTap(ButtonSoundType.primary);
                  Navigator.of(context).pop();
                  _openStoreSheet();
                },
              ),
            ]
          : goods.map((item) {
              return _SheetActionTile(
                icon: item.icon,
                color: item.categoryColor,
                title: item.quantity > 1
                    ? '${item.name} x${item.quantity}  •  [${item.category}]'
                    : '${item.name}  •  [${item.category}]',
                subtitle:
                    '${item.description}  •  Sell: ${_formatCash(item.sellValue)}',
                onTap: () {
                  _playTap();
                  Navigator.of(context).pop();
                  _openInventoryItemActions(
                    item,
                    fromActivities: fromActivities,
                  );
                },
              );
            }).toList(),
    );
  }

  void _openOwnedEquipmentInventoryActions(
    EquipmentItem eq, {
    required bool fromActivities,
  }) {
    final bool isEquipped = eq.id == _equippedWeaponId ||
        eq.id == _equippedArmorId ||
        eq.id == _equippedRelicId;
    final int sellPrice = (eq.price * 0.65).round();

    _showActionSheet(
      title: '${eq.name} [${eq.rarityLabel}]',
      subtitle:
          '${eq.slot.label} • ${eq.statsSummary}${isEquipped ? ' • Currently Equipped' : ''}',
      icon: eq.slot.icon,
      accentColor: eq.color,
      onBack: () => _openInventoryCategorySheet(
        categoryKey: 'gear',
        fromActivities: fromActivities,
      ),
      children: [
        _SheetActionTile(
          icon: isEquipped
              ? Icons.remove_circle_outline_rounded
              : Icons.check_circle_rounded,
          color: isEquipped ? AppTheme.exitCoral : const Color(0xFF5CF2C7),
          title: isEquipped ? 'Unequip ${eq.name}' : 'Equip ${eq.name}',
          subtitle: isEquipped
              ? 'Remove from your ${eq.slot.label} slot (adjusts max stat caps)'
              : 'Wear in your ${eq.slot.label} slot (${eq.statsSummary})',
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            setState(() {
              final int oldHp = _maxHealthCap;
              final int oldMp = _maxPowersCap;
              final int oldSk = _maxSkillsCap;
              final int oldIn = _maxIntelligenceCap;
              if (eq.slot == EquipmentSlot.weapon) {
                _equippedWeaponId = isEquipped ? null : eq.id;
              } else if (eq.slot == EquipmentSlot.armor) {
                _equippedArmorId = isEquipped ? null : eq.id;
              } else if (eq.slot == EquipmentSlot.relic) {
                _equippedRelicId = isEquipped ? null : eq.id;
              }
              _syncEquipmentStatChange(
                oldMaxHp: oldHp,
                oldMaxMp: oldMp,
                oldMaxSkills: oldSk,
                oldMaxInt: oldIn,
              );
            });
            _persistSave();
            _openInventoryCategorySheet(
              categoryKey: 'gear',
              fromActivities: fromActivities,
            );
          },
        ),
        _SheetActionTile(
          icon: Icons.sell_rounded,
          color: const Color(0xFFFFD166),
          title: 'Sell ${eq.name}  •  +${_formatCash(sellPrice)}',
          costText: isEquipped ? 'Auto-unequips & sells item' : 'Removes from Inventory',
          effectText: '+${_formatCash(sellPrice)} Cash (65% Market Value)',
          subtitle: '',
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            setState(() {
              final int oldHp = _maxHealthCap;
              final int oldMp = _maxPowersCap;
              final int oldSk = _maxSkillsCap;
              final int oldIn = _maxIntelligenceCap;
              _ownedEquipmentIds.remove(eq.id);
              _unequipEquipmentEverywhere(eq.id);
              _syncEquipmentStatChange(
                oldMaxHp: oldHp,
                oldMaxMp: oldMp,
                oldMaxSkills: oldSk,
                oldMaxInt: oldIn,
              );
            });
            _applyChanges(
              cash: sellPrice,
              title: 'Sold ${eq.name}',
              detail:
                  'Sold your ${eq.rarityLabel} ${eq.slot.label} (${eq.name}) for ${_formatCash(sellPrice)}!',
              accentColor: const Color(0xFFFFD166),
            );
          },
        ),
      ],
    );
  }

  void _openOwnedGrimoireInventoryActions(
    CombatSkill skill, {
    required bool fromActivities,
  }) {
    final bool isEquipped = _equippedSkillIds.contains(skill.id);
    final int sellPrice = (skill.price * 0.65).round();

    _showActionSheet(
      title: '${skill.name} [${skill.rarityLabel} Grimoire]',
      subtitle:
          '${skill.element.label} • ${skill.manaCost} MP • PWR ${skill.power} • ${skill.description}',
      icon: Icons.auto_stories_rounded,
      accentColor: skill.element.color,
      onBack: () => _openInventoryCategorySheet(
        categoryKey: 'grimoires',
        fromActivities: fromActivities,
      ),
      children: [
        _SheetActionTile(
          icon: Icons.military_tech_rounded,
          color: const Color(0xFF5CF2C7),
          title: isEquipped
              ? 'Manage in Skill Set Loadout (Equipped)'
              : 'Equip in Skill Set Loadout',
          subtitle: 'Open Skill Set & Equipment Loadout to assign this Grimoire spell',
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openLoadoutSheet();
          },
        ),
        _SheetActionTile(
          icon: Icons.sell_rounded,
          color: const Color(0xFFFFD166),
          title: 'Sell Grimoire: ${skill.name}  •  +${_formatCash(sellPrice)}',
          costText: isEquipped
              ? 'Removes from Skill Set & sells Grimoire'
              : 'Removes Grimoire from Inventory',
          effectText: '+${_formatCash(sellPrice)} Cash (65% Market Value)',
          subtitle: '',
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            setState(() {
              _ownedSkillIds.remove(skill.id);
              _equippedSkillIds.remove(skill.id);
              for (final list in _allySkillsMap.values) {
                list.remove(skill.id);
              }
              if (_equippedSkillIds.isEmpty) {
                _equippedSkillIds =
                    defaultSkillsForOrigin(_origin.id).map((s) => s.id).toList();
              }
            });
            _applyChanges(
              cash: sellPrice,
              title: 'Sold Grimoire: ${skill.name}',
              detail:
                  'Sold your ${skill.rarityLabel} Grimoire Skill Book (${skill.name}) for ${_formatCash(sellPrice)}!',
              accentColor: const Color(0xFFFFD166),
            );
          },
        ),
      ],
    );
  }

  void _openInventoryItemActions(
    _InventoryItem item, {
    required bool fromActivities,
  }) {
    final bool isLandAndYoung = item.category == 'Land' && _age < 18;
    final bool canSell = item.sellable && !isLandAndYoung;

    _showActionSheet(
      title: '${item.name} (x${item.quantity})',
      subtitle: '${item.category} • ${item.description}',
      icon: item.icon,
      accentColor: item.categoryColor,
      onBack: () => _openInventoryCategorySheet(
        categoryKey: item.category == 'Land'
            ? 'land'
            : item.category == 'Vehicle'
                ? 'vehicles'
                : 'goods',
        fromActivities: fromActivities,
      ),
      children: [
        if (item.category == 'Vehicle' && _age >= 16)
          _SheetActionTile(
            icon: Icons.sports_score_rounded,
            color: const Color(0xFFFFD166),
            title:
                '🏁 Race ${item.name} (${_raceDomainForVehicle(item).shortLabel} Circuits)',
            costText:
                'From ${_formatCash(_raceEntryFee(_raceDomainForVehicle(item)))} • 1 Action',
            effectText:
                'SPD ${_speedRatingForVehicle(item)} • 2 Circuits • Rookie → Extreme (Up to 3.6× Prize!)',
            subtitle: _actionsLeftThisYear <= 0
                ? 'No actions left this year — tap + Age'
                : 'Choose Sprint or Endurance circuit & Difficulty!',
            enabled: _actionsLeftThisYear > 0,
            onTap: () {
              _playTap(ButtonSoundType.primary);
              Navigator.of(context).pop();
              final RaceDomain dom = _raceDomainForVehicle(item);
              _openRaceEventPicker(
                domain: dom,
                vehicles: [item],
                fromTransport: false,
                preselectedVehicle: item,
              );
            },
          ),
        if (item.category == 'Vehicle') ...[
          Builder(
            builder: (_) {
              final int maxLife = item.maxLifespanYears ??
                  _defaultVehicleLifespan(item.name, item.iconKey);
              final int curLife =
                  (item.lifespanYears ?? maxLife).clamp(1, maxLife);
              final int repairCost = _vehicleRepairCost(item);
              final bool needsRepair = curLife < maxLife;
              return _SheetActionTile(
                icon: Icons.build_rounded,
                color: curLife <= 3
                    ? AppTheme.exitCoral
                    : needsRepair
                        ? const Color(0xFF5CF2C7)
                        : AppTheme.mutedText,
                title: needsRepair
                    ? 'Mechanic Overhaul & Repair ($curLife/$maxLife yrs)'
                    : 'Vehicle Condition: Mint ($curLife/$maxLife yrs)',
                costText: needsRepair ? _formatCash(repairCost) : 'Full Lifespan',
                effectText: needsRepair
                    ? 'Restores ${item.name} back to full $maxLife/$maxLife yrs lifespan!'
                    : 'No maintenance needed right now',
                subtitle: needsRepair && _cash < repairCost
                    ? 'Not enough cash for overhaul'
                    : '',
                enabled: needsRepair && _cash >= repairCost,
                onTap: () {
                  _playTap(ButtonSoundType.primary);
                  Navigator.of(context).pop();
                  setState(() {
                    item.maxLifespanYears = maxLife;
                    item.lifespanYears = maxLife;
                  });
                  _applyChanges(
                    cash: -repairCost,
                    title: 'Overhauled ${item.name}',
                    detail:
                        'Paid ${_formatCash(repairCost)} for a full mechanic overhaul on your ${item.name} — Lifespan restored to $maxLife/$maxLife yrs!',
                    accentColor: const Color(0xFF5CF2C7),
                  );
                },
              );
            },
          ),
        ],
        if (item.consumable)
          _SheetActionTile(
            icon: Icons.auto_awesome_rounded,
            color: const Color(0xFF5CF2C7),
            title: 'Use ${item.name}',
            subtitle: 'Apply effect: ${item.description}',
            onTap: () {
              _playTap(ButtonSoundType.primary);
              Navigator.of(context).pop();
              setState(() => _removeOneInventoryItem(item));
              _applyChanges(
                health: item.healthDelta,
                intelligence: item.intelligenceDelta,
                wealth: item.wealthDelta,
                skills: item.skillsDelta,
                powers: item.powersDelta,
                title: 'Used ${item.name}',
                detail: 'Used ${item.name} from Inventory. (${item.description})',
                accentColor: const Color(0xFF5CF2C7),
              );
            },
          ),
        _SheetActionTile(
          icon: item.sellable ? Icons.sell_rounded : Icons.lock_rounded,
          color: canSell ? const Color(0xFFFFD166) : AppTheme.mutedText,
          title: item.sellable
              ? 'Sell for ${_formatCash(item.sellValue)}'
              : 'Cannot Sell Royal Kingdom',
          subtitle: !item.sellable
              ? 'A royal family cannot sell their own home castle — conquer enemy kingdoms in Chess War to sell theirs!'
              : isLandAndYoung
                  ? 'Must be Age 18+ to sell real estate & land'
                  : 'Convert 1x ${item.name} into cash',
          enabled: canSell,
          lockLabel: !item.sellable
              ? 'Royal Seat'
              : isLandAndYoung
                  ? 'Age 18+'
                  : null,
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            setState(() => _removeOneInventoryItem(item));
            _applyChanges(
              cash: item.sellValue,
              title: 'Sold ${item.name}',
              detail:
                  'Sold 1x ${item.name} (${item.category}) for ${_formatCash(item.sellValue)}.',
              accentColor: const Color(0xFFFFD166),
            );
          },
        ),
      ],
    );
  }

  _InventoryItem _dungeonLootForRank(
    String rank, {
    String rarity = 'COMMON',
    int? overrideValue,
  }) {
    final int val = overrideValue ??
        switch (rank) {
          'SSS-Rank' => 240000,
          'SS-Rank' => 165000,
          'S-Rank' => 110000,
          'A-Rank' => 68000,
          'B-Rank' => 38000,
          'C-Rank' => 20000,
          'D-Rank' => 9500,
          'E-Rank' => 4200,
          _ => 1800,
        };
    final List<String> lootPool = switch (rank) {
      'SSS-Rank' => const [
          'Monarch\'s Sovereign Core',
          'Eternal Singularity Crown',
          'World-Tree Celestial Heart',
        ],
      'SS-Rank' => const [
          'Eclipse Leviathan Fang',
          'Astral Titan Tear',
          'Void Sovereign Sigil',
        ],
      'S-Rank' => const [
          'Void Dragon Scale',
          'Abyssal Starlight Crystal',
          'Archdemon Chaos Horn',
        ],
      'A-Rank' => const [
          'Obsidian Wyrm Heart',
          'A-Rank Bloodstone Relic',
          'Phantom Valkyrie Plume',
        ],
      'B-Rank' => const [
          'Crimson Spire Ruby',
          'B-Rank Bloodstone Relic',
          'Elder Drake Claw',
        ],
      'C-Rank' => const [
          'Lich Phylactery Shard',
          'C-Rank Phantom Shard',
          'Cursed Soul Opal',
        ],
      'D-Rank' => const [
          'Goblin King Gold Idol',
          'D-Rank Phantom Shard',
          'Runed Iron Crest',
        ],
      'E-Rank' => const [
          'Crypt Shadow Pearl',
          'E-Rank Monster Core',
          'Spectral Bone Amulet',
        ],
      _ => const [
          'Ancient Slime Pearl',
          'F-Rank Monster Core',
          'Glowing Cave Amber',
        ],
    };
    final String baseName = lootPool[_random.nextInt(lootPool.length)];
    final String slug = baseName.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
    final int manaBonus = switch (rank) {
      'SSS-Rank' => 30,
      'SS-Rank' => 22,
      'S-Rank' => 15,
      'A-Rank' || 'B-Rank' => 10,
      'C-Rank' || 'D-Rank' => 6,
      _ => 4,
    };
    final int hpBonus = rank == 'SSS-Rank'
        ? 12
        : rank == 'SS-Rank'
            ? 8
            : rank == 'S-Rank'
                ? 5
                : 0;
    final int skillBonus = rank == 'SSS-Rank'
        ? 8
        : (rank == 'A-Rank' || rank == 'B-Rank')
            ? 5
            : 3;

    return _InventoryItem(
      id: 'loot_${rank.toLowerCase()}_${rarity.toLowerCase()}_$slug',
      name: '[$rarity] $baseName',
      description:
          '$rarity Dungeon Relic • +$manaBonus Mana • +$skillBonus Skills${hpBonus > 0 ? ' • +$hpBonus Health' : ''}',
      category: 'Dungeon',
      iconKey: rank == 'SSS-Rank' ? 'wand' : 'loot',
      sellValue: val,
      consumable: true,
      healthDelta: hpBonus,
      skillsDelta: skillBonus,
      powersDelta: manaBonus,
    );
  }

  bool _isCrownedFamilyRelation(String relation) {
    return relation == 'Father' ||
        relation == 'Mother' ||
        relation == 'Royal Wife' ||
        relation == 'Royal Husband' ||
        relation == 'Prince' ||
        relation == 'Princess';
  }

  bool _isRomanticPartnerRelation(String relation) {
    return relation == 'Royal Wife' ||
        relation == 'Royal Husband' ||
        relation == 'Wife' ||
        relation == 'Husband' ||
        relation == 'Girlfriend' ||
        relation == 'Boyfriend' ||
        relation == 'Concubine';
  }

  int _bondPriority(_FamilyMember m) {
    if (!m.isAlive) return 99;
    return switch (m.relation) {
      'Royal Wife' || 'Royal Husband' || 'Wife' || 'Husband' => 0,
      'Prince' || 'Princess' || 'Son' || 'Daughter' => 1,
      'Concubine' || 'Girlfriend' || 'Boyfriend' => 2,
      'Father' || 'Mother' => 3,
      'Brother' || 'Sister' => 4,
      'Friend' => 6,
      _ => 5,
    };
  }

  bool _isChildRelation(String relation) {
    return relation == 'Prince' ||
        relation == 'Princess' ||
        relation == 'Son' ||
        relation == 'Daughter';
  }

  void _openBondSheet() {
    _playTap();
    final int livingFamilyCount = _family.where((m) => m.isAlive).length;
    final int livingSchoolCount = _schoolPeople.where((p) => p.isAlive).length;
    final int livingWorkCount = _workPeople.where((p) => p.isAlive).length;
    final int livingNeighborCount = _neighbors.where((n) => n.isAlive).length;
    final int deceasedCount = _family.where((m) => !m.isAlive).length +
        _schoolPeople.where((p) => !p.isAlive).length +
        _workPeople.where((p) => !p.isAlive).length +
        _neighbors.where((n) => !n.isAlive).length;
    final List<String> partyNames = _isActiveRoyal
        ? const ['Royal Captain', 'Court Battle Mage']
        : _guildParty;

    _showActionSheet(
      title: 'Bonds • Family ($livingFamilyCount)',
      subtitle: 'Choose a group to view & interact with people in your life.',
      icon: Icons.favorite_rounded,
      accentColor: AppTheme.exitCoral,
      children: [
        _SheetActionTile(
          icon: Icons.favorite_rounded,
          color: AppTheme.exitCoral,
          title: 'Family & Friends ($livingFamilyCount)',
          subtitle:
              'Spouse, Children, Parents, Siblings, Partners & Friends',
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openFamilyBondsCategorySheet();
          },
        ),
        _SheetActionTile(
          icon: _currentAcademy?.icon ?? Icons.school_rounded,
          color: _isCurrentlyEnrolledInSchool
              ? (_currentAcademy?.accentColor ?? AppTheme.accentCyan)
              : AppTheme.mutedText,
          title: !_isCurrentlyEnrolledInSchool
              ? (_hasGraduatedHighSchool
                  ? 'School Bonds (Graduated — Empty)'
                  : 'School Bonds (Unlocks at Age 5)')
              : 'School Bonds ($livingSchoolCount)',
          subtitle: !_isCurrentlyEnrolledInSchool
              ? (_hasGraduatedHighSchool
                  ? 'Finished High School — enroll in a Final Academy in School to meet new Academy Bonds'
                  : 'Not enrolled in school yet (starts at Age 5)')
              : '${_currentAcademy?.name ?? 'School'} • Principal, Teachers & Classmates',
          enabled: _isCurrentlyEnrolledInSchool && livingSchoolCount > 0,
          lockLabel: !_isCurrentlyEnrolledInSchool
              ? (_hasGraduatedHighSchool ? 'Graduated' : 'Age 5+')
              : null,
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openSchoolBondsSheet(fromSchool: false);
          },
        ),
        _SheetActionTile(
          icon: Icons.work_rounded,
          color: const Color(0xFFFFD166),
          title: _currentJob != null && _workPeople.isNotEmpty
              ? 'Workplace Bonds ($livingWorkCount)'
              : _isActiveRoyal
                  ? 'Workplace Bonds (Royalty)'
                  : 'Workplace Bonds (Unemployed)',
          subtitle: _currentJob != null && _workPeople.isNotEmpty
              ? '${_currentJob!.title} • Supervisor & Colleagues'
              : _isActiveRoyal
                  ? 'Royalty cannot hold regular jobs unless dethroned'
                  : 'Apply for a job in Activities to meet your Supervisor & Colleagues',
          enabled: _currentJob != null && _workPeople.isNotEmpty,
          lockLabel: _currentJob != null && _workPeople.isNotEmpty
              ? null
              : (_isActiveRoyal ? 'Royal' : 'No Job'),
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openWorkplaceBondsSheet(fromBond: true);
          },
        ),
        _SheetActionTile(
          icon: Icons.favorite_border_rounded,
          color: const Color(0xFFFF85C0),
          title: 'Love & Dating (Find Your Soulmate)',
          subtitle: _age < 16
              ? 'Unlocks at Age 16 — meet matches & find your Soulmate!'
              : _currentSpouse != null
                  ? '⚠️ Married to ${_currentSpouse!.name} — Adultery is illegal!'
                  : 'Meet randomized matches with Cash, Debt, Property & Soulmate %',
          enabled: _age >= 16,
          lockLabel: _age < 16 ? 'Age 16+' : null,
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openDatingSheet(fromBond: true);
          },
        ),
        _SheetActionTile(
          icon: Icons.holiday_village_rounded,
          color: const Color(0xFFFF9F68),
          title: 'Neighbors ($livingNeighborCount)',
          subtitle:
              'Befriend neighbors, steal valuables (up to \$100k), or raid Garages for cars!',
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openNeighborsBondsSheet();
          },
        ),
        _SheetActionTile(
          icon: Icons.shield_rounded,
          color: const Color(0xFF5CF2C7),
          title: _isActiveRoyal
              ? 'Royal Vanguard Party (${partyNames.length})'
              : 'Guild Party (${partyNames.length}/2)',
          subtitle: _age < 10
              ? 'Unlocks at Age 10 • Dungeon combat allies'
              : partyNames.isEmpty
                  ? 'No party allies yet — visit Adventurers Guild to recruit'
                  : 'Spar & coordinate tactics with ${partyNames.join(', ')}',
          enabled: _age >= 10,
          lockLabel: _age < 10 ? 'Age 10+' : null,
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openPartyBondsCategorySheet();
          },
        ),
        _SheetActionTile(
          icon: Icons.church_rounded,
          color: AppTheme.mutedText,
          title: 'Morgue & Memorial ($deceasedCount)',
          subtitle: deceasedCount == 0
              ? 'No deceased family or acquaintances yet'
              : 'View departed family members & pay respects',
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openMorgueSheet(fromBond: true);
          },
        ),
      ],
    );
  }

  void _openFamilyBondsCategorySheet() {
    _rememberActivity(
      title: 'Family & Friends',
      icon: Icons.favorite_rounded,
      color: AppTheme.exitCoral,
      action: _openFamilyBondsCategorySheet,
    );
    final List<_FamilyMember> livingFamily =
        _family.where((m) => m.isAlive).toList()
          ..sort((a, b) => _bondPriority(a).compareTo(_bondPriority(b)));

    _showActionSheet(
      title: 'Family & Friends (${livingFamily.length})',
      subtitle: 'Tap anyone to hug, talk, date, gift, propose, or fight.',
      icon: Icons.favorite_rounded,
      accentColor: AppTheme.exitCoral,
      onBack: _openBondSheet,
      children: [
        ...livingFamily.map((member) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: AppTheme.deepNight.withValues(alpha: 0.68),
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  _playTap();
                  Navigator.of(context).pop();
                  _openFamilyMemberActions(member);
                },
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppTheme.exitCoral.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    children: [
                      CharacterAvatar(
                        gender: member.gender,
                        age: member.age,
                        size: 46,
                        isAlive: member.isAlive,
                        hasCrown: _isActiveRoyal &&
                            _isCrownedFamilyRelation(member.relation),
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
                                    style: const TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.softWhite,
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
                              member.childStatus != null
                                  ? 'Age ${member.age} • Bond ${member.bond}% • ${member.childStatus}'
                                  : member.traitId != null
                                      ? 'Age ${member.age} • Bond ${member.bond}% • ${_findAnyTraitById(member.traitId!)?.name ?? ''}'
                                      : 'Age ${member.age} • Bond ${member.bond}%',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.mutedText,
                              ),
                            ),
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
                        ),
                      ),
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
        }),
      ],
    );
  }

  void _openPartyBondsCategorySheet() {
    final List<String> partyNames = _isActiveRoyal
        ? const ['Royal Captain', 'Court Battle Mage']
        : _guildParty;

    _showActionSheet(
      title: _isActiveRoyal ? 'Royal Vanguard Party' : 'Guild Party',
      subtitle: partyNames.isEmpty
          ? 'Visit Adventurers Guild to recruit dungeon allies!'
          : 'Tap an ally to spar and improve your Skills!',
      icon: Icons.shield_rounded,
      accentColor: const Color(0xFF5CF2C7),
      onBack: _openBondSheet,
      children: [
        if (partyNames.isEmpty)
          _SheetActionTile(
            icon: Icons.shield_rounded,
            color: const Color(0xFF5CF2C7),
            title: 'Visit Adventurers Guild',
            subtitle:
                'Recruit up to 2 allies to fight beside you in Dungeons!',
            onTap: () {
              _playTap();
              Navigator.of(context).pop();
              _openAdventurersGuildSheet();
            },
          )
        else
          ...partyNames.map((allyName) {
            final CharacterGender allyGender =
                allyName.contains('Cleric') || allyName.contains('Mage')
                    ? CharacterGender.girl
                    : CharacterGender.boy;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Material(
                color: AppTheme.deepNight.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    _playTap();
                    Navigator.of(context).pop();
                    _applyChanges(
                      skills: 1,
                      title: 'Trained with $allyName',
                      detail:
                          'You sparred and coordinated Dungeon tactics with $allyName. (+1 Skills)',
                      accentColor: const Color(0xFF5CF2C7),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFF5CF2C7).withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      children: [
                        CharacterAvatar(
                          gender: allyGender,
                          age: 24,
                          size: 44,
                          seed: allyName.hashCode,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                allyName,
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.softWhite,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                _isActiveRoyal
                                    ? 'Royal Vanguard • Tap to spar (+1 Skills)'
                                    : 'Guild Party ($_guildRank) • Tap to spar (+1 Skills)',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.mutedText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.sports_martial_arts_rounded,
                          color: Color(0xFF5CF2C7),
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }

  void _openMorgueSheet({required bool fromBond}) {
    final List<_FamilyMember> deadFamily =
        _family.where((m) => !m.isAlive).toList();
    final List<_FamilyMember> deadSchool = [
      ..._schoolPeople.where((p) => !p.isAlive),
      ..._workPeople.where((p) => !p.isAlive),
      ..._neighbors.where((n) => !n.isAlive),
    ];
    final int totalDead = deadFamily.length + deadSchool.length;

    _showActionSheet(
      title: 'Morgue & Memorial ($totalDead)',
      subtitle: totalDead == 0
          ? 'All your loved ones are still alive.'
          : 'Tap a departed family member to pay respects or hold a memorial.',
      icon: Icons.church_rounded,
      accentColor: AppTheme.mutedText,
      onBack: fromBond ? _openBondSheet : _openLifestyleCategorySheet,
      children: totalDead == 0
          ? [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: AppTheme.deepNight.withValues(alpha: 0.55),
                  border: Border.all(color: Colors.white12),
                ),
                child: const Text(
                  'The Morgue is empty.\nWhen family members or acquaintances pass away, they will rest here.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5,
                    color: AppTheme.mutedText,
                    height: 1.5,
                  ),
                ),
              ),
            ]
          : [
              if (deadFamily.isNotEmpty) ...[
                const Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: Text(
                    'DEPARTED FAMILY',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.exitCoral,
                      letterSpacing: 1.4,
                    ),
                  ),
                ),
                ...deadFamily.map((member) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Material(
                      color: AppTheme.deepNight.withValues(alpha: 0.52),
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          _playTap();
                          Navigator.of(context).pop();
                          _openMorguePersonActions(member, fromBond: fromBond);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.white12),
                          ),
                          child: Row(
                            children: [
                              CharacterAvatar(
                                gender: member.gender,
                                age: member.age,
                                size: 46,
                                isAlive: false,
                                hasCrown: _isActiveRoyal &&
                                    _isCrownedFamilyRelation(member.relation),
                                seed: member.name.hashCode,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${member.name} (${member.relation})',
                                      style: const TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.mutedText,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      'Passed away at Age ${member.age} • Final Bond ${member.bond}%',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppTheme.mutedText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right_rounded,
                                color: AppTheme.mutedText,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ],
              if (deadSchool.isNotEmpty) ...[
                const SizedBox(height: 6),
                const Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: Text(
                    'DEPARTED ACQUAINTANCES',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.mutedText,
                      letterSpacing: 1.4,
                    ),
                  ),
                ),
                ...deadSchool.map((person) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.deepNight.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: Row(
                        children: [
                          CharacterAvatar(
                            gender: person.gender,
                            age: person.age,
                            size: 42,
                            isAlive: false,
                            seed: person.name.hashCode,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${person.name} (${person.relation})',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.mutedText,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Deceased at Age ${person.age}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.mutedText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ],
    );
  }

  void _openMorguePersonActions(
    _FamilyMember member, {
    required bool fromBond,
  }) {
    final bool canInteract = !member.talkedThisYear;
    _showActionSheet(
      title: '${member.name} (${member.relation})',
      subtitle: 'Rest in Peace • Passed away at Age ${member.age}',
      icon: Icons.church_rounded,
      leadingWidget: CharacterAvatar(
        gender: member.gender,
        age: member.age,
        size: 38,
        isAlive: false,
        hasCrown: _isActiveRoyal && _isCrownedFamilyRelation(member.relation),
        seed: member.name.hashCode,
      ),
      accentColor: AppTheme.mutedText,
      onBack: () => _openMorgueSheet(fromBond: fromBond),
      children: [
        _SheetActionTile(
          icon: Icons.local_florist_rounded,
          color: AppTheme.accentCyan,
          title: 'Leave Flowers & Pay Respects  •  \$40',
          subtitle: !canInteract
              ? 'Already visited this year — tap + Age'
              : _cash < 40
                  ? 'Need \$40 (+3 Health • +4 Mana)'
                  : '+3 Health • +4 Mana (Honors ${member.relation})',
          enabled: canInteract && _cash >= 40,
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            setState(() => member.talkedThisYear = true);
            _applyChanges(
              cash: -40,
              health: 3,
              powers: 4,
              title: 'Visited ${member.relation}\'s Grave',
              detail:
                  'You left fresh flowers for ${member.name} and reflected quietly. (+3 Health, +4 Mana)',
              accentColor: AppTheme.accentCyan,
            );
          },
        ),
        _SheetActionTile(
          icon: Icons.auto_awesome_rounded,
          color: const Color(0xFFFFD166),
          title: 'Hold Memorial Service  •  \$250',
          subtitle: !canInteract
              ? 'Already visited this year — tap + Age'
              : _cash < 250
                  ? 'Need \$250 (+8 Mana${_isActiveRoyal ? ' • +4% Royal Approval' : ''})'
                  : '+8 Mana${_isActiveRoyal ? ' • +4% Royal Approval' : ''}',
          enabled: canInteract && _cash >= 250,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            setState(() => member.talkedThisYear = true);
            _applyChanges(
              cash: -250,
              powers: 8,
              title: 'Held Memorial for ${member.name}',
              detail:
                  'You hosted a solemn memorial honoring ${member.name} (${member.relation}). (+8 Mana${_isActiveRoyal ? ', +4% Royal Approval' : ''})',
              accentColor: const Color(0xFFFFD166),
            );
            if (_isActiveRoyal) {
              _adjustRoyalApproval(4, reason: 'honoring royal ancestors');
            }
          },
        ),
      ],
    );
  }

  void _openFamilyMemberActions(_FamilyMember member) {
    final bool canAskMoney = _age >= 8 && !member.talkedThisYear;
    final bool canGift = _age >= 8 && _cash >= 80 && !member.talkedThisYear;
    final bool isPartner = _isRomanticPartnerRelation(member.relation);
    final bool isChild = _isChildRelation(member.relation);
    final bool canHaveBaby =
        isPartner && _age >= 18 && !member.talkedThisYear && member.bond >= 55;
    final bool canPassThrone = _isActiveRoyal && isChild && member.age >= 18;

    _showActionSheet(
      title:
          '${member.name} (${member.relation})${member.isSoulmate ? ' ✨' : ''}',
      subtitle: member.age >= 18
          ? '${member.gender.label} • Age ${member.age} • Bond ${member.bond}% • Cash ${_formatCash(member.netCash)}${member.debt > 0 ? ' • Debt -${_formatCash(member.debt)}' : ''}${member.propertyName != null ? ' • ${member.propertyName}' : ''}'
          : '${member.gender.label} • Age ${member.age} • Bond: ${member.bond}%',
      icon: member.gender.icon,
      leadingWidget: CharacterAvatar(
        gender: member.gender,
        age: member.age,
        size: 38,
        isAlive: member.isAlive,
        hasCrown: _isActiveRoyal && _isCrownedFamilyRelation(member.relation),
        seed: member.name.hashCode,
      ),
      accentColor: member.gender.color,
      onBack: _openBondSheet,
      children: [
        if (member.hasGenes)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: AppTheme.deepNight.withValues(alpha: 0.65),
              border: Border.all(
                color: AppTheme.accentLavender.withValues(alpha: 0.35),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.t(
                    isChild ? 'INHERITED GENES & STATS' : 'GENETIC PROFILE',
                  ),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.accentLavender,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 6),
                _buildGenePillsWrap(member.toParentGenes()),
              ],
            ),
          ),
        if (isChild)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: member.dreamColor.withValues(alpha: 0.1),
              border: Border.all(
                color: member.dreamColor.withValues(alpha: 0.45),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(member.dreamIcon, size: 15, color: member.dreamColor),
                    const SizedBox(width: 6),
                    Text(
                      AppStrings.t("CHILD'S OWN DREAM & PATH"),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: member.dreamColor,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  '${AppStrings.t('Dream')}: ${AppStrings.t(member.dreamLabel)}   •   ${AppStrings.t('Current')}: ${AppStrings.t(member.childStatus ?? (member.age < 5 ? 'Toddler' : 'Growing Up'))}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.softWhite,
                  ),
                ),
                if (member.netCash > 0) ...[
                  const SizedBox(height: 3),
                  Text(
                    '${AppStrings.t('Personal Savings')}: ${_formatCash(member.netCash)}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF5CF2C7),
                    ),
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  AppStrings.t(
                    'Makes their own life choices as they grow — you can be reborn as them when you die!',
                  ),
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.mutedText,
                  ),
                ),
              ],
            ),
          ),
        if (_isActiveRoyal && isChild)
          _SheetActionTile(
            icon: Icons.workspace_premium_rounded,
            color: const Color(0xFFFFD166),
            title: 'Pass the Throne to ${member.name}',
            subtitle: member.age < 18
                ? 'Child must reach legal age (18+) to inherit a throne (Current: Age ${member.age})'
                : 'Grant your own Kingdom (Abdicate & play as heir) or a Conquered Territory!',
            enabled: canPassThrone,
            lockLabel: member.age < 18 ? 'Child 18+' : null,
            onTap: () {
              _playTap(ButtonSoundType.primary);
              Navigator.of(context).pop();
              _openPassThroneToChildSheet(member);
            },
          ),
        if (member.relation == 'Girlfriend' || member.relation == 'Boyfriend')
          _SheetActionTile(
            icon: Icons.diamond_rounded,
            color: const Color(0xFFFFD166),
            title: 'Propose Marriage (Choose Ring & Venue)',
            costText: 'From \$350 • Acceptance depends on Bond (${member.bond}%)!',
            effectText:
                'Choose from 4 Proposal Styles — Higher Bond & Better Ring = Higher YES Chance!',
            subtitle: _age < 18
                ? 'Cannot marry under Age 18 (Current: Age $_age)'
                : _currentSpouse != null
                    ? 'Already married to ${_currentSpouse!.name} — Divorce first!'
                    : member.bond < 50
                        ? 'Requires at least 50%+ Bond to propose (Current: ${member.bond}%)'
                        : member.talkedThisYear
                            ? 'Already interacted this year — tap + Age'
                            : 'Tap to choose how to propose to ${member.name}!',
            enabled: _age >= 18 &&
                _currentSpouse == null &&
                member.bond >= 50 &&
                !member.talkedThisYear,
            lockLabel: _age < 18
                ? 'Age 18+'
                : _currentSpouse != null
                    ? 'Married'
                    : member.bond < 50
                        ? 'Bond 50%+'
                        : null,
            onTap: () {
              _playTap(ButtonSoundType.primary);
              Navigator.of(context).pop();
              _openMarriageProposalSheet(member);
            },
          ),
        if (isPartner)
          _SheetActionTile(
            icon: Icons.child_friendly_rounded,
            color: const Color(0xFFFF85C0),
            title: 'Try for a Baby',
            subtitle: member.talkedThisYear
                ? 'Already spent time together this year — tap + Age'
                : _age < 18
                    ? 'Unlocks at Age 18'
                    : member.bond < 55
                        ? 'Requires 55%+ Bond (Current: ${member.bond}%)'
                        : 'Welcome a Royal Heir (${widget.destiny.surname} family line!)',
            enabled: canHaveBaby,
            lockLabel: _age < 18 ? 'Age 18+' : null,
            onTap: () {
              _playTap(ButtonSoundType.primary);
              Navigator.of(context).pop();
              setState(() => member.talkedThisYear = true);
              if (_random.nextInt(100) < 75) {
                _showNameBabyDialog(partner: member);
              } else {
                _applyChanges(
                  title: 'No Baby This Year',
                  detail:
                      'You and ${member.name} spent a romantic evening together, though no child was conceived this year.',
                  accentColor: AppTheme.mutedText,
                );
              }
            },
          ),
        _SheetActionTile(
          icon: Icons.volunteer_activism_rounded,
          color: const Color(0xFFFF85C0),
          title: 'Hug ${member.name}',
          costText: 'Free',
          effectText: '+6 Bond • +2 Health',
          subtitle: member.talkedThisYear
              ? 'Already spent time together this year — tap + Age'
              : '',
          enabled: !member.talkedThisYear,
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            setState(() {
              member.talkedThisYear = true;
              member.bond = (member.bond + 6).clamp(0, 100);
            });
            _applyChanges(
              health: 2,
              title: 'Hugged ${member.name}',
              detail:
                  'You gave ${member.name} (${member.relation}) a warm hug. (+6 Bond, +2 Health)',
              accentColor: const Color(0xFFFF85C0),
            );
          },
        ),
        if (isPartner || (member.relation == 'Friend' && _age >= 16))
          _SheetActionTile(
            icon: Icons.restaurant_rounded,
            color: const Color(0xFFFF6EC7),
            title: member.relation == 'Friend'
                ? 'Confess Love: Ask ${member.name} to Be Your ${member.gender == CharacterGender.girl ? 'Girlfriend' : 'Boyfriend'}'
                : 'Go on a Romantic Date',
            costText: member.relation == 'Friend'
                ? '\$250${_currentSpouse != null ? ' • 40% Adultery Arrest Risk!' : ''}'
                : '\$200',
            effectText: member.relation == 'Friend'
                ? 'Acceptance Chance: ${((member.bond - 15) + (member.isSoulmate ? 12 : 0) + (_isActiveRoyal ? 8 : 0)).clamp(30, 95)}% (Based on ${member.bond}% Bond!)'
                : '+14 Bond • +3 Health • -10 Stress',
            subtitle: member.talkedThisYear
                ? 'Already spent time together this year — tap + Age'
                : (member.relation == 'Friend' && member.bond < 65)
                    ? 'Build stronger friendship first! Requires 65%+ Bond (Current: ${member.bond}%)'
                    : _cash < (member.relation == 'Friend' ? 250 : 200)
                        ? 'Not enough cash'
                        : '',
            enabled: !member.talkedThisYear &&
                _cash >= (member.relation == 'Friend' ? 250 : 200) &&
                (member.relation != 'Friend' || member.bond >= 65),
            lockLabel: (member.relation == 'Friend' && member.bond < 65)
                ? 'Bond 65%+'
                : null,
            onTap: () {
              _playTap(ButtonSoundType.primary);
              Navigator.of(context).pop();
              setState(() => member.talkedThisYear = true);
              if (member.relation == 'Friend') {
                if (_currentSpouse != null) {
                  setState(() => _cash -= 250);
                  final bool caught = _checkAndTriggerAdultery(
                    loverName: member.name,
                    caughtChancePercent: 40,
                  );
                  if (caught) return;
                  setState(() => _cash += 250);
                }
                final int chance = ((member.bond - 15) +
                        (member.isSoulmate ? 12 : 0) +
                        (_isActiveRoyal ? 8 : 0))
                    .clamp(30, 95);
                if (_random.nextInt(100) < chance) {
                  final String newRel = member.gender == CharacterGender.girl
                      ? 'Girlfriend'
                      : 'Boyfriend';
                  setState(() {
                    member.relation = newRel;
                    member.bond = (member.bond + 12).clamp(0, 100);
                  });
                  _applyChanges(
                    cash: -250,
                    health: 3,
                    stress: -8,
                    title: 'Now Dating ${member.name}!',
                    detail:
                        'You confessed your feelings over a romantic dinner and ${member.name} said YES ($chance% chance)! ${member.name} is now your $newRel! (Bond ${member.bond}%)',
                    accentColor: const Color(0xFFFF6EC7),
                  );
                } else {
                  setState(() => member.bond = (member.bond - 10).clamp(0, 100));
                  _applyChanges(
                    cash: -250,
                    stress: 6,
                    title: '${member.name} Rejected Your Confession',
                    detail:
                        '${member.name} gently turned you down ($chance% chance) and wants to stay just friends for now. Strengthen your Bond even more! (Bond ${member.bond}%, +6 Stress)',
                    accentColor: AppTheme.mutedText,
                  );
                }
              } else {
                setState(() => member.bond = (member.bond + 14).clamp(0, 100));
                _applyChanges(
                  cash: -200,
                  health: 3,
                  stress: -10,
                  title: 'Romantic Date with ${member.name}',
                  detail:
                      'You took ${member.name} (${member.relation}) out for a candlelit evening. (+14 Bond, +3 Health, -10 Stress)',
                  accentColor: const Color(0xFFFF6EC7),
                );
              }
            },
          ),
        _SheetActionTile(
          icon: Icons.chat_bubble_outline_rounded,
          color: AppTheme.accentCyan,
          title: 'Talk & Spend Time',
          subtitle: _age < 5
              ? 'Too young to talk yet — unlocks at Age 5'
              : member.age < 3
                  ? '${member.name} is still a baby/toddler (Too young to talk!)'
                  : member.talkedThisYear
                      ? 'Already spent time together this year — tap + Age'
                      : 'Strengthen your bond (+8 Bond • +1 Health • -6 Stress)',
          enabled: _age >= 5 && member.age >= 3 && !member.talkedThisYear,
          lockLabel: _age < 5
              ? 'Age 5+'
              : member.age < 3
                  ? 'Too Young'
                  : null,
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            setState(() {
              member.talkedThisYear = true;
              member.bond = (member.bond + 8).clamp(0, 100);
            });
            _applyChanges(
              health: 1,
              stress: -6,
              title: 'Talked with ${member.relation}',
              detail:
                  'You had a warm conversation with ${member.name} (${member.relation}). Bond rose to ${member.bond}%. (-6 Stress)',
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
        if (member.relation == 'Wife' ||
            member.relation == 'Husband' ||
            member.relation == 'Royal Wife' ||
            member.relation == 'Royal Husband')
          _SheetActionTile(
            icon: Icons.heart_broken_rounded,
            color: const Color(0xFFFF9F68),
            title: 'Divorce ${member.name}',
            costText:
                '50/50 Combined Money Split → You keep ${_formatCash(((_cash + member.totalNetWorth) / 2).round())}${_isActiveRoyal ? ' • -10% Approval' : ''}',
            effectText:
                'Divides BOTH finances (Your ${_formatCash(_cash)} + Their ${_formatCash(member.totalNetWorth)}) 50/50',
            subtitle: '',
            onTap: () {
              _playTap(ButtonSoundType.danger);
              Navigator.of(context).pop();
              final int oldCash = _cash;
              final int spouseNet = member.totalNetWorth;
              final int eachShare = ((oldCash + spouseNet) / 2).round();
              final int delta = eachShare - oldCash;
              setState(() => _family.remove(member));
              _applyChanges(
                cash: delta,
                health: -4,
                stress: 16,
                title: 'Divorced ${member.name}',
                detail:
                    'You divorced ${member.name} and split BOTH of your combined finances 50/50 (Your ${_formatCash(oldCash)} + Their ${_formatCash(spouseNet)} → ${_formatCash(eachShare)} each, ${delta >= 0 ? '+' : ''}${_formatCash(delta)}). (-4 Health, +16 Stress)',
                accentColor: const Color(0xFFFF9F68),
              );
              if (_isActiveRoyal) {
                _adjustRoyalApproval(-10, reason: 'royal divorce scandal');
              }
            },
          ),
        if (member.relation == 'Girlfriend' ||
            member.relation == 'Boyfriend' ||
            member.relation == 'Concubine')
          _SheetActionTile(
            icon: Icons.heart_broken_rounded,
            color: const Color(0xFFFF9F68),
            title: 'Break Up with ${member.name}',
            subtitle: 'End your relationship cleanly',
            onTap: () {
              _playTap(ButtonSoundType.danger);
              Navigator.of(context).pop();
              setState(() => _family.remove(member));
              _applyChanges(
                health: -2,
                stress: 10,
                title: 'Broke Up with ${member.name}',
                detail:
                    'You ended your relationship with ${member.name} (${member.relation}). (-2 Health, +10 Stress)',
                accentColor: const Color(0xFFFF9F68),
              );
            },
          ),
        _SheetActionTile(
          icon: Icons.record_voice_over_rounded,
          color: const Color(0xFFFF9F68),
          title: 'Insult / Argue',
          costText: '-18 Bond',
          effectText: 'Start a heated argument (May cause retaliation)',
          subtitle: _age < 5
              ? 'Too young to argue — unlocks at Age 5'
              : member.age < 4
                  ? '${member.name} is too young to understand'
                  : member.talkedThisYear
                      ? 'Already interacted this year — tap + Age'
                      : '',
          enabled: _age >= 5 && member.age >= 4 && !member.talkedThisYear,
          lockLabel: _age < 5 ? 'Age 5+' : null,
          onTap: () {
            _playTap(ButtonSoundType.danger);
            Navigator.of(context).pop();
            setState(() {
              member.talkedThisYear = true;
              member.bond = (member.bond - 18).clamp(0, 100);
            });
            final bool slappedBack = _random.nextInt(100) < 35;
            _applyChanges(
              health: slappedBack ? -4 : 0,
              title: 'Argued with ${member.name}',
              detail: slappedBack
                  ? 'You insulted ${member.name} (${member.relation}) and they snapped back! (-4 Health, Bond ${member.bond}%)'
                  : 'You had a bitter argument with ${member.name} (${member.relation}). (Bond ${member.bond}%)',
              accentColor: const Color(0xFFFF9F68),
            );
          },
        ),
        _SheetActionTile(
          icon: Icons.sports_martial_arts_rounded,
          color: AppTheme.exitCoral,
          title: 'Attack / Fight ${member.name}',
          costText: 'High Crime Risk',
          effectText:
              'Punch, Kick, or ${_origin.signaturePower.name} (Risk of Killing & Jail!)',
          subtitle: member.talkedThisYear
              ? 'Already interacted this year — tap + Age'
              : _age < 6
                  ? 'Unlocks at Age 6'
                  : '',
          enabled: _age >= 6 && !member.talkedThisYear,
          lockLabel: _age < 6 ? 'Age 6+' : null,
          onTap: () {
            _playTap(ButtonSoundType.danger);
            Navigator.of(context).pop();
            _openAttackSheet(member, fromSchool: false, fromBond: true);
          },
        ),
      ],
    );
  }

  void _openMarriageProposalSheet(_FamilyMember partner) {
    if (_age < 18 || _currentSpouse != null) return;
    final String spouseTitle =
        partner.gender == CharacterGender.girl ? 'Wife' : 'Husband';
    final int soulmateBonus = partner.isSoulmate ? 10 : 0;

    const List<
        ({
          String title,
          String venue,
          String ring,
          int cost,
          int bonus,
          IconData icon,
          Color color,
        })> options = [
      (
        title: 'Simple Street Proposal',
        venue: 'Park Bench',
        ring: 'Simple Silver Band',
        cost: 350,
        bonus: -10,
        icon: Icons.park_rounded,
        color: AppTheme.mutedText,
      ),
      (
        title: 'Candlelight Dinner Proposal',
        venue: 'Fine Dining Restaurant',
        ring: 'Classic Gold Ring',
        cost: 1800,
        bonus: 0,
        icon: Icons.restaurant_rounded,
        color: AppTheme.accentCyan,
      ),
      (
        title: 'Sunset Beach Fireworks',
        venue: 'Oceanfront Cliff & Fireworks',
        ring: 'Radiant Diamond Ring',
        cost: 7500,
        bonus: 12,
        icon: Icons.celebration_rounded,
        color: AppTheme.accentLavender,
      ),
      (
        title: 'Grand Palace / Private Yacht',
        venue: 'Luxury Private Yacht under the Stars',
        ring: 'Mythic Crown Diamond',
        cost: 28000,
        bonus: 22,
        icon: Icons.diamond_rounded,
        color: Color(0xFFFFD166),
      ),
    ];

    _showActionSheet(
      title: 'Propose to ${partner.name}',
      subtitle:
          'Bond: ${partner.bond}%${partner.isSoulmate ? ' • ✨ Soulmate (+10%)' : ''} • Choose your Ring & Proposal Venue! (Rejection is possible!)',
      icon: Icons.diamond_rounded,
      accentColor: const Color(0xFFFFD166),
      onBack: () => _openFamilyMemberActions(partner),
      children: options.map((opt) {
        final int acceptChance =
            (partner.bond - 26 + opt.bonus + soulmateBonus).clamp(8, 96);
        final bool canAfford = _cash >= opt.cost;
        return _SheetActionTile(
          icon: opt.icon,
          color: opt.color,
          title: '${opt.title}  •  ${opt.ring}',
          costText: _formatCash(opt.cost),
          effectText:
              'Accept Chance: $acceptChance% (Bond ${partner.bond}% ${opt.bonus >= 0 ? '+ ${opt.bonus}%' : '${opt.bonus}%'} ring)${partner.isSoulmate ? ' +10% Soulmate' : ''}',
          subtitle: canAfford
              ? 'Venue: ${opt.venue} • Rejection costs -15 Bond & +14 Stress!'
              : 'Not enough cash (Need ${_formatCash(opt.cost)})',
          enabled: canAfford,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            setState(() => partner.talkedThisYear = true);
            final bool accepted = _random.nextInt(100) < acceptChance;
            if (accepted) {
              setState(() {
                partner.relation = spouseTitle;
                partner.bond = (partner.bond + 15).clamp(0, 100);
              });
              _applyChanges(
                cash: -opt.cost,
                health: 4,
                stress: -12,
                title: '💍 Married ${partner.name}!',
                detail:
                    'At ${opt.venue}, you offered the ${opt.ring} and ${partner.name} said YES ($acceptChance% chance)! ${partner.name} is now your $spouseTitle! (Their Assets: Cash ${_formatCash(partner.netCash)}, Debt ${_formatCash(partner.debt)}${partner.propertyName != null ? ', ${partner.propertyName}' : ''})',
                accentColor: const Color(0xFFFFD166),
              );
            } else {
              final int nextBond = (partner.bond - 15).clamp(0, 100);
              final bool brokeUp = nextBond < 25;
              setState(() {
                partner.bond = nextBond;
                if (brokeUp) {
                  _family.remove(partner);
                }
              });
              _applyChanges(
                cash: -opt.cost,
                health: -4,
                stress: 14,
                title: brokeUp
                    ? '💔 Proposal Rejected & Breakup!'
                    : '💔 ${partner.name} Rejected Your Proposal!',
                detail: brokeUp
                    ? '${partner.name} rejected your ${opt.title} ($acceptChance% chance) and decided to end the relationship! (-15 Bond, +14 Stress, -4 Health)'
                    : '${partner.name} wasn\'t ready to marry you ($acceptChance% chance) and turned down the ${opt.ring} at ${opt.venue}. Build a stronger Bond first! (Bond $nextBond%, +14 Stress, -4 Health)',
                accentColor: AppTheme.exitCoral,
              );
            }
          },
        );
      }).toList(),
    );
  }

  UniqueTrait? _findAnyTraitById(String traitId) {
    for (final origin in kLifeOrigins) {
      for (final trait in origin.connectedTraits) {
        if (trait.id == traitId) return trait;
      }
    }
    return null;
  }

  UniqueTrait _rollRandomBabyTrait() {
    final List<UniqueTrait> allTraits = [
      for (final origin in kLifeOrigins) ...origin.connectedTraits,
    ];
    return allTraits[_random.nextInt(allTraits.length)];
  }

  String _extractPartnerSurname(_FamilyMember partner) {
    final String raw = partner.name;
    if (raw.contains(' of ')) {
      return raw.split(' of ').last.trim();
    }
    final List<String> parts = raw.trim().split(RegExp(r'\s+'));
    return parts.length > 1 ? parts.last : raw;
  }

  Widget _buildGenePillsWrap(ParentGenes genes) {
    Widget chip(String label, int value, Color color) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(7),
          color: color.withValues(alpha: 0.14),
          border: Border.all(color: color.withValues(alpha: 0.42)),
        ),
        child: Text(
          '$label $value',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      );
    }

    return Wrap(
      spacing: 6,
      runSpacing: 5,
      children: [
        chip('HP', genes.health, const Color(0xFF5CF2C7)),
        chip('INT', genes.intelligence, AppTheme.accentCyan),
        chip('WLT', genes.wealth, const Color(0xFFFFD166)),
        chip('SKL', genes.skills, AppTheme.accentLavender),
        chip('MP', genes.powers, const Color(0xFFFF6EC7)),
      ],
    );
  }

  Future<void> _showNameBabyDialog({required _FamilyMember partner}) async {
    if (!partner.hasGenes) {
      _assignRandomGenes(partner);
    }
    final CharacterGender childGender =
        _random.nextBool() ? CharacterGender.boy : CharacterGender.girl;
    final List<String> pool =
        childGender == CharacterGender.boy ? kBoyFirstNames : kGirlFirstNames;
    final String defaultFirst = pool[_random.nextInt(pool.length)];
    final String playerSurname = widget.destiny.surname;
    final String partnerSurname = _extractPartnerSurname(partner);
    final UniqueTrait babyTrait = _rollRandomBabyTrait();
    final String childRelation = _isActiveRoyal
        ? (childGender == CharacterGender.boy ? 'Prince' : 'Princess')
        : (childGender == CharacterGender.boy ? 'Son' : 'Daughter');

    // Compute randomized newborn stats from Mom's & Dad's genes + unique trait
    final ParentGenes playerGenes = ParentGenes(
      name: widget.destiny.fullName,
      health: _stats.health.clamp(20, 100),
      intelligence: _stats.intelligence.clamp(15, 100),
      wealth: _stats.wealth.clamp(5, 100),
      skills: _stats.skills.clamp(15, 100),
      powers: _stats.powers.clamp(5, 80),
    );
    final ParentGenes partnerGenes = partner.toParentGenes();
    final ParentGenes momGenes = widget.destiny.gender == CharacterGender.girl
        ? playerGenes
        : partnerGenes;
    final ParentGenes dadGenes = widget.destiny.gender == CharacterGender.girl
        ? partnerGenes
        : playerGenes;
    final LifeStats babyStats = inheritStatsFromParents(
      mom: momGenes,
      dad: dadGenes,
      traitBonus: babyTrait.statBonus,
      random: _random,
    );

    final TextEditingController firstCtrl =
        TextEditingController(text: defaultFirst);
    final TextEditingController surnameCtrl =
        TextEditingController(text: playerSurname);

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: AppTheme.midnightIndigo,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
                side: BorderSide(
                  color: const Color(0xFFFF85C0).withValues(alpha: 0.65),
                ),
              ),
              title: Row(
                children: [
                  CharacterAvatar(
                    gender: childGender,
                    age: 0,
                    size: 40,
                    hasCrown: _isActiveRoyal,
                    seed: firstCtrl.text.hashCode,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'It\'s a ${childGender.label} ($childRelation)!',
                          style: const TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.softWhite,
                          ),
                        ),
                        Text(
                          'With ${partner.name}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppTheme.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Baby's random unique trait card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        color: AppTheme.deepNight.withValues(alpha: 0.7),
                        border: Border.all(
                          color: babyTrait.rarity.color.withValues(alpha: 0.55),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            babyTrait.icon,
                            color: babyTrait.rarity.color,
                            size: 22,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'BORN WITH UNIQUE TRAIT (${babyTrait.rarity.label})',
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                    color: babyTrait.rarity.color,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  babyTrait.name,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.softWhite,
                                  ),
                                ),
                                Text(
                                  babyTrait.bonusSummary,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppTheme.mutedText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Newborn inherited stats from Mom & Dad's genes
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        color: AppTheme.deepNight.withValues(alpha: 0.7),
                        border: Border.all(
                          color: AppTheme.accentCyan.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.t('INHERITED STATS (MOM & DAD GENES)'),
                            style: const TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.accentCyan,
                              letterSpacing: 1.0,
                            ),
                          ),
                          const SizedBox(height: 6),
                          _buildGenePillsWrap(
                            ParentGenes(
                              name: defaultFirst,
                              health: babyStats.health,
                              intelligence: babyStats.intelligence,
                              wealth: babyStats.wealth,
                              skills: babyStats.skills,
                              powers: babyStats.powers,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${AppStrings.t('Mom')}: ${momGenes.name}  •  ${AppStrings.t('Dad')}: ${dadGenes.name}',
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: AppTheme.mutedText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: firstCtrl,
                      style: const TextStyle(
                        color: AppTheme.softWhite,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Baby First Name',
                        labelStyle: const TextStyle(color: AppTheme.mutedText),
                        isDense: true,
                        filled: true,
                        fillColor: AppTheme.deepNight.withValues(alpha: 0.7),
                        suffixIcon: IconButton(
                          tooltip: 'Random Name',
                          icon: const Icon(
                            Icons.casino_rounded,
                            color: AppTheme.accentCyan,
                            size: 20,
                          ),
                          onPressed: () {
                            setDialogState(() {
                              firstCtrl.text =
                                  pool[_random.nextInt(pool.length)];
                            });
                          },
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: surnameCtrl,
                      style: const TextStyle(
                        color: AppTheme.softWhite,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Baby Surname',
                        labelStyle: const TextStyle(color: AppTheme.mutedText),
                        isDense: true,
                        filled: true,
                        fillColor: AppTheme.deepNight.withValues(alpha: 0.7),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        ActionChip(
                          label: Text(
                            'Your Surname ($playerSurname)',
                            style: const TextStyle(fontSize: 11.5),
                          ),
                          onPressed: () => setDialogState(
                            () => surnameCtrl.text = playerSurname,
                          ),
                        ),
                        if (partnerSurname != playerSurname)
                          ActionChip(
                            label: Text(
                              '${partner.relation}\'s ($partnerSurname)',
                              style: const TextStyle(fontSize: 11.5),
                            ),
                            onPressed: () => setDialogState(
                              () => surnameCtrl.text = partnerSurname,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFFF85C0),
                    foregroundColor: AppTheme.deepNight,
                  ),
                  onPressed: () {
                    _playTap(ButtonSoundType.primary);
                    final String chosenFirst = firstCtrl.text.trim().isEmpty
                        ? defaultFirst
                        : firstCtrl.text.trim();
                    final String chosenSurname = surnameCtrl.text.trim().isEmpty
                        ? playerSurname
                        : surnameCtrl.text.trim();
                    final String fullName = '$chosenFirst $chosenSurname';
                    Navigator.of(dialogContext).pop();

                    setState(() {
                      partner.bond = (partner.bond + 10).clamp(0, 100);
                      final _FamilyMember newborn = _FamilyMember(
                        name: fullName,
                        relation: childRelation,
                        gender: childGender,
                        age: 0,
                        bond: 90,
                        traitId: babyTrait.id,
                        geneHealth: babyStats.health,
                        geneIntelligence: babyStats.intelligence,
                        geneWealth: babyStats.wealth,
                        geneSkills: babyStats.skills,
                        genePowers: babyStats.powers,
                        childStatus: 'Newborn',
                      );
                      newborn.childDream = _rollChildDream(newborn);
                      _family.add(newborn);
                    });
                    _applyChanges(
                      health: -2,
                      title: 'Welcomed $fullName ($childRelation)!',
                      detail:
                          'You and ${partner.name} welcomed $fullName (${childGender.label}) born with the ${babyTrait.rarity.label} trait "${babyTrait.name}" (${babyTrait.bonusSummary})!\nInherited Stats (Mom & Dad Genes): HP ${babyStats.health} • INT ${babyStats.intelligence} • WLT ${babyStats.wealth} • SKL ${babyStats.skills} • MP ${babyStats.powers}.${_isActiveRoyal ? ' (+6% Royal Approval)' : ''}',
                      accentColor: const Color(0xFFFF85C0),
                    );
                    if (_isActiveRoyal) {
                      _adjustRoyalApproval(6, reason: 'birth of a royal heir');
                    }
                  },
                  icon: const Icon(Icons.child_friendly_rounded, size: 18),
                  label: const Text('Welcome Baby'),
                ),
              ],
            );
          },
        );
      },
    );

    firstCtrl.dispose();
    surnameCtrl.dispose();
  }

  void _openPassThroneToChildSheet(_FamilyMember child) {
    final String royalTitle =
        child.gender == CharacterGender.boy ? 'King' : 'Queen';

    _showActionSheet(
      title: 'Pass Throne to ${child.name}',
      subtitle:
          'Crown ${child.name} ($royalTitle • Age ${child.age}) over your own kingdom or a conquered territory.',
      icon: Icons.workspace_premium_rounded,
      accentColor: const Color(0xFFFFD166),
      onBack: () => _openFamilyMemberActions(child),
      children: [
        _SheetActionTile(
          icon: Icons.castle_rounded,
          color: const Color(0xFFFFD166),
          title: 'Abdicate Your Own Kingdom Throne',
          subtitle:
              'Crown ${child.name} as $royalTitle and immediately continue playing as them!',
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            _continueAsChild(child, parentStillAlive: true);
          },
        ),
        if (_conqueredKingdoms.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: AppTheme.deepNight.withValues(alpha: 0.5),
              border: Border.all(color: Colors.white12),
            ),
            child: const Text(
              'No conquered territories yet — win a Chess War in Royal Government to grant another kingdom\'s throne!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5, color: AppTheme.mutedText),
            ),
          )
        else
          ..._conqueredKingdoms.map((kingdom) {
            final String newRuler = '$royalTitle ${child.name} (Royal Heir)';
            final bool alreadyRuler = kingdom.rulerTitle == newRuler;
            return _SheetActionTile(
              icon: Icons.military_tech_rounded,
              color: const Color(0xFF5CF2C7),
              title: alreadyRuler
                  ? '${kingdom.name} (Ruled by ${child.name})'
                  : 'Grant Throne of ${kingdom.name} (Lv.${kingdom.level})',
              subtitle: alreadyRuler
                  ? 'Currently ruled by $newRuler'
                  : 'Makes ${child.name} $royalTitle of ${kingdom.name} (+20% Stability, +15 Bond, +6% Approval)',
              enabled: !alreadyRuler,
              onTap: () {
                _playTap(ButtonSoundType.primary);
                Navigator.of(context).pop();
                setState(() {
                  kingdom.isSelfRuled = true;
                  kingdom.rulerTitle = newRuler;
                  kingdom.stability = (kingdom.stability + 20).clamp(0, 100);
                  child.bond = (child.bond + 15).clamp(0, 100);
                });
                _applyChanges(
                  title: 'Crowned $royalTitle ${child.name} of ${kingdom.name}!',
                  detail:
                      'You passed the throne of ${kingdom.name} to your adult child, ${child.name}! Stability surged to ${kingdom.stability}% and yearly tribute is ${_formatCash(kingdom.yearlyTribute)}/yr. (+15 Bond, +6% Approval)',
                  accentColor: const Color(0xFFFFD166),
                );
                _adjustRoyalApproval(6, reason: 'crowning a royal heir');
              },
            );
          }),
      ],
    );
  }

  void _openRoyalGovernmentSheet() {
    final bool hasActions = _actionsLeftThisYear > 0;
    _showActionSheet(
      title: 'Royal Government',
      subtitle:
          'Kingdom Approval: $_royalApproval% (≤15% triggers Dethronement!) • Actions left: $_actionsLeftThisYear/$_maxActionsPerYear',
      icon: Icons.account_balance_rounded,
      accentColor: const Color(0xFFFFD166),
      onBack: _openActivitiesSheet,
      children: [
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: AppTheme.deepNight.withValues(alpha: 0.72),
            border: Border.all(
              color: (_royalApproval >= 70
                      ? const Color(0xFF5CF2C7)
                      : _royalApproval >= 45
                          ? const Color(0xFFFFD166)
                          : AppTheme.exitCoral)
                  .withValues(alpha: 0.45),
            ),
          ),
          child: _CompactStat(
            label: AppStrings.t('Royal Approval'),
            value: _royalApproval,
            color: _royalApproval >= 70
                ? const Color(0xFF5CF2C7)
                : _royalApproval >= 45
                    ? const Color(0xFFFFD166)
                    : AppTheme.exitCoral,
          ),
        ),
        _SheetActionTile(
          icon: Icons.location_city_rounded,
          color: const Color(0xFF5CF2C7),
          title:
              'Cities & Economy ($_cityCount • $_cityStatusLabel $_cityProsperity%)',
          subtitle:
              'Tax: $_taxRateLabel • Yearly Tax: ${_formatCash(_yearlyCityTaxIncome)} • Make cities bloom, suffer, or add new cities!',
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openCityEconomySheet();
          },
        ),
        _SheetActionTile(
          icon: Icons.shield_rounded,
          color: AppTheme.accentCyan,
          title: 'Kingdom Defense System ($_kingdomDefense/100)',
          subtitle:
              'Balanced upgrades scaled by Morality (${_royalApproval >= 70 ? 'Benevolent -20% cost' : _royalApproval < 45 ? 'Tyrant Conscription' : 'Neutral'}) & Conquered Realms!',
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openKingdomDefenseSheet();
          },
        ),
        _SheetActionTile(
          icon: Icons.favorite_rounded,
          color: const Color(0xFFFF85C0),
          title: 'Royal Marriage & Concubines',
          subtitle: _age < 18
              ? 'Marry a Royal from another kingdom or take a Concubine at Age 18+'
              : 'Marry royalty from another kingdom, take concubines & have royal heirs!',
          enabled: _age >= 18,
          lockLabel: _age < 18 ? 'Age 18+' : null,
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openRoyalMarriageSheet();
          },
        ),
        if (_conqueredKingdoms.isNotEmpty)
          _SheetActionTile(
            icon: Icons.castle_rounded,
            color: const Color(0xFF5CF2C7),
            title: 'Conquered Kingdoms (${_conqueredKingdoms.length})',
            subtitle:
                'Govern realms, appoint/replace Kings, collect taxes & upgrade kingdoms',
            onTap: () {
              _playTap();
              Navigator.of(context).pop();
              _openConqueredKingdomsSheet();
            },
          ),
        _SheetActionTile(
          icon: Icons.savings_rounded,
          color: const Color(0xFFFFD166),
          title: 'Steal from Royal Treasury',
          costText:
              '${(42 - (_stats.intelligence ~/ 5) - (_stats.skills ~/ 6)).clamp(15, 48)}% Scandal Risk (-16% Approval if caught)',
          effectText: '+\$3,500 • +4 Wealth (No Approval loss if undetected)',
          subtitle: !hasActions ? 'No actions left this year — tap + Age' : '',
          enabled: hasActions,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            setState(() => _actionsLeftThisYear--);
            final int caughtChance =
                (42 - (_stats.intelligence ~/ 5) - (_stats.skills ~/ 6))
                    .clamp(15, 48);
            final bool caught = _random.nextInt(100) < caughtChance;
            if (!caught) {
              _applyChanges(
                cash: 3500,
                wealth: 4,
                title: 'Embezzled Royal Treasury (Undetected!)',
                detail:
                    'You discreetly siphoned \$3,500 from the royal vaults and covered your tracks — nobody noticed! (+\$3,500, +4 Wealth)',
                accentColor: const Color(0xFF5CF2C7),
              );
            } else {
              _applyChanges(
                title: 'Embezzlement Scandal Exposed!',
                detail:
                    'Royal auditors uncovered your missing treasury funds before you could hide them! Word leaked to the court. (-16% Approval)',
                accentColor: AppTheme.exitCoral,
              );
              _adjustRoyalApproval(-16, reason: 'being caught embezzling treasury funds');
            }
          },
        ),
        _SheetActionTile(
          icon: Icons.trending_up_rounded,
          color: const Color(0xFFFF9F68),
          title: 'Raise Kingdom Taxes  •  +\$2,200',
          subtitle: !hasActions
              ? 'No actions left this year — tap + Age'
              : '+\$2,200 • +3 Wealth • -16% Approval',
          enabled: hasActions,
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            setState(() => _actionsLeftThisYear--);
            _applyChanges(
              cash: 2200,
              wealth: 3,
              title: 'Raised Kingdom Taxes',
              detail:
                  'You decreed harsher taxes across the provinces, collecting \$2,200 while citizens grumbled. (-16% Approval)',
              accentColor: const Color(0xFFFF9F68),
            );
            _adjustRoyalApproval(-16, reason: 'raising kingdom taxes');
          },
        ),
        _SheetActionTile(
          icon: Icons.gavel_rounded,
          color: AppTheme.exitCoral,
          title: 'Punish Rival / Rebel Noble',
          subtitle: !hasActions
              ? 'No actions left this year — tap + Age'
              : '+4 Mana • +3 Skills • -15% Approval',
          enabled: hasActions,
          onTap: () {
            _playTap(ButtonSoundType.danger);
            Navigator.of(context).pop();
            setState(() => _actionsLeftThisYear--);
            _applyChanges(
              powers: 4,
              skills: 3,
              title: 'Punished a Rival Noble',
              detail:
                  'You ordered a public punishment to silence dissent. Fear spread across the court. (+4 Mana, +3 Skills, -15% Approval)',
              accentColor: AppTheme.exitCoral,
            );
            _adjustRoyalApproval(-15, reason: 'punishing rivals harshly');
          },
        ),
        _SheetActionTile(
          icon: Icons.military_tech_rounded,
          color: AppTheme.accentCyan,
          title: 'Battle Another Country (Chess War!)',
          subtitle: !hasActions
              ? 'No actions left this year — tap + Age'
              : 'Choose Easy, Hard, Insane (6×6), or Imperial War — Defeat risks Dethronement, Torture, Foreign Labor Jail, or Execution!',
          enabled: hasActions,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            _openChessWarDifficultySheet();
          },
        ),
      ],
    );
  }

  void _openChessWarDifficultySheet() {
    _showActionSheet(
      title: 'Choose War Difficulty',
      subtitle:
          'Higher tiers bring 6×6 boards, Queens & smarter enemy generals — and harsher punishments if you lose!',
      icon: Icons.military_tech_rounded,
      accentColor: const Color(0xFFFFD166),
      onBack: _openRoyalGovernmentSheet,
      children: ChessWarDifficulty.values.map((diff) {
        return _SheetActionTile(
          icon: Icons.military_tech_rounded,
          color: diff.color,
          title: '${diff.label}  •  +${_formatCash(diff.winReward)}',
          subtitle: switch (diff) {
            ChessWarDifficulty.easy =>
              '5×5 board • Weaker enemy • Defeat: War debt or Dethronement',
            ChessWarDifficulty.hard =>
              '5×5 full army • Defeat: Torture, Foreign Labor Jail, Dethroned, or Execution',
            ChessWarDifficulty.insane =>
              '6×6 with Queens + tactical AI • High reward, brutal defeat consequences!',
            ChessWarDifficulty.imperial =>
              '6×6 vs TWO Enemy Queens • Legend prestige, extreme risk of Execution!',
          },
          onTap: () async {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            const List<String> countries = [
              'Iron Empire',
              'Crimson Duchy',
              'Obsidian Republic',
              'Azure Dominion',
            ];
            final String enemy = countries[_random.nextInt(countries.length)];
            final bool? won = await showDialog<bool>(
              context: context,
              barrierDismissible: false,
              builder: (_) => RoyalWarChessDialog(
                enemyCountry: enemy,
                difficulty: diff,
              ),
            );
            if (!mounted || won == null) return;
            setState(() => _actionsLeftThisYear--);
            if (won) {
              final int landValue = switch (diff) {
                ChessWarDifficulty.easy => 18000,
                ChessWarDifficulty.hard => 38000,
                ChessWarDifficulty.insane => 75000,
                ChessWarDifficulty.imperial => 150000,
              };
              final List<_InventoryItem> treasures =
                  _warTreasuresForDifficulty(diff, enemy);
              setState(() {
                _addInventoryItem(
                  _InventoryItem(
                    id: 'conquered_${enemy.toLowerCase().replaceAll(' ', '_')}_${diff.name}',
                    name: 'Defeated $enemy Kingdom',
                    description:
                        'Conquered ${diff.name.toUpperCase()} Castle & Land — can be sold in Inventory!',
                    category: 'Land',
                    iconKey: 'castle',
                    sellValue: landValue,
                    consumable: false,
                    sellable: true,
                  ),
                );
                for (final t in treasures) {
                  _addInventoryItem(t);
                }
              });
              final String treasureNames =
                  treasures.map((t) => t.name).join(', ');
              _applyChanges(
                cash: diff.winReward,
                wealth: diff == ChessWarDifficulty.imperial ? 12 : 6,
                skills: diff == ChessWarDifficulty.easy ? 3 : 6,
                title: 'Conquered $enemy (${diff.name.toUpperCase()})!',
                detail:
                    'Captured the $enemy King! Claimed ${_formatCash(diff.winReward)}, Land (${_formatCash(landValue)}), and Treasures: $treasureNames (Inventory)!',
                accentColor: const Color(0xFF5CF2C7),
              );
              _adjustRoyalApproval(12, reason: 'military victory');
              await _showAppointRulerDialog(
                countryName: enemy,
                difficulty: diff,
              );
            } else {
              _applyWarDefeatPunishment(enemy: enemy, difficulty: diff);
            }
          },
        );
      }).toList(),
    );
  }

  List<_InventoryItem> _warTreasuresForDifficulty(
    ChessWarDifficulty diff,
    String enemy,
  ) {
    final List<_InventoryItem> pool = [
      _InventoryItem(
        id: 'treasure_arcane_wand',
        name: 'Sovereign Arcane Wand',
        description: '+16 Mana • +4 Intelligence',
        category: 'Treasure',
        iconKey: 'wand',
        sellValue: 4200,
        consumable: true,
        intelligenceDelta: 4,
        powersDelta: 16,
      ),
      _InventoryItem(
        id: 'treasure_imperial_grimoire',
        name: 'Forbidden Imperial Grimoire',
        description: '+10 Intelligence • +8 Mana',
        category: 'Treasure',
        iconKey: 'book',
        sellValue: 5000,
        consumable: true,
        intelligenceDelta: 10,
        powersDelta: 8,
      ),
      _InventoryItem(
        id: 'treasure_fallen_crown',
        name: 'Crown of the Fallen King',
        description: '+10 Wealth • +6 Skills',
        category: 'Treasure',
        iconKey: 'crown',
        sellValue: 7500,
        consumable: true,
        wealthDelta: 10,
        skillsDelta: 6,
      ),
      _InventoryItem(
        id: 'treasure_aegis_warblade',
        name: 'Aegis Warblade',
        description: '+10 Skills • +8 Health',
        category: 'Treasure',
        iconKey: 'blade',
        sellValue: 5500,
        consumable: true,
        healthDelta: 8,
        skillsDelta: 10,
      ),
    ];

    pool.shuffle(_random);
    final List<_InventoryItem> loot = [pool.first];
    if (diff == ChessWarDifficulty.insane ||
        diff == ChessWarDifficulty.imperial) {
      loot.add(
        _InventoryItem(
          id: 'treasure_empire_heart',
          name: 'Heart of $enemy Relic',
          description: '+20 Mana • +8 Health • +6 Intelligence',
          category: 'Treasure',
          iconKey: 'wand',
          sellValue: 11000,
          consumable: true,
          healthDelta: 8,
          intelligenceDelta: 6,
          powersDelta: 20,
        ),
      );
    }
    return loot;
  }

  Future<void> _showAppointRulerDialog({
    required String countryName,
    required ChessWarDifficulty difficulty,
  }) {
    final int baseTribute = switch (difficulty) {
      ChessWarDifficulty.easy => 900,
      ChessWarDifficulty.hard => 1600,
      ChessWarDifficulty.insane => 2800,
      ChessWarDifficulty.imperial => 4500,
    };
    const List<String> vassalTitles = [
      'King Cedric (Vassal)',
      'Queen Seraphina (Vassal)',
      'King Soren (Vassal)',
      'Queen Lyra (Vassal)',
    ];
    final String appointedKing =
        vassalTitles[_random.nextInt(vassalTitles.length)];

    return _showEventDialog(
      title: 'Rule Over $countryName',
      description:
          'You have conquered $countryName! Will you govern this kingdom yourself for maximum taxes & direct control, or appoint a loyal Vassal King to keep it stable?',
      icon: Icons.castle_rounded,
      accentColor: const Color(0xFFFFD166),
      actionsBuilder: (dialogContext) => [
        TextButton(
          onPressed: () {
            _playTap();
            Navigator.of(dialogContext).pop();
            setState(() {
              _conqueredKingdoms.add(
                _ConqueredKingdom(
                  name: countryName,
                  rulerTitle: appointedKing,
                  isSelfRuled: false,
                  baseTribute: baseTribute,
                  stability: 85,
                ),
              );
            });
            _applyChanges(
              title: 'Appointed $appointedKing',
              detail:
                  'You installed $appointedKing to govern $countryName, securing steady yearly tribute and high stability (85%).',
              accentColor: AppTheme.accentCyan,
            );
          },
          child: Text(
            'Appoint $appointedKing',
            style: const TextStyle(color: AppTheme.accentCyan),
          ),
        ),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFFFD166),
            foregroundColor: AppTheme.deepNight,
          ),
          onPressed: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(dialogContext).pop();
            setState(() {
              _conqueredKingdoms.add(
                _ConqueredKingdom(
                  name: countryName,
                  rulerTitle: '${widget.destiny.fullName} (Direct Rule)',
                  isSelfRuled: true,
                  baseTribute: baseTribute,
                  stability: 68,
                ),
              );
            });
            _applyChanges(
              title: 'Self-Rule Over $countryName',
              detail:
                  'You crowned yourself sovereign of $countryName! Manage taxes and kingdom upgrades in Royal Government → Conquered Kingdoms.',
              accentColor: const Color(0xFFFFD166),
            );
          },
          icon: const Icon(Icons.workspace_premium_rounded, size: 17),
          label: const Text('Govern Yourself'),
        ),
      ],
    );
  }

  void _openCityEconomySheet() {
    final bool hasActions = _actionsLeftThisYear > 0;
    final int bloomCost = 4500 + (_cityCount * 1500);
    final int newCityCost = 18000 * _cityCount;
    final int drainGain = 5500 * _cityCount;

    _showActionSheet(
      title: 'Cities & Economy ($_cityCount ${_cityCount == 1 ? 'City' : 'Cities'})',
      subtitle:
          'Prosperity: $_cityProsperity% ($_cityStatusLabel) • Tax: $_taxRateLabel • Est. Yearly Tax: ${_formatCash(_yearlyCityTaxIncome)}',
      icon: Icons.location_city_rounded,
      accentColor: const Color(0xFF5CF2C7),
      onBack: _openRoyalGovernmentSheet,
      children: [
        StatefulBuilder(
          builder: (BuildContext ctx, StateSetter setSliderState) {
            final Color taxColor = switch (_taxRate) {
              1 => const Color(0xFF5CF2C7),
              2 => AppTheme.accentCyan,
              3 => const Color(0xFFFFD166),
              _ => AppTheme.exitCoral,
            };
            final String taxImpact = switch (_taxRate) {
              1 => '+5 Prosperity/yr • +2% Approval/yr (Cities Bloom)',
              2 => '+1 Prosperity/yr • Balanced steady income',
              3 => '-4 Prosperity/yr • -3% Approval/yr (Cities Strain)',
              _ => '-9 Prosperity/yr • -6% Approval/yr (Cities Suffer)',
            };
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: AppTheme.deepNight.withValues(alpha: 0.7),
                border: Border.all(color: taxColor.withValues(alpha: 0.45)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.tune_rounded, color: taxColor, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            AppStrings.t('Tax Bracket'),
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.softWhite,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: taxColor.withValues(alpha: 0.18),
                          border: Border.all(
                            color: taxColor.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Text(
                          '$_taxRateLabel  •  ${_formatCash(_yearlyCityTaxIncome)}/yr',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: taxColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Slider.adaptive(
                    value: _taxRate.toDouble(),
                    min: 1,
                    max: 4,
                    divisions: 3,
                    activeColor: taxColor,
                    label: _taxRateLabel,
                    onChanged: (double value) {
                      final int next = value.round().clamp(1, 4);
                      if (next == _taxRate) return;
                      _playTap();
                      setState(() => _taxRate = next);
                      setSliderState(() {});
                      _persistSave();
                    },
                  ),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('10%',
                          style: TextStyle(
                              fontSize: 10, color: AppTheme.mutedText)),
                      Text('20%',
                          style: TextStyle(
                              fontSize: 10, color: AppTheme.mutedText)),
                      Text('35%',
                          style: TextStyle(
                              fontSize: 10, color: AppTheme.mutedText)),
                      Text('50%',
                          style: TextStyle(
                              fontSize: 10, color: AppTheme.mutedText)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    taxImpact,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: taxColor,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        _SheetActionTile(
          icon: Icons.park_rounded,
          color: const Color(0xFF5CF2C7),
          title: 'Invest in City Bloom',
          costText: _formatCash(bloomCost),
          effectText: '+15 City Prosperity • +5% Approval • Higher Yearly Tax',
          subtitle: !hasActions
              ? 'No actions left this year — tap + Age'
              : _cash < bloomCost
                  ? 'Not enough cash'
                  : _cityProsperity >= 100
                      ? 'Cities are already at peak prosperity (100%)'
                      : '',
          enabled: hasActions && _cash >= bloomCost && _cityProsperity < 100,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            setState(() {
              _actionsLeftThisYear--;
              _cityProsperity = (_cityProsperity + 15).clamp(0, 100);
            });
            _applyChanges(
              cash: -bloomCost,
              wealth: 2,
              title: 'Cities Flourish & Bloom!',
              detail:
                  'Invested ${_formatCash(bloomCost)} into markets, roads, and guilds! City Prosperity is now $_cityProsperity% ($_cityStatusLabel). Yearly tax: ${_formatCash(_yearlyCityTaxIncome)}.',
              accentColor: const Color(0xFF5CF2C7),
            );
            _adjustRoyalApproval(5, reason: 'making your cities bloom');
          },
        ),
        _SheetActionTile(
          icon: Icons.add_business_rounded,
          color: AppTheme.accentCyan,
          title: 'Found New Royal City (City #${_cityCount + 1})',
          costText: _formatCash(newCityCost),
          effectText: '+1 City • Major Yearly Tax Boost • +6% Approval • +5 Wealth',
          subtitle: !hasActions
              ? 'No actions left this year — tap + Age'
              : _cash < newCityCost
                  ? 'Not enough cash'
                  : '',
          enabled: hasActions && _cash >= newCityCost,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            setState(() {
              _actionsLeftThisYear--;
              _cityCount++;
            });
            _applyChanges(
              cash: -newCityCost,
              wealth: 5,
              title: 'Founded City #$_cityCount!',
              detail:
                  'Spent ${_formatCash(newCityCost)} to charter a brand-new royal city! Your realm now spans $_cityCount cities earning ${_formatCash(_yearlyCityTaxIncome)}/yr in taxes.',
              accentColor: AppTheme.accentCyan,
            );
            _adjustRoyalApproval(6, reason: 'founding a new royal city');
          },
        ),
        _SheetActionTile(
          icon: Icons.warning_amber_rounded,
          color: AppTheme.exitCoral,
          title: 'Drain City Coffers (Make Cities Suffer)',
          costText: '18 City Prosperity • 10% Approval',
          effectText: '+${_formatCash(drainGain)} immediately • +3 Wealth',
          subtitle: !hasActions
              ? 'No actions left this year — tap + Age'
              : _cityProsperity <= 10
                  ? 'Cities are too devastated to drain further'
                  : '',
          enabled: hasActions && _cityProsperity > 10,
          onTap: () {
            _playTap(ButtonSoundType.danger);
            Navigator.of(context).pop();
            setState(() {
              _actionsLeftThisYear--;
              _cityProsperity = (_cityProsperity - 18).clamp(0, 100);
            });
            _applyChanges(
              cash: drainGain,
              wealth: 3,
              title: 'Drained City Coffers',
              detail:
                  'Seized ${_formatCash(drainGain)} from your $_cityCount ${_cityCount == 1 ? 'city' : 'cities'}. Citizens suffer as Prosperity drops to $_cityProsperity% ($_cityStatusLabel).',
              accentColor: AppTheme.exitCoral,
            );
            _adjustRoyalApproval(-10, reason: 'draining city coffers');
          },
        ),
      ],
    );
  }

  void _openKingdomDefenseSheet() {
    final bool hasActions = _actionsLeftThisYear > 0;
    final int defendChance =
        (20 + (_kingdomDefense * 0.72)).round().clamp(20, 92);
    final bool isBenevolent = _royalApproval >= 70;
    final bool isTyrant = _royalApproval < 45;
    final double scale = 1.0 + ((_kingdomDefense ~/ 20) * 0.45);
    final double moralDiscount = isBenevolent ? 0.80 : 1.0;

    final int wallCost = (3500 * scale * moralDiscount).round();
    final int garrisonCost = (6000 * scale * moralDiscount).round();
    final int barrierCost = (9500 * scale * moralDiscount).round();
    final int militiaCost = (2200 * scale).round();
    final int tyrantCost = (2500 * scale).round();
    final int imperialCost = (5500 * scale).round();
    final int imperialGain = (12 + (_conqueredKingdoms.length * 4)).clamp(12, 32);

    final String moralityTag = isBenevolent
        ? 'Benevolent Ruler (-20% Cost)'
        : isTyrant
            ? 'Ruthless Tyrant'
            : 'Balanced Ruler';

    _showActionSheet(
      title: 'Kingdom Defense System ($_kingdomDefense/100)',
      subtitle:
          '$moralityTag • Auto-defend: $defendChance% • Conquered: ${_conqueredKingdoms.length}',
      icon: Icons.shield_rounded,
      accentColor: AppTheme.accentCyan,
      onBack: _openRoyalGovernmentSheet,
      children: [
        _SheetActionTile(
          icon: Icons.fort_rounded,
          color: AppTheme.accentCyan,
          title: 'Fortify Castle Walls',
          costText: _formatCash(wallCost),
          effectText: '+10 Kingdom Defense • +2% Royal Approval',
          subtitle: !hasActions
              ? 'No actions left this year — tap + Age'
              : _cash < wallCost
                  ? 'Not enough cash'
                  : '',
          enabled: hasActions && _cash >= wallCost && _kingdomDefense < 100,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            setState(() {
              _actionsLeftThisYear--;
              _kingdomDefense = (_kingdomDefense + 10).clamp(0, 100);
            });
            _applyChanges(
              cash: -wallCost,
              title: 'Fortified Castle Walls',
              detail:
                  'Spent ${_formatCash(wallCost)} reinforcing the outer walls! Kingdom Defense is now $_kingdomDefense/100. (+2% Approval)',
              accentColor: AppTheme.accentCyan,
            );
            _adjustRoyalApproval(2, reason: 'strengthening kingdom walls');
          },
        ),
        _SheetActionTile(
          icon: Icons.military_tech_rounded,
          color: const Color(0xFF5CF2C7),
          title: 'Train Royal Garrison',
          costText: _formatCash(garrisonCost),
          effectText: '+15 Kingdom Defense • +3 Skills',
          subtitle: !hasActions
              ? 'No actions left this year — tap + Age'
              : _cash < garrisonCost
                  ? 'Not enough cash'
                  : '',
          enabled: hasActions && _cash >= garrisonCost && _kingdomDefense < 100,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            setState(() {
              _actionsLeftThisYear--;
              _kingdomDefense = (_kingdomDefense + 15).clamp(0, 100);
            });
            _applyChanges(
              cash: -garrisonCost,
              skills: 3,
              title: 'Trained Royal Garrison',
              detail:
                  'Invested ${_formatCash(garrisonCost)} in elite garrison soldiers! Kingdom Defense rose to $_kingdomDefense/100. (+3 Skills)',
              accentColor: const Color(0xFF5CF2C7),
            );
          },
        ),
        _SheetActionTile(
          icon: Icons.bolt_rounded,
          color: AppTheme.accentLavender,
          title: 'Arcane Defense Barrier',
          costText: '${_formatCash(barrierCost)} • 18 Mana',
          effectText: '+22 Kingdom Defense • +4% Royal Approval',
          subtitle: !hasActions
              ? 'No actions left this year — tap + Age'
              : _cash < barrierCost
                  ? 'Not enough cash'
                  : _stats.powers < 18
                      ? 'Need 18 Mana (You have ${_stats.powers})'
                      : '',
          enabled: hasActions &&
              _cash >= barrierCost &&
              _stats.powers >= 18 &&
              _kingdomDefense < 100,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            setState(() {
              _actionsLeftThisYear--;
              _kingdomDefense = (_kingdomDefense + 22).clamp(0, 100);
            });
            _applyChanges(
              cash: -barrierCost,
              powers: -18,
              title: 'Raised Arcane Defense Barrier',
              detail:
                  'Channeled 18 Mana and ${_formatCash(barrierCost)} to weave an arcane shield! Kingdom Defense is now $_kingdomDefense/100. (+4% Approval)',
              accentColor: AppTheme.accentLavender,
            );
            _adjustRoyalApproval(4, reason: 'erecting an arcane shield');
          },
        ),
        if (isBenevolent)
          _SheetActionTile(
            icon: Icons.volunteer_activism_rounded,
            color: const Color(0xFF5CF2C7),
            title: 'Volunteer Citizens\' Militia (Good Morality)',
            costText: _formatCash(militiaCost),
            effectText: '+14 Kingdom Defense • +4% Approval • +5 City Prosperity',
            subtitle: !hasActions
                ? 'No actions left this year — tap + Age'
                : _cash < militiaCost
                    ? 'Not enough cash'
                    : 'Unlocked by high Royal Approval (≥70%)!',
            enabled: hasActions && _cash >= militiaCost && _kingdomDefense < 100,
            onTap: () {
              _playTap(ButtonSoundType.primary);
              Navigator.of(context).pop();
              setState(() {
                _actionsLeftThisYear--;
                _kingdomDefense = (_kingdomDefense + 14).clamp(0, 100);
                _cityProsperity = (_cityProsperity + 5).clamp(0, 100);
              });
              _applyChanges(
                cash: -militiaCost,
                title: 'Rallied Volunteer Militia',
                detail:
                    'Devoted citizens rallied to defend your benevolent reign! Kingdom Defense is now $_kingdomDefense/100. (+4% Approval, +5 Prosperity)',
                accentColor: const Color(0xFF5CF2C7),
              );
              _adjustRoyalApproval(4, reason: 'inspiring volunteer defenders');
            },
          ),
        if (isTyrant)
          _SheetActionTile(
            icon: Icons.gavel_rounded,
            color: AppTheme.exitCoral,
            title: 'Iron Conscription & Dread Walls (Tyrant)',
            costText: '${_formatCash(tyrantCost)} • 6% Approval • 8 Prosperity',
            effectText: '+18 Kingdom Defense',
            subtitle: !hasActions
                ? 'No actions left this year — tap + Age'
                : _cash < tyrantCost
                    ? 'Not enough cash'
                    : 'Unlocked by ruthless reign (Approval <45%)',
            enabled: hasActions && _cash >= tyrantCost && _kingdomDefense < 100,
            onTap: () {
              _playTap(ButtonSoundType.danger);
              Navigator.of(context).pop();
              setState(() {
                _actionsLeftThisYear--;
                _kingdomDefense = (_kingdomDefense + 18).clamp(0, 100);
                _cityProsperity = (_cityProsperity - 8).clamp(0, 100);
              });
              _applyChanges(
                cash: -tyrantCost,
                title: 'Forced Iron Conscription',
                detail:
                    'Drafted forced labor to erect dread walls! Kingdom Defense surged to $_kingdomDefense/100 while cities suffered. (-6% Approval, -8 Prosperity)',
                accentColor: AppTheme.exitCoral,
              );
              _adjustRoyalApproval(-6, reason: 'forced conscription');
            },
          ),
        if (_conqueredKingdoms.isNotEmpty)
          _SheetActionTile(
            icon: Icons.castle_rounded,
            color: const Color(0xFFFFD166),
            title:
                'Imperial War Fortifications (${_conqueredKingdoms.length} Conquered)',
            costText: _formatCash(imperialCost),
            effectText: '+$imperialGain Kingdom Defense • +3 Skills',
            subtitle: !hasActions
                ? 'No actions left this year — tap + Age'
                : _cash < imperialCost
                    ? 'Not enough cash'
                    : 'Scales stronger with every conquered kingdom!',
            enabled:
                hasActions && _cash >= imperialCost && _kingdomDefense < 100,
            onTap: () {
              _playTap(ButtonSoundType.primary);
              Navigator.of(context).pop();
              setState(() {
                _actionsLeftThisYear--;
                _kingdomDefense = (_kingdomDefense + imperialGain).clamp(0, 100);
              });
              _applyChanges(
                cash: -imperialCost,
                skills: 3,
                title: 'Built Imperial War Fortifications',
                detail:
                    'Used warspoils & engineers from your ${_conqueredKingdoms.length} conquered realm${_conqueredKingdoms.length == 1 ? '' : 's'} to boost Kingdom Defense to $_kingdomDefense/100!',
                accentColor: const Color(0xFFFFD166),
              );
            },
          ),
      ],
    );
  }

  void _openRoyalMarriageSheet() {
    final bool hasSpouse = _family.any(
      (m) =>
          m.isAlive &&
          (m.relation == 'Royal Wife' || m.relation == 'Royal Husband'),
    );
    final int concubineCount =
        _family.where((m) => m.isAlive && m.relation == 'Concubine').length;
    final bool playerIsBoy = widget.destiny.gender == CharacterGender.boy;
    final String spouseRelation = playerIsBoy ? 'Royal Wife' : 'Royal Husband';
    final CharacterGender spouseGender =
        playerIsBoy ? CharacterGender.girl : CharacterGender.boy;

    const List<({String kingdom, String femaleName, String maleName})>
        royalSuitors = [
      (
        kingdom: 'Iron Empire',
        femaleName: 'Princess Isolde',
        maleName: 'Prince Cassian',
      ),
      (
        kingdom: 'Crimson Duchy',
        femaleName: 'Duchess Evelina',
        maleName: 'Duke Valerius',
      ),
      (
        kingdom: 'Azure Dominion',
        femaleName: 'Princess Aurelia',
        maleName: 'Prince Lucian',
      ),
      (
        kingdom: 'Obsidian Republic',
        femaleName: 'Lady Selene',
        maleName: 'Lord Alaric',
      ),
    ];

    _showActionSheet(
      title: 'Royal Marriage & Court',
      subtitle:
          'Balance: ${_formatCash(_cash)} • Concubines: $concubineCount/3 • Open Bond to try for a baby!',
      icon: Icons.favorite_rounded,
      accentColor: const Color(0xFFFF85C0),
      onBack: _openRoyalGovernmentSheet,
      children: [
        if (!hasSpouse)
          ...royalSuitors.map((suitor) {
            final String name =
                playerIsBoy ? suitor.femaleName : suitor.maleName;
            final bool canAfford = _cash >= 2000;
            return _SheetActionTile(
              icon: Icons.workspace_premium_rounded,
              color: const Color(0xFFFFD166),
              title: 'Marry $name (${suitor.kingdom})  •  \$2,000',
              subtitle: canAfford
                  ? 'Royal alliance (+10% Approval) • Joins your Bond as $spouseRelation'
                  : 'Need \$2,000 for Royal Wedding',
              enabled: canAfford,
              onTap: () {
                _playTap(ButtonSoundType.primary);
                Navigator.of(context).pop();
                setState(() {
                  final _FamilyMember royalSpouse = _FamilyMember(
                    name: '$name of ${suitor.kingdom}',
                    relation: spouseRelation,
                    gender: spouseGender,
                    age: (_age - 2 + _random.nextInt(5)).clamp(18, 55),
                    bond: 75 + _random.nextInt(15),
                  );
                  _assignRandomFinances(royalSpouse, richBias: true);
                  _assignRandomGenes(royalSpouse, originId: 'royalty');
                  _family.add(royalSpouse);
                });
                _applyChanges(
                  cash: -2000,
                  wealth: 4,
                  title: 'Royal Wedding with $name!',
                  detail:
                      'You married $name of ${suitor.kingdom} in a grand ceremony! Open Bond to spend time and try for a royal heir. (+10% Approval)',
                  accentColor: const Color(0xFFFFD166),
                );
                _adjustRoyalApproval(10, reason: 'grand royal marriage');
              },
            );
          })
        else
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: AppTheme.deepNight.withValues(alpha: 0.55),
              border: Border.all(
                color: const Color(0xFFFFD166).withValues(alpha: 0.4),
              ),
            ),
            child: const Text(
              'You are already married! Open Bond and tap your Royal Spouse to try for a baby.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5, color: AppTheme.mutedText),
            ),
          ),
        _SheetActionTile(
          icon: Icons.auto_awesome_rounded,
          color: const Color(0xFFFF85C0),
          title: 'Take a Royal Concubine ($concubineCount/3)  •  \$1,000',
          subtitle: concubineCount >= 3
              ? 'Maximum 3 concubines in your Royal Court'
              : _cash < 1000
                  ? 'Need \$1,000 court stipend'
                  : 'Joins Bond as Concubine (can have royal children; -10 Bond with Spouse if married)',
          enabled: concubineCount < 3 && _cash >= 1000,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            const List<String> femaleConcubines = [
              'Lady Mireille',
              'Lady Mei',
              'Lady Rosalia',
              'Lady Camille',
              'Lady Astrid',
            ];
            const List<String> maleConcubines = [
              'Lord Dorian',
              'Lord Renzo',
              'Lord Sebastian',
              'Lord Julian',
              'Lord Adrian',
            ];
            final List<String> pool =
                playerIsBoy ? femaleConcubines : maleConcubines;
            final String name = pool[_random.nextInt(pool.length)];
            setState(() {
              for (final m in _family) {
                if (m.isAlive &&
                    (m.relation == 'Royal Wife' ||
                        m.relation == 'Royal Husband')) {
                  m.bond = (m.bond - 10).clamp(0, 100);
                }
              }
              final _FamilyMember concubine = _FamilyMember(
                name: name,
                relation: 'Concubine',
                gender: spouseGender,
                age: (_age - 2 + _random.nextInt(5)).clamp(18, 45),
                bond: 70 + _random.nextInt(20),
              );
              _assignRandomFinances(concubine, richBias: true);
              _assignRandomGenes(concubine, originId: 'royalty');
              _family.add(concubine);
            });
            _applyChanges(
              cash: -1000,
              title: 'Welcomed Concubine $name',
              detail:
                  '$name joined your royal court as a Concubine! Open Bond to spend time or try for a baby.',
              accentColor: const Color(0xFFFF85C0),
            );
          },
        ),
      ],
    );
  }

  void _openConqueredKingdomsSheet() {
    _showActionSheet(
      title: 'Conquered Kingdoms (${_conqueredKingdoms.length})',
      subtitle:
          'Collect taxes, invest to upgrade realms, or appoint a new Vassal King.',
      icon: Icons.castle_rounded,
      accentColor: const Color(0xFF5CF2C7),
      onBack: _openRoyalGovernmentSheet,
      children: _conqueredKingdoms.map((kingdom) {
        return _SheetActionTile(
          icon: Icons.castle_rounded,
          color: kingdom.isSelfRuled
              ? const Color(0xFFFFD166)
              : AppTheme.accentCyan,
          title: '${kingdom.name}  •  Lv.${kingdom.level}',
          subtitle:
              'Ruler: ${kingdom.rulerTitle} • Stability ${kingdom.stability}% • Tribute ${_formatCash(kingdom.yearlyTribute)}/yr',
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openManageKingdomSheet(kingdom);
          },
        );
      }).toList(),
    );
  }

  void _openManageKingdomSheet(_ConqueredKingdom kingdom) {
    final bool hasActions = _actionsLeftThisYear > 0;
    final int taxHaul = (kingdom.yearlyTribute * 1.35).round();
    final int upgradeCost = 1200 * kingdom.level;

    _showActionSheet(
      title: '${kingdom.name} (Lv.${kingdom.level})',
      subtitle:
          'Ruler: ${kingdom.rulerTitle} • Stability: ${kingdom.stability}% • Tribute: ${_formatCash(kingdom.yearlyTribute)}/yr',
      icon: Icons.castle_rounded,
      accentColor: const Color(0xFFFFD166),
      onBack: _openConqueredKingdomsSheet,
      children: [
        _SheetActionTile(
          icon: Icons.payments_rounded,
          color: const Color(0xFFFFD166),
          title: 'Collect Extra Taxes  •  +${_formatCash(taxHaul)}',
          subtitle: kingdom.taxedThisYear
              ? 'Already taxed this year — tap + Age'
              : !hasActions
                  ? 'No actions left this year — tap + Age'
                  : '+${_formatCash(taxHaul)} • -12% Stability',
          enabled: hasActions && !kingdom.taxedThisYear,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            setState(() {
              _actionsLeftThisYear--;
              kingdom.taxedThisYear = true;
              kingdom.stability = (kingdom.stability - 12).clamp(10, 100);
            });
            _applyChanges(
              cash: taxHaul,
              wealth: 2,
              title: 'Taxed ${kingdom.name}',
              detail:
                  'Collected ${_formatCash(taxHaul)} in taxes from ${kingdom.name}. (Stability ${kingdom.stability}%)',
              accentColor: const Color(0xFFFFD166),
            );
          },
        ),
        _SheetActionTile(
          icon: Icons.upgrade_rounded,
          color: const Color(0xFF5CF2C7),
          title: 'Improve Kingdom (Lv.${kingdom.level + 1})  •  ${_formatCash(upgradeCost)}',
          subtitle: !hasActions
              ? 'No actions left this year — tap + Age'
              : _cash < upgradeCost
                  ? 'Need ${_formatCash(upgradeCost)} (Boosts yearly tribute & +15% Stability)'
                  : 'Boosts yearly tribute & +15% Stability, +4% Royal Approval',
          enabled: hasActions && _cash >= upgradeCost,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            setState(() {
              _actionsLeftThisYear--;
              kingdom.level++;
              kingdom.stability = (kingdom.stability + 15).clamp(0, 100);
            });
            _applyChanges(
              cash: -upgradeCost,
              wealth: 3,
              title: 'Upgraded ${kingdom.name} to Lv.${kingdom.level}',
              detail:
                  'Built roads, markets, and defenses in ${kingdom.name}! Yearly tribute is now ${_formatCash(kingdom.yearlyTribute)}/yr.',
              accentColor: const Color(0xFF5CF2C7),
            );
            _adjustRoyalApproval(4, reason: 'improving conquered realms');
          },
        ),
        if (_family.any(
          (m) => m.isAlive && _isChildRelation(m.relation) && m.age >= 18,
        ))
          _SheetActionTile(
            icon: Icons.workspace_premium_rounded,
            color: const Color(0xFFFFD166),
            title: 'Pass Throne of ${kingdom.name} to Adult Child',
            subtitle:
                'Crown one of your Age 18+ children as King/Queen of ${kingdom.name} (+20% Stability)',
            onTap: () {
              _playTap();
              Navigator.of(context).pop();
              final List<_FamilyMember> adultChildren = _family
                  .where(
                    (m) =>
                        m.isAlive &&
                        _isChildRelation(m.relation) &&
                        m.age >= 18,
                  )
                  .toList();
              _showActionSheet(
                title: 'Crown Ruler of ${kingdom.name}',
                subtitle: 'Choose an adult child (Age 18+) to take the throne.',
                icon: Icons.workspace_premium_rounded,
                accentColor: const Color(0xFFFFD166),
                onBack: () => _openManageKingdomSheet(kingdom),
                children: adultChildren.map((child) {
                  final String royalTitle =
                      child.gender == CharacterGender.boy ? 'King' : 'Queen';
                  return _SheetActionTile(
                    icon: child.gender.icon,
                    color: const Color(0xFFFFD166),
                    title: 'Crown $royalTitle ${child.name} (Age ${child.age})',
                    subtitle: '+20% Stability • +15 Bond • Royal Heir Rule',
                    onTap: () {
                      _playTap(ButtonSoundType.primary);
                      Navigator.of(context).pop();
                      setState(() {
                        kingdom.isSelfRuled = true;
                        kingdom.rulerTitle =
                            '$royalTitle ${child.name} (Royal Heir)';
                        kingdom.stability =
                            (kingdom.stability + 20).clamp(0, 100);
                        child.bond = (child.bond + 15).clamp(0, 100);
                      });
                      _applyChanges(
                        title:
                            'Crowned $royalTitle ${child.name} of ${kingdom.name}!',
                        detail:
                            'You passed the throne of ${kingdom.name} to ${child.name}! Stability rose to ${kingdom.stability}% and tribute is ${_formatCash(kingdom.yearlyTribute)}/yr.',
                        accentColor: const Color(0xFFFFD166),
                      );
                      _adjustRoyalApproval(6, reason: 'crowning a royal heir');
                    },
                  );
                }).toList(),
              );
            },
          ),
        _SheetActionTile(
          icon: Icons.swap_horiz_rounded,
          color: AppTheme.accentCyan,
          title: kingdom.isSelfRuled
              ? 'Appoint a Loyal Vassal King'
              : 'Take Over & Govern Yourself',
          subtitle: kingdom.isSelfRuled
              ? 'Hands over day-to-day rule (+15% Stability, steady tribute)'
              : 'Increases yearly tribute (+30%) under your direct rule',
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            setState(() {
              if (kingdom.isSelfRuled) {
                kingdom.isSelfRuled = false;
                kingdom.rulerTitle = 'Appointed Vassal King';
                kingdom.stability = (kingdom.stability + 15).clamp(0, 100);
              } else {
                kingdom.isSelfRuled = true;
                kingdom.rulerTitle = '${widget.destiny.fullName} (Direct Rule)';
              }
            });
            _applyChanges(
              title: 'Changed Ruler of ${kingdom.name}',
              detail:
                  '${kingdom.name} is now governed by ${kingdom.rulerTitle}. Yearly tribute: ${_formatCash(kingdom.yearlyTribute)}/yr.',
              accentColor: AppTheme.accentCyan,
            );
          },
        ),
      ],
    );
  }

  void _applyWarDefeatPunishment({
    required String enemy,
    required ChessWarDifficulty difficulty,
  }) {
    final int roll = _random.nextInt(100);
    final int executeChance = switch (difficulty) {
      ChessWarDifficulty.easy => 0,
      ChessWarDifficulty.hard => 15,
      ChessWarDifficulty.insane => 25,
      ChessWarDifficulty.imperial => 35,
    };

    if (roll < executeChance) {
      // Executed by the conquering country!
      _applyChanges(
        health: -100,
        title: 'Executed by $enemy!',
        detail:
            'After your crushing defeat in war, $enemy troops stormed the palace and publicly executed you.',
        accentColor: AppTheme.exitCoral,
      );
      return;
    }

    if (roll < executeChance + 30) {
      // Captured & thrown into Foreign Labor Prison (bypasses Royal Immunity!)
      final int laborYears = switch (difficulty) {
        ChessWarDifficulty.easy => 2 + _random.nextInt(2),
        ChessWarDifficulty.hard => 4 + _random.nextInt(3),
        ChessWarDifficulty.insane => 6 + _random.nextInt(4),
        ChessWarDifficulty.imperial => 8 + _random.nextInt(5),
      };
      setState(() {
        _isDethroned = true;
        _jailYearsRemaining += laborYears;
        _jailCrime = 'War Prisoner ($enemy Labor Camp)';
        _currentJob = null;
      });
      _applyChanges(
        cash: -2000,
        health: -14,
        title: 'Captured by $enemy — Foreign Labor Prison!',
        detail:
            '$enemy stripped your crown and threw you into a Foreign Labor Prison for $laborYears years of grueling forced labor! (-14 Health, -\$2,000)',
        accentColor: AppTheme.exitCoral,
      );
      return;
    }

    if (roll < executeChance + 60) {
      // Tortured in enemy dungeons
      _applyChanges(
        cash: -2500,
        health: -32,
        powers: -15,
        title: 'Tortured by $enemy!',
        detail:
            '$enemy soldiers captured and tortured you before your kingdom paid a \$2,500 ransom for your release. (-32 Health, -15 Mana, -22% Approval)',
        accentColor: AppTheme.exitCoral,
      );
      _adjustRoyalApproval(-22, reason: 'humiliating war defeat to $enemy');
      return;
    }

    // Dethroned by your own furious people
    setState(() => _isDethroned = true);
    _applyChanges(
      cash: -2000,
      health: -12,
      wealth: -20,
      title: 'Dethroned After Losing War to $enemy!',
      detail:
          'Following your defeat against $enemy, furious nobles staged a coup and stripped your family of the crown! (-12 Health, -\$2,000, -20 Wealth)',
      accentColor: AppTheme.exitCoral,
    );
  }

  void _openJobsSheet() {
    if (_isActiveRoyal) return;
    if (_isGuildMember) {
      _showActionSheet(
        title: 'Careers & Jobs (Locked)',
        subtitle:
            'You can only choose ONE path: Adventurer OR Job! Retire from the Adventurers Guild first to apply for a regular Job.',
        icon: Icons.work_off_rounded,
        accentColor: const Color(0xFFFFD166),
        onBack: _openCareerCategorySheet,
        children: [
          _SheetActionTile(
            icon: Icons.shield_rounded,
            color: const Color(0xFF5CF2C7),
            title: 'Open Adventurers Guild (Retire First)',
            subtitle:
                'Currently Rank ${_guildRank.replaceAll('-Rank', '')} Adventurer • Retire to switch to a Job (your Guild rank stays on record)',
            onTap: () {
              _playTap();
              Navigator.of(context).pop();
              _openAdventurersGuildSheet();
            },
          ),
        ],
      );
      return;
    }
    final bool hasActions = _actionsLeftThisYear > 0;
    if (_currentJob != null) {
      final _JobRole job = _currentJob!;
      if (_workPeople.isEmpty) {
        _workPeople = _generateWorkPeople();
      }
      final int successChance = _jobSchemeSuccessChance(job);
      final bool hasSynergy = _origin.id == job.synergyOriginId;
      final int salary = _effectiveJobSalary(job);
      final int shiftPay = _effectiveShiftPay(job);
      final bool canPromote = _jobRankLevel < _jobRankTitles.length - 1;
      final int requiredShifts = (_jobRankLevel + 1) * 2;
      final _FamilyMember? supervisor = _workPeople
          .where((p) => p.relation == 'Supervisor' && p.isAlive)
          .cast<_FamilyMember?>()
          .firstOrNull;
      final int supBond = supervisor?.bond ?? 65;
      final int promoteChance = (28 +
              (_stats.skills ~/ 4) +
              (_stats.intelligence ~/ 5) +
              (supBond ~/ 3) +
              (_jobShiftsWorked * 3))
          .clamp(18, 92);
      final String nextRankTitle = canPromote
          ? _jobRankTitles[_jobRankLevel + 1]
          : _currentJobRankTitle;
      final int livingWorkCount = _workPeople.where((p) => p.isAlive).length;

      _showActionSheet(
        title: '${job.title} ($_currentJobRankTitle)',
        subtitle:
            '${job.sector} • ${_formatCash(salary)}/yr • Shifts: $_jobShiftsWorked',
        icon: job.icon,
        accentColor: const Color(0xFF5CF2C7),
        onBack: _openCareerCategorySheet,
        children: [
          _SheetActionTile(
            icon: Icons.groups_rounded,
            color: AppTheme.accentCyan,
            title: 'Workplace Bonds: Supervisor & Colleagues ($livingWorkCount)',
            subtitle: _jobRankLevel >= 3
                ? 'You are a $_currentJobRankTitle! Mentor & manage your team of Colleagues'
                : 'Build bond with your Supervisor (${supervisor?.bond ?? 0}%) & Colleagues to boost promotion!',
            onTap: () {
              _playTap();
              Navigator.of(context).pop();
              _openWorkplaceBondsSheet();
            },
          ),
          _SheetActionTile(
            icon: Icons.work_outline_rounded,
            color: const Color(0xFF5CF2C7),
            title: 'Work Shift',
            costText: '7 Health',
            effectText: '+${_formatCash(shiftPay)} • +3 Skills • +1 Shift Progress',
            subtitle: !hasActions ? 'No actions left this year — tap + Age' : '',
            enabled: hasActions,
            onTap: () {
              _playTap();
              Navigator.of(context).pop();
              setState(() {
                _actionsLeftThisYear--;
                _jobShiftsWorked++;
              });
              _applyChanges(
                cash: shiftPay,
                skills: 3,
                health: -7,
                wealth: 1,
                stress: 5,
                title: 'Worked as ${job.title} ($_currentJobRankTitle)',
                detail:
                    'You put in a solid shift in ${job.sector}. (-7 Health, +5 Stress, +${_formatCash(shiftPay)}, +3 Skills)',
                accentColor: const Color(0xFF5CF2C7),
              );
            },
          ),
          if (canPromote)
            _SheetActionTile(
              icon: Icons.trending_up_rounded,
              color: const Color(0xFFFFD166),
              title: 'Apply for Promotion → $nextRankTitle ($promoteChance%)',
              costText: 'Need $requiredShifts Shifts (Have $_jobShiftsWorked)',
              effectText:
                  'Climb to $nextRankTitle (+30%–40% Salary & Shift Pay!)',
              subtitle: !hasActions
                  ? 'No actions left this year — tap + Age'
                  : _jobShiftsWorked < requiredShifts
                      ? 'Work ${requiredShifts - _jobShiftsWorked} more shift(s) first'
                      : 'Higher Supervisor Bond, Skills & Intelligence raise success!',
              enabled: hasActions && _jobShiftsWorked >= requiredShifts,
              onTap: () {
                _playTap(ButtonSoundType.primary);
                Navigator.of(context).pop();
                setState(() => _actionsLeftThisYear--);
                if (_random.nextInt(100) < promoteChance) {
                  setState(() {
                    _jobRankLevel++;
                    if (_jobRankLevel == 3 && supervisor != null) {
                      supervisor.relation = 'Senior Director';
                    }
                  });
                  final int newSal = _effectiveJobSalary(job);
                  _applyChanges(
                    wealth: 3,
                    skills: 2,
                    stress: -12,
                    title: 'Promoted to $_currentJobRankTitle!',
                    detail:
                        'Congratulations! You climbed the career ladder at ${job.title} and became $_currentJobRankTitle! New salary: ${_formatCash(newSal)}/yr. (-12 Stress)',
                    accentColor: const Color(0xFFFFD166),
                  );
                } else {
                  _applyChanges(
                    health: -2,
                    stress: 10,
                    title: 'Promotion Denied',
                    detail:
                        'Management turned down your promotion to $nextRankTitle ($promoteChance% chance). Build a stronger bond with your Supervisor and keep working shifts! (+10 Stress, -2 Health)',
                    accentColor: AppTheme.mutedText,
                  );
                }
              },
            ),
          if (_jobRankLevel >= 3)
            _SheetActionTile(
              icon: Icons.supervisor_account_rounded,
              color: const Color(0xFFFFD166),
              title: 'Lead Team & Supervise Staff',
              costText: '5 Health',
              effectText:
                  '+${_formatCash((shiftPay * 1.25).round())} Leadership Bonus • +4 Skills • +6 Team Bond',
              subtitle:
                  !hasActions ? 'No actions left this year — tap + Age' : '',
              enabled: hasActions,
              onTap: () {
                _playTap(ButtonSoundType.primary);
                Navigator.of(context).pop();
                setState(() {
                  _actionsLeftThisYear--;
                  for (final w in _workPeople) {
                    if (w.isAlive) w.bond = (w.bond + 6).clamp(0, 100);
                  }
                });
                final int bonus = (shiftPay * 1.25).round();
                _applyChanges(
                  cash: bonus,
                  health: -5,
                  skills: 4,
                  wealth: 2,
                  title: 'Led Department as $_currentJobRankTitle',
                  detail:
                      'Your team crushed their quarterly goals under your supervision! (+${_formatCash(bonus)}, +4 Skills, +6 Bond with all coworkers)',
                  accentColor: const Color(0xFFFFD166),
                );
              },
            ),
          _SheetActionTile(
            icon: _origin.signaturePower.icon,
            color:
                _stats.powers >= 18 ? _origin.accentColor : AppTheme.mutedText,
            title: '${job.schemeTitle} ($successChance%)',
            costText: '18 Mana • 5 Health',
            effectText: hasSynergy
                ? 'POWER SYNERGY! +${_formatCash(job.schemeReward)} • +4 Wealth'
                : '+${_formatCash(job.schemeReward)} • Risk: Fired & fined',
            subtitle: !hasActions
                ? 'No actions left this year — tap + Age'
                : _stats.powers < 18
                    ? 'Need 18 Mana (You have ${_stats.powers})'
                    : '',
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
                setState(() {
                  _currentJob = null;
                  _jobRankLevel = 0;
                  _jobShiftsWorked = 0;
                  _workPeople = [];
                });
                _applyChanges(
                  cash: -450,
                  health: -12,
                  powers: -18,
                  title: 'Caught at ${job.title}!',
                  detail:
                      '${job.schemeFailLog} (Fired, -18 Mana, -\$450 fine, -12 Health)',
                  accentColor: AppTheme.exitCoral,
                );
                if (_random.nextBool()) {
                  _sentenceToJail(
                    crime: 'Corporate Fraud',
                    juvenileYears: 1 + _random.nextInt(2),
                    adultYears: 2 + _random.nextInt(3),
                    extraDetail:
                        'Authorities prosecuted you after the incident at ${job.title}.',
                  );
                }
              }
            },
          ),
          _SheetActionTile(
            icon: Icons.exit_to_app_rounded,
            color: AppTheme.exitCoral,
            title: 'Resign from ${job.title}',
            subtitle: 'You must resign before applying for any other job',
            onTap: () {
              _playTap(ButtonSoundType.danger);
              Navigator.of(context).pop();
              setState(() {
                _currentJob = null;
                _jobRankLevel = 0;
                _jobShiftsWorked = 0;
                _workPeople = [];
              });
              _applyChanges(
                title: 'Resigned from ${job.title}',
                detail:
                    'You officially resigned from ${job.title} and can now apply for a new career.',
                accentColor: AppTheme.mutedText,
              );
            },
          ),
        ],
      );
      return;
    }

    // Category Hub when applying for a new job!
    final int degreeCount =
        _availableJobs.where((j) => j.requiredAcademyId != null).length;
    final int nonDegreeCount =
        _availableJobs.where((j) => j.requiredAcademyId == null).length;

    _showActionSheet(
      title: 'Careers & Jobs',
      subtitle:
          'Academy: ${_currentAcademy?.name ?? 'None'} • Choose Academy Degree Careers or Non-Degree Work!',
      icon: Icons.work_rounded,
      accentColor: const Color(0xFF5CF2C7),
      onBack: _openCareerCategorySheet,
      children: [
        _SheetActionTile(
          icon: Icons.school_rounded,
          color: AppTheme.accentCyan,
          title: 'Academy Degree Careers ($degreeCount)',
          subtitle: _blockedFromHigherEd
              ? 'Barred from Higher Education careers due to legal-age criminal record'
              : 'High-paying careers matched to Cyber Tech, Magician, Combat & Governance Academies',
          enabled: !_blockedFromHigherEd,
          lockLabel: _blockedFromHigherEd ? 'Barred' : null,
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openJobCategoryListSheet(degreeJobs: true);
          },
        ),
        _SheetActionTile(
          icon: Icons.work_outline_rounded,
          color: const Color(0xFF5CF2C7),
          title: 'Non-Degree Jobs ($nonDegreeCount)',
          subtitle:
              'Open at Age 16+ without a degree — Cafe, Retail, Dock, Delivery, Sanctuary & Broker',
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openJobCategoryListSheet(degreeJobs: false);
          },
        ),
      ],
    );
  }

  void _openJobCategoryListSheet({required bool degreeJobs}) {
    final List<_JobRole> jobs = _availableJobs
        .where((j) => degreeJobs
            ? j.requiredAcademyId != null
            : j.requiredAcademyId == null)
        .toList();

    String academyNameFor(String? id) {
      if (id == null) return '';
      for (final a in _availableAcademies) {
        if (a.id == id) return a.name;
      }
      return id;
    }

    _showActionSheet(
      title: degreeJobs ? 'Academy Degree Careers' : 'Non-Degree Jobs',
      subtitle: degreeJobs
          ? 'Your Academy: ${_currentAcademy?.name ?? 'None'} — enroll in matching Final Academy at Age 18+'
          : 'No degree required — climb from Staff all the way to Supervisor & Director!',
      icon: degreeJobs ? Icons.school_rounded : Icons.work_outline_rounded,
      accentColor: degreeJobs ? AppTheme.accentCyan : const Color(0xFF5CF2C7),
      onBack: _openJobsSheet,
      children: jobs.map((job) {
        final bool meetsAge = _age >= job.minAge;
        final bool blockedByRecord =
            _blockedFromHigherEd && job.requiresHigherEd;
        final bool meetsAcademy = job.requiredAcademyId == null ||
            _currentAcademy?.id == job.requiredAcademyId;
        final bool canApply = meetsAge && !blockedByRecord && meetsAcademy;
        final bool hasSynergy = _origin.id == job.synergyOriginId;
        final int salary = _effectiveJobSalary(job);
        final String reqAcademyName = academyNameFor(job.requiredAcademyId);

        return _SheetActionTile(
          icon: job.icon,
          color: !canApply
              ? AppTheme.mutedText
              : hasSynergy
                  ? _origin.accentColor
                  : const Color(0xFF5CF2C7),
          title: hasSynergy ? '${job.title} ★' : job.title,
          costText: job.requiredAcademyId != null
              ? 'Requires: $reqAcademyName'
              : 'No Degree Required (Age ${job.minAge}+)',
          effectText:
              'Salary: ${_formatCash(salary)}/yr • Promotable to Supervisor!',
          subtitle: blockedByRecord
              ? 'Barred by criminal record'
              : !meetsAge
                  ? 'Unlocks at Age ${job.minAge}'
                  : !meetsAcademy
                      ? 'Enroll in $reqAcademyName in School first'
                      : '',
          enabled: canApply,
          lockLabel: blockedByRecord
              ? 'Barred'
              : !meetsAge
                  ? 'Age ${job.minAge}+'
                  : !meetsAcademy
                      ? 'Academy'
                      : null,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            setState(() {
              _currentJob = job;
              _jobRankLevel = 0;
              _jobShiftsWorked = 0;
              _workPeople = _generateWorkPeople();
            });
            _applyChanges(
              title: 'Hired as ${job.title}',
              detail:
                  'You started as Staff in ${job.title} (${_formatCash(salary)}/yr)! Meet your Supervisor & 5 Colleagues in Workplace Bonds and work shifts to climb to Supervisor!',
              accentColor:
                  hasSynergy ? _origin.accentColor : const Color(0xFF5CF2C7),
            );
          },
        );
      }).toList(),
    );
  }

  void _openNeighborsBondsSheet() {
    _rememberActivity(
      title: 'Neighbors',
      icon: Icons.holiday_village_rounded,
      color: const Color(0xFFFF9F68),
      action: _openNeighborsBondsSheet,
    );
    if (_neighbors.isEmpty) {
      _neighbors = _generateNeighbors();
    }
    final List<_FamilyMember> living =
        _neighbors.where((n) => n.isAlive).toList();

    _showActionSheet(
      title: 'Neighbors (${living.length})',
      subtitle:
          'Tap a neighbor to chat, gift, sneak inside to steal valuables, or break into their Garage!',
      icon: Icons.holiday_village_rounded,
      accentColor: const Color(0xFFFF9F68),
      onBack: _openBondSheet,
      children: living.map((neighbor) {
        final bool isRich = neighbor.relation != 'Neighbor';
        final Color accent =
            isRich ? const Color(0xFFFFD166) : const Color(0xFFFF9F68);
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Material(
            color: AppTheme.deepNight.withValues(alpha: 0.68),
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                _playTap();
                Navigator.of(context).pop();
                _openNeighborActions(neighbor);
              },
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: accent.withValues(alpha: 0.35)),
                ),
                child: Row(
                  children: [
                    CharacterAvatar(
                      gender: neighbor.gender,
                      age: neighbor.age,
                      size: 46,
                      seed: neighbor.name.hashCode,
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
                                  neighbor.name,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.softWhite,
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
                                  color: accent.withValues(alpha: 0.16),
                                ),
                                child: Text(
                                  AppStrings.t(neighbor.relation.toUpperCase()),
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                    color: accent,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            AppStrings.t(
                              'Age ${neighbor.age} • Bond ${neighbor.bond}%',
                            ),
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.mutedText,
                            ),
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: neighbor.bond / 100,
                              minHeight: 5,
                              backgroundColor: Colors.white10,
                              valueColor: AlwaysStoppedAnimation<Color>(accent),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: accent),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  void _openNeighborActions(_FamilyMember neighbor) {
    final bool canInteract = !neighbor.talkedThisYear;
    final bool canStealHouse = _age >= 10 && canInteract && _actionsLeftThisYear > 0;
    final bool canStealGarage =
        _age >= 14 && canInteract && _actionsLeftThisYear > 0;

    _showActionSheet(
      title: '${neighbor.name} (${neighbor.relation})',
      subtitle:
          '${neighbor.gender.label} • Age ${neighbor.age} • Bond: ${neighbor.bond}%',
      icon: Icons.holiday_village_rounded,
      leadingWidget: CharacterAvatar(
        gender: neighbor.gender,
        age: neighbor.age,
        size: 38,
        seed: neighbor.name.hashCode,
      ),
      accentColor: const Color(0xFFFF9F68),
      onBack: _openNeighborsBondsSheet,
      children: [
        _SheetActionTile(
          icon: Icons.chat_bubble_outline_rounded,
          color: AppTheme.accentCyan,
          title: 'Chat & Be Friendly',
          costText: 'Free',
          effectText: '+10 Bond • -4 Stress',
          subtitle: !canInteract ? 'Already interacted this year — tap + Age' : '',
          enabled: canInteract,
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            setState(() {
              neighbor.talkedThisYear = true;
              neighbor.bond = (neighbor.bond + 10).clamp(0, 100);
            });
            _applyChanges(
              stress: -4,
              title: 'Chatted with Neighbor ${neighbor.name}',
              detail:
                  'You caught up with ${neighbor.name} over the fence. Bond rose to ${neighbor.bond}%. (-4 Stress)',
              accentColor: AppTheme.accentCyan,
            );
          },
        ),
        _SheetActionTile(
          icon: Icons.card_giftcard_rounded,
          color: const Color(0xFFFFD166),
          title: 'Give Neighborly Gift',
          costText: '\$60',
          effectText: '+16 Bond',
          subtitle: !canInteract
              ? 'Already interacted this year — tap + Age'
              : _cash < 60
                  ? 'Not enough cash'
                  : '',
          enabled: canInteract && _cash >= 60,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            setState(() {
              neighbor.talkedThisYear = true;
              neighbor.bond = (neighbor.bond + 16).clamp(0, 100);
            });
            _applyChanges(
              cash: -60,
              title: 'Gifted Neighbor ${neighbor.name}',
              detail:
                  'You brought over baked goods & a thoughtful gift for ${neighbor.name}! Bond rose to ${neighbor.bond}%.',
              accentColor: const Color(0xFFFFD166),
            );
          },
        ),
        _SheetActionTile(
          icon: Icons.lock_open_rounded,
          color: const Color(0xFFFF6EC7),
          title: 'Sneak Inside: Steal Items (Heist Game)',
          costText: '1 Action • Risk: Kicked Out or Jailed!',
          effectText: 'Steal valuables worth \$350 up to \$100,000!',
          subtitle: _age < 10
              ? 'Unlocks at Age 10'
              : !canInteract
                  ? 'Already visited this neighbor this year — tap + Age'
                  : _actionsLeftThisYear <= 0
                      ? 'No actions left this year — tap + Age'
                      : 'Cheaper items are EASY • \$100,000 jewels are INSANE!',
          enabled: canStealHouse,
          lockLabel: _age < 10 ? 'Age 10+' : null,
          onTap: () {
            _playTap(ButtonSoundType.danger);
            Navigator.of(context).pop();
            _openNeighborStealSheet(neighbor, isGarage: false);
          },
        ),
        _SheetActionTile(
          icon: Icons.garage_rounded,
          color: AppTheme.exitCoral,
          title: 'Break Into Garage: Steal Cars (Heist Game)',
          costText: '1 Action • Risk: Kicked Out or Grand Theft Auto Jail!',
          effectText: 'Hotwire vehicles worth \$1,800 up to \$100,000!',
          subtitle: _age < 14
              ? 'Unlocks at Age 14'
              : !canInteract
                  ? 'Already visited this neighbor this year — tap + Age'
                  : _actionsLeftThisYear <= 0
                      ? 'No actions left this year — tap + Age'
                      : 'Cheaper rides are EASY • \$100,000 Supercars are INSANE!',
          enabled: canStealGarage,
          lockLabel: _age < 14 ? 'Age 14+' : null,
          onTap: () {
            _playTap(ButtonSoundType.danger);
            Navigator.of(context).pop();
            _openNeighborStealSheet(neighbor, isGarage: true);
          },
        ),
        _SheetActionTile(
          icon: Icons.sports_martial_arts_rounded,
          color: AppTheme.exitCoral,
          title: 'Attack / Fight ${neighbor.name}',
          costText: 'Risk of Jail!',
          effectText: 'Punch, Kick, or Power Strike',
          subtitle: !canInteract ? 'Already interacted this year — tap + Age' : '',
          enabled: canInteract,
          onTap: () {
            _playTap(ButtonSoundType.danger);
            Navigator.of(context).pop();
            _openAttackSheet(neighbor, fromSchool: false, fromNeighbor: true);
          },
        ),
      ],
    );
  }

  void _openNeighborStealSheet(
    _FamilyMember neighbor, {
    required bool isGarage,
  }) {
    final List<StealHeistConfig> targets = isGarage
        ? const [
            StealHeistConfig(
              itemName: 'Used Moped Scooter',
              value: 1800,
              isGarage: true,
              difficultyLabel: 'EASY',
              gridSize: 3,
              stages: 2,
              baseSeqLength: 3,
              flashMs: 620,
              secondsPerStage: 14,
              maxMistakes: 2,
              accentColor: Color(0xFF5CF2C7),
            ),
            StealHeistConfig(
              itemName: 'Commuter Sedan',
              value: 7500,
              isGarage: true,
              difficultyLabel: 'NORMAL',
              gridSize: 3,
              stages: 2,
              baseSeqLength: 4,
              flashMs: 520,
              secondsPerStage: 12,
              maxMistakes: 2,
              accentColor: AppTheme.accentCyan,
            ),
            StealHeistConfig(
              itemName: 'Custom Street Motorcycle',
              value: 18000,
              isGarage: true,
              difficultyLabel: 'MEDIUM',
              gridSize: 3,
              stages: 3,
              baseSeqLength: 4,
              flashMs: 440,
              secondsPerStage: 11,
              maxMistakes: 1,
              accentColor: Color(0xFFFFD166),
            ),
            StealHeistConfig(
              itemName: 'Luxury Executive SUV',
              value: 42000,
              isGarage: true,
              difficultyLabel: 'HARD',
              gridSize: 4,
              stages: 3,
              baseSeqLength: 5,
              flashMs: 380,
              secondsPerStage: 10,
              maxMistakes: 1,
              accentColor: Color(0xFFFF9F68),
            ),
            StealHeistConfig(
              itemName: 'Twin-Turbo Sports Coupe',
              value: 72000,
              isGarage: true,
              difficultyLabel: 'VERY HARD',
              gridSize: 4,
              stages: 4,
              baseSeqLength: 5,
              flashMs: 320,
              secondsPerStage: 9,
              maxMistakes: 1,
              accentColor: Color(0xFFFF6EC7),
            ),
            StealHeistConfig(
              itemName: 'Hyperion V12 Supercar',
              value: 100000,
              isGarage: true,
              difficultyLabel: 'INSANE',
              gridSize: 4,
              stages: 4,
              baseSeqLength: 6,
              flashMs: 260,
              secondsPerStage: 8,
              maxMistakes: 0,
              accentColor: AppTheme.exitCoral,
            ),
          ]
        : const [
            StealHeistConfig(
              itemName: 'Vintage Silver Watch',
              value: 350,
              isGarage: false,
              difficultyLabel: 'EASY',
              gridSize: 3,
              stages: 2,
              baseSeqLength: 3,
              flashMs: 620,
              secondsPerStage: 14,
              maxMistakes: 2,
              accentColor: Color(0xFF5CF2C7),
            ),
            StealHeistConfig(
              itemName: 'Gaming Console & Cash Box',
              value: 1200,
              isGarage: false,
              difficultyLabel: 'NORMAL',
              gridSize: 3,
              stages: 2,
              baseSeqLength: 4,
              flashMs: 520,
              secondsPerStage: 12,
              maxMistakes: 2,
              accentColor: AppTheme.accentCyan,
            ),
            StealHeistConfig(
              itemName: 'Designer Handbag & Jewelry',
              value: 4500,
              isGarage: false,
              difficultyLabel: 'MEDIUM',
              gridSize: 3,
              stages: 3,
              baseSeqLength: 4,
              flashMs: 440,
              secondsPerStage: 11,
              maxMistakes: 1,
              accentColor: Color(0xFFFFD166),
            ),
            StealHeistConfig(
              itemName: 'Rare Antique Painting',
              value: 15000,
              isGarage: false,
              difficultyLabel: 'HARD',
              gridSize: 4,
              stages: 3,
              baseSeqLength: 5,
              flashMs: 380,
              secondsPerStage: 10,
              maxMistakes: 1,
              accentColor: Color(0xFFFF9F68),
            ),
            StealHeistConfig(
              itemName: 'Encrypted Cold-Storage Ledger',
              value: 45000,
              isGarage: false,
              difficultyLabel: 'VERY HARD',
              gridSize: 4,
              stages: 4,
              baseSeqLength: 5,
              flashMs: 320,
              secondsPerStage: 9,
              maxMistakes: 1,
              accentColor: Color(0xFFFF6EC7),
            ),
            StealHeistConfig(
              itemName: 'Royal Diamond Crown Jewel',
              value: 100000,
              isGarage: false,
              difficultyLabel: 'INSANE',
              gridSize: 4,
              stages: 4,
              baseSeqLength: 6,
              flashMs: 260,
              secondsPerStage: 8,
              maxMistakes: 0,
              accentColor: AppTheme.exitCoral,
            ),
          ];

    _showActionSheet(
      title: isGarage
          ? '${neighbor.name}\'s Garage'
          : 'Steal from ${neighbor.name}\'s Home',
      subtitle: isGarage
          ? 'Pick a vehicle to hotwire — cheaper rides are easier, \$100,000 supercars are INSANE!'
          : 'Pick a target to steal — cheaper items are easier, \$100,000 treasures are INSANE!',
      icon: isGarage ? Icons.garage_rounded : Icons.lock_open_rounded,
      accentColor: isGarage ? AppTheme.exitCoral : const Color(0xFFFF6EC7),
      onBack: () => _openNeighborActions(neighbor),
      children: targets.map((cfg) {
        return _SheetActionTile(
          icon: isGarage
              ? Icons.directions_car_rounded
              : Icons.diamond_rounded,
          color: cfg.accentColor,
          title: '${cfg.itemName}  [${cfg.difficultyLabel}]',
          costText:
              '${cfg.gridSize}×${cfg.gridSize} Grid • ${cfg.stages} Layers • ${cfg.maxMistakes == 0 ? '0 Mistakes' : '${cfg.maxMistakes} Mistake${cfg.maxMistakes == 1 ? '' : 's'}'}',
          effectText:
              'Worth ${_formatCash(cfg.value)} → Added to ${isGarage ? 'Vehicles Inventory' : 'Stolen Inventory'}',
          subtitle: 'Caught = Kicked Out (-Health) or Jailed!',
          onTap: () async {
            _playTap(ButtonSoundType.danger);
            Navigator.of(context).pop();
            final bool? succeeded = await showDialog<bool>(
              context: context,
              barrierDismissible: false,
              builder: (_) => StealMinigameDialog(
                config: cfg,
                neighborName: neighbor.name,
                playerSkills: _stats.skills,
                playerIntelligence: _stats.intelligence,
                soundEnabled: widget.settings.soundEnabled,
              ),
            );
            if (!mounted || succeeded == null) return;

            setState(() {
              neighbor.talkedThisYear = true;
              _actionsLeftThisYear =
                  (_actionsLeftThisYear - 1).clamp(0, _maxActionsPerYear);
            });

            if (succeeded) {
              _syncAchievements(addHeists: 1);
              final String itemId =
                  'stolen_${isGarage ? 'car' : 'item'}_${cfg.itemName.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_')}';
              final String iconKey = isGarage
                  ? ((cfg.itemName.toLowerCase().contains('moped') ||
                          cfg.itemName.toLowerCase().contains('motorcycle'))
                      ? 'bike'
                      : 'car')
                  : 'diamond';
              final int? stolenMaxLife = isGarage
                  ? _defaultVehicleLifespan(cfg.itemName, iconKey)
                  : null;
              final int? stolenCurLife = stolenMaxLife != null
                  ? (stolenMaxLife * (0.65 + _random.nextDouble() * 0.22))
                      .round()
                      .clamp(4, stolenMaxLife)
                  : null;
              setState(() {
                _addInventoryItem(
                  _InventoryItem(
                    id: itemId,
                    name: cfg.itemName,
                    description: isGarage
                        ? 'Hotwired from ${neighbor.name}\'s Garage! Raceable in Grand Prix! Worth ${_formatCash(cfg.value)}.'
                        : 'Stolen from ${neighbor.name}\'s Home! Worth ${_formatCash(cfg.value)}.',
                    category: isGarage ? 'Vehicle' : 'Stolen',
                    iconKey: iconKey,
                    sellValue: cfg.value,
                    consumable: false,
                    wealthDelta: cfg.value >= 40000 ? 4 : 2,
                    skillsDelta: 2,
                    lifespanYears: stolenCurLife,
                    maxLifespanYears: stolenMaxLife,
                  ),
                );
              });
              _applyChanges(
                skills: cfg.value >= 40000 ? 4 : 2,
                wealth: cfg.value >= 40000 ? 3 : 1,
                stress: 4,
                title: isGarage
                    ? 'Stole ${cfg.itemName} from Garage!'
                    : 'Stole ${cfg.itemName}!',
                detail:
                    'You bypassed ${neighbor.name}\'s ${cfg.difficultyLabel} security and escaped with ${cfg.itemName} (Value ${_formatCash(cfg.value)})! Stored in your Inventory.',
                accentColor: const Color(0xFF5CF2C7),
              );
            } else {
              // Caught! Either Kicked Out (-Health) OR Jailed (scales with item value)
              setState(() {
                neighbor.bond = (neighbor.bond - 55).clamp(0, 100);
              });
              final int jailChance = cfg.value >= 40000
                  ? 72
                  : cfg.value >= 10000
                      ? 58
                      : 45;
              final bool jailed = _random.nextInt(100) < jailChance;
              if (jailed) {
                final int juvYrs = cfg.value >= 40000
                    ? 3 + _random.nextInt(2)
                    : 1 + _random.nextInt(2);
                final int adultYrs = cfg.value >= 70000
                    ? 5 + _random.nextInt(4)
                    : cfg.value >= 15000
                        ? 3 + _random.nextInt(3)
                        : 1 + _random.nextInt(2);
                setState(() => _stress = (_stress + 18).clamp(0, 100));
                _sentenceToJail(
                  crime: isGarage ? 'Grand Theft Auto' : 'Burglary',
                  juvenileYears: juvYrs,
                  adultYears: adultYrs,
                  extraDetail:
                      '${neighbor.name} caught you trying to steal ${cfg.itemName} (${_formatCash(cfg.value)}) and called the police! (+18 Stress)',
                );
              } else {
                final int dmg = cfg.value >= 40000 ? 16 : 10;
                _applyChanges(
                  health: -dmg,
                  stress: 14,
                  title: 'Caught & Kicked Out by ${neighbor.name}!',
                  detail:
                      '${neighbor.name} caught you red-handed trying to steal ${cfg.itemName}, beat you up, and kicked you off their property! (-$dmg Health, +14 Stress, Bond ${neighbor.bond}%)',
                  accentColor: AppTheme.exitCoral,
                );
              }
            }
          },
        );
      }).toList(),
    );
  }

  void _openWorkplaceBondsSheet({bool fromBond = false}) {
    final List<_FamilyMember> supervisors =
        _workPeople.where((p) => p.relation != 'Colleague').toList();
    final List<_FamilyMember> colleagues =
        _workPeople.where((p) => p.relation == 'Colleague').toList();

    _showActionSheet(
      title: 'Workplace Bonds',
      subtitle:
          '${_currentJob?.title ?? 'Job'} • Choose Supervisor or Colleagues to interact!',
      icon: Icons.groups_rounded,
      accentColor: AppTheme.accentCyan,
      onBack: fromBond ? _openBondSheet : _openJobsSheet,
      children: [
        _SheetActionTile(
          icon: Icons.supervisor_account_rounded,
          color: const Color(0xFFFFD166),
          title: 'Supervisor & Management (${supervisors.length})',
          subtitle: 'Build bond to boost your Promotion chance!',
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openWorkGroupListSheet(
              title: 'Supervisor & Management',
              people: supervisors,
              color: const Color(0xFFFFD166),
              fromBond: fromBond,
            );
          },
        ),
        _SheetActionTile(
          icon: Icons.groups_rounded,
          color: const Color(0xFF5CF2C7),
          title: 'Colleagues (${colleagues.length})',
          subtitle: 'Chat, gift, befriend, argue, or clash with coworkers',
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            _openWorkGroupListSheet(
              title: 'Colleagues (${colleagues.length})',
              people: colleagues,
              color: const Color(0xFF5CF2C7),
              fromBond: fromBond,
            );
          },
        ),
      ],
    );
  }

  void _openWorkGroupListSheet({
    required String title,
    required List<_FamilyMember> people,
    required Color color,
    bool fromBond = false,
  }) {
    _showActionSheet(
      title: title,
      subtitle: 'Tap anyone at ${_currentJob?.title ?? 'work'} to interact.',
      icon: Icons.groups_rounded,
      accentColor: color,
      onBack: () => _openWorkplaceBondsSheet(fromBond: fromBond),
      children: people.map((person) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Material(
            color: AppTheme.deepNight.withValues(alpha: 0.68),
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: person.isAlive
                  ? () {
                      _playTap();
                      Navigator.of(context).pop();
                      _openWorkPersonActions(person, fromBond: fromBond);
                    }
                  : null,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: person.isAlive
                        ? color.withValues(alpha: 0.35)
                        : Colors.white12,
                  ),
                ),
                child: Row(
                  children: [
                    CharacterAvatar(
                      gender: person.gender,
                      age: person.age,
                      size: 46,
                      isAlive: person.isAlive,
                      seed: person.name.hashCode,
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
                                  person.name,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    color: person.isAlive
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
                                  color: color.withValues(alpha: 0.16),
                                ),
                                child: Text(
                                  AppStrings.t(person.relation.toUpperCase()),
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                    color: color,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            AppStrings.t(
                              person.isAlive
                                  ? 'Age ${person.age} • Bond ${person.bond}%'
                                  : 'Deceased at Age ${person.age}',
                            ),
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.mutedText,
                            ),
                          ),
                          if (person.isAlive) ...[
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: person.bond / 100,
                                minHeight: 5,
                                backgroundColor: Colors.white10,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(color),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (person.isAlive)
                      Icon(Icons.chevron_right_rounded, color: color),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  void _openWorkPersonActions(_FamilyMember person, {bool fromBond = false}) {
    final bool canInteract = !person.talkedThisYear;
    _showActionSheet(
      title: '${person.name} (${person.relation})',
      subtitle:
          '${person.gender.label} • Age ${person.age} • Bond: ${person.bond}%',
      icon: person.gender.icon,
      leadingWidget: CharacterAvatar(
        gender: person.gender,
        age: person.age,
        size: 38,
        seed: person.name.hashCode,
      ),
      accentColor: person.relation == 'Supervisor'
          ? const Color(0xFFFFD166)
          : const Color(0xFF5CF2C7),
      onBack: () => _openWorkplaceBondsSheet(fromBond: fromBond),
      children: [
        _SheetActionTile(
          icon: Icons.chat_bubble_outline_rounded,
          color: AppTheme.accentCyan,
          title: 'Chat & Network',
          costText: 'Free',
          effectText: '+10 Bond • +1 Skills (Helps Promotion!)',
          subtitle: !canInteract ? 'Already interacted this year — tap + Age' : '',
          enabled: canInteract,
          onTap: () {
            _playTap();
            Navigator.of(context).pop();
            setState(() {
              person.talkedThisYear = true;
              person.bond = (person.bond + 10).clamp(0, 100);
            });
            _applyChanges(
              skills: 1,
              title: 'Networked with ${person.name} (${person.relation})',
              detail:
                  'You shared lunch and discussed work goals with ${person.name}. Bond rose to ${person.bond}%! (+1 Skills)',
              accentColor: AppTheme.accentCyan,
            );
          },
        ),
        _SheetActionTile(
          icon: Icons.card_giftcard_rounded,
          color: const Color(0xFFFFD166),
          title: 'Buy Coffee / Gift',
          costText: '\$60',
          effectText: '+18 Bond',
          subtitle: !canInteract
              ? 'Already interacted this year — tap + Age'
              : _cash < 60
                  ? 'Not enough cash'
                  : '',
          enabled: canInteract && _cash >= 60,
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            setState(() {
              person.talkedThisYear = true;
              person.bond = (person.bond + 18).clamp(0, 100);
            });
            _applyChanges(
              cash: -60,
              title: 'Gifted ${person.name} (${person.relation})',
              detail:
                  'You treated ${person.name} to premium coffee & gifts! Bond surged to ${person.bond}%.',
              accentColor: const Color(0xFFFFD166),
            );
          },
        ),
        _SheetActionTile(
          icon: Icons.sports_martial_arts_rounded,
          color: AppTheme.exitCoral,
          title: 'Attack / Fight ${person.name}',
          costText: 'Risk of Firing & Jail!',
          effectText: 'Punch, Kick, or Power Strike',
          subtitle: !canInteract ? 'Already interacted this year — tap + Age' : '',
          enabled: canInteract,
          onTap: () {
            _playTap(ButtonSoundType.danger);
            Navigator.of(context).pop();
            _openAttackSheet(
              person,
              fromSchool: false,
              fromWork: true,
              fromWorkBond: fromBond,
            );
          },
        ),
      ],
    );
  }

  void _openAdventurersGuildSheet() {
    if (_isActiveRoyal) {
      _showActionSheet(
        title: 'Royal Vanguard Squad',
        subtitle:
            'As active Royalty, your personal Royal Guard automatically accompanies you in every Dungeon stage!',
        icon: Icons.workspace_premium_rounded,
        accentColor: const Color(0xFFFFD166),
        onBack: _openActivitiesSheet,
        children: [
          _SheetActionTile(
            icon: Icons.shield_rounded,
            color: const Color(0xFFFFD166),
            title: 'Royal Captain & Court Mage',
            subtitle:
                'Active in Dungeons (Scales with Dungeon Rank) — no auto-heal between enemies; protect them!',
            onTap: () {
              _playTap();
              Navigator.of(context).pop();
              _openDungeonPickerSheet();
            },
          ),
        ],
      );
      return;
    }

    if (!_isGuildMember) {
      final bool hasJob = _currentJob != null;
      final bool canAfford = _cash >= 1500;
      final String targetRank = _guildRank.isEmpty ? 'F-Rank' : _guildRank;
      _showActionSheet(
        title: 'Adventurers Guild Hall',
        subtitle: hasJob
            ? 'You can only choose ONE path: Adventurer OR Job! Resign from ${_currentJob!.title} first to enlist.'
            : 'Become a Rank ${targetRank.replaceAll('-Rank', '')} Adventurer to raid Dungeons, climb F → SSS, and recruit party allies!',
        icon: Icons.shield_rounded,
        accentColor: const Color(0xFF5CF2C7),
        onBack: _openAdventureCombatCategorySheet,
        children: [
          _SheetActionTile(
            icon: Icons.how_to_reg_rounded,
            color: const Color(0xFF5CF2C7),
            title:
                'Enlist as Rank ${targetRank.replaceAll('-Rank', '')} Adventurer  •  \$1,500',
            subtitle: hasJob
                ? 'Locked — Resign from ${_currentJob!.title} first to switch to the Adventurer path!'
                : canAfford
                    ? 'Unlock Dungeons, Guild Party & your Rank ${targetRank.replaceAll('-Rank', '')} Adventurer title!'
                    : 'Need \$1,500 registration fee',
            enabled: !hasJob && canAfford,
            lockLabel: hasJob ? 'Has Job' : null,
            onTap: () {
              _playTap(ButtonSoundType.primary);
              Navigator.of(context).pop();
              setState(() {
                _isGuildMember = true;
                if (_guildRank.isEmpty) _guildRank = 'F-Rank';
              });
              _applyChanges(
                cash: -1500,
                skills: 2,
                title:
                    'Enlisted as Rank ${_guildRank.replaceAll('-Rank', '')} Adventurer!',
                detail:
                    'You paid \$1,500 to join the Adventurers Guild as a Rank ${_guildRank.replaceAll('-Rank', '')} Adventurer! Clear Dungeons to rank up all the way to SSS-Rank!',
                accentColor: const Color(0xFF5CF2C7),
              );
            },
          ),
          if (hasJob)
            _SheetActionTile(
              icon: Icons.work_off_rounded,
              color: const Color(0xFFFFD166),
              title: 'Go to Jobs (Resign from ${_currentJob!.title})',
              subtitle:
                  'Resign from your current job so you can switch to the Adventurer path',
              onTap: () {
                _playTap();
                Navigator.of(context).pop();
                _openJobsSheet();
              },
            ),
        ],
      );
      return;
    }

    _showActionSheet(
      title: 'Adventurers Guild ($_guildRank)',
      subtitle:
          'Active Party (${_guildParty.length}/2): ${_guildParty.isEmpty ? 'Solo' : _guildParty.join(', ')} • ⚠️ Fallen allies die permanently!',
      icon: Icons.shield_rounded,
      accentColor: const Color(0xFF5CF2C7),
      onBack: _openAdventureCombatCategorySheet,
      children: [
        ...kGuildAdventurers.map((r) {
          final bool inParty = _guildParty.contains(r.name);
          final bool meetsRank = _hunterRankIndex >= r.minRankIdx;
          final bool canJoin =
              !inParty && meetsRank && _guildParty.length < 2 && _cash >= r.fee;
          return _SheetActionTile(
            icon: inParty ? Icons.check_circle_rounded : r.icon,
            color: inParty ? const Color(0xFF5CF2C7) : r.accentColor,
            title: inParty
                ? '${r.name} [${r.rankCode}] (In Party)'
                : '${r.name} [${r.rankCode}] • ${r.role}',
            costText: inParty ? 'Active Ally' : _formatCash(r.fee),
            effectText: '${r.statsBadge}\n${r.effectSummary}',
            subtitle: inParty
                ? 'HP ${(_allyHpMap[r.name] ?? r.maxHp).clamp(1, r.maxHp)}/${r.maxHp} • MP ${(_allyManaMap[r.name] ?? r.maxMp).clamp(0, r.maxMp)}/${r.maxMp}'
                : !meetsRank
                    ? 'Locked — Reach ${_hunterRanks[r.minRankIdx]} to recruit'
                    : _guildParty.length >= 2
                        ? 'Party full (2/2) — disband to swap'
                        : _cash < r.fee
                            ? 'Need ${_formatCash(r.fee)} contract fee'
                            : 'Warning: If killed in a Dungeon, cannot be resurrected!',
            enabled: canJoin,
            lockLabel: !meetsRank ? _hunterRanks[r.minRankIdx] : null,
            onTap: () {
              _playTap(ButtonSoundType.primary);
              Navigator.of(context).pop();
              setState(() {
                _guildParty.add(r.name);
                _allyHpMap[r.name] = r.maxHp;
                _allyManaMap[r.name] = r.maxMp;
              });
              _applyChanges(
                cash: -r.fee,
                title: '${r.name} Joined Your Party!',
                detail:
                    'Hired ${r.name} [${r.rankCode} ${r.role}] for ${_formatCash(r.fee)} (${r.statsBadge}). Protect them — fallen allies cannot be resurrected!',
                accentColor: r.accentColor,
              );
            },
          );
        }),
        if (_guildParty.isNotEmpty)
          _SheetActionTile(
            icon: Icons.group_remove_rounded,
            color: const Color(0xFFFF9F68),
            title: 'Disband Party',
            subtitle: 'Clear current party slots to recruit different allies',
            onTap: () {
              _playTap();
              Navigator.of(context).pop();
              setState(() {
                for (final String n in _guildParty) {
                  _allyHpMap.remove(n);
                  _allyManaMap.remove(n);
                  _allyEquipmentMap.remove(n);
                  _allySkillsMap.remove(n);
                }
                _guildParty.clear();
              });
              _applyChanges(
                title: 'Disbanded Guild Party',
                detail: 'You parted ways with your guild party members.',
                accentColor: AppTheme.mutedText,
              );
            },
          ),
        _SheetActionTile(
          icon: Icons.logout_rounded,
          color: AppTheme.exitCoral,
          title: 'Retire as Adventurer',
          subtitle:
              'Step down from Rank ${_guildRank.replaceAll('-Rank', '')} Adventurer so you can apply for regular Jobs (your Guild rank stays saved!)',
          onTap: () {
            _playTap(ButtonSoundType.danger);
            Navigator.of(context).pop();
            final String oldRank = _guildRank.replaceAll('-Rank', '');
            setState(() {
              _isGuildMember = false;
              _guildParty.clear();
            });
            _applyChanges(
              title: 'Retired as Rank $oldRank Adventurer',
              detail:
                  'You hung up your Guild badge and retired as a Rank $oldRank Adventurer. You can now apply for regular Jobs or re-enlist anytime!',
              accentColor: AppTheme.mutedText,
            );
          },
        ),
      ],
    );
  }

  List<String> get _activePartyMembersList => _isActiveRoyal
      ? const ['Royal Captain', 'Court Mage']
      : List<String>.of(_guildParty);

  int _allyMaxHp(String memberName) {
    final GuildAdventurer? adv = findAdventurerByName(memberName);
    final int gearHp = _allyEquippedItems(memberName)
        .fold<int>(0, (sum, e) => sum + e.hpBonus);
    if (adv != null) {
      final int royalScale = adv.rankCode == 'ROYAL' ? _hunterRankIndex : 0;
      return adv.maxHp + (royalScale * 18) + gearHp;
    }
    return 95 + (_hunterRankIndex * 10) + gearHp;
  }

  int _allyMaxMana(String memberName) {
    final GuildAdventurer? adv = findAdventurerByName(memberName);
    final int gearMp = _allyEquippedItems(memberName)
        .fold<int>(0, (sum, e) => sum + e.mpBonus);
    if (adv != null) {
      final int royalScale = adv.rankCode == 'ROYAL' ? _hunterRankIndex : 0;
      return adv.maxMp + (royalScale * 8) + gearMp;
    }
    return 70 + gearMp;
  }

  int _allyHealCost(String name) {
    final int maxHp = _allyMaxHp(name);
    final int maxMp = _allyMaxMana(name);
    final int curHp = (_allyHpMap[name] ?? maxHp).clamp(0, maxHp);
    final int curMp = (_allyManaMap[name] ?? maxMp).clamp(0, maxMp);
    // Dead teammates cannot be resurrected — only surviving wounded allies can be treated!
    if (curHp <= 0) return 0;
    if (curHp >= maxHp && curMp >= maxMp) return 0;
    final int missingHp = maxHp - curHp;
    final int missingMp = maxMp - curMp;
    return 650 + (missingHp * 14) + (missingMp * 8) + (_hunterRankIndex * 180);
  }

  int get _woundedAllyCount {
    int count = 0;
    for (final String name in _activePartyMembersList) {
      if (_allyHealCost(name) > 0) count++;
    }
    return count;
  }

  void _openDungeonMedicalCenterSheet({bool fromDungeonPicker = false}) {
    final List<String> allies = _activePartyMembersList;
    int totalCost = 0;
    for (final String name in allies) {
      totalCost += _allyHealCost(name);
    }

    _showActionSheet(
      title: 'Dungeon Medical Center',
      subtitle:
          'Treats SURVIVING wounded Party Allies ONLY (NOT you!) • Dead teammates cannot be resurrected — recruit replacements in Guild! • Balance: ${_formatCash(_cash)}',
      icon: Icons.local_hospital_rounded,
      accentColor: AppTheme.accentCyan,
      onBack: fromDungeonPicker
          ? _openDungeonPickerSheet
          : _openAdventureCombatCategorySheet,
      children: [
        if (totalCost > 0 && allies.length > 1)
          _SheetActionTile(
            icon: Icons.medical_services_rounded,
            color: const Color(0xFF5CF2C7),
            title: 'Full Party Treatment (Surviving Allies)',
            costText: _formatCash(totalCost),
            effectText: 'Fully restores HP & MP for ALL surviving allies (NOT you)',
            subtitle: _cash < totalCost ? 'Not enough cash' : '',
            enabled: _cash >= totalCost,
            onTap: () {
              _playTap(ButtonSoundType.heal);
              Navigator.of(context).pop();
              setState(() {
                for (final String name in allies) {
                  if ((_allyHpMap[name] ?? _allyMaxHp(name)) > 0) {
                    _allyHpMap[name] = _allyMaxHp(name);
                    _allyManaMap[name] = _allyMaxMana(name);
                  }
                }
              });
              _applyChanges(
                cash: -totalCost,
                title: 'Treated Dungeon Party at Medical Center',
                detail:
                    'Paid ${_formatCash(totalCost)} at the Dungeon Medical Center to fully restore HP & MP for ${allies.join(', ')}. (Your own HP/MP was not healed.)',
                accentColor: const Color(0xFF5CF2C7),
              );
            },
          ),
        ...allies.map((name) {
          final int maxHp = _allyMaxHp(name);
          final int maxMp = _allyMaxMana(name);
          final int curHp = (_allyHpMap[name] ?? maxHp).clamp(0, maxHp);
          final int curMp = (_allyManaMap[name] ?? maxMp).clamp(0, maxMp);
          final int cost = _allyHealCost(name);
          final bool needsHeal = curHp > 0 && cost > 0;

          return _SheetActionTile(
            icon: needsHeal
                ? Icons.healing_rounded
                : Icons.check_circle_rounded,
            color: needsHeal
                ? const Color(0xFFFFD166)
                : const Color(0xFF5CF2C7),
            title: needsHeal
                ? '$name (HP $curHp/$maxHp • MP $curMp/$maxMp)'
                : '$name (Full HP & MP)',
            costText: needsHeal ? _formatCash(cost) : 'No Treatment Needed',
            effectText: needsHeal
                ? 'Restores $name to $maxHp HP & $maxMp MP (Allies only)'
                : 'HP $curHp/$maxHp • MP $curMp/$maxMp • Ready for Dungeon',
            subtitle: needsHeal && _cash < cost ? 'Not enough cash' : '',
            enabled: needsHeal && _cash >= cost,
            onTap: () {
              _playTap(ButtonSoundType.heal);
              Navigator.of(context).pop();
              setState(() {
                _allyHpMap[name] = maxHp;
                _allyManaMap[name] = maxMp;
              });
              _applyChanges(
                cash: -cost,
                title: 'Healed $name at Medical Center',
                detail:
                    'Paid ${_formatCash(cost)} to restore $name to full HP ($maxHp) & MP ($maxMp). (Your own HP/MP is unaffected.)',
                accentColor: AppTheme.accentCyan,
              );
            },
          );
        }),
      ],
    );
  }

  void _openDungeonPickerSheet() {
    final String? teamName = _isActiveRoyal
        ? 'Royal Vanguard'
        : (_guildParty.isNotEmpty ? 'Guild Party' : null);
    final List<String> teamMembers = _activePartyMembersList;

    _showActionSheet(
      title: 'Dungeons (Your Rank: $_guildRank)',
      subtitle: teamName != null
          ? 'Team: $teamName • Party HP/MP persists — visit Medical Center to heal allies!'
          : 'Solo Mode • Clear $_guildRank to rank up! (Join Guild for a party)',
      icon: Icons.local_fire_department_rounded,
      accentColor: AppTheme.exitCoral,
      onBack: _openAdventureCombatCategorySheet,
      children: [
        if (teamMembers.isNotEmpty)
          _SheetActionTile(
            icon: Icons.local_hospital_rounded,
            color: _woundedAllyCount > 0
                ? AppTheme.exitCoral
                : AppTheme.accentCyan,
            title: _woundedAllyCount > 0
                ? 'Dungeon Medical Center ($_woundedAllyCount Ally Hurt!)'
                : 'Dungeon Medical Center (Party Allies ONLY)',
            subtitle:
                'Heal surviving wounded allies for heavy fees (Dead teammates cannot be resurrected!)',
            onTap: () {
              _playTap();
              Navigator.of(context).pop();
              _openDungeonMedicalCenterSheet(fromDungeonPicker: true);
            },
          ),
        ...DungeonTier.values.map((tier) {
        final bool meetsRank = tier.index <= _hunterRankIndex;
        final bool canAfford = _cash >= tier.entryFee;
        final bool enabled = meetsRank && canAfford;
        return _SheetActionTile(
          icon: Icons.local_fire_department_rounded,
          color: tier.color,
          title: '${tier.label}  •  Entry ${_formatCash(tier.entryFee)}',
          subtitle: !meetsRank
              ? 'Locked — Reach ${tier.rankCode} by clearing ${_hunterRanks[tier.index - 1]} first!'
              : canAfford
                  ? '3 Stages + Boss • Clear Bounty: ${_formatCash(tier.totalReward)} + Rare Loot!'
                  : 'Need ${_formatCash(tier.entryFee)} entry fee',
          enabled: enabled,
          lockLabel: meetsRank ? null : tier.rankCode,
          onTap: () async {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            setState(() {
              _cash = (_cash - tier.entryFee).clamp(0, 999999999);
              _actionsLeftThisYear--;
            });
            final DungeonRaidResult? result =
                await showDialog<DungeonRaidResult>(
              context: context,
              barrierDismissible: false,
              builder: (_) => DungeonRaidDialog(
                tier: tier,
                playerName:
                    '${widget.destiny.firstName} ${widget.destiny.surname}',
                originId: _origin.id,
                originName: _origin.name,
                uniqueTraitName: _trait.name,
                powerName: _origin.signaturePower.name,
                powerIcon: _origin.signaturePower.icon,
                accentColor: _origin.accentColor,
                playerHealth: _stats.health,
                playerMana: _stats.powers,
                playerSkills: _stats.skills,
                playerIntelligence: _stats.intelligence,
                academyCombatBonus:
                    _currentAcademy?.id == 'knight_academy' ? 10 : 0,
                teamName: teamName,
                teamMembers: teamMembers,
                equippedSkills: _resolvedEquippedSkills,
                equippedWeapon: findEquipmentById(_equippedWeaponId),
                equippedArmor: findEquipmentById(_equippedArmorId),
                equippedRelic: findEquipmentById(_equippedRelicId),
                playerAge: _age,
                playerGender: widget.destiny.gender,
                avatarSeed: widget.destiny.fullName.hashCode,
                playerHasCrown: _isActiveRoyal,
                hairStyle: _hairStyle,
                hairColorIndex: _hairColorIndex,
                outfitStyle: _outfitStyle,
                accessoryStyle: _accessoryStyle,
                soundEnabled: widget.settings.soundEnabled,
                initialAllyHp: Map<String, int>.of(_allyHpMap),
                initialAllyMana: Map<String, int>.of(_allyManaMap),
                allyEquipment: {
                  for (final String ally in teamMembers)
                    ally: _allyEquippedItems(ally),
                },
                allySkills: {
                  for (final String ally in teamMembers)
                    ally: _resolvedAllySkills(ally),
                },
                powerScaleHpBonus: _powerScaleTotals.maxHealth,
                powerScaleMpBonus: _powerScaleTotals.maxMana,
                powerScaleAtkBonus: _powerScaleTotals.dungeonAtk,
                powerScaleDefBonus: _powerScaleTotals.dungeonDef,
                onStatsChanged: (liveHp, liveMana) {
                  if (!mounted) return;
                  setState(() {
                    _stats = LifeStats(
                      health: liveHp.clamp(0, _maxHealthCap),
                      intelligence: _stats.intelligence,
                      wealth: _stats.wealth,
                      skills: _stats.skills,
                      powers: liveMana.clamp(0, _maxPowersCap),
                    );
                  });
                },
              ),
            );
            if (!mounted || result == null) return;

            // Sync exact final HP & Mana for player AND surviving party allies!
            // Dead teammates CANNOT be resurrected — permanently removed from party!
            final List<String> fallenTeammates = [];
            setState(() {
              _stats = LifeStats(
                health: result.finalHealth.clamp(0, _maxHealthCap),
                intelligence: _stats.intelligence,
                wealth: _stats.wealth,
                skills: _stats.skills,
                powers: result.finalMana.clamp(0, _maxPowersCap),
              );
              for (final entry in result.finalAllyHp.entries) {
                final String allyName = entry.key;
                final int allyHp = entry.value;
                if (allyHp <= 0) {
                  fallenTeammates.add(allyName);
                  _allyHpMap.remove(allyName);
                  _allyManaMap.remove(allyName);
                  if (!_isActiveRoyal) {
                    _guildParty.remove(allyName);
                    _allyEquipmentMap.remove(allyName);
                    _allySkillsMap.remove(allyName);
                  }
                } else {
                  _allyHpMap[allyName] = allyHp;
                  final int? allyMp = result.finalAllyMana[allyName];
                  if (allyMp != null) {
                    _allyManaMap[allyName] = allyMp;
                  }
                }
              }
            });
            final String fallenNote = fallenTeammates.isEmpty
                ? ''
                : _isActiveRoyal
                    ? ' • 💀 FALLEN GUARD: ${fallenTeammates.join(', ')} died in battle (new royal guard assigned next raid).'
                    : ' • 💀 PERMANENT DEATH: ${fallenTeammates.join(', ')} died and CANNOT be resurrected — recruit replacements in the Adventurers Guild!';
            final String hpSummary = result.healthDelta >= 0
                ? '+${result.healthDelta} Health'
                : '${result.healthDelta} Health';

            if (result.cleared) {
              _syncAchievements(addDungeons: 1);
              final _InventoryItem loot = _dungeonLootForRank(
                tier.rankCode,
                rarity: result.lootRarity,
                overrideValue: result.lootRelicValue,
              );
              final EquipmentItem? eqDrop = result.droppedEquipment;
              final CombatSkill? bookDrop = result.droppedSkillBook;
              String? promotionMsg;
              final StringBuffer dropNotes = StringBuffer();
              int dupBonusCash = 0;
              setState(() {
                _addInventoryItem(loot);
                if (eqDrop != null) {
                  if (_ownedEquipmentIds.contains(eqDrop.id)) {
                    final int dupEq = (eqDrop.price * 0.6).round();
                    dupBonusCash += dupEq;
                    dropNotes.write(
                      ' • [${eqDrop.rarityLabel}] ${eqDrop.name} (Dup +${_formatCash(dupEq)})',
                    );
                  } else {
                    _ownedEquipmentIds.add(eqDrop.id);
                    final int oldHp = _maxHealthCap;
                    final int oldMp = _maxPowersCap;
                    final int oldSk = _maxSkillsCap;
                    final int oldIn = _maxIntelligenceCap;
                    if (eqDrop.slot == EquipmentSlot.weapon &&
                        _equippedWeaponId == null) {
                      _equippedWeaponId = eqDrop.id;
                    } else if (eqDrop.slot == EquipmentSlot.armor &&
                        _equippedArmorId == null) {
                      _equippedArmorId = eqDrop.id;
                    } else if (eqDrop.slot == EquipmentSlot.relic &&
                        _equippedRelicId == null) {
                      _equippedRelicId = eqDrop.id;
                    }
                    _syncEquipmentStatChange(
                      oldMaxHp: oldHp,
                      oldMaxMp: oldMp,
                      oldMaxSkills: oldSk,
                      oldMaxInt: oldIn,
                    );
                    dropNotes.write(
                      ' • [${eqDrop.rarityLabel}] GEAR DROP: ${eqDrop.name}!',
                    );
                  }
                }
                if (bookDrop != null) {
                  if (_ownedSkillIds.contains(bookDrop.id)) {
                    final int dupBook = (bookDrop.price * 0.65).round();
                    dupBonusCash += dupBook;
                    dropNotes.write(
                      ' • [${bookDrop.rarityLabel}] Grimoire ${bookDrop.name} (Dup +${_formatCash(dupBook)})',
                    );
                  } else {
                    _ownedSkillIds.add(bookDrop.id);
                    dropNotes.write(
                      ' • [${bookDrop.rarityLabel}] GRIMOIRE DROP: ${bookDrop.name} (Equip in Loadout!)',
                    );
                  }
                }
                if (tier.index == _hunterRankIndex &&
                    _hunterRankIndex < _hunterRanks.length - 1) {
                  _guildRank = _hunterRanks[_hunterRankIndex + 1];
                  promotionMsg = ' PROMOTED TO $_guildRank!';
                }
              });
              _applyChanges(
                cash: result.cashEarned + dupBonusCash,
                skills: 4,
                wealth: 2,
                title: promotionMsg != null
                    ? 'Cleared ${tier.rankCode} — Promoted to $_guildRank!'
                    : 'Cleared ${tier.label}!',
                detail:
                    '${result.summaryLog}${promotionMsg ?? ''} Earned ${_formatCash(result.cashEarned + dupBonusCash)} + looted ${loot.name} (Sell: ${_formatCash(loot.sellValue)})$dropNotes$fallenNote ($hpSummary, -${result.manaSpent} Mana)',
                accentColor: const Color(0xFF5CF2C7),
              );
            } else if (result.retreated) {
              _applyChanges(
                cash: result.cashEarned,
                skills: result.stagesCleared,
                title: 'Retreated from ${tier.label}',
                detail:
                    '${result.summaryLog} Kept ${_formatCash(result.cashEarned)}.$fallenNote ($hpSummary, -${result.manaSpent} Mana)',
                accentColor: AppTheme.mutedText,
              );
            } else {
              _applyChanges(
                skills: 1,
                title: 'Defeated in ${tier.label}!',
                detail:
                    '${result.summaryLog} You fell in battle.$fallenNote Visit the Dungeon Medical Center to treat surviving wounded allies! ($hpSummary, -${result.manaSpent} Mana)',
                accentColor: AppTheme.exitCoral,
              );
            }
          },
        );
      }),
      ],
    );
  }

  void _openInstructionsSheet() {
    _playTap();
    final bool isZh = AppStrings(widget.settings.language).isZh;
    Widget guideCard({
      required IconData icon,
      required Color color,
      required String title,
      required String body,
    }) {
      return Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: AppTheme.deepNight.withValues(alpha: 0.72),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    body,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.mutedText,
                      height: 1.42,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    _showActionSheet(
      title: isZh ? '游戏玩法说明' : 'How to Play',
      subtitle: isZh
          ? '《重生模拟：另一段人生》快速上手指南'
          : 'Quick guide to Resurrection Simulation : Another Life',
      icon: Icons.help_outline_rounded,
      accentColor: AppTheme.accentLavender,
      children: isZh
          ? [
              guideCard(
                icon: Icons.add_circle_outline_rounded,
                color: AppTheme.accentCyan,
                title: '1. 成长、行动、压力与基因遗传',
                body:
                    '你每年拥有 5 次行动机会。点击底部中央的「+ 成长」进入下一年，结算年薪/税费、恢复魔力并触发重大人生事件弹窗。\n• 18岁起取消生活费补贴，每年需缴纳税费——务必工作、刷副本或投资理财。\n• 压力过高（生病、负债、赌博亏损等）会持续扣除生命值，可通过休息、水疗或胜利减压。\n• 新角色与新生子女都会遗传父母双方的基因属性！',
              ),
              guideCard(
                icon: Icons.bar_chart_rounded,
                color: const Color(0xFF5CF2C7),
                title: '2. 五大属性与突破 100 上限',
                body:
                    '• 生命 (Health)：归零即死亡。\n• 智力 (Intelligence)：增强法术/治疗、降低致死被捕概率、提升律师胜诉率。\n• 财富 (Wealth)：社会地位与经济影响力（购置房产/载具可提升上限）。\n• 技能 (Skills)：提升战斗伤害、逃跑率、赛车操控与盗窃成功率。\n• 魔力 (Mana)：释放地下城魔导书技能的能量来源。\n装备武器/防具/圣遗物与角色力量阶位均可让属性上限突破 100！',
              ),
              guideCard(
                icon: Icons.bolt_rounded,
                color: _origin.accentColor,
                title: '3. 角色被动力量阶位 (8岁觉醒 • 0魔力)',
                body:
                    '专属角色力量已重做为【永久被动成长阶位】！随年龄成长（8、10、15、20、30、45岁）自动觉醒 6 大阶位，完全不消耗魔力，永久提升生命/智力/财富/技能/魔力上限与地下城攻防。在底部「异能」中可随时查看各阶位路线图。',
              ),
              guideCard(
                icon: Icons.local_fire_department_rounded,
                color: AppTheme.exitCoral,
                title: '4. 异世界地下城、全队配装与医疗中心 (10岁+)',
                body:
                    '• 魔导书与武器装备店分为四大专区（魔导书、武器、防具、圣遗物），可在配装栏为【自己与每位队友】分别装备武器、防具、圣遗物与 4 个技能。\n• 战斗采用敌方意图预警（提前查看攻击伤害/防御/蓄力），合理格挡、克制属性 (★) 与积攒 100% 爆发技。\n• 闯关中切换敌人不会自动回血；队友一旦阵亡将永久死亡无法复活！受伤的存活队友需前往「医疗中心」高价治疗（不治疗主角本人）。\n• 通关开启首领宝箱有几率掉落稀有/传说/神话装备与魔导书，也可在背包出售换取巨额金币。',
              ),
              guideCard(
                icon: Icons.work_rounded,
                color: AppTheme.accentLavender,
                title: '5. 校园、职业路径 vs 冒险者路线',
                body:
                    '• 经历小学 (5岁) → 高中 (12岁) → 终极学院 (18岁)，毕业后校园羁绊自动清空，可入读专业学院解锁高薪学位职业。\n• 你只能在「职业工作」与「冒险者公会」中二选一（随时可辞职或退役切换）。努力工作可从新人晋升至主管/总监，与上司和同事建立职场羁绊。',
              ),
              guideCard(
                icon: Icons.favorite_rounded,
                color: const Color(0xFFFF6B9D),
                title: '6. 羁绊、恋爱求婚与自主成长的子女',
                body:
                    '• 5岁起才能与家人和他人交谈互动。\n• 在相亲交友或霓虹夜店结识的对象会先成为朋友，提升亲密度至 65%+（16岁+）后方可告白成为恋人；年满 18 岁方可求婚（提供 4 档戒指与场地，成功率取决于亲密度）。婚内出轨被抓将强制离婚、平分双方资产并入狱！\n• 子女拥有独立梦想（冒险者/职场/学者/皇室），会自主上学、工作、晋升与存钱。角色去世或投降时，可选择「以子女身份转生」继承血脉与家产！',
              ),
              guideCard(
                icon: Icons.sports_motorsports_rounded,
                color: const Color(0xFF4ADE80),
                title: '7. 载具寿命、大奖赛竞速与星光赌场',
                body:
                    '• 在车行购买汽车、摩托、游艇、飞机（或从邻居车库盗窃），进入「博弈与赛事」参加陆/水/空 8 大赛道与 4 档难度竞速（撞击红色障碍会大幅减速甚至有致命风险）。\n• 每辆载具均有使用寿命，逐年老化与参赛磨损会消耗寿命，归零将报废，记得在背包进行「机械师大修保养」！18岁后还可在星光赌场体验多种博弈玩法。',
              ),
              guideCard(
                icon: Icons.account_balance_rounded,
                color: const Color(0xFFFFD166),
                title: '8. 皇室治理与象棋国战 (14岁+)',
                body:
                    '皇室成员可强化王国防御、通过滑块调节税率（繁荣或凋敝城市）、扩建新城、联姻并传位给成年子嗣 (18岁+)，还能亲自指挥象棋国战征服领土！保持民心支持率高于 15%，否则将被叛乱废黜。',
              ),
              guideCard(
                icon: Icons.dangerous_rounded,
                color: const Color(0xFFFF9F68),
                title: '9. 稀有危机事件、邻里盗窃与监狱系统',
                body:
                    '• 13岁起每年有低概率遭遇街头持枪抢劫、暗巷埋伏、午夜入室盗窃、帮派勒索、黑帮绑架赎金或职业刺客暗杀——你可选择交钱/付赎金保命、尝试逃跑，或正面生死反击（小概率致死；若反杀对方将按百分比判定是否被捕入狱或正当防卫脱身）。\n• 也可潜入邻居住宅/车库挑战潜行小游戏（最高价值 \$100k），失手可能挨打或入狱（支持请律师、魔力越狱与破锁逃脱）。',
              ),
              guideCard(
                icon: Icons.settings_rounded,
                color: AppTheme.accentCyan,
                title: '10. 快捷入口、护眼主题与全生涯成就',
                body:
                    '• 点击顶部头像可直达换装沙龙，点击现金余额直达商店，点击齿轮图标可随时打开设置。\n• 在设置中可切换中英文、6 款护眼背景主题，并查看跨越所有周目累计保存的 28 项「全生涯总成就」与历史最高记录！',
              ),
            ]
          : [
              guideCard(
                icon: Icons.add_circle_outline_rounded,
                color: AppTheme.accentCyan,
                title: '1. Aging, Actions, Stress & Genetics',
                body:
                    'You get 5 Actions each year. Tap + Age to advance a year, settle salaries/taxes, regenerate Mana, and view major Life Event modals.\n• At Age 18, yearly allowance ends and annual taxes begin — earn income via Jobs, Dungeons, or investments.\n• High Stress (sickness, debt, casino losses) drains Health — Rest, visit the Spa, or win events to recover.\n• Every new character and newborn child inherits blended stats from Mom & Dad\'s Genes!',
              ),
              guideCard(
                icon: Icons.bar_chart_rounded,
                color: const Color(0xFF5CF2C7),
                title: '2. Core Stats & Breaking the 100 Cap',
                body:
                    '• Health: Keeps you alive (0 = Death).\n• Intelligence: Boosts spell/heal power, lowers arrest odds after lethal fights & helps legal appeals.\n• Wealth: Prestige & financial influence (owning Land/Vehicles raises its Max Cap).\n• Skills: Boosts combat damage, escape odds, racing handling & heist success.\n• Powers (Mana): Energy for Dungeon Grimoire skills.\nEquipped Gear and Role Power Scales push your Stat Max Caps beyond 100!',
              ),
              guideCard(
                icon: Icons.bolt_rounded,
                color: _origin.accentColor,
                title: '3. Role Power Scale (Age 8+ • 0 Mana Passive)',
                body:
                    'Your Role\'s Signature Power is an always-on Passive Power Scale (NO Mana cost)! At milestone ages (8, 10, 15, 20, 30, 45), you automatically awaken 6 Role-specific stages that permanently expand your Stat Max Caps (e.g. +10 Max HP at Age 10) and boost Dungeon ATK & DEF. View your roadmap anytime in Powers.',
              ),
              guideCard(
                icon: Icons.local_fire_department_rounded,
                color: AppTheme.exitCoral,
                title: '4. Isekai Dungeons, Party Loadouts & Medical Center (Age 10+)',
                body:
                    '• Grimoire & Armory Store has 4 dedicated categories (Grimoires, Weapons, Armor, Relics). In Loadout, equip gear & 4 combat skills for BOTH yourself and every Party Ally!\n• Watch Enemy Intent previews (Attack/Heavy/Defend/Charge), match Elements (★), and unleash 100% Overdrive.\n• Switching enemies does NOT auto-heal; fallen guild allies suffer Permanent Death! Heal wounded survivors at the Dungeon Medical Center (Allies ONLY).\n• Open the Boss Chest for Rare/Epic/Legendary/Mythic drops — equip them or sell loot in Inventory!',
              ),
              guideCard(
                icon: Icons.work_rounded,
                color: AppTheme.accentLavender,
                title: '5. School, Careers vs Adventurer Path',
                body:
                    '• Progress through Elementary (5) → High School (12) → Final Academy (18) for degree careers & combat bonuses. Completed school bonds clear automatically after graduation.\n• Choose either a Career Job OR the Adventurers Guild (you can resign/retire anytime to switch). Work shifts to earn promotions to Supervisor/Director and bond with coworkers.',
              ),
              guideCard(
                icon: Icons.favorite_rounded,
                color: const Color(0xFFFF6B9D),
                title: '6. Bonds, Dating, Marriage & Autonomous Children',
                body:
                    '• Talking & arguing unlock at Age 5+.\n• People met via Love & Dating or Neon Club start as Friends — raise Bond to 65%+ (Age 16+) to confess! Marriage requires Age 18+ with 4 proposal tiers whose acceptance depends on Bond. Adultery risks arrest, divorce & splitting 50% of combined wealth!\n• Children pursue their own dreams (Adventurer, Career, Scholar, Royalty) — when you die or Surrender, choose Reborn as Child to continue their life!',
              ),
              guideCard(
                icon: Icons.sports_motorsports_rounded,
                color: const Color(0xFF4ADE80),
                title: '7. Vehicles, Lifespan, Racing & Starlight Casino',
                body:
                    '• Buy Cars, Bikes, Boats, Yachts & Jets (or steal cars from Neighbor Garages) to compete across 8 Grand Prix Circuits & 4 Difficulty tiers in Bet & Games (hitting red hazards stalls your engine and carries fatal crash risk).\n• Vehicles age each year and wear down from racing — use Mechanic Overhaul & Repair in Inventory before lifespan hits 0! Gamble at Starlight Casino at Age 18+.',
              ),
              guideCard(
                icon: Icons.account_balance_rounded,
                color: const Color(0xFFFFD166),
                title: '8. Royalty & Kingdom Rule (Age 14+)',
                body:
                    'Royals upgrade Kingdom Defense, adjust City Taxes via slider (make cities Bloom or Suffer), build new cities, arrange Royal Marriages, wage Chess Wars, and pass the throne to adult heirs (18+). Keep Approval above 15% or risk Dethronement!',
              ),
              guideCard(
                icon: Icons.dangerous_rounded,
                color: const Color(0xFFFF9F68),
                title: '9. Rare Street Dangers, Heists & Prison',
                body:
                    '• Starting at Age 13, rare dangerous encounters (Armed Holdup, Alley Ambush, Home Robbery, Gang Shakedown, Kidnapping Ransom & Hired Assassins) can strike: Pay/Give Ransom to stay safe, Run, or Fight Back (small lethal risk; killing an attacker rolls a % chance of arrest vs escaping clean!).\n• Raid Neighbor Homes & Garages in Bonds for loot up to \$100k — if jailed, hire a Lawyer, use Mana Breakout, or play Lock-Breach Escape.',
              ),
              guideCard(
                icon: Icons.settings_rounded,
                color: AppTheme.accentCyan,
                title: '10. Shortcuts, Eye-Comfort Themes & Overall Achievements',
                body:
                    '• Tap your Avatar for Dress Up Salon, tap your Cash badge for Normal Store, or tap the Settings Gear in the top bar anytime mid-game.\n• Switch between 6 Eye-Comfort Background Themes and track 28 persistent Overall Achievements & lifetime records inside Settings!',
              ),
            ],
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
    final EdgeInsets safeInsets = MediaQuery.viewPaddingOf(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.72),
      constraints: const BoxConstraints.expand(),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      builder: (sheetContext) {
        final double keyboardBottom =
            MediaQuery.viewInsetsOf(sheetContext).bottom;
        final double bottomClearance =
            max(safeInsets.bottom + 12, keyboardBottom + 12);
        return Padding(
          padding: EdgeInsets.fromLTRB(
            safeInsets.left + 8,
            safeInsets.top + 22,
            safeInsets.right + 8,
            bottomClearance,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Container(
                width: double.infinity,
                height: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.42),
                    width: 1.2,
                  ),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: AppSettings.backgroundNotifier.value.sheetColors,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(21),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 14, 12),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                if (onBack != null) ...[
                                  IconButton(
                                    key: const Key('sheet_back_button'),
                                    tooltip: 'Back',
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(
                                      minWidth: 36,
                                      minHeight: 36,
                                    ),
                                    icon: const Icon(
                                      Icons.arrow_back_rounded,
                                      color: AppTheme.softWhite,
                                      size: 24,
                                    ),
                                    onPressed: () {
                                      _playTap();
                                      Navigator.of(sheetContext).pop();
                                      onBack();
                                    },
                                  ),
                                  const SizedBox(width: 4),
                                ],
                                leadingWidget ??
                                    Icon(icon, color: accentColor, size: 26),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    AppStrings.t(title),
                                    style: const TextStyle(
                                      fontSize: 19.5,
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
                                    minWidth: 36,
                                    minHeight: 36,
                                  ),
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    color: AppTheme.softWhite,
                                    size: 24,
                                  ),
                                  onPressed: () {
                                    _playTap();
                                    Navigator.of(sheetContext).pop();
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              AppStrings.t(subtitle),
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppTheme.mutedText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1, color: Colors.white12),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 22),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: children,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showGameOverDialog({bool surrendered = false}) {
    final List<_FamilyMember> livingChildren = _family
        .where((m) => m.isAlive && _isChildRelation(m.relation))
        .toList();

    final String fateVerb =
        surrendered ? 'surrendered and ended their life' : 'passed away';

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.midnightIndigo,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: BorderSide(
              color: AppTheme.accentCyan.withValues(alpha: 0.45),
            ),
          ),
          title: Text(
            AppStrings.t('End of This Life'),
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: AppTheme.softWhite,
            ),
          ),
          content: Text(
            livingChildren.isNotEmpty
                ? '${widget.destiny.fullName} (${_origin.name}) $fateVerb at Age $_age with ${_formatCash(_cash)}.\n\nYou have ${livingChildren.length} living heir${livingChildren.length == 1 ? '' : 's'} — continue your dynasty as your child!'
                : '${widget.destiny.fullName} (${_origin.name}) $fateVerb at Age $_age with ${_formatCash(_cash)} and ${_stats.powers} Mana.',
            style: const TextStyle(color: AppTheme.mutedText, height: 1.45),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                Navigator.of(context).pop();
              },
              child: const Text('Main Menu'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) => SimulationScreen(settings: widget.settings),
                  ),
                );
              },
              child: const Text('New Life'),
            ),
            if (livingChildren.isNotEmpty)
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFFFD166),
                  foregroundColor: AppTheme.deepNight,
                ),
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  if (livingChildren.length == 1) {
                    _continueAsChild(livingChildren.first);
                  } else {
                    _showChooseHeirSheet(livingChildren);
                  }
                },
                icon: const Icon(Icons.child_care_rounded, size: 18),
                label: Text(AppStrings.t('Reborn as Child')),
              ),
          ],
        );
      },
    );
  }

  void _showChooseHeirSheet(List<_FamilyMember> children) {
    _showActionSheet(
      title: 'Choose Your Heir (Reborn as Child)',
      subtitle:
          'Step directly into your child\'s own life path, stats, guild rank/job & inherited wealth!',
      icon: Icons.workspace_premium_rounded,
      accentColor: const Color(0xFFFFD166),
      children: children.map((child) {
        final String pathSummary =
            child.childStatus ?? (child.age < 5 ? 'Toddler' : child.dreamLabel);
        final int totalCash =
            (_cash * 0.85).round() + child.netCash;
        return _SheetActionTile(
          icon: child.dreamIcon,
          color: child.dreamColor,
          title: '${child.name} (${child.relation} • Age ${child.age})',
          subtitle:
              'Path: $pathSummary • Dream: ${child.dreamLabel}\nTotal Cash: ${_formatCash(totalCash)} • HP ${child.geneHealth ?? 75} • INT ${child.geneIntelligence ?? 50} • SKL ${child.geneSkills ?? 50} • MP ${child.genePowers ?? 15}',
          onTap: () {
            _playTap(ButtonSoundType.primary);
            Navigator.of(context).pop();
            _continueAsChild(child);
          },
        );
      }).toList(),
    );
  }

  void _continueAsChild(
    _FamilyMember heir, {
    bool parentStillAlive = false,
  }) {
    _syncAchievements(extraIds: const ['reborn_child'], showToast: false);
    final List<String> parts = heir.name.split(' ');
    final String heirFirst = parts.isNotEmpty ? parts.first : heir.name;
    final String heirSurname =
        parts.length > 1 ? parts.sublist(1).join(' ') : widget.destiny.surname;
    final int inheritedCash =
        (parentStillAlive ? _cash : (_cash * 0.85).round()) + heir.netCash;

    // Build heir's family: parent is either retired & living (abdication) or in Morgue (death)
    final List<SavedFamilyMember> heirFamily = [
      SavedFamilyMember(
        name: widget.destiny.fullName,
        relation:
            widget.destiny.gender == CharacterGender.boy ? 'Father' : 'Mother',
        genderName: widget.destiny.gender.name,
        age: _age,
        bond: 95,
        isAlive: parentStillAlive,
        talkedThisYear: false,
        geneHealth: _stats.health.clamp(20, 100),
        geneIntelligence: _stats.intelligence.clamp(15, 100),
        geneWealth: _stats.wealth.clamp(5, 100),
        geneSkills: _stats.skills.clamp(15, 100),
        genePowers: _stats.powers.clamp(5, 100),
      ),
    ];
    for (final m in _family) {
      if (!m.isAlive || m == heir) continue;
      if (m.relation == 'Royal Wife' ||
          m.relation == 'Royal Husband' ||
          m.relation == 'Wife' ||
          m.relation == 'Husband' ||
          m.relation == 'Concubine') {
        heirFamily.add(
          SavedFamilyMember(
            name: m.name,
            relation: m.gender == CharacterGender.girl ? 'Mother' : 'Father',
            genderName: m.gender.name,
            age: m.age,
            bond: 85,
            isAlive: true,
            talkedThisYear: false,
            netCash: m.netCash,
            debt: m.debt,
            propertyName: m.propertyName,
            propertyValue: m.propertyValue,
            isSoulmate: m.isSoulmate,
            geneHealth: m.geneHealth,
            geneIntelligence: m.geneIntelligence,
            geneWealth: m.geneWealth,
            geneSkills: m.geneSkills,
            genePowers: m.genePowers,
          ),
        );
      } else if (_isChildRelation(m.relation)) {
        heirFamily.add(
          SavedFamilyMember(
            name: m.name,
            relation: m.gender == CharacterGender.boy ? 'Brother' : 'Sister',
            genderName: m.gender.name,
            age: m.age,
            bond: 75,
            isAlive: true,
            talkedThisYear: false,
            traitId: m.traitId,
            geneHealth: m.geneHealth,
            geneIntelligence: m.geneIntelligence,
            geneWealth: m.geneWealth,
            geneSkills: m.geneSkills,
            genePowers: m.genePowers,
          ),
        );
      }
    }

    final UniqueTrait heirTrait = (heir.traitId != null
            ? _findAnyTraitById(heir.traitId!)
            : null) ??
        _origin.connectedTraits[
            _random.nextInt(_origin.connectedTraits.length)];
    final int heirHealth = (heir.geneHealth ?? 80).clamp(35, 100);
    final int heirIntel =
        ((heir.geneIntelligence ?? _origin.baseStats.intelligence) +
                (heir.age ~/ 3))
            .clamp(20, 100);
    final int heirWealth = (heir.geneWealth ?? _stats.wealth).clamp(10, 100);
    final int heirSkills =
        ((heir.geneSkills ?? _origin.baseStats.skills) + (heir.age ~/ 3))
            .clamp(20, 100);
    final int heirMana =
        ((heir.genePowers ?? _origin.baseStats.powers) + (heir.age * 2))
            .clamp(8, 80);

    final bool heirIsGuild = heir.childGuildRank != null;
    final String heirGuildRank = heir.childGuildRank ?? 'F-Rank';
    final String? heirJobId =
        (!_isActiveRoyal && !heirIsGuild) ? heir.childJobId : null;
    final int heirJobRank = heirJobId != null ? heir.childJobRank : 0;
    final String? heirAcademyId = heir.childAcademyId ??
        (heir.age >= 12 && heir.age < 18
            ? 'high_school'
            : (heir.age >= 5 && heir.age < 12 ? 'elementary_school' : null));
    final String heirPathDesc = heir.childStatus != null
        ? ' Carrying over their own path: ${heir.childStatus}!'
        : '';

    final GameSaveData heirSave = GameSaveData(
      firstName: heirFirst,
      surname: heirSurname,
      genderName: heir.gender.name,
      originId: _origin.id,
      traitId: heirTrait.id,
      age: heir.age,
      cash: inheritedCash,
      health: heirHealth,
      intelligence: heirIntel,
      wealth: heirWealth,
      skills: heirSkills,
      powers: heirMana,
      powerUsedThisYear: false,
      restedThisYear: false,
      parentsDivorced: false,
      actionsLeftThisYear: _maxActionsPerYear,
      currentJobId: heirJobId,
      jobRankLevel: heirJobRank,
      jobShiftsWorked: heirJobRank * 3,
      enrolledAcademyId: heirAcademyId,
      isGuildMember: heirIsGuild,
      guildRank: heirGuildRank,
      family: heirFamily,
      inventory: _inventory
          .map(
            (i) => SavedInventoryItem(
              id: i.id,
              name: i.name,
              description: i.description,
              category: i.category,
              iconKey: i.iconKey,
              quantity: i.quantity,
              sellValue: i.sellValue,
              consumable: i.consumable,
              sellable: i.sellable,
              healthDelta: i.healthDelta,
              intelligenceDelta: i.intelligenceDelta,
              wealthDelta: i.wealthDelta,
              skillsDelta: i.skillsDelta,
              powersDelta: i.powersDelta,
              lifespanYears: i.lifespanYears,
              maxLifespanYears: i.maxLifespanYears,
            ),
          )
          .toList(),
      ownedEquipmentIds: List<String>.of(_ownedEquipmentIds),
      isDethroned: _isDethroned,
      royalApproval: _isActiveRoyal ? 75 : 50,
      conqueredKingdoms: _conqueredKingdoms
          .map(
            (k) => SavedConqueredKingdom(
              name: k.name,
              rulerTitle: k.isSelfRuled
                  ? '$heirFirst $heirSurname (Direct Rule)'
                  : k.rulerTitle,
              isSelfRuled: k.isSelfRuled,
              level: k.level,
              stability: k.stability,
              baseTribute: k.baseTribute,
            ),
          )
          .toList(),
      elementaryYearsDone: heir.age >= 5
          ? (heir.age - 5).clamp(0, _elementaryRequiredYears)
          : 0,
      highSchoolYearsDone: heir.age >= 12
          ? (heir.age - 12).clamp(0, _highSchoolRequiredYears)
          : 0,
      logs: [
        SavedLogEntry(
          age: heir.age,
          title: parentStillAlive
              ? '${widget.destiny.fullName} Passed the Throne to You!'
              : 'Reborn as ${heir.name} (Succeeded ${widget.destiny.fullName})!',
          detail: parentStillAlive
              ? 'Your parent abdicated the throne in your favor at Age ${heir.age}!$heirPathDesc You now rule the ${widget.destiny.surname} kingdom with ${_formatCash(inheritedCash)}, all Land & Castles, Treasures, and conquered territories.'
              : 'You were reborn into ${heir.name}\'s life at Age ${heir.age}!$heirPathDesc You inherited ${_formatCash(inheritedCash)} (including personal savings), all Land & Castles, Treasures, and conquered realms!',
          accentColorValue: const Color(0xFFFFD166).toARGB32(),
        ),
      ],
    );

    unawaited(SaveService.instance.saveGame(heirSave));
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => LifeGameplayScreen(
          settings: widget.settings,
          destiny: heirSave.toRolledDestiny(),
          savedGame: heirSave,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.settings,
      builder: (context, _) {
        final AppStrings s = AppStrings(widget.settings.language);
        return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: 4,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.destiny.fullName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w800,
                color: AppTheme.softWhite,
                height: 1.15,
              ),
            ),
            Text(
              s.ageLabel(_age),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppTheme.accentCyan,
                height: 1.15,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            key: const Key('appbar_instructions_button'),
            tooltip: AppStrings.t('How to Play'),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
            visualDensity: VisualDensity.compact,
            onPressed: _openInstructionsSheet,
            icon: const Icon(
              Icons.help_outline_rounded,
              color: AppTheme.accentLavender,
              size: 21,
            ),
          ),
          IconButton(
            key: const Key('appbar_settings_button'),
            tooltip: s.settings,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
            visualDensity: VisualDensity.compact,
            onPressed: _openSettingsScreen,
            icon: const Icon(
              Icons.settings_rounded,
              color: AppTheme.softWhite,
              size: 21,
            ),
          ),
          if (!_isInJail)
            IconButton(
              key: const Key('appbar_inventory_button'),
              tooltip: s.inventoryTooltip,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
              visualDensity: VisualDensity.compact,
              onPressed: _openInventorySheet,
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(
                    Icons.inventory_2_rounded,
                    color: AppTheme.accentCyan,
                    size: 21,
                  ),
                  if (_totalInventoryCount > 0)
                    Positioned(
                      right: -6,
                      top: -6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: AppTheme.exitCoral,
                        ),
                        child: Text(
                          '$_totalInventoryCount',
                          style: const TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(left: 2, right: 12),
            child: Center(
              child: Tooltip(
                message: AppStrings.t('Normal Store'),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    key: const Key('appbar_cash_button'),
                    borderRadius: BorderRadius.circular(12),
                    onTap: _isInJail ? null : _openStoreSheet,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: (_cash < 0
                                ? AppTheme.exitCoral
                                : const Color(0xFFFFD166))
                            .withValues(alpha: 0.16),
                        border: Border.all(
                          color: (_cash < 0
                                  ? AppTheme.exitCoral
                                  : const Color(0xFFFFD166))
                              .withValues(alpha: 0.5),
                        ),
                      ),
                      child: Text(
                        _formatCash(_cash),
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: _cash < 0
                              ? AppTheme.exitCoral
                              : const Color(0xFFFFD166),
                        ),
                      ),
                    ),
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
          maintainBottomViewPadding: true,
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
                          Tooltip(
                            message: AppStrings.t('Dress Up & Hair Salon'),
                            child: InkWell(
                              key: const Key('banner_profile_button'),
                              customBorder: const CircleBorder(),
                              onTap: (_isInJail || _age < 5)
                                  ? null
                                  : _openDressUpSheet,
                              child: CharacterAvatar(
                                gender: widget.destiny.gender,
                                age: _age,
                                size: 48,
                                hasCrown: _isActiveRoyal,
                                seed: widget.destiny.fullName.hashCode,
                                hairStyle: _hairStyle,
                                hairColorIndex: _hairColorIndex,
                                outfitStyle: _outfitStyle,
                                accessoryStyle: _accessoryStyle,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppStrings.t(
                                    '$_characterTitle • ${_trait.name}',
                                  ),
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.softWhite,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  AppStrings.t(
                                    _isInJail
                                        ? '$_jailFacilityName ($_jailYearsRemaining yr${_jailYearsRemaining == 1 ? '' : 's'} left) • $_jailCrime'
                                        : _powerScaleTotals.unlockedStages > 0
                                            ? 'Power: ${_origin.signaturePower.name} (St.${_powerScaleTotals.unlockedStages})  •  Actions: $_actionsLeftThisYear/$_maxActionsPerYear'
                                            : 'Power: ${_origin.signaturePower.name}  •  Actions: $_actionsLeftThisYear/$_maxActionsPerYear',
                                  ),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: _isInJail
                                        ? AppTheme.exitCoral
                                        : _origin.accentColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Life journal timeline — strictly clipped inside its own middle viewport
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        16,
                        4,
                        16,
                        (!_isInJail &&
                                _lastActivityTitle != null &&
                                _lastActivityAction != null)
                            ? 6
                            : 10,
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          color: AppTheme.deepNight.withValues(alpha: 0.42),
                          border: Border.all(
                            color: AppTheme.accentLavender.withValues(alpha: 0.22),
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(17),
                          child: ShaderMask(
                            shaderCallback: (Rect bounds) {
                              return const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.white,
                                  Colors.white,
                                  Colors.transparent,
                                ],
                                stops: [0.0, 0.04, 0.96, 1.0],
                              ).createShader(bounds);
                            },
                            blendMode: BlendMode.dstIn,
                            child: ListView.separated(
                              controller: _logScrollController,
                              padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
                              itemCount: _logs.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (context, index) {
                                final _LifeLogEntry entry = _logs[index];
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(13),
                                    color: AppTheme.midnightIndigo
                                        .withValues(alpha: 0.76),
                                    border: Border.all(
                                      color: entry.accentColor
                                          .withValues(alpha: 0.32),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(7),
                                              color: entry.accentColor
                                                  .withValues(alpha: 0.16),
                                            ),
                                            child: Text(
                                              s.isZh
                                                  ? '${entry.age} 岁'
                                                  : 'AGE ${entry.age}',
                                              style: TextStyle(
                                                fontSize: 9.5,
                                                fontWeight: FontWeight.w800,
                                                color: entry.accentColor,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 7),
                                          Expanded(
                                            child: Text(
                                              AppStrings.t(entry.title),
                                              style: const TextStyle(
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w700,
                                                color: AppTheme.softWhite,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        AppStrings.t(entry.detail),
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          color: AppTheme.mutedText,
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (!_isInJail &&
                      _lastActivityTitle != null &&
                      _lastActivityAction != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            key: const Key('journal_return_button'),
                            borderRadius: BorderRadius.circular(10),
                            onTap: () {
                              _playTap(ButtonSoundType.primary);
                              _lastActivityAction?.call();
                            },
                            child: Container(
                              constraints: const BoxConstraints(maxWidth: 165),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                color: AppTheme.midnightIndigo
                                    .withValues(alpha: 0.9),
                                border: Border.all(
                                  color: (_lastActivityColor ??
                                          AppTheme.accentCyan)
                                      .withValues(alpha: 0.65),
                                  width: 1.0,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.keyboard_return_rounded,
                                    size: 11,
                                    color: _lastActivityColor ??
                                        AppTheme.accentCyan,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      AppStrings.t(
                                        'Return to ${_lastActivityTitle!}',
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: _lastActivityColor ??
                                            AppTheme.accentCyan,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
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
                                label: s.statHealth,
                                value: _stats.health,
                                maxValue: _maxHealthCap,
                                color: const Color(0xFF5CF2C7),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _CompactStat(
                                label: s.statIntelligence,
                                value: _stats.intelligence,
                                maxValue: _maxIntelligenceCap,
                                color: AppTheme.accentCyan,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _CompactStat(
                                label: AppStrings.t('Stress'),
                                value: _stress,
                                color: _stress >= 65
                                    ? AppTheme.exitCoral
                                    : _stress >= 36
                                        ? const Color(0xFFFFD166)
                                        : const Color(0xFF5CF2C7),
                              ),
                            ),
                            if (_isActiveRoyal) ...[
                              const SizedBox(width: 10),
                              Expanded(
                                child: _CompactStat(
                                  label: AppStrings.t('Approval'),
                                  value: _royalApproval,
                                  color: _royalApproval >= 70
                                      ? const Color(0xFF5CF2C7)
                                      : _royalApproval >= 45
                                          ? const Color(0xFFFFD166)
                                          : AppTheme.exitCoral,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(
                              child: _CompactStat(
                                label: s.statWealth,
                                value: _stats.wealth,
                                maxValue: _maxWealthCap,
                                color: const Color(0xFFFFD166),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _CompactStat(
                                label: s.statSkills,
                                value: _stats.skills,
                                maxValue: _maxSkillsCap,
                                color: AppTheme.accentLavender,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _CompactStat(
                                label: s.statPowers,
                                value: _stats.powers,
                                maxValue: _maxPowersCap,
                                color: const Color(0xFFFF6EC7),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // BitLife-inspired bottom action dock (Prison/Juvenile mode shows ONLY + Age & Prison/Juvenile)
                  Container(
                    padding: const EdgeInsets.fromLTRB(10, 8, 10, 12),
                    decoration: BoxDecoration(
                      color: AppTheme.midnightIndigo.withValues(alpha: 0.94),
                      border: Border(
                        top: BorderSide(
                          color: (_isInJail
                                  ? AppTheme.exitCoral
                                  : AppTheme.accentCyan)
                              .withValues(alpha: 0.3),
                        ),
                      ),
                    ),
                    child: _isInJail
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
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
                                        AppTheme.exitCoral,
                                        Color(0xFFFF9F68),
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppTheme.exitCoral
                                            .withValues(alpha: 0.45),
                                        blurRadius: 16,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.add_rounded,
                                        color: AppTheme.deepNight,
                                        size: 24,
                                      ),
                                      Text(
                                        s.dockAge,
                                        style: const TextStyle(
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
                                key: const Key('dock_prison_button'),
                                icon: Icons.gavel_rounded,
                                label:
                                    _age < 18 ? s.dockJuvenile : s.dockPrison,
                                color: AppTheme.exitCoral,
                                onTap: () {
                                  _playTap();
                                  _showLockedByJailNotice(_jailFacilityName);
                                },
                              ),
                            ],
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _DockButton(
                                key: const Key('dock_school_button'),
                                icon: Icons.school_rounded,
                                label: s.dockSchool,
                                color: AppTheme.accentCyan,
                                onTap: _openSchoolSheet,
                              ),
                              _DockButton(
                                key: const Key('dock_bond_button'),
                                icon: Icons.favorite_rounded,
                                label: s.dockBond,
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
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.add_rounded,
                                        color: AppTheme.deepNight,
                                        size: 24,
                                      ),
                                      Text(
                                        s.dockAge,
                                        style: const TextStyle(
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
                                label: s.dockPowers,
                                color: _origin.accentColor,
                                badgeDot: powerScaleForOrigin(_origin.id)
                                    .any((st) => st.unlockAge == _age),
                                onTap: _openPowersSheet,
                              ),
                              _DockButton(
                                key: const Key('dock_activities_button'),
                                icon: Icons.explore_rounded,
                                label: s.dockActivities,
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
      },
    );
  }
}

class _CompactStat extends StatelessWidget {
  const _CompactStat({
    required this.label,
    required this.value,
    required this.color,
    this.maxValue = 100,
  });

  final String label;
  final int value;
  final Color color;
  final int maxValue;

  @override
  Widget build(BuildContext context) {
    final int safeMax = maxValue > 0 ? maxValue : 100;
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
              safeMax > 100 ? '$value/$safeMax' : '$value',
              style: TextStyle(
                fontSize: 10.5,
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
            value: (value / safeMax).clamp(0.0, 1.0),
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
    this.costText,
    this.effectText,
    this.enabled = true,
    this.lockLabel,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String? costText;
  final String? effectText;
  final VoidCallback onTap;
  final bool enabled;
  final String? lockLabel;

  @override
  Widget build(BuildContext context) {
    final Color effectiveColor = enabled ? color : AppTheme.mutedText;
    final bool hasStructured = costText != null || effectText != null;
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
                        AppStrings.t(title),
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: enabled
                              ? AppTheme.softWhite
                              : AppTheme.mutedText,
                        ),
                      ),
                      if (hasStructured) ...[
                        if (costText != null && costText!.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: '${AppStrings.t('Cost:')} ',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: enabled
                                        ? const Color(0xFFFFD166)
                                        : AppTheme.mutedText,
                                  ),
                                ),
                                TextSpan(
                                  text: AppStrings.t(costText!),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: enabled
                                        ? AppTheme.softWhite
                                        : AppTheme.mutedText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (effectText != null && effectText!.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: '${AppStrings.t('Effect:')} ',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: enabled
                                        ? const Color(0xFF5CF2C7)
                                        : AppTheme.mutedText,
                                  ),
                                ),
                                TextSpan(
                                  text: AppStrings.t(effectText!),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.mutedText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (subtitle.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(
                            AppStrings.t(subtitle),
                            style: TextStyle(
                              fontSize: 11.5,
                              fontStyle: FontStyle.italic,
                              color: enabled
                                  ? AppTheme.mutedText
                                  : AppTheme.exitCoral.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ] else ...[
                        const SizedBox(height: 2),
                        Text(
                          AppStrings.t(subtitle),
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppTheme.mutedText,
                          ),
                        ),
                      ],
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
                      AppStrings.t(lockLabel!),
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
