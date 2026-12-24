import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/life_choice.dart';

class SavedFamilyMember {
  const SavedFamilyMember({
    required this.name,
    required this.relation,
    required this.genderName,
    required this.age,
    required this.bond,
    required this.isAlive,
    required this.talkedThisYear,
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
  final String relation;
  final String genderName;
  final int age;
  final int bond;
  final bool isAlive;
  final bool talkedThisYear;
  final String? traitId;
  final int netCash;
  final int debt;
  final String? propertyName;
  final int propertyValue;
  final bool isSoulmate;
  final int? geneHealth;
  final int? geneIntelligence;
  final int? geneWealth;
  final int? geneSkills;
  final int? genePowers;
  final String? childDream;
  final String? childStatus;
  final String? childAcademyId;
  final String? childJobId;
  final int childJobRank;
  final String? childGuildRank;

  Map<String, dynamic> toJson() => {
        'name': name,
        'relation': relation,
        'genderName': genderName,
        'age': age,
        'bond': bond,
        'isAlive': isAlive,
        'talkedThisYear': talkedThisYear,
        'traitId': traitId,
        'netCash': netCash,
        'debt': debt,
        'propertyName': propertyName,
        'propertyValue': propertyValue,
        'isSoulmate': isSoulmate,
        'geneHealth': geneHealth,
        'geneIntelligence': geneIntelligence,
        'geneWealth': geneWealth,
        'geneSkills': geneSkills,
        'genePowers': genePowers,
        'childDream': childDream,
        'childStatus': childStatus,
        'childAcademyId': childAcademyId,
        'childJobId': childJobId,
        'childJobRank': childJobRank,
        'childGuildRank': childGuildRank,
      };

  factory SavedFamilyMember.fromJson(Map<String, dynamic> json) {
    return SavedFamilyMember(
      name: json['name'] as String? ?? 'Unknown',
      relation: json['relation'] as String? ?? 'Family',
      genderName: json['genderName'] as String? ?? 'boy',
      age: json['age'] as int? ?? 20,
      bond: json['bond'] as int? ?? 50,
      isAlive: json['isAlive'] as bool? ?? true,
      talkedThisYear: json['talkedThisYear'] as bool? ?? false,
      traitId: json['traitId'] as String?,
      netCash: json['netCash'] as int? ?? 0,
      debt: json['debt'] as int? ?? 0,
      propertyName: json['propertyName'] as String?,
      propertyValue: json['propertyValue'] as int? ?? 0,
      isSoulmate: json['isSoulmate'] as bool? ?? false,
      geneHealth: json['geneHealth'] as int?,
      geneIntelligence: json['geneIntelligence'] as int?,
      geneWealth: json['geneWealth'] as int?,
      geneSkills: json['geneSkills'] as int?,
      genePowers: json['genePowers'] as int?,
      childDream: json['childDream'] as String?,
      childStatus: json['childStatus'] as String?,
      childAcademyId: json['childAcademyId'] as String?,
      childJobId: json['childJobId'] as String?,
      childJobRank: json['childJobRank'] as int? ?? 0,
      childGuildRank: json['childGuildRank'] as String?,
    );
  }
}

class SavedInventoryItem {
  const SavedInventoryItem({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.iconKey,
    required this.quantity,
    required this.sellValue,
    required this.consumable,
    this.sellable = true,
    required this.healthDelta,
    required this.intelligenceDelta,
    required this.wealthDelta,
    required this.skillsDelta,
    required this.powersDelta,
    this.lifespanYears,
    this.maxLifespanYears,
  });

  final String id;
  final String name;
  final String description;
  final String category;
  final String iconKey;
  final int quantity;
  final int sellValue;
  final bool consumable;
  final bool sellable;
  final int healthDelta;
  final int intelligenceDelta;
  final int wealthDelta;
  final int skillsDelta;
  final int powersDelta;
  final int? lifespanYears;
  final int? maxLifespanYears;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'category': category,
        'iconKey': iconKey,
        'quantity': quantity,
        'sellValue': sellValue,
        'consumable': consumable,
        'sellable': sellable,
        'healthDelta': healthDelta,
        'intelligenceDelta': intelligenceDelta,
        'wealthDelta': wealthDelta,
        'skillsDelta': skillsDelta,
        'powersDelta': powersDelta,
        'lifespanYears': lifespanYears,
        'maxLifespanYears': maxLifespanYears,
      };

  factory SavedInventoryItem.fromJson(Map<String, dynamic> json) {
    return SavedInventoryItem(
      id: json['id'] as String? ?? 'item',
      name: json['name'] as String? ?? 'Item',
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? 'Store',
      iconKey: json['iconKey'] as String? ?? 'bag',
      quantity: json['quantity'] as int? ?? 1,
      sellValue: json['sellValue'] as int? ?? 50,
      consumable: json['consumable'] as bool? ?? true,
      sellable: json['sellable'] as bool? ?? true,
      healthDelta: json['healthDelta'] as int? ?? 0,
      intelligenceDelta: json['intelligenceDelta'] as int? ?? 0,
      wealthDelta: json['wealthDelta'] as int? ?? 0,
      skillsDelta: json['skillsDelta'] as int? ?? 0,
      powersDelta: json['powersDelta'] as int? ?? 0,
      lifespanYears: json['lifespanYears'] as int?,
      maxLifespanYears: json['maxLifespanYears'] as int?,
    );
  }
}

class SavedConqueredKingdom {
  const SavedConqueredKingdom({
    required this.name,
    required this.rulerTitle,
    required this.isSelfRuled,
    required this.level,
    required this.stability,
    required this.baseTribute,
  });

