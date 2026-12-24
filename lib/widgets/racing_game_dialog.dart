import 'dart:math';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import '../services/sound_service.dart';
import '../theme/app_theme.dart';
import '../utils/app_strings.dart';

enum RaceDomain { car, moto, water, air }

enum RaceDifficulty { rookie, pro, master, extreme }

extension RaceDifficultyMeta on RaceDifficulty {
  String get label => switch (this) {
        RaceDifficulty.rookie => 'ROOKIE',
        RaceDifficulty.pro => 'PRO',
        RaceDifficulty.master => 'MASTER',
        RaceDifficulty.extreme => 'EXTREME',
      };

  String get subtitle => switch (this) {
        RaceDifficulty.rookie =>
          'Standard pace • 4 Hull Hits • 1.0× Prize (Great for learning)',
        RaceDifficulty.pro =>
          'Fast AI rivals • 4 Hull Hits • 1.65× Prize (Barrier hits cost podium!)',
        RaceDifficulty.master =>
          'Aggressive rivals & double gates • 3 Hull Hits • 2.5× Prize',
        RaceDifficulty.extreme =>
          'Insane speed & deadly hazards • ONLY 2 Hull Hits • 3.6× Prize!',
      };

  Color get color => switch (this) {
        RaceDifficulty.rookie => const Color(0xFF5CF2C7),
        RaceDifficulty.pro => AppTheme.accentCyan,
        RaceDifficulty.master => const Color(0xFFFFD166),
        RaceDifficulty.extreme => AppTheme.exitCoral,
      };

  double get feeMultiplier => switch (this) {
        RaceDifficulty.rookie => 1.0,
        RaceDifficulty.pro => 1.4,
        RaceDifficulty.master => 2.0,
        RaceDifficulty.extreme => 3.0,
      };

  double get prizeMultiplier => switch (this) {
        RaceDifficulty.rookie => 1.0,
        RaceDifficulty.pro => 1.65,
        RaceDifficulty.master => 2.5,
        RaceDifficulty.extreme => 3.6,
      };

  int get maxHits => switch (this) {
        RaceDifficulty.rookie => 4,
        RaceDifficulty.pro => 4,
        RaceDifficulty.master => 3,
        RaceDifficulty.extreme => 2,
      };

  double get rivalSpeedFactor => switch (this) {
        RaceDifficulty.rookie => 0.99,
        RaceDifficulty.pro => 1.06,
        RaceDifficulty.master => 1.13,
        RaceDifficulty.extreme => 1.20,
      };

  double get spawnRateFactor => switch (this) {
        RaceDifficulty.rookie => 1.0,
        RaceDifficulty.pro => 0.82,
        RaceDifficulty.master => 0.68,
        RaceDifficulty.extreme => 0.54,
      };

  int get doubleGateChance => switch (this) {
        RaceDifficulty.rookie => 8,
        RaceDifficulty.pro => 28,
        RaceDifficulty.master => 46,
        RaceDifficulty.extreme => 64,
      };

  double get fatalMultiplier => switch (this) {
        RaceDifficulty.rookie => 0.7,
        RaceDifficulty.pro => 1.0,
        RaceDifficulty.master => 1.4,
        RaceDifficulty.extreme => 1.9,
      };
}

class RaceEventConfig {
  const RaceEventConfig({
    required this.id,
    required this.name,
    required this.domain,
    required this.subtitle,
    required this.distanceScale,
    required this.prizeMultiplier,
    required this.feeMultiplier,
    required this.icon,
  });

  final String id;
  final String name;
  final RaceDomain domain;
  final String subtitle;
  final double distanceScale; // 1.0 = Sprint (~16s), 1.38 = Endurance (~23s)
  final double prizeMultiplier;
  final double feeMultiplier;
  final IconData icon;
}

const List<RaceEventConfig> kRaceEvents = [
  // CAR (2 Events)
  RaceEventConfig(
    id: 'car_street_sprint',
    name: 'Neon Street Sprint',
    domain: RaceDomain.car,
    subtitle: 'High-speed urban night sprint • Quick corners & dense traffic barriers',
    distanceScale: 1.0,
    prizeMultiplier: 1.0,
    feeMultiplier: 1.0,
    icon: Icons.directions_car_rounded,
  ),
  RaceEventConfig(
    id: 'car_apex_endurance',
    name: 'Apex Circuit Grand Prix',
    domain: RaceDomain.car,
    subtitle: 'Extended championship endurance circuit • +45% Prize Payout!',
    distanceScale: 1.38,
    prizeMultiplier: 1.45,
    feeMultiplier: 1.35,
    icon: Icons.emoji_events_rounded,
  ),
  // MOTO (2 Events)
  RaceEventConfig(
    id: 'moto_midnight_run',
    name: 'Midnight Highway Run',
    domain: RaceDomain.moto,
    subtitle: 'Razor-sharp lane weaving at breakneck highway speeds',
    distanceScale: 1.0,
    prizeMultiplier: 1.0,
    feeMultiplier: 1.0,
    icon: Icons.two_wheeler_rounded,
  ),
  RaceEventConfig(
    id: 'moto_isle_tt',
    name: 'Isle of Thunder TT',
    domain: RaceDomain.moto,
    subtitle: 'Notorious long-course superbike time trial • +50% Prize Payout!',
    distanceScale: 1.38,
    prizeMultiplier: 1.50,
    feeMultiplier: 1.40,
    icon: Icons.bolt_rounded,
  ),
  // WATER (2 Events)
  RaceEventConfig(
    id: 'water_azure_regatta',
    name: 'Azure Wave Regatta',
    domain: RaceDomain.water,
    subtitle: 'Coastal buoy slalom sprint across choppy neon swells',
    distanceScale: 1.0,
    prizeMultiplier: 1.0,
    feeMultiplier: 1.0,
    icon: Icons.sailing_rounded,
  ),
  RaceEventConfig(
    id: 'water_offshore_cup',
    name: 'Deep Sea Offshore Cup',
    domain: RaceDomain.water,
    subtitle: 'Stormy open-ocean endurance marathon • +45% Prize Payout!',
    distanceScale: 1.38,
    prizeMultiplier: 1.45,
    feeMultiplier: 1.35,
    icon: Icons.tsunami_rounded,
  ),
  // AIR (2 Events)
  RaceEventConfig(
    id: 'air_canyon_slalom',
    name: 'Canyon Air Slalom',
    domain: RaceDomain.air,
    subtitle: 'Low-altitude supersonic canyon gate dash through storm cells',
    distanceScale: 1.0,
    prizeMultiplier: 1.0,
    feeMultiplier: 1.0,
    icon: Icons.airplanemode_active_rounded,
  ),
  RaceEventConfig(
    id: 'air_stratosphere_rally',
    name: 'Stratosphere Mach-2 Rally',
    domain: RaceDomain.air,
    subtitle: 'Extreme high-altitude endurance air race • +55% Prize Payout!',
    distanceScale: 1.42,
    prizeMultiplier: 1.55,
    feeMultiplier: 1.45,
    icon: Icons.rocket_launch_rounded,
  ),
];

