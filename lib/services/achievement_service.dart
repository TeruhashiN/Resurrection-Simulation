import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';

enum AchievementCategory {
  life,
  wealth,
  career,
  family,
  dungeon,
  risk,
}

extension AchievementCategoryX on AchievementCategory {
  String get label {
    switch (this) {
      case AchievementCategory.life:
        return 'Life';
      case AchievementCategory.wealth:
        return 'Wealth';
      case AchievementCategory.career:
        return 'Career';
      case AchievementCategory.family:
        return 'Family';
      case AchievementCategory.dungeon:
        return 'Dungeon';
      case AchievementCategory.risk:
        return 'Risk';
    }
  }

  Color get color {
    switch (this) {
      case AchievementCategory.life:
        return AppTheme.accentCyan;
      case AchievementCategory.wealth:
        return const Color(0xFFFFD166);
      case AchievementCategory.career:
        return AppTheme.accentLavender;
      case AchievementCategory.family:
        return AppTheme.exitCoral;
      case AchievementCategory.dungeon:
        return const Color(0xFFFF9F43);
      case AchievementCategory.risk:
        return const Color(0xFF4ADE80);
    }
  }
}

class AchievementDef {
  const AchievementDef({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.icon,
    required this.tier,
  });

  final String id;
  final String title;
  final String description;
  final AchievementCategory category;
  final IconData icon;

  /// 'Bronze', 'Silver', 'Gold', or 'Mythic'
  final String tier;

  Color get tierColor {
    switch (tier) {
      case 'Mythic':
        return const Color(0xFFFF6B9D);
      case 'Gold':
        return const Color(0xFFFFD166);
      case 'Silver':
        return const Color(0xFF8BE9FD);
      default:
        return const Color(0xFFD4A373);
    }
  }
}