  final String name;
  final String rulerTitle;
  final bool isSelfRuled;
  final int level;
  final int stability;
  final int baseTribute;

  Map<String, dynamic> toJson() => {
        'name': name,
        'rulerTitle': rulerTitle,
        'isSelfRuled': isSelfRuled,
        'level': level,
        'stability': stability,
        'baseTribute': baseTribute,
      };

  factory SavedConqueredKingdom.fromJson(Map<String, dynamic> json) {
    return SavedConqueredKingdom(
      name: json['name'] as String? ?? 'Conquered Realm',
      rulerTitle: json['rulerTitle'] as String? ?? 'You (Supreme Ruler)',
      isSelfRuled: json['isSelfRuled'] as bool? ?? true,
      level: json['level'] as int? ?? 1,
      stability: json['stability'] as int? ?? 70,
      baseTribute: json['baseTribute'] as int? ?? 1200,
    );
  }
}

class SavedLogEntry {
  const SavedLogEntry({
    required this.age,
    required this.title,
    required this.detail,
    required this.accentColorValue,
  });

  final int age;
  final String title;
  final String detail;
  final int accentColorValue;

  Map<String, dynamic> toJson() => {
        'age': age,
        'title': title,
        'detail': detail,
        'accentColorValue': accentColorValue,
      };

  factory SavedLogEntry.fromJson(Map<String, dynamic> json) {
    return SavedLogEntry(
      age: json['age'] as int? ?? 0,
      title: json['title'] as String? ?? '',
      detail: json['detail'] as String? ?? '',
      accentColorValue: json['accentColorValue'] as int? ?? 0xFF7CE8FF,
    );
  }
}

class GameSaveData {
  const GameSaveData({
    required this.firstName,
    required this.surname,
    required this.genderName,
    required this.originId,
    required this.traitId,
    required this.age,
    required this.cash,
    required this.health,
    required this.intelligence,
    required this.wealth,
    required this.skills,
    required this.powers,
    required this.powerUsedThisYear,
    required this.restedThisYear,
    required this.parentsDivorced,
    required this.actionsLeftThisYear,
    required this.currentJobId,
    required this.family,
    required this.logs,
    this.inventory = const [],
    this.enrolledAcademyId,
    this.schoolPeople = const [],
    this.jailYearsRemaining = 0,
    this.jailCrime,
    this.elementaryYearsDone = 0,
    this.highSchoolYearsDone = 0,
    this.blockedFromHigherEd = false,
    this.isDethroned = false,
    this.royalApproval = 75,
    this.conqueredKingdoms = const [],
    this.isGuildMember = false,
    this.guildRank = 'F-Rank',
    this.guildParty = const [],
    this.kingdomDefense = 25,
    this.cityCount = 1,
    this.cityProsperity = 55,
    this.taxRate = 2,
    this.hairStyle,
    this.hairColorIndex,
    this.outfitStyle,
    this.accessoryStyle,
    this.ownedSkillIds = const [],
    this.equippedSkillIds = const [],
    this.ownedEquipmentIds = const [],
    this.equippedWeaponId,
    this.equippedArmorId,
    this.equippedRelicId,
    this.jobRankLevel = 0,
    this.jobShiftsWorked = 0,
    this.workPeople = const [],
    this.neighbors = const [],
    this.stress = 0,
    this.allyHpMap = const {},
    this.allyManaMap = const {},
    this.allyEquipmentMap = const {},
    this.allySkillsMap = const {},
  });