extension RaceDomainMeta on RaceDomain {
  String get title => switch (this) {
        RaceDomain.car => 'Neon Street Grand Prix',
        RaceDomain.moto => 'Moto Street Championship',
        RaceDomain.water => 'Azure Wave Regatta',
        RaceDomain.air => 'Stratosphere Sky Rally',
      };

  String get shortLabel => switch (this) {
        RaceDomain.car => 'CAR',
        RaceDomain.moto => 'MOTO',
        RaceDomain.water => 'WATER',
        RaceDomain.air => 'AIR',
      };

  String get speedUnit => switch (this) {
        RaceDomain.car => 'KM/H',
        RaceDomain.moto => 'KM/H',
        RaceDomain.water => 'KTS',
        RaceDomain.air => 'KM/H',
      };

  IconData get icon => switch (this) {
        RaceDomain.car => Icons.directions_car_rounded,
        RaceDomain.moto => Icons.two_wheeler_rounded,
        RaceDomain.water => Icons.sailing_rounded,
        RaceDomain.air => Icons.airplanemode_active_rounded,
      };

  Color get color => switch (this) {
        RaceDomain.car => const Color(0xFFFFD166),
        RaceDomain.moto => const Color(0xFFFF9F68),
        RaceDomain.water => AppTheme.accentCyan,
        RaceDomain.air => const Color(0xFFFF6EC7),
      };

  Color get trackColor => switch (this) {
        RaceDomain.car => const Color(0xFF1F2230),
        RaceDomain.moto => const Color(0xFF211E2E),
        RaceDomain.water => const Color(0xFF0A3254),
        RaceDomain.air => const Color(0xFF191D42),
      };

  IconData get obstacleIcon => switch (this) {
        RaceDomain.car => Icons.warning_amber_rounded,
        RaceDomain.moto => Icons.warning_amber_rounded,
        RaceDomain.water => Icons.waves_rounded,
        RaceDomain.air => Icons.thunderstorm_rounded,
      };
}

class RaceResult {
  const RaceResult({
    required this.placement,
    required this.crashed,
    required this.hitsTaken,
    required this.prizeMoney,
    required this.vehicleName,
    required this.domain,
  });

  final int placement; // 1..4
  final bool crashed;
  final int hitsTaken;
  final int prizeMoney;
  final String vehicleName;
  final RaceDomain domain;
}

class _TrackHazard {
  _TrackHazard({
    required this.x,
    required this.y,
    required this.radius,
    required this.isBoost,
  });

  final double x; // 0.14 .. 0.86
  double y; // -0.1 .. 1.15
  final double radius;
  final bool isBoost;
  bool consumed = false;
}

class _RivalRacer {
  _RivalRacer({
    required this.name,
    required this.color,
    required this.x,
    required this.targetX,
    required this.baseSpeed,
  });

  final String name;
  final Color color;
  double x; // 0.18 .. 0.82
  double targetX;
  double progress = 0.0;
  final double baseSpeed;
  double laneTimer = 0.0;
}

class _Particle {
  _Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.life,
    required this.size,
    required this.color,
  });

  double x;
  double y;
  final double vx;
  final double vy;
  double life; // 1.0 -> 0.0
  final double size;
  final Color color;
}

/// 60-120fps VSync-driven realistic Grand Prix Racing Mini-Game supporting
/// LAND (Cars & Motorcycles), WATER (Speedboats & Yachts), and AIR (Helicopters & Jets).
/// Uses smooth analog drag/button steering, banking tilt, live AI rivals on track,
/// custom-painted realistic vehicles, speedometers, nitro exhaust & water wakes!
class RacingGameDialog extends StatefulWidget {
  const RacingGameDialog({
    super.key,
    required this.domain,
    required this.vehicleName,
    required this.vehicleIcon,
    required this.vehicleSpeedRating,
    this.vehicleHandlingRating = 80,
    this.vehicleNitroRating = 80,
    required this.playerSkills,
    required this.firstPrize,
    required this.soundEnabled,
    this.difficulty = RaceDifficulty.pro,
    this.eventName,
    this.distanceScale = 1.0,
  });

  final RaceDomain domain;
  final String vehicleName;
  final IconData vehicleIcon;
  final int vehicleSpeedRating; // 55..100
  final int vehicleHandlingRating; // 60..100
  final int vehicleNitroRating; // 60..100
  final int playerSkills;
  final int firstPrize;
  final bool soundEnabled;
  final RaceDifficulty difficulty;
  final String? eventName;
  final double distanceScale;

  @override
  State<RacingGameDialog> createState() => _RacingGameDialogState();
}