const List<AchievementDef> kAllAchievements = [
  // Life & Legacy
  AchievementDef(
    id: 'first_life',
    title: 'Another Beginning',
    description: 'Begin your first reincarnated life in Another Life.',
    category: AchievementCategory.life,
    icon: Icons.auto_awesome_rounded,
    tier: 'Bronze',
  ),
  AchievementDef(
    id: 'reach_age_18',
    title: 'Coming of Age',
    description: 'Grow up and reach Age 18.',
    category: AchievementCategory.life,
    icon: Icons.cake_rounded,
    tier: 'Bronze',
  ),
  AchievementDef(
    id: 'reach_age_50',
    title: 'Half a Century',
    description: 'Live a long journey and reach Age 50.',
    category: AchievementCategory.life,
    icon: Icons.hourglass_bottom_rounded,
    tier: 'Silver',
  ),
  AchievementDef(
    id: 'reach_age_80',
    title: 'Elder Sage',
    description: 'Survive through the decades to reach Age 80.',
    category: AchievementCategory.life,
    icon: Icons.elderly_rounded,
    tier: 'Gold',
  ),
  AchievementDef(
    id: 'reborn_child',
    title: 'Bloodline Legacy',
    description: 'Be reborn and continue your bloodline as your own child.',
    category: AchievementCategory.life,
    icon: Icons.family_restroom_rounded,
    tier: 'Gold',
  ),
  AchievementDef(
    id: 'stat_transcend',
    title: 'Limit Breaker',
    description: 'Push any character stat beyond 100 using gear or mastery.',
    category: AchievementCategory.life,
    icon: Icons.bolt_rounded,
    tier: 'Silver',
  ),

  // Wealth & Luxury
  AchievementDef(
    id: 'cash_10k',
    title: 'Rising Fortune',
    description: 'Hold at least \$10,000 in personal cash.',
    category: AchievementCategory.wealth,
    icon: Icons.savings_rounded,
    tier: 'Bronze',
  ),
  AchievementDef(
    id: 'cash_100k',
    title: 'Six-Figure Mogul',
    description: 'Accumulate at least \$100,000 in personal cash.',
    category: AchievementCategory.wealth,
    icon: Icons.account_balance_wallet_rounded,
    tier: 'Silver',
  ),
  AchievementDef(
    id: 'cash_1m',
    title: 'Millionaire Tycoon',
    description: 'Amass a fortune of \$1,000,000 or more.',
    category: AchievementCategory.wealth,
    icon: Icons.diamond_rounded,
    tier: 'Mythic',
  ),
  AchievementDef(
    id: 'first_property',
    title: 'Homeowner',
    description: 'Purchase your first house or real estate property.',
    category: AchievementCategory.wealth,
    icon: Icons.home_work_rounded,
    tier: 'Bronze',
  ),
  AchievementDef(
    id: 'first_vehicle',
    title: 'Keys to Freedom',
    description: 'Own your first vehicle in your garage.',
    category: AchievementCategory.wealth,
    icon: Icons.directions_car_rounded,
    tier: 'Bronze',
  ),

  // Education & Career
  AchievementDef(
    id: 'grad_highschool',
    title: 'High School Graduate',
    description: 'Complete and graduate from High School.',
    category: AchievementCategory.career,
    icon: Icons.school_rounded,
    tier: 'Bronze',
  ),
  AchievementDef(
    id: 'grad_academy',
    title: 'Academy Scholar',
    description: 'Enroll in a Final Academy degree program at Age 18+.',
    category: AchievementCategory.career,
    icon: Icons.workspace_premium_rounded,
    tier: 'Silver',
  ),
  AchievementDef(
    id: 'first_job',
    title: 'First Paycheck',
    description: 'Land your first career job.',
    category: AchievementCategory.career,
    icon: Icons.work_rounded,
    tier: 'Bronze',
  ),
  AchievementDef(
    id: 'supervisor_promo',
    title: 'Climbing the Ladder',
    description: 'Earn a workplace promotion to Supervisor or higher.',
    category: AchievementCategory.career,
    icon: Icons.trending_up_rounded,
    tier: 'Silver',
  ),
  AchievementDef(
    id: 'royal_ruler',
    title: 'Crown Sovereign',
    description: 'Come of age and rule a kingdom as Royalty.',
    category: AchievementCategory.career,
    icon: Icons.castle_rounded,
    tier: 'Silver',
  ),

  // Love & Family
  AchievementDef(
    id: 'first_romance',
    title: 'True Romance',
    description: 'Win someone\'s heart and begin a romantic relationship.',
    category: AchievementCategory.family,
    icon: Icons.favorite_rounded,
    tier: 'Bronze',
  ),
  AchievementDef(
    id: 'get_married',
    title: 'Happily Ever After',
    description: 'Propose and get married to your soulmate.',
    category: AchievementCategory.family,
    icon: Icons.volunteer_activism_rounded,
    tier: 'Silver',
  ),
  AchievementDef(
    id: 'have_child',
    title: 'New Generation',
    description: 'Welcome your own child into the world.',
    category: AchievementCategory.family,
    icon: Icons.child_care_rounded,
    tier: 'Silver',
  ),

  // Dungeon & Combat
  AchievementDef(
    id: 'join_guild',
    title: 'Registered Adventurer',
    description: 'Join the Adventurers Guild.',
    category: AchievementCategory.dungeon,
    icon: Icons.shield_rounded,
    tier: 'Bronze',
  ),
  AchievementDef(
    id: 'first_dungeon',
    title: 'Dungeon Delver',
    description: 'Clear your very first Isekai Dungeon.',
    category: AchievementCategory.dungeon,
    icon: Icons.local_fire_department_rounded,
    tier: 'Bronze',
  ),
  AchievementDef(
    id: 'dungeon_veteran_5',
    title: 'Rift Conqueror',
    description: 'Clear 5 Isekai Dungeons across all lives.',
    category: AchievementCategory.dungeon,
    icon: Icons.military_tech_rounded,
    tier: 'Silver',
  ),
  AchievementDef(
    id: 'dungeon_s_rank',
    title: 'S-Rank Legend',
    description: 'Reach S-Rank or higher in the Adventurers Guild.',
    category: AchievementCategory.dungeon,
    icon: Icons.stars_rounded,
    tier: 'Mythic',
  ),
  AchievementDef(
    id: 'rare_loot',
    title: 'Treasure Hunter',
    description: 'Obtain an Epic, Legendary, or Mythic gear or grimoire.',
    category: AchievementCategory.dungeon,
    icon: Icons.auto_stories_rounded,
    tier: 'Gold',
  ),

  // Risk, Racing & Underworld
  AchievementDef(
    id: 'race_winner',
    title: 'Grand Prix Champion',
    description: 'Win a Grand Prix racing event.',
    category: AchievementCategory.risk,
    icon: Icons.emoji_events_rounded,
    tier: 'Silver',
  ),
  AchievementDef(
    id: 'casino_big_win',
    title: 'High Roller',
    description: 'Score a big win at the Starlight Casino.',
    category: AchievementCategory.risk,
    icon: Icons.casino_rounded,
    tier: 'Silver',
  ),
  AchievementDef(
    id: 'master_thief',
    title: 'Shadow Phantom',
    description: 'Pull off a successful neighborhood or garage heist.',
    category: AchievementCategory.risk,
    icon: Icons.masks_rounded,
    tier: 'Silver',
  ),
  AchievementDef(
    id: 'jailbreak_survivor',
    title: 'Behind Bars',
    description: 'Experience life inside the city prison.',
    category: AchievementCategory.risk,
    icon: Icons.gavel_rounded,
    tier: 'Bronze',
  ),
];

