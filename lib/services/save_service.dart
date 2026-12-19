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
  });

  final String name;
  final String relation;
  final String genderName;
  final int age;
  final int bond;
  final bool isAlive;
  final bool talkedThisYear;

  Map<String, dynamic> toJson() => {
        'name': name,
        'relation': relation,
        'genderName': genderName,
        'age': age,
        'bond': bond,
        'isAlive': isAlive,
        'talkedThisYear': talkedThisYear,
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
      actionsLeftThisYear: json['actionsLeftThisYear'] as int? ?? 2,
      currentJobId: json['currentJobId'] as String?,
      family: (json['family'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(SavedFamilyMember.fromJson)
          .toList(),
      logs: (json['logs'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(SavedLogEntry.fromJson)
          .toList(),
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