  final String firstName;
  final String surname;
  final String genderName;
  final String originId;
  final String traitId;
  final int age;
  final int cash;
  final int health;
  final int intelligence;
  final int wealth;
  final int skills;
  final int powers;
  final bool powerUsedThisYear;
  final bool restedThisYear;
  final bool parentsDivorced;
  final int actionsLeftThisYear;
  final String? currentJobId;
  final List<SavedFamilyMember> family;
  final List<SavedLogEntry> logs;
  final List<SavedInventoryItem> inventory;
  final String? enrolledAcademyId;
  final List<SavedFamilyMember> schoolPeople;
  final int jailYearsRemaining;
  final String? jailCrime;
  final int elementaryYearsDone;
  final int highSchoolYearsDone;
  final bool blockedFromHigherEd;
  final bool isDethroned;
  final int royalApproval;
  final List<SavedConqueredKingdom> conqueredKingdoms;
  final bool isGuildMember;
  final String guildRank;
  final List<String> guildParty;
  final int kingdomDefense;
  final int cityCount;
  final int cityProsperity;
  final int taxRate;
  final int? hairStyle;
  final int? hairColorIndex;
  final int? outfitStyle;
  final int? accessoryStyle;
  final List<String> ownedSkillIds;
  final List<String> equippedSkillIds;
  final List<String> ownedEquipmentIds;
  final String? equippedWeaponId;
  final String? equippedArmorId;
  final String? equippedRelicId;
  final int jobRankLevel;
  final int jobShiftsWorked;
  final List<SavedFamilyMember> workPeople;
  final List<SavedFamilyMember> neighbors;
  final int stress;
  final Map<String, int> allyHpMap;
  final Map<String, int> allyManaMap;
  final Map<String, Map<String, String>> allyEquipmentMap;
  final Map<String, List<String>> allySkillsMap;

  String get fullName => '$firstName $surname';

  RolledDestiny toRolledDestiny() {
    final LifeOrigin origin = findOriginById(originId);
    final UniqueTrait trait = findTraitById(origin, traitId);
    final CharacterGender gender =
        genderName == 'girl' ? CharacterGender.girl : CharacterGender.boy;
    return RolledDestiny(
      firstName: firstName,
      surname: surname,
      gender: gender,
      origin: origin,
      trait: trait,
      finalStats: LifeStats(
        health: health,
        intelligence: intelligence,
        wealth: wealth,
        skills: skills,
        powers: powers,
      ),
    );
  }

