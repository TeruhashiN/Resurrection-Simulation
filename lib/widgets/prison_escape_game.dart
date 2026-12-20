import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

/// Original Prison Escape Mini-Game: "Lock-Breach Timing"
/// Crack 3 prison security locks by tapping STRIKE LOCK while the moving
/// scanner needle is inside the glowing green sweet spot.
/// - Once you make at least 1 attempt, you CANNOT cancel (committed to escape).
/// - 2 misses trigger the alarm and guards capture you.
/// Returns `true` if escaped, `false` if captured, or `null` if cancelled before playing.
class PrisonEscapeMiniGameDialog extends StatefulWidget {
  const PrisonEscapeMiniGameDialog({
    super.key,
    required this.facilityName,
    required this.sentenceYears,
  });

  final String facilityName;
  final int sentenceYears;

  @override
  State<PrisonEscapeMiniGameDialog> createState() =>
      _PrisonEscapeMiniGameDialogState();
}

class _PrisonEscapeMiniGameDialogState extends State<PrisonEscapeMiniGameDialog>
    with SingleTickerProviderStateMixin {
  final Random _random = Random();
  late AnimationController _controller;

  static const int _maxStrikes = 2;

  int get _totalLocks =>
      widget.sentenceYears >= 8 ? 5 : (widget.sentenceYears >= 4 ? 4 : 3);

  String get _securityTier => widget.sentenceYears >= 8
      ? 'MAX SECURITY'
      : (widget.sentenceYears >= 4 ? 'MEDIUM SECURITY' : 'LOW SECURITY');

  int _locksCracked = 0;
  int _strikes = 0;
  int _attempts = 0;
  double _zoneStart = 0.35;
  double _zoneWidth = 0.24;
  String _statusMessage = 'Tap STRIKE LOCK when the needle hits the green zone!';
  Color _statusColor = AppTheme.mutedText;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
    _randomizeTargetZone();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _randomizeTargetZone() {
    // Higher sentence = narrower green zone & faster scanner speed
    final double sentencePenalty =
        (widget.sentenceYears * 0.008).clamp(0.0, 0.08);
    final double width =
        (0.24 - sentencePenalty - (_locksCracked * 0.025)).clamp(0.10, 0.24);
    final double start = 0.08 + _random.nextDouble() * (0.84 - width);

    final int sentenceSpeedPenalty = (widget.sentenceYears * 28).clamp(0, 320);
    final int speedMs =
        (1150 - sentenceSpeedPenalty - (_locksCracked * 110)).clamp(480, 1150);

    _zoneWidth = width;
    _zoneStart = start;
    _controller.duration = Duration(milliseconds: speedMs);
    if (_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  void _strikeLock() {
    final double pos = _controller.value;
    final bool hit = pos >= _zoneStart && pos <= (_zoneStart + _zoneWidth);

    setState(() {
      _attempts++;
      if (hit) {
        _locksCracked++;
        _statusMessage = 'Lock $_locksCracked/$_totalLocks cracked!';
        _statusColor = const Color(0xFF5CF2C7);
      } else {
        _strikes++;
        _statusMessage =
            'ALARM! Missed lock ($_strikes/$_maxStrikes strikes before capture)';
        _statusColor = AppTheme.exitCoral;
      }
    });

    if (_locksCracked >= _totalLocks) {
      _controller.stop();
      Navigator.of(context).pop(true);
      return;
    }

    if (_strikes >= _maxStrikes) {
      _controller.stop();
      Navigator.of(context).pop(false);
      return;
    }

    if (hit) {
      setState(_randomizeTargetZone);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool canCancel = _attempts == 0;

    return PopScope(
      canPop: canCancel,
      child: AlertDialog(
        backgroundColor: AppTheme.midnightIndigo,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: AppTheme.exitCoral.withValues(alpha: 0.65)),
        ),
        title: Row(
          children: [
            const Icon(Icons.lock_open_rounded, color: AppTheme.exitCoral),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Lock-Breach: ${widget.facilityName}',
                style: const TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.softWhite,
                ),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 290,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$_securityTier • $_totalLocks LOCKS (${widget.sentenceYears} yr sentence)',
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.exitCoral,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 10),
              // Lock progress indicators
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: List.generate(_totalLocks, (index) {
                  final bool cracked = index < _locksCracked;
                  return Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: cracked
                          ? const Color(0xFF5CF2C7).withValues(alpha: 0.2)
                          : AppTheme.deepNight.withValues(alpha: 0.8),
                      border: Border.all(
                        color: cracked
                            ? const Color(0xFF5CF2C7)
                            : AppTheme.accentLavender.withValues(alpha: 0.4),
                        width: 1.5,
                      ),
                    ),
                    child: Icon(
                      cracked ? Icons.lock_open_rounded : Icons.lock_rounded,
                      size: 18,
                      color: cracked
                          ? const Color(0xFF5CF2C7)
                          : AppTheme.mutedText,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 16),
              // Moving scanner bar
              AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final double barWidth = constraints.maxWidth;
                      final double zoneLeft = _zoneStart * barWidth;
                      final double zoneW = _zoneWidth * barWidth;
                      final double needleLeft =
                          (_controller.value * (barWidth - 8)).clamp(
                        0.0,
                        barWidth - 8,
                      );

                      return Container(
                        height: 36,
                        width: barWidth,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: AppTheme.deepNight,
                          border: Border.all(color: Colors.white24),
                        ),
                        child: Stack(
                          children: [
                            Positioned(
                              left: zoneLeft,
                              top: 2,
                              bottom: 2,
                              width: zoneW,
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(9),
                                  color: const Color(0xFF5CF2C7)
                                      .withValues(alpha: 0.35),
                                  border: Border.all(
                                    color: const Color(0xFF5CF2C7),
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              left: needleLeft,
                              top: 0,
                              bottom: 0,
                              width: 8,
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(4),
                                  color: AppTheme.softWhite,
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppTheme.accentCyan
                                          .withValues(alpha: 0.75),
                                      blurRadius: 10,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 12),
              Text(
                _statusMessage,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: _statusColor,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Alarms: $_strikes / $_maxStrikes  •  ${canCancel ? 'Cancel allowed before 1st try' : 'No turning back!'}',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.mutedText,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF5CF2C7),
                    foregroundColor: AppTheme.deepNight,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _strikeLock,
                  icon: const Icon(Icons.bolt_rounded),
                  label: const Text(
                    'STRIKE LOCK',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: canCancel
            ? [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(null),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: AppTheme.mutedText),
                  ),
                ),
              ]
            : null,
      ),
    );
  }
}
