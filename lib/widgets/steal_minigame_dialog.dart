import 'dart:async';
import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../services/sound_service.dart';
import '../theme/app_theme.dart';
import '../utils/app_strings.dart';

/// Difficulty tier for stealing items or garage cars, scaling strictly by value
/// from cheap/easy ($350) up to $100,000 Insane security.
class StealHeistConfig {
  const StealHeistConfig({
    required this.itemName,
    required this.value,
    required this.isGarage,
    required this.difficultyLabel,
    required this.gridSize,
    required this.stages,
    required this.baseSeqLength,
    required this.flashMs,
    required this.secondsPerStage,
    required this.maxMistakes,
    required this.accentColor,
  });

  final String itemName;
  final int value;
  final bool isGarage;
  final String difficultyLabel;
  final int gridSize;
  final int stages;
  final int baseSeqLength;
  final int flashMs;
  final int secondsPerStage;
  final int maxMistakes;
  final Color accentColor;
}

/// Interactive Heist Mini-Game: "Stealth Security Grid & Ignition Bypass"
/// Watch the glowing bypass sequence on the security keypad/grid, then tap
/// the tiles in exact order before the alarm timer runs out.
/// - Cheaper items = 3x3 grid, slower flashes, fewer stages, forgiving mistakes.
/// - Expensive ($100k) items/supercars = 4x4 grid, fast long sequences, 0 mistakes!
/// Returns `true` if stolen, `false` if caught, or `null` if cancelled before playing.
class StealMinigameDialog extends StatefulWidget {
  const StealMinigameDialog({
    super.key,
    required this.config,
    required this.neighborName,
    required this.playerSkills,
    required this.playerIntelligence,
    required this.soundEnabled,
  });

  final StealHeistConfig config;
  final String neighborName;
  final int playerSkills;
  final int playerIntelligence;
  final bool soundEnabled;

  @override
  State<StealMinigameDialog> createState() => _StealMinigameDialogState();
}

class _StealMinigameDialogState extends State<StealMinigameDialog> {
  final Random _random = Random();

  int _currentStage = 0;
  int _mistakes = 0;
  bool _hasAttempted = false;
  bool _isShowingPattern = false;
  bool _isFinished = false;

  List<int> _sequence = [];
  int _inputIndex = 0;
  int? _highlightedTile;
  int? _wrongTile;
  Set<int> _completedTiles = {};

  int _secondsLeft = 12;
  Timer? _countdownTimer;

  String _statusText = 'Memorize the glowing bypass sequence...';
  Color _statusColor = AppTheme.accentCyan;

  int get _bonusFlashMs =>
      (widget.playerIntelligence >= 70 ? 45 : 0) +
      (widget.playerSkills >= 70 ? 35 : 0);

  int get _bonusSeconds =>
      (widget.playerSkills >= 70 ? 2 : 0) +
      (widget.playerIntelligence >= 70 ? 1 : 0);

  int get _effectiveFlashMs => widget.config.flashMs + _bonusFlashMs;
  int get _effectiveSeconds => widget.config.secondsPerStage + _bonusSeconds;