  Map<String, dynamic> toJson() => {
        'firstName': firstName,
        'surname': surname,
        'genderName': genderName,
        'originId': originId,
        'traitId': traitId,
        'age': age,
        'cash': cash,
        'health': health,
        'intelligence': intelligence,
        'wealth': wealth,
        'skills': skills,
        'powers': powers,
        'powerUsedThisYear': powerUsedThisYear,
        'restedThisYear': restedThisYear,
        'parentsDivorced': parentsDivorced,
        'actionsLeftThisYear': actionsLeftThisYear,
        'currentJobId': currentJobId,
        'family': family.map((f) => f.toJson()).toList(),
        'logs': logs.map((l) => l.toJson()).toList(),
        'inventory': inventory.map((i) => i.toJson()).toList(),
        'enrolledAcademyId': enrolledAcademyId,
        'schoolPeople': schoolPeople.map((p) => p.toJson()).toList(),
        'jailYearsRemaining': jailYearsRemaining,
        'jailCrime': jailCrime,
        'elementaryYearsDone': elementaryYearsDone,
        'highSchoolYearsDone': highSchoolYearsDone,
        'blockedFromHigherEd': blockedFromHigherEd,
        'isDethroned': isDethroned,
        'royalApproval': royalApproval,
        'conqueredKingdoms':
            conqueredKingdoms.map((k) => k.toJson()).toList(),
        'isGuildMember': isGuildMember,
        'guildRank': guildRank,
        'guildParty': guildParty,
        'kingdomDefense': kingdomDefense,
        'cityCount': cityCount,
        'cityProsperity': cityProsperity,
        'taxRate': taxRate,
        'hairStyle': hairStyle,
        'hairColorIndex': hairColorIndex,
        'outfitStyle': outfitStyle,
        'accessoryStyle': accessoryStyle,
        'ownedSkillIds': ownedSkillIds,
        'equippedSkillIds': equippedSkillIds,
        'ownedEquipmentIds': ownedEquipmentIds,
        'equippedWeaponId': equippedWeaponId,
        'equippedArmorId': equippedArmorId,
        'equippedRelicId': equippedRelicId,
        'jobRankLevel': jobRankLevel,
        'jobShiftsWorked': jobShiftsWorked,
        'workPeople': workPeople.map((w) => w.toJson()).toList(),
        'neighbors': neighbors.map((n) => n.toJson()).toList(),
        'stress': stress,
        'allyHpMap': allyHpMap,
        'allyManaMap': allyManaMap,
        'allyEquipmentMap': allyEquipmentMap,
        'allySkillsMap': allySkillsMap,
      };