/// Global, offline, cross-life achievements & lifetime records service.
class AchievementService extends ChangeNotifier {
  AchievementService._();

  static final AchievementService instance = AchievementService._();

  static const String _storageKey = 'resurrection_sim_achievements_v1';

  bool _loaded = false;
  final Map<String, String> _unlockedDates = <String, String>{};

  int _totalLives = 0;
  int _totalDungeonsCleared = 0;
  int _totalRacesWon = 0;
  int _totalHeistsSucceeded = 0;
  int _highestCashEver = 0;
  int _highestAgeEver = 0;

  bool get isLoaded => _loaded;
  int get totalCount => kAllAchievements.length;
  int get unlockedCount => _unlockedDates.length;
  double get progress =>
      totalCount == 0 ? 0.0 : (unlockedCount / totalCount).clamp(0.0, 1.0);

  int get totalLives => _totalLives;
  int get totalDungeonsCleared => _totalDungeonsCleared;
  int get totalRacesWon => _totalRacesWon;
  int get totalHeistsSucceeded => _totalHeistsSucceeded;
  int get highestCashEver => _highestCashEver;
  int get highestAgeEver => _highestAgeEver;

  bool isUnlocked(String id) => _unlockedDates.containsKey(id);
  String? unlockedDate(String id) => _unlockedDates[id];