  @override
  void initState() {
    super.initState();
    _startStage();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _playSound([ButtonSoundType type = ButtonSoundType.click]) {
    SoundService.instance.playButton(
      type,
      enabled: widget.soundEnabled,
    );
  }

  String _formatCash(int amount) {
    final String raw = amount.abs().toString();
    final StringBuffer buf = StringBuffer();
    for (int i = 0; i < raw.length; i++) {
      final int fromEnd = raw.length - i;
      if (i > 0 && fromEnd % 3 == 0) buf.write(',');
      buf.write(raw[i]);
    }
    return '\$$buf';
  }

  Future<void> _startStage() async {
    _countdownTimer?.cancel();
    final int totalCells = widget.config.gridSize * widget.config.gridSize;
    final int seqLen = (widget.config.baseSeqLength + _currentStage)
        .clamp(3, totalCells - 1);

    // Pick distinct random tiles for clean visual sequence
    final List<int> pool = List<int>.generate(totalCells, (i) => i)
      ..shuffle(_random);
    final List<int> nextSeq = pool.take(seqLen).toList();

    if (!mounted) return;
    setState(() {
      _sequence = nextSeq;
      _inputIndex = 0;
      _completedTiles = {};
      _wrongTile = null;
      _highlightedTile = null;
      _isShowingPattern = true;
      _secondsLeft = _effectiveSeconds;
      _statusText = widget.config.isGarage
          ? 'Scanning ignition circuit (${_currentStage + 1}/${widget.config.stages})...'
          : 'Scanning house alarm grid (${_currentStage + 1}/${widget.config.stages})...';
      _statusColor = AppTheme.accentCyan;
    });

    await Future<void>.delayed(const Duration(milliseconds: 520));
    for (final int tile in nextSeq) {
      if (!mounted || _isFinished) return;
      setState(() => _highlightedTile = tile);
      _playSound(ButtonSoundType.click);
      await Future<void>.delayed(Duration(milliseconds: _effectiveFlashMs));
      if (!mounted || _isFinished) return;
      setState(() => _highlightedTile = null);
      await Future<void>.delayed(const Duration(milliseconds: 140));
    }

    if (!mounted || _isFinished) return;
    setState(() {
      _isShowingPattern = false;
      _statusText = widget.config.isGarage
          ? 'Tap the ${nextSeq.length} ignition nodes in order!'
          : 'Tap the ${nextSeq.length} security nodes in order!';
      _statusColor = widget.config.accentColor;
    });

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _isFinished) {
        timer.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        timer.cancel();
        _triggerCaught('Time expired! The silent alarm went off!');
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  void _onTileTap(int index) {
    if (_isShowingPattern || _isFinished) return;
    setState(() => _hasAttempted = true);

    if (_sequence[_inputIndex] == index) {
      _playSound(ButtonSoundType.primary);
      setState(() {
        _completedTiles.add(index);
        _inputIndex++;
        _wrongTile = null;
      });

      if (_inputIndex >= _sequence.length) {
        _countdownTimer?.cancel();
        if (_currentStage + 1 >= widget.config.stages) {
          setState(() {
            _isFinished = true;
            _statusText = widget.config.isGarage
                ? 'ENGINE STARTED! Vehicle stolen cleanly!'
                : 'SAFE CRACKED! Loot secured!';
            _statusColor = const Color(0xFF5CF2C7);
          });
          _playSound(ButtonSoundType.chest);
          Future<void>.delayed(const Duration(milliseconds: 700), () {
            if (mounted) Navigator.of(context).pop(true);
          });
        } else {
          setState(() {
            _currentStage++;
            _statusText = 'Layer bypassed! Next security layer...';
            _statusColor = const Color(0xFF5CF2C7);
          });
          Future<void>.delayed(const Duration(milliseconds: 550), _startStage);
        }
      }
    } else {
      _playSound(ButtonSoundType.danger);
      setState(() {
        _mistakes++;
        _wrongTile = index;
      });

      if (_mistakes > widget.config.maxMistakes) {
        _countdownTimer?.cancel();
        _triggerCaught('ALARM TRIPPED! ${widget.neighborName} heard you!');
      } else {
        final int remaining = widget.config.maxMistakes - _mistakes;
        setState(() {
          _statusText =
              'Wrong node! Alarm spike! ($remaining mistake${remaining == 1 ? '' : 's'} left — replay!)';
          _statusColor = AppTheme.exitCoral;
        });
        _countdownTimer?.cancel();
        Future<void>.delayed(const Duration(milliseconds: 650), _startStage);
      }
    }
  }

  void _triggerCaught(String reason) {
    _playSound(ButtonSoundType.danger);
    setState(() {
      _isFinished = true;
      _statusText = reason;
      _statusColor = AppTheme.exitCoral;
    });
    Future<void>.delayed(const Duration(milliseconds: 850), () {
      if (mounted) Navigator.of(context).pop(false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final int gridSize = widget.config.gridSize;
    final int totalCells = gridSize * gridSize;
    final int mistakesRemaining =
        (widget.config.maxMistakes - _mistakes).clamp(0, 9);

    return PopScope(
      canPop: !_hasAttempted,
      child: Dialog(
        backgroundColor: AppTheme.midnightIndigo,
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(
            color: widget.config.accentColor.withValues(alpha: 0.55),
            width: 1.5,
          ),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: widget.config.accentColor.withValues(alpha: 0.18),
                      ),
                      child: Icon(
                        widget.config.isGarage
                            ? Icons.directions_car_rounded
                            : Icons.lock_open_rounded,
                        color: widget.config.accentColor,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.t(
                              widget.config.isGarage
                                  ? 'Garage Ignition Hack'
                                  : 'Stealth Security Bypass',
                            ),
                            style: const TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.softWhite,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            AppStrings.t(
                              '${widget.config.itemName} • ${_formatCash(widget.config.value)}',
                            ),
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: widget.config.accentColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: widget.config.accentColor.withValues(alpha: 0.18),
                        border: Border.all(
                          color: widget.config.accentColor.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Text(
                        AppStrings.t(widget.config.difficultyLabel),
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: widget.config.accentColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Metrics Row (Stage, Timer, Allowed Mistakes)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: AppTheme.deepNight.withValues(alpha: 0.7),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppStrings.t(
                          'Layer ${_currentStage + 1}/${widget.config.stages}',
                        ),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.softWhite,
                        ),
                      ),
                      Row(
                        children: [
                          Icon(
                            Icons.timer_rounded,
                            size: 14,
                            color: _secondsLeft <= 3
                                ? AppTheme.exitCoral
                                : AppTheme.accentCyan,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${_secondsLeft}s',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: _secondsLeft <= 3
                                  ? AppTheme.exitCoral
                                  : AppTheme.accentCyan,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        AppStrings.t(
                          widget.config.maxMistakes == 0
                              ? '0 Mistakes!'
                              : 'Buffer: $mistakesRemaining',
                        ),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: widget.config.maxMistakes == 0 ||
                                  mistakesRemaining == 0
                              ? AppTheme.exitCoral
                              : const Color(0xFFFFD166),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // Status banner
                Text(
                  AppStrings.t(_statusText),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: _statusColor,
                  ),
                ),
                if (_bonusFlashMs > 0) ...[
                  const SizedBox(height: 3),
                  Text(
                    AppStrings.t('Skill & Intel Bonus Active (+${_bonusSeconds}s)'),
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF5CF2C7),
                    ),
                  ),
                ],
                const SizedBox(height: 14),

                // Interactive Security Grid
                AspectRatio(
                  aspectRatio: 1,
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: gridSize,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: totalCells,
                    itemBuilder: (context, index) {
                      final bool isLit = _highlightedTile == index;
                      final bool isDone = _completedTiles.contains(index);
                      final bool isWrong = _wrongTile == index;

                      final Color tileColor = isWrong
                          ? AppTheme.exitCoral
                          : isLit
                              ? widget.config.accentColor
                              : isDone
                                  ? const Color(0xFF5CF2C7)
                                  : AppTheme.deepNight.withValues(alpha: 0.85);

                      final int stepNum = isDone
                          ? (_sequence.indexOf(index) + 1)
                          : (isLit ? (_sequence.indexOf(index) + 1) : 0);

                      return Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: (_isShowingPattern || _isFinished)
                              ? null
                              : () => _onTileTap(index),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 140),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              color: tileColor.withValues(
                                alpha: (isLit || isDone || isWrong) ? 0.85 : 0.9,
                              ),
                              border: Border.all(
                                color: isWrong
                                    ? AppTheme.exitCoral
                                    : isLit
                                        ? Colors.white
                                        : isDone
                                            ? const Color(0xFF5CF2C7)
                                            : Colors.white24,
                                width: (isLit || isDone) ? 2 : 1,
                              ),
                              boxShadow: (isLit || isDone)
                                  ? [
                                      BoxShadow(
                                        color: tileColor.withValues(alpha: 0.55),
                                        blurRadius: 12,
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Center(
                              child: stepNum > 0
                                  ? Text(
                                      '$stepNum',
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w900,
                                        color: AppTheme.deepNight,
                                      ),
                                    )
                                  : Icon(
                                      widget.config.isGarage
                                          ? Icons.bolt_rounded
                                          : Icons.fingerprint_rounded,
                                      color: Colors.white24,
                                      size: gridSize == 3 ? 26 : 20,
                                    ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),

                // Footer button (cancel only before 1st tap)
                if (!_hasAttempted && !_isFinished)
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () {
                        _playSound();
                        Navigator.of(context).pop(null);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.mutedText,
                        side: const BorderSide(color: Colors.white24),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(AppStrings.t('Abort Heist (Walk Away)')),
                    ),
                  )
                else
                  Text(
                    AppStrings.t(
                      'Committed to heist — finish cracking or trigger the alarm!',
                    ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppTheme.mutedText,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