class _RacingGameDialogState extends State<RacingGameDialog>
    with SingleTickerProviderStateMixin {
  final Random _random = Random();
  late final Ticker _ticker;
  final ValueNotifier<int> _paintTick = ValueNotifier<int>(0);
  Duration _lastElapsed = Duration.zero;

  // Race lifecycle
  double _countdownSec = 2.6;
  int _lastBeepSec = 3;
  bool _raceStarted = false;
  bool _raceFinished = false;
  bool _crashed = false;
  double _elapsedRaceTime = 0.0;

  // Smooth continuous player physics
  double _playerX = 0.5; // 0.14 .. 0.86
  double _targetX = 0.5;
  double _playerTilt = 0.0; // -0.35 .. +0.35 radians
  bool _holdingLeft = false;
  bool _holdingRight = false;

  double _playerProgress = 0.0; // 0.0 -> 1.0
  double _speed = 0.0; // progress units per second
  double _scrollDist = 0.0;
  double _nitro = 45.0; // 0..100
  double _nitroTimeLeft = 0.0;
  double _hitFlashTime = 0.0;
  double _shakeIntensity = 0.0;
  double _stumbleTimer = 0.0;
  int _hitsTaken = 0;
  int get _maxHits => widget.difficulty.maxHits;

  // Track entities & rivals
  late List<_RivalRacer> _rivals;
  final List<_TrackHazard> _hazards = [];
  final List<_Particle> _particles = [];
  double _spawnTimer = 0.7;
  double _hudSyncAccum = 0.0;

  bool get _isMotorcycle =>
      widget.domain == RaceDomain.moto ||
      widget.vehicleName.toLowerCase().contains('motorcycle') ||
      widget.vehicleName.toLowerCase().contains('superbike') ||
      widget.vehicleName.toLowerCase().contains('moto') ||
      widget.vehicleName.toLowerCase().contains('bike') ||
      widget.vehicleName.toLowerCase().contains('moped');
  bool get _isHelicopter =>
      widget.vehicleName.toLowerCase().contains('helicopter');
  bool get _isYacht => widget.vehicleName.toLowerCase().contains('yacht');

  // Top progress speed scaled by circuit distance (~15–24 seconds full thrilling race!)
  double get _maxProgressSpeed =>
      (0.046 +
          (widget.vehicleSpeedRating / 100.0) * 0.020 +
          (widget.playerSkills / 100.0) * 0.006) /
      widget.distanceScale.clamp(0.8, 1.8);

  // Realistic display speed (KM/H or Knots)
  int get _displaySpeed {
    if (!_raceStarted || _crashed) return 0;
    final double ratio = (_speed / _maxProgressSpeed).clamp(0.0, 1.55);
    final double maxDisplay = switch (widget.domain) {
      RaceDomain.car => 165 + (widget.vehicleSpeedRating * 2.1),
      RaceDomain.moto => 155 + (widget.vehicleSpeedRating * 1.95),
      RaceDomain.water => 32 + (widget.vehicleSpeedRating * 0.60),
      RaceDomain.air =>
        _isHelicopter ? 310 : (500 + (widget.vehicleSpeedRating * 4.5)),
    };
    return (maxDisplay * ratio).round();
  }

  @override
  void initState() {
    super.initState();
    // AI Rivals now scale genuinely with selected Difficulty so mistakes & barrier hits cost places!
    final double rivalRef =
        _maxProgressSpeed * widget.difficulty.rivalSpeedFactor;
    _rivals = [
      _RivalRacer(
        name: 'APEX',
        color: const Color(0xFFFF5252),
        x: 0.25,
        targetX: 0.25,
        baseSpeed: rivalRef * 0.95,
      ),
      _RivalRacer(
        name: 'VALKYRIE',
        color: const Color(0xFF40C4FF),
        x: 0.50,
        targetX: 0.50,
        baseSpeed: rivalRef * 1.00,
      ),
      _RivalRacer(
        name: 'BLAZE',
        color: const Color(0xFFFFAB40),
        x: 0.75,
        targetX: 0.75,
        baseSpeed: rivalRef * 1.05,
      ),
    ];
    _playSfx(ButtonSoundType.click);
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _paintTick.dispose();
    super.dispose();
  }

  void _playSfx(ButtonSoundType type, {double volume = 0.7}) {
    SoundService.instance.playButton(
      type,
      enabled: widget.soundEnabled,
      volume: volume,
    );
  }

  void _onTick(Duration elapsed) {
    final double rawDt = _lastElapsed == Duration.zero
        ? 0.016
        : (elapsed - _lastElapsed).inMicroseconds / 1000000.0;
    _lastElapsed = elapsed;
    final double dt = rawDt.clamp(0.001, 0.05);

    if (_raceFinished) {
      // Keep fading particles smoothly after finish
      _updateParticles(dt);
      _paintTick.value++;
      return;
    }

    // Countdown lights (3..2..1..GO!)
    if (!_raceStarted) {
      _countdownSec -= dt;
      final int secInt = _countdownSec.ceil().clamp(0, 3);
      if (secInt < _lastBeepSec && secInt > 0) {
        _lastBeepSec = secInt;
        _playSfx(ButtonSoundType.click);
        if (mounted) setState(() {});
      }
      if (_countdownSec <= 0) {
        _raceStarted = true;
        _speed = _maxProgressSpeed * 0.45;
        _playSfx(ButtonSoundType.primary, volume: 0.9);
        if (mounted) setState(() {});
      }
      _paintTick.value++;
      return;
    }

    _elapsedRaceTime += dt;
    final bool boosting = _nitroTimeLeft > 0;
    if (_nitroTimeLeft > 0) {
      _nitroTimeLeft = (_nitroTimeLeft - dt).clamp(0.0, 5.0);
    }
    if (_hitFlashTime > 0) {
      _hitFlashTime = (_hitFlashTime - dt).clamp(0.0, 1.0);
    }
    if (_shakeIntensity > 0) {
      _shakeIntensity = (_shakeIntensity - dt * 18.0).clamp(0.0, 12.0);
    }
    if (_stumbleTimer > 0) {
      _stumbleTimer = (_stumbleTimer - dt).clamp(0.0, 2.0);
    }

    // Smooth steering scaled by vehicle Handling rating
    final double handleFactor = 0.85 + (widget.vehicleHandlingRating / 100.0) * 0.55;
    if (_holdingLeft) {
      _targetX = (_targetX - dt * 1.05 * handleFactor).clamp(0.14, 0.86);
    } else if (_holdingRight) {
      _targetX = (_targetX + dt * 1.05 * handleFactor).clamp(0.14, 0.86);
    }

    final double prevX = _playerX;
    // Critically damped silky interpolation toward targetX
    final double steerFactor = 1.0 - exp(-(10.5 + widget.vehicleHandlingRating * 0.08) * dt);
    _playerX += (_targetX - _playerX) * steerFactor;
    final double vx = (_playerX - prevX) / dt;
    final double desiredTilt = (vx * 0.28).clamp(-0.34, 0.34);
    _playerTilt += (desiredTilt - _playerTilt) * (1.0 - exp(-16.0 * dt));

    // Smooth engine acceleration curve (heavy slowdown while recovering from a barrier crash!)
    final double targetSpeed = _stumbleTimer > 0
        ? _maxProgressSpeed * 0.34
        : (boosting ? _maxProgressSpeed * 1.44 : _maxProgressSpeed);
    final double accelRate = _stumbleTimer > 0
        ? 0.9
        : (boosting ? 4.4 : 1.75);
    _speed += (targetSpeed - _speed) * (1.0 - exp(-accelRate * dt));

    // Advance track & progress
    _playerProgress = (_playerProgress + _speed * dt).clamp(0.0, 1.0);
    final double visualScrollSpeed = (_speed / _maxProgressSpeed) * 1.65;
    _scrollDist += visualScrollSpeed * dt;

    // Passive nitro recharge scaled by vehicle Nitro rating
    if (!boosting && _stumbleTimer <= 0) {
      _nitro = (_nitro + (8.0 + widget.vehicleNitroRating * 0.11) * dt)
          .clamp(0.0, 100.0);
    }

    // Emit realistic exhaust flames / water wake / jet contrails
    _emitPlayerTrail(boosting);

    // Update AI Rivals — light rubber-banding only so hitting barriers genuinely lets rivals pass you!
    for (int i = 0; i < _rivals.length; i++) {
      final _RivalRacer r = _rivals[i];
      final double diff = _playerProgress - r.progress;
      final double rubber = (diff * 0.06).clamp(-0.002, 0.006);
      final double wave = sin(_elapsedRaceTime * (1.4 + i * 0.45) + i) * 0.003;
      r.progress =
          (r.progress + (r.baseSpeed + rubber + wave) * dt).clamp(0.0, 1.0);

      r.laneTimer -= dt;
      if (r.laneTimer <= 0) {
        r.laneTimer = 1.4 + _random.nextDouble() * 1.8;
        r.targetX = 0.20 + _random.nextDouble() * 0.60;
      }
      r.x += (r.targetX - r.x) * (1.0 - exp(-3.5 * dt));
    }

    // Spawn hazards & nitro pickups scaled by difficulty (including double-barrier gates!)
    _spawnTimer -= dt;
    if (_spawnTimer <= 0 && _playerProgress < 0.94) {
      final bool isBoost = _random.nextInt(100) < 28;
      if (isBoost) {
        final double hx = 0.18 + _random.nextDouble() * 0.64;
        _hazards.add(
          _TrackHazard(x: hx, y: -0.09, radius: 0.058, isBoost: true),
        );
      } else if (_random.nextInt(100) < widget.difficulty.doubleGateChance) {
        // Spawn a 2-barrier gate with a guaranteed navigable gap!
        final int openLane = _random.nextInt(3); // 0=left, 1=mid, 2=right
        const List<double> lanes = [0.23, 0.50, 0.77];
        for (int l = 0; l < 3; l++) {
          if (l == openLane) continue;
          _hazards.add(
            _TrackHazard(
              x: lanes[l] + (_random.nextDouble() - 0.5) * 0.05,
              y: -0.09,
              radius: 0.064,
              isBoost: false,
            ),
          );
        }
      } else {
        final double hx = 0.17 + _random.nextDouble() * 0.66;
        _hazards.add(
          _TrackHazard(x: hx, y: -0.09, radius: 0.064, isBoost: false),
        );
      }
      final double rateScale = widget.difficulty.spawnRateFactor;
      _spawnTimer = (boosting
              ? (0.42 + _random.nextDouble() * 0.24)
              : (0.58 + _random.nextDouble() * 0.30)) *
          rateScale;
    }

    // Move hazards & smooth circle collision around player (y = 0.78)
    final double hazardSpeed =
        max(0.55, visualScrollSpeed * 0.66) * (1.0 + widget.difficulty.index * 0.08);
    for (final h in _hazards) {
      h.y += hazardSpeed * dt;
      if (!h.consumed) {
        final double dx = h.x - _playerX;
        final double dy = (h.y - 0.78) * 1.35;
        final double dist = sqrt(dx * dx + dy * dy);
        if (dist < h.radius + 0.054) {
          h.consumed = true;
          if (h.isBoost) {
            _nitro = (_nitro + 32).clamp(0.0, 100.0);
            _speed = max(_speed, _maxProgressSpeed * 1.24);
            _playSfx(ButtonSoundType.primary, volume: 0.72);
            _spawnBurst(h.x, 0.78, const Color(0xFFFFD166), 12);
          } else if (boosting) {
            // Nitro absorbs the hull hit, BUT slamming a barrier kills your boost & slows you sharply!
            _nitroTimeLeft = 0.0;
            _speed *= 0.45;
            _stumbleTimer = 0.35;
            _shakeIntensity = 6.0;
            _playSfx(ButtonSoundType.sword, volume: 0.65);
            _spawnBurst(h.x, 0.78, const Color(0xFFFF9F68), 14);
          } else {
            // Heavy barrier impact: near-halt, engine stall, nitro loss & hull damage!
            _hitsTaken++;
            _hitFlashTime = 0.38;
            _shakeIntensity = 9.5;
            _speed = _maxProgressSpeed * 0.14;
            _stumbleTimer = 0.75;
            _nitro = (_nitro - 22.0).clamp(0.0, 100.0);
            _playSfx(ButtonSoundType.enemyHit, volume: 0.9);
            _spawnBurst(_playerX, 0.78, AppTheme.exitCoral, 18);
            if (_hitsTaken >= _maxHits) {
              _finishRace(crashed: true);
              return;
            }
          }
        }
      }
    }
    _hazards.removeWhere((h) => h.y > 1.18 || h.consumed);

    _updateParticles(dt);

    if (_playerProgress >= 1.0) {
      _finishRace(crashed: false);
      return;
    }

    // Repaint canvas at full 60-120fps, sync lightweight HUD labels ~10x/sec
    _paintTick.value++;
    _hudSyncAccum += dt;
    if (_hudSyncAccum >= 0.10) {
      _hudSyncAccum = 0.0;
      if (mounted) setState(() {});
    }
  }

  void _emitPlayerTrail(bool boosting) {
    if (widget.domain == RaceDomain.water) {
      // Frothy white-water wake V-spray
      for (final double side in [-0.032, 0.032]) {
        _particles.add(
          _Particle(
            x: _playerX + side,
            y: 0.84,
            vx: side * 2.4 + (_random.nextDouble() - 0.5) * 0.04,
            vy: 0.55 + _random.nextDouble() * 0.25,
            life: 0.65,
            size: boosting ? 5.5 : 4.0,
            color: boosting ? const Color(0xFF9DF7FF) : Colors.white70,
          ),
        );
      }
    } else if (widget.domain == RaceDomain.air) {
      // Jet afterburner or wingtip contrails
      _particles.add(
        _Particle(
          x: _playerX + (_random.nextDouble() - 0.5) * 0.018,
          y: 0.85,
          vx: (_random.nextDouble() - 0.5) * 0.03,
          vy: boosting ? 1.1 : 0.72,
          life: boosting ? 0.55 : 0.42,
          size: boosting ? 6.5 : 4.0,
          color: boosting ? const Color(0xFFFFD166) : const Color(0xFFB3E5FC),
        ),
      );
    } else {
      // Land car exhaust / nitro flame
      if (boosting || _random.nextInt(100) < 45) {
        _particles.add(
          _Particle(
            x: _playerX + (_random.nextDouble() - 0.5) * 0.025,
            y: 0.85,
            vx: (_random.nextDouble() - 0.5) * 0.04,
            vy: boosting ? 0.95 : 0.55,
            life: boosting ? 0.45 : 0.30,
            size: boosting ? 6.2 : 3.2,
            color: boosting
                ? (_random.nextBool()
                    ? const Color(0xFFFFD166)
                    : const Color(0xFF40C4FF))
                : Colors.white38,
          ),
        );
      }
    }
  }

  void _spawnBurst(double x, double y, Color color, int count) {
    for (int i = 0; i < count; i++) {
      final double ang = _random.nextDouble() * pi * 2;
      final double spd = 0.15 + _random.nextDouble() * 0.45;
      _particles.add(
        _Particle(
          x: x,
          y: y,
          vx: cos(ang) * spd,
          vy: sin(ang) * spd,
          life: 0.45 + _random.nextDouble() * 0.25,
          size: 3.5 + _random.nextDouble() * 3.5,
          color: color,
        ),
      );
    }
  }

  void _updateParticles(double dt) {
    for (final p in _particles) {
      p.x += p.vx * dt;
      p.y += p.vy * dt;
      p.life -= dt * 1.8;
    }
    _particles.removeWhere((p) => p.life <= 0);
  }

  int get _currentPlacement {
    if (_crashed) return 4;
    int ahead = 0;
    for (final r in _rivals) {
      if (r.progress > _playerProgress) ahead++;
    }
    return ahead + 1;
  }

  void _finishRace({required bool crashed}) {
    _crashed = crashed;
    _raceFinished = true;
    final int place = _currentPlacement;
    final int prize = crashed
        ? 0
        : switch (place) {
            1 => widget.firstPrize,
            2 => (widget.firstPrize * 0.45).round(),
            3 => (widget.firstPrize * 0.20).round(),
            _ => 0,
          };

    if (!crashed && place == 1) {
      _playSfx(ButtonSoundType.chest, volume: 0.9);
    } else if (crashed) {
      _playSfx(ButtonSoundType.danger, volume: 0.9);
    } else {
      _playSfx(ButtonSoundType.primary, volume: 0.8);
    }

    if (mounted) setState(() {});
    Future<void>.delayed(const Duration(milliseconds: 1150), () {
      if (!mounted) return;
      Navigator.of(context).pop(
        RaceResult(
          placement: place,
          crashed: crashed,
          hitsTaken: _hitsTaken,
          prizeMoney: prize,
          vehicleName: widget.vehicleName,
          domain: widget.domain,
        ),
      );
    });
  }

  void _activateNitro() {
    if (!_raceStarted || _raceFinished || _nitro < 95 || _nitroTimeLeft > 0) {
      return;
    }
    _playSfx(ButtonSoundType.magic, volume: 0.85);
    setState(() {
      _nitro = 0;
      _nitroTimeLeft = 1.6;
    });
  }

  String _placeLabel(int p) => switch (p) {
        1 => '1ST',
        2 => '2ND',
        3 => '3RD',
        _ => '4TH',
      };

  @override
  Widget build(BuildContext context) {
    final Color accent = widget.domain.color;
    final int place = _currentPlacement;
    final bool nitroReady = _nitro >= 95 && _nitroTimeLeft <= 0;
    final bool boosting = _nitroTimeLeft > 0;

    return PopScope(
      canPop: false,
      child: Dialog(
        backgroundColor: AppTheme.midnightIndigo,
        insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: accent.withValues(alpha: 0.65), width: 1.6),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 410),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header + Live Speedometer + Rank
                Row(
                  children: [
                    Icon(widget.domain.icon, color: accent, size: 22),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  AppStrings.t(
                                    widget.eventName ?? widget.domain.title,
                                  ),
                                  maxLines: 1,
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
                                  vertical: 1.5,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(6),
                                  color: widget.difficulty.color
                                      .withValues(alpha: 0.2),
                                  border: Border.all(
                                    color: widget.difficulty.color
                                        .withValues(alpha: 0.7),
                                  ),
                                ),
                                child: Text(
                                  AppStrings.t(widget.difficulty.label),
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w900,
                                    color: widget.difficulty.color,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            '${widget.vehicleName} • $_displaySpeed ${widget.domain.speedUnit}',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: boosting ? const Color(0xFFFFD166) : accent,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: (place == 1 ? const Color(0xFF5CF2C7) : accent)
                            .withValues(alpha: 0.2),
                        border: Border.all(
                          color: place == 1 ? const Color(0xFF5CF2C7) : accent,
                        ),
                      ),
                      child: Text(
                        _placeLabel(place),
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w900,
                          color: place == 1 ? const Color(0xFF5CF2C7) : accent,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Mini Race Progress & Hull Bar
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: AppTheme.deepNight.withValues(alpha: 0.8),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppStrings.t(
                              'Finish: ${(_playerProgress * 100).round()}%',
                            ),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.softWhite,
                            ),
                          ),
                          Text(
                            AppStrings.t('Drag track or hold ◀ ▶ to steer'),
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppTheme.mutedText,
                            ),
                          ),
                          Text(
                            AppStrings.t('Hull: ${_maxHits - _hitsTaken}/$_maxHits'),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: _hitsTaken >= 2
                                  ? AppTheme.exitCoral
                                  : const Color(0xFF5CF2C7),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      SizedBox(
                        height: 11,
                        child: LayoutBuilder(
                          builder: (context, c) {
                            final double w = c.maxWidth;
                            return Stack(
                              alignment: Alignment.centerLeft,
                              children: [
                                Container(
                                  height: 4,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(999),
                                    color: Colors.white12,
                                  ),
                                ),
                                ..._rivals.map((r) => Positioned(
                                      left: (r.progress * (w - 8))
                                          .clamp(0.0, w - 8),
                                      child: Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: r.color,
                                        ),
                                      ),
                                    )),
                                Positioned(
                                  left: (_playerProgress * (w - 11))
                                      .clamp(0.0, w - 11),
                                  child: Container(
                                    width: 11,
                                    height: 11,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: const Color(0xFF5CF2C7),
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 1.5,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // Silky 60-120fps CustomPaint Realistic Racing Canvas
                SizedBox(
                  height: 295,
                  width: double.infinity,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final double trackW = constraints.maxWidth;
                        void steerToDx(double dx) {
                          if (!_raceStarted || _raceFinished) return;
                          _targetX = (dx / trackW).clamp(0.14, 0.86);
                        }

                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onPanDown: (d) => steerToDx(d.localPosition.dx),
                          onPanUpdate: (d) => steerToDx(d.localPosition.dx),
                          onTapDown: (d) => steerToDx(d.localPosition.dx),
                          child: CustomPaint(
                            painter: _RealisticRacePainter(
                              repaint: _paintTick,
                              domain: widget.domain,
                              isMotorcycle: _isMotorcycle,
                              isHelicopter: _isHelicopter,
                              isYacht: _isYacht,
                              getScrollDist: () => _scrollDist,
                              getPlayerX: () => _playerX,
                              getPlayerTilt: () => _playerTilt,
                              getPlayerProgress: () => _playerProgress,
                              getBoosting: () => _nitroTimeLeft > 0,
                              getHitFlash: () => _hitFlashTime,
                              getShake: () => _shakeIntensity,
                              getCountdown: () =>
                                  _raceStarted ? 0 : _countdownSec.ceil().clamp(1, 3),
                              getFinished: () => _raceFinished,
                              getCrashed: () => _crashed,
                              getPlacementText: () => _placeLabel(_currentPlacement),
                              rivals: _rivals,
                              hazards: _hazards,
                              particles: _particles,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 9),

                // Smooth Nitro Bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: (_nitro / 100.0).clamp(0.0, 1.0),
                    minHeight: 6,
                    backgroundColor: Colors.white10,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      nitroReady || boosting
                          ? const Color(0xFFFFD166)
                          : AppTheme.accentCyan,
                    ),
                  ),
                ),
                const SizedBox(height: 9),

                // Hold-to-Steer Left / NITRO / Hold-to-Steer Right Controls
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTapDown: (_) => _holdingLeft = true,
                        onTapUp: (_) => _holdingLeft = false,
                        onTapCancel: () => _holdingLeft = false,
                        child: Container(
                          height: 44,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: AppTheme.deepNight.withValues(alpha: 0.9),
                            border: Border.all(color: Colors.white24),
                          ),
                          child: const Icon(
                            Icons.arrow_back_rounded,
                            color: AppTheme.softWhite,
                            size: 22,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: SizedBox(
                        height: 44,
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: nitroReady
                                ? const Color(0xFFFFD166)
                                : AppTheme.deepNight,
                            foregroundColor: nitroReady
                                ? const Color(0xFF0B0A1A)
                                : AppTheme.mutedText,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(
                                color: nitroReady
                                    ? const Color(0xFFFFD166)
                                    : Colors.white12,
                              ),
                            ),
                          ),
                          onPressed: nitroReady ? _activateNitro : null,
                          icon: const Icon(Icons.bolt_rounded, size: 18),
                          label: Text(
                            AppStrings.t(
                              boosting
                                  ? 'BOOSTING!'
                                  : nitroReady
                                      ? 'NITRO!'
                                      : 'NITRO ${_nitro.round()}%',
                            ),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: GestureDetector(
                        onTapDown: (_) => _holdingRight = true,
                        onTapUp: (_) => _holdingRight = false,
                        onTapCancel: () => _holdingRight = false,
                        child: Container(
                          height: 44,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: AppTheme.deepNight.withValues(alpha: 0.9),
                            border: Border.all(color: Colors.white24),
                          ),
                          child: const Icon(
                            Icons.arrow_forward_rounded,
                            color: AppTheme.softWhite,
                            size: 22,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RealisticRacePainter extends CustomPainter {
  _RealisticRacePainter({
    required Listenable repaint,
    required this.domain,
    required this.isMotorcycle,
    required this.isHelicopter,
    required this.isYacht,
    required this.getScrollDist,
    required this.getPlayerX,
    required this.getPlayerTilt,
    required this.getPlayerProgress,
    required this.getBoosting,
    required this.getHitFlash,
    required this.getShake,
    required this.getCountdown,
    required this.getFinished,
    required this.getCrashed,
    required this.getPlacementText,
    required this.rivals,
    required this.hazards,
    required this.particles,
  }) : super(repaint: repaint);

  final RaceDomain domain;
  final bool isMotorcycle;
  final bool isHelicopter;
  final bool isYacht;
  final double Function() getScrollDist;
  final double Function() getPlayerX;
  final double Function() getPlayerTilt;
  final double Function() getPlayerProgress;
  final bool Function() getBoosting;
  final double Function() getHitFlash;
  final double Function() getShake;
  final int Function() getCountdown;
  final bool Function() getFinished;
  final bool Function() getCrashed;
  final String Function() getPlacementText;
  final List<_RivalRacer> rivals;
  final List<_TrackHazard> hazards;
  final List<_Particle> particles;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double scroll = getScrollDist();
    final double shake = getShake();

    canvas.save();
    if (shake > 0.2) {
      canvas.translate(sin(scroll * 90) * shake, cos(scroll * 70) * shake * 0.5);
    }

    // 1. Realistic Environment Background (Asphalt / Ocean / Stratosphere)
    _paintEnvironment(canvas, w, h, scroll);

    // 2. Checkered Finish Line scrolling into view near 94%+
    final double prog = getPlayerProgress();
    if (prog > 0.90) {
      final double finishY = (0.78 - (1.0 - prog) * 8.5) * h;
      if (finishY > -30 && finishY < h + 30) {
        _paintFinishLine(canvas, w, finishY);
      }
    }

    // 3. Particles (Water wakes, Exhaust flames, Sparks)
    for (final p in particles) {
      final Paint pp = Paint()
        ..color = p.color.withValues(alpha: p.life.clamp(0.0, 1.0));
      canvas.drawCircle(Offset(p.x * w, p.y * h), p.size * p.life.clamp(0.3, 1.0), pp);
    }

    // 4. Hazards & Nitro Orbs
    for (final hz in hazards) {
      _paintHazard(canvas, Offset(hz.x * w, hz.y * h), hz.isBoost, scroll);
    }

    // 5. Visible AI Rival Racers on the Track!
    for (final r in rivals) {
      final double relDiff = r.progress - prog; // positive = ahead of player
      if (relDiff.abs() < 0.14) {
        final double ry = (0.78 - relDiff * 6.0) * h;
        if (ry > -40 && ry < h + 40) {
          _paintVehicle(
            canvas,
            Offset(r.x * w, ry),
            0.0,
            r.color,
            boosting: false,
            isPlayer: false,
            label: r.name,
          );
        }
      }
    }

    // 6. Player Vehicle (Smooth banking tilt + realistic chassis/hull/wings!)
    _paintVehicle(
      canvas,
      Offset(getPlayerX() * w, h * 0.78),
      getPlayerTilt(),
      const Color(0xFF5CF2C7),
      boosting: getBoosting(),
      isPlayer: true,
      label: null,
    );

    // 7. Speed lines when Nitro Boosting
    if (getBoosting()) {
      final Paint speedLine = Paint()
        ..color = Colors.white.withValues(alpha: 0.25)
        ..strokeWidth = 1.6;
      for (int i = 0; i < 10; i++) {
        final double lx = ((i * 37) % 100) / 100.0 * w;
        final double ly = ((scroll * 3.8 + i * 0.17) % 1.0) * h;
        canvas.drawLine(Offset(lx, ly), Offset(lx, ly + 36), speedLine);
      }
    }

    // 8. Red Hit Impact Flash
    final double hitFlash = getHitFlash();
    if (hitFlash > 0) {
      canvas.drawRect(
        Rect.fromLTWH(0, 0, w, h),
        Paint()..color = AppTheme.exitCoral.withValues(alpha: hitFlash * 0.75),
      );
    }

    canvas.restore();

    // 9. Countdown Traffic Lights / Finish Banner
    final int cd = getCountdown();
    if (cd > 0) {
      _paintCountdownLights(canvas, w, h, cd);
    } else if (getFinished()) {
      _paintFinishBanner(canvas, w, h, getCrashed(), getPlacementText());
    }
  }

  void _paintEnvironment(Canvas canvas, double w, double h, double scroll) {
    if (domain == RaceDomain.car || domain == RaceDomain.moto) {
      // Grass verges + dark asphalt track + red/white F1 racing curbs
      canvas.drawRect(
        Rect.fromLTWH(0, 0, w, h),
        Paint()..color = const Color(0xFF152922),
      );
      final double roadLeft = w * 0.08;
      final double roadW = w * 0.84;
      canvas.drawRect(
        Rect.fromLTWH(roadLeft, 0, roadW, h),
        Paint()..color = const Color(0xFF212432),
      );
      // Red & white alternating racing curbs
      const double curbH = 22.0;
      final double offset = (scroll * 190) % (curbH * 2);
      for (double y = -curbH * 2 + offset; y < h + curbH; y += curbH) {
        final bool isRed = ((y - offset) / curbH).round().isEven;
        final Paint cp = Paint()
          ..color = isRed ? const Color(0xFFE53935) : const Color(0xFFECEFF1);
        canvas.drawRect(Rect.fromLTWH(roadLeft - 7, y, 7, curbH), cp);
        canvas.drawRect(Rect.fromLTWH(roadLeft + roadW, y, 7, curbH), cp);
      }
      // Dashed lane markings
      final Paint dashPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.45)
        ..strokeWidth = 2.6;
      final double dashOff = (scroll * 190) % 46;
      for (final double frac in [0.36, 0.64]) {
        for (double y = -46 + dashOff; y < h + 46; y += 46) {
          canvas.drawLine(
            Offset(w * frac, y),
            Offset(w * frac, y + 22),
            dashPaint,
          );
        }
      }
    } else if (domain == RaceDomain.water) {
      // Deep sunlit ocean gradient + scrolling wave crests + race buoys
      canvas.drawRect(
        Rect.fromLTWH(0, 0, w, h),
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF062542), Color(0xFF0B4168), Color(0xFF082E4D)],
          ).createShader(Rect.fromLTWH(0, 0, w, h)),
      );
      final Paint wavePaint = Paint()
        ..color = const Color(0xFF64E2FF).withValues(alpha: 0.16)
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke;
      final double waveOff = (scroll * 150) % 52;
      for (double y = -52 + waveOff; y < h + 52; y += 52) {
        final Path wp = Path();
        for (double x = 0; x <= w; x += 18) {
          final double wy = y + sin((x / w) * pi * 4 + scroll * 3) * 4;
          if (x == 0) {
            wp.moveTo(x, wy);
          } else {
            wp.lineTo(x, wy);
          }
        }
        canvas.drawPath(wp, wavePaint);
      }
      // Side channel buoys
      final double buoyOff = (scroll * 150) % 70;
      for (double y = -70 + buoyOff; y < h + 70; y += 70) {
        canvas.drawCircle(
          Offset(w * 0.06, y),
          5,
          Paint()..color = const Color(0xFFFF5252),
        );
        canvas.drawCircle(
          Offset(w * 0.94, y),
          5,
          Paint()..color = const Color(0xFF5CF2C7),
        );
      }
    } else {
      // Stratosphere twilight sky + multi-layer parallax drifting clouds
      canvas.drawRect(
        Rect.fromLTWH(0, 0, w, h),
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0D102C), Color(0xFF1F2558), Color(0xFF2B1F54)],
          ).createShader(Rect.fromLTWH(0, 0, w, h)),
      );
      // Soft cloud puffs scrolling past
      final Paint cloudPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.10);
      for (int i = 0; i < 8; i++) {
        final double cx = ((i * 43 + 17) % 100) / 100.0 * w;
        final double cy = ((scroll * 0.85 + i * 0.19) % 1.25 - 0.1) * h;
        canvas.drawOval(
          Rect.fromCenter(center: Offset(cx, cy), width: 78, height: 34),
          cloudPaint,
        );
      }
      // Subtle airway corridor beams
      final Paint airBorder = Paint()
        ..color = const Color(0xFFFF6EC7).withValues(alpha: 0.25)
        ..strokeWidth = 2;
      canvas.drawLine(Offset(w * 0.08, 0), Offset(w * 0.08, h), airBorder);
      canvas.drawLine(Offset(w * 0.92, 0), Offset(w * 0.92, h), airBorder);
    }
  }

  void _paintFinishLine(Canvas canvas, double w, double y) {
    const double sq = 14.0;
    final int cols = (w / sq).ceil();
    for (int r = 0; r < 2; r++) {
      for (int c = 0; c < cols; c++) {
        final bool white = (r + c).isEven;
        canvas.drawRect(
          Rect.fromLTWH(c * sq, y + r * sq, sq, sq),
          Paint()..color = white ? Colors.white : Colors.black,
        );
      }
    }
  }

  void _paintHazard(Canvas canvas, Offset pos, bool isBoost, double scroll) {
    if (isBoost) {
      // Glowing golden Nitro / Turbo Ring
      final double pulse = 1.0 + sin(scroll * 14) * 0.12;
      canvas.drawCircle(
        pos,
        15 * pulse,
        Paint()..color = const Color(0xFFFFD166).withValues(alpha: 0.25),
      );
      canvas.drawCircle(
        pos,
        11,
        Paint()
          ..color = const Color(0xFFFFD166)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6,
      );
      // Lightning bolt icon
      final Path bolt = Path()
        ..moveTo(pos.dx + 2, pos.dy - 7)
        ..lineTo(pos.dx - 4, pos.dy + 1)
        ..lineTo(pos.dx + 1, pos.dy + 1)
        ..lineTo(pos.dx - 2, pos.dy + 7)
        ..lineTo(pos.dx + 4, pos.dy - 1)
        ..lineTo(pos.dx - 1, pos.dy - 1)
        ..close();
      canvas.drawPath(bolt, Paint()..color = const Color(0xFFFFF59D));
      return;
    }

    if (domain == RaceDomain.car || domain == RaceDomain.moto) {
      // Roadblock Barrier / Striped Hazard Cone
      final RRect barrier = RRect.fromRectAndRadius(
        Rect.fromCenter(center: pos, width: 32, height: 14),
        const Radius.circular(4),
      );
      canvas.drawRRect(barrier, Paint()..color = const Color(0xFFFF5252));
      canvas.drawRect(
        Rect.fromCenter(center: pos, width: 10, height: 14),
        Paint()..color = const Color(0xFFFFD166),
      );
      canvas.drawRRect(
        barrier,
        Paint()
          ..color = Colors.white70
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    } else if (domain == RaceDomain.water) {
      // Jagged Sea Reef Rock with white foam ring
      canvas.drawCircle(
        pos,
        16,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.3)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      final Path rock = Path()
        ..moveTo(pos.dx, pos.dy - 13)
        ..lineTo(pos.dx + 13, pos.dy - 3)
        ..lineTo(pos.dx + 9, pos.dy + 11)
        ..lineTo(pos.dx - 10, pos.dy + 10)
        ..lineTo(pos.dx - 13, pos.dy - 4)
        ..close();
      canvas.drawPath(rock, Paint()..color = const Color(0xFF455A64));
      canvas.drawPath(
        rock,
        Paint()
          ..color = const Color(0xFFFF8A80)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    } else {
      // Storm Cloud + Crackling Lightning Cell
      final Paint storm = Paint()..color = const Color(0xFF372F54);
      canvas.drawCircle(pos.translate(-8, 2), 11, storm);
      canvas.drawCircle(pos.translate(8, 2), 11, storm);
      canvas.drawCircle(pos.translate(0, -4), 13, storm);
      final Paint arc = Paint()
        ..color = const Color(0xFFFF5252)
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke;
      canvas.drawPath(
        Path()
          ..moveTo(pos.dx - 4, pos.dy - 7)
          ..lineTo(pos.dx + 3, pos.dy)
          ..lineTo(pos.dx - 2, pos.dy + 9),
        arc,
      );
    }
  }

  void _paintVehicle(
    Canvas canvas,
    Offset pos,
    double tilt,
    Color bodyColor, {
    required bool boosting,
    required bool isPlayer,
    required String? label,
  }) {
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.rotate(tilt);

    if (domain == RaceDomain.car || domain == RaceDomain.moto) {
      if (isPlayer && isMotorcycle) {
        // Sleek top-down Racing Motorcycle
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: 12, height: 34),
            const Radius.circular(6),
          ),
          Paint()..color = bodyColor,
        );
        canvas.drawCircle(
          const Offset(0, -4),
          5,
          Paint()..color = const Color(0xFF141824),
        ); // Helmet
      } else {
        // Headlight beams
        if (isPlayer) {
          final Path beam = Path()
            ..moveTo(-9, -18)
            ..lineTo(-20, -68)
            ..lineTo(20, -68)
            ..lineTo(9, -18)
            ..close();
          canvas.drawPath(
            beam,
            Paint()..color = Colors.white.withValues(alpha: 0.10),
          );
        }
        // 4 Rubber Tires
        final Paint tire = Paint()..color = const Color(0xFF0E0F14);
        for (final Offset t in const [
          Offset(-13, -10),
          Offset(13, -10),
          Offset(-13, 11),
          Offset(13, 11),
        ]) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: t, width: 5, height: 10),
              const Radius.circular(2),
            ),
            tire,
          );
        }
        // Aerodynamic Sports Car Chassis
        final RRect hull = RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: 24, height: 42),
          const Radius.circular(8),
        );
        canvas.drawRRect(hull, Paint()..color = bodyColor);
        // Dark tinted windshield + cockpit
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: const Offset(0, -3), width: 16, height: 16),
            const Radius.circular(5),
          ),
          Paint()..color = const Color(0xFF101828),
        );
        // Rear Carbon Spoiler
        canvas.drawRect(
          Rect.fromCenter(center: const Offset(0, 17), width: 24, height: 4),
          Paint()..color = const Color(0xFF101828),
        );
        // Glowing Red Tail Lights
        canvas.drawCircle(
          const Offset(-7, 20),
          2.2,
          Paint()..color = const Color(0xFFFF1744),
        );
        canvas.drawCircle(
          const Offset(7, 20),
          2.2,
          Paint()..color = const Color(0xFFFF1744),
        );
      }
    } else if (domain == RaceDomain.water) {
      // Sleek Pointed-Bow Speedboat / Mega Luxury Yacht
      final double scale = (isPlayer && isYacht) ? 1.18 : 1.0;
      canvas.scale(scale, scale);
      final Path hull = Path()
        ..moveTo(0, -24)
        ..quadraticBezierTo(14, -6, 12, 18)
        ..lineTo(-12, 18)
        ..quadraticBezierTo(-14, -6, 0, -24)
        ..close();
      canvas.drawPath(hull, Paint()..color = Colors.white);
      canvas.drawPath(
        hull,
        Paint()
          ..color = bodyColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4,
      );
      // Teak deck & glass cabin
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: const Offset(0, 2), width: 12, height: 18),
          const Radius.circular(5),
        ),
        Paint()..color = const Color(0xFF16243A),
      );
    } else {
      if (isPlayer && isHelicopter) {
        // Private Helicopter Fuselage + Spinning Rotor Blades
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(0, -2), width: 16, height: 28),
          Paint()..color = bodyColor,
        );
        canvas.drawRect(
          Rect.fromCenter(center: const Offset(0, 18), width: 4, height: 18),
          Paint()..color = bodyColor,
        );
        final double rotorAng = getScrollDist() * 35;
        canvas.save();
        canvas.rotate(rotorAng);
        final Paint blade = Paint()
          ..color = Colors.white.withValues(alpha: 0.75)
          ..strokeWidth = 2.6;
        canvas.drawLine(const Offset(-22, 0), const Offset(22, 0), blade);
        canvas.drawLine(const Offset(0, -22), const Offset(0, 22), blade);
        canvas.restore();
      } else {
        // Swept-Wing Private Jet Plane
        final Path wings = Path()
          ..moveTo(0, -10)
          ..lineTo(25, 10)
          ..lineTo(22, 14)
          ..lineTo(4, 6)
          ..lineTo(10, 20)
          ..lineTo(-10, 20)
          ..lineTo(-4, 6)
          ..lineTo(-22, 14)
          ..lineTo(-25, 10)
          ..close();
        canvas.drawPath(wings, Paint()..color = bodyColor);
        // Fuselage body
        canvas.drawOval(
          Rect.fromCenter(center: Offset.zero, width: 11, height: 42),
          Paint()..color = Colors.white,
        );
        // Cockpit glass
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(0, -10), width: 6, height: 10),
          Paint()..color = const Color(0xFF0E1B33),
        );
      }
    }

    // Nitro Boost Halo
    if (boosting) {
      canvas.drawCircle(
        const Offset(0, 24),
        8,
        Paint()..color = const Color(0xFFFFD166).withValues(alpha: 0.75),
      );
    }

    canvas.restore();

    // Rival tag above rival vehicles
    if (label != null) {
      final TextPainter tp = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w900,
            color: bodyColor,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(pos.dx - tp.width / 2, pos.dy - 33));
    }
  }

  void _paintCountdownLights(Canvas canvas, double w, double h, int cd) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = AppTheme.deepNight.withValues(alpha: 0.45),
    );
    final TextPainter tp = TextPainter(
      text: TextSpan(
        text: '$cd',
        style: TextStyle(
          fontSize: 54,
          fontWeight: FontWeight.w900,
          color: cd == 1 ? const Color(0xFF5CF2C7) : const Color(0xFFFFD166),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset((w - tp.width) / 2, (h - tp.height) / 2));
  }

  void _paintFinishBanner(
    Canvas canvas,
    double w,
    double h,
    bool crashed,
    String placeText,
  ) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = AppTheme.deepNight.withValues(alpha: 0.62),
    );
    final TextPainter tp = TextPainter(
      text: TextSpan(
        text: crashed ? AppStrings.t('CRASHED!') : '🏆 $placeText!',
        style: TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w900,
          color: crashed ? AppTheme.exitCoral : const Color(0xFFFFD166),
          letterSpacing: 1.4,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset((w - tp.width) / 2, (h - tp.height) / 2));
  }

  @override
  bool shouldRepaint(covariant _RealisticRacePainter oldDelegate) => false;
}