  factory GameSaveData.fromJson(Map<String, dynamic> json) {
    return GameSaveData(
      firstName: json['firstName'] as String? ?? 'Alex',
      surname: json['surname'] as String? ?? 'Vance',
      genderName: json['genderName'] as String? ?? 'boy',
      originId: json['originId'] as String? ?? 'poor',
      traitId: json['traitId'] as String? ?? 'iron_will',
      age: json['age'] as int? ?? 0,
      cash: json['cash'] as int? ?? 100,
      health: json['health'] as int? ?? 70,
      intelligence: json['intelligence'] as int? ?? 60,
      wealth: json['wealth'] as int? ?? 10,
      skills: json['skills'] as int? ?? 60,
      powers: json['powers'] as int? ?? 10,
      powerUsedThisYear: json['powerUsedThisYear'] as bool? ?? false,
      restedThisYear: json['restedThisYear'] as bool? ?? false,
      parentsDivorced: json['parentsDivorced'] as bool? ?? false,
      actionsLeftThisYear: json['actionsLeftThisYear'] as int? ?? 5,
      currentJobId: json['currentJobId'] as String?,
      family: (json['family'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(SavedFamilyMember.fromJson)
          .toList(),
      logs: (json['logs'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(SavedLogEntry.fromJson)
          .toList(),
      inventory: (json['inventory'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(SavedInventoryItem.fromJson)
          .toList(),
      enrolledAcademyId: json['enrolledAcademyId'] as String?,
      schoolPeople: (json['schoolPeople'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(SavedFamilyMember.fromJson)
          .toList(),
      jailYearsRemaining: json['jailYearsRemaining'] as int? ?? 0,
      jailCrime: json['jailCrime'] as String?,
      elementaryYearsDone: json['elementaryYearsDone'] as int? ?? 0,
      highSchoolYearsDone: json['highSchoolYearsDone'] as int? ?? 0,
      blockedFromHigherEd: json['blockedFromHigherEd'] as bool? ?? false,
      isDethroned: json['isDethroned'] as bool? ?? false,
      royalApproval: json['royalApproval'] as int? ?? 75,
      conqueredKingdoms:
          (json['conqueredKingdoms'] as List<dynamic>? ?? const [])
              .whereType<Map<String, dynamic>>()
              .map(SavedConqueredKingdom.fromJson)
              .toList(),
      isGuildMember: json['isGuildMember'] as bool? ?? false,
      guildRank: json['guildRank'] as String? ?? 'F-Rank',
      guildParty: (json['guildParty'] as List<dynamic>? ?? const [])
          .whereType<String>()
          .toList(),
      kingdomDefense: json['kingdomDefense'] as int? ?? 25,
      cityCount: json['cityCount'] as int? ?? 1,
      cityProsperity: json['cityProsperity'] as int? ?? 55,
      taxRate: json['taxRate'] as int? ?? 2,
      hairStyle: json['hairStyle'] as int?,
      hairColorIndex: json['hairColorIndex'] as int?,
      outfitStyle: json['outfitStyle'] as int?,
      accessoryStyle: json['accessoryStyle'] as int?,
      ownedSkillIds: (json['ownedSkillIds'] as List<dynamic>? ?? const [])
          .whereType<String>()
          .toList(),
      equippedSkillIds:
          (json['equippedSkillIds'] as List<dynamic>? ?? const [])
              .whereType<String>()
              .toList(),
      ownedEquipmentIds:
          (json['ownedEquipmentIds'] as List<dynamic>? ?? const [])
              .whereType<String>()
              .toList(),
      equippedWeaponId: json['equippedWeaponId'] as String?,
      equippedArmorId: json['equippedArmorId'] as String?,
      equippedRelicId: json['equippedRelicId'] as String?,
      jobRankLevel: json['jobRankLevel'] as int? ?? 0,
      jobShiftsWorked: json['jobShiftsWorked'] as int? ?? 0,
      workPeople: (json['workPeople'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(SavedFamilyMember.fromJson)
          .toList(),
      neighbors: (json['neighbors'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(SavedFamilyMember.fromJson)
          .toList(),
      stress: json['stress'] as int? ?? 0,
      allyHpMap: (json['allyHpMap'] as Map<String, dynamic>? ?? const {})
          .map((k, v) => MapEntry(k, (v as num?)?.toInt() ?? 100)),
      allyManaMap: (json['allyManaMap'] as Map<String, dynamic>? ?? const {})
          .map((k, v) => MapEntry(k, (v as num?)?.toInt() ?? 60)),
      allyEquipmentMap:
          (json['allyEquipmentMap'] as Map<String, dynamic>? ?? const {}).map(
        (k, v) => MapEntry(
          k,
          (v is Map<String, dynamic>)
              ? v.map((sk, sv) => MapEntry(sk, sv?.toString() ?? ''))
              : <String, String>{},
        ),
      ),
      allySkillsMap:
          (json['allySkillsMap'] as Map<String, dynamic>? ?? const {}).map(
        (k, v) => MapEntry(
          k,
          (v is List<dynamic>) ? v.whereType<String>().toList() : <String>[],
        ),
      ),
    );
  }
}

/// Automatically persists the active life to local storage
/// (browser localStorage on Chrome localhost, SharedPreferences on mobile).
class SaveService {
  SaveService._();

  static final SaveService instance = SaveService._();
  static const String _saveKey = 'resurrection_sim_active_save_v1';

  Future<void> saveGame(GameSaveData data) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_saveKey, jsonEncode(data.toJson()));
    } catch (_) {
      // Ignore storage errors in headless/test environments.
    }
  }

  Future<GameSaveData?> loadGame() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? raw = prefs.getString(_saveKey);
      if (raw == null || raw.isEmpty) return null;
      final dynamic decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      return GameSaveData.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<void> clearSave() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.remove(_saveKey);
    } catch (_) {
      // Ignore storage errors in headless/test environments.
    }
  }
}