  AchievementDef? findById(String id) {
    for (final def in kAllAchievements) {
      if (def.id == id) return def;
    }
    return null;
  }

  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        final Map<String, dynamic> data =
            jsonDecode(raw) as Map<String, dynamic>;
        final Map<String, dynamic>? unlockedRaw =
            data['unlocked'] as Map<String, dynamic>?;
        if (unlockedRaw != null) {
          for (final entry in unlockedRaw.entries) {
            if (findById(entry.key) != null) {
              _unlockedDates[entry.key] = entry.value.toString();
            }
          }
        }
        _totalLives = (data['totalLives'] as num?)?.toInt() ?? 0;
        _totalDungeonsCleared =
            (data['totalDungeonsCleared'] as num?)?.toInt() ?? 0;
        _totalRacesWon = (data['totalRacesWon'] as num?)?.toInt() ?? 0;
        _totalHeistsSucceeded =
            (data['totalHeistsSucceeded'] as num?)?.toInt() ?? 0;
        _highestCashEver = (data['highestCashEver'] as num?)?.toInt() ?? 0;
        _highestAgeEver = (data['highestAgeEver'] as num?)?.toInt() ?? 0;
      }
    } catch (_) {
      // Ignore storage errors in headless/test environments.
    }
    notifyListeners();
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final Map<String, dynamic> payload = {
        'unlocked': _unlockedDates,
        'totalLives': _totalLives,
        'totalDungeonsCleared': _totalDungeonsCleared,
        'totalRacesWon': _totalRacesWon,
        'totalHeistsSucceeded': _totalHeistsSucceeded,
        'highestCashEver': _highestCashEver,
        'highestAgeEver': _highestAgeEver,
      };
      await prefs.setString(_storageKey, jsonEncode(payload));
    } catch (_) {
      // Ignore storage errors in headless/test environments.
    }
  }

  String _todayStamp() {
    final now = DateTime.now();
    final String y = now.year.toString().padLeft(4, '0');
    final String m = now.month.toString().padLeft(2, '0');
    final String d = now.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Unlocks a single achievement by ID. Returns the [AchievementDef] only if
  /// it was newly unlocked (null if already unlocked or invalid).
  AchievementDef? unlock(String id) {
    final def = findById(id);
    if (def == null || _unlockedDates.containsKey(id)) return null;
    _unlockedDates[id] = _todayStamp();
    _save();
    notifyListeners();
    return def;
  }

  /// Evaluates metrics and unlocks any matching achievements in one batch.
  /// Returns the list of newly unlocked achievements.
  List<AchievementDef> recordProgress({
    Iterable<String> triggerIds = const <String>[],
    int? currentAge,
    int? currentCash,
    int addLives = 0,
    int addDungeons = 0,
    int addRacesWon = 0,
    int addHeists = 0,
  }) {
    bool changed = false;
    final List<AchievementDef> newlyUnlocked = <AchievementDef>[];

    void tryUnlock(String id) {
      final def = findById(id);
      if (def != null && !_unlockedDates.containsKey(id)) {
        _unlockedDates[id] = _todayStamp();
        newlyUnlocked.add(def);
        changed = true;
      }
    }

    if (addLives > 0) {
      _totalLives += addLives;
      changed = true;
      tryUnlock('first_life');
    }
    if (addDungeons > 0) {
      _totalDungeonsCleared += addDungeons;
      changed = true;
      tryUnlock('first_dungeon');
      if (_totalDungeonsCleared >= 5) {
        tryUnlock('dungeon_veteran_5');
      }
    }
    if (addRacesWon > 0) {
      _totalRacesWon += addRacesWon;
      changed = true;
      tryUnlock('race_winner');
    }
    if (addHeists > 0) {
      _totalHeistsSucceeded += addHeists;
      changed = true;
      tryUnlock('master_thief');
    }
    if (currentAge != null) {
      if (currentAge > _highestAgeEver) {
        _highestAgeEver = currentAge;
        changed = true;
      }
      if (currentAge >= 18) tryUnlock('reach_age_18');
      if (currentAge >= 50) tryUnlock('reach_age_50');
      if (currentAge >= 80) tryUnlock('reach_age_80');
    }
    if (currentCash != null) {
      if (currentCash > _highestCashEver) {
        _highestCashEver = currentCash;
        changed = true;
      }
      if (currentCash >= 10000) tryUnlock('cash_10k');
      if (currentCash >= 100000) tryUnlock('cash_100k');
      if (currentCash >= 1000000) tryUnlock('cash_1m');
    }

    for (final id in triggerIds) {
      tryUnlock(id);
    }

    if (changed) {
      _save();
      notifyListeners();
    }
    return newlyUnlocked;
  }

  Future<void> resetAll() async {
    _unlockedDates.clear();
    _totalLives = 0;
    _totalDungeonsCleared = 0;
    _totalRacesWon = 0;
    _totalHeistsSucceeded = 0;
    _highestCashEver = 0;
    _highestAgeEver = 0;
    await _save();
    notifyListeners();
  }
}
