import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../services/sound_service.dart';
import '../theme/app_theme.dart';
import '../utils/app_strings.dart';

enum CasinoGameType {
  slots,
  blackjack,
  roulette,
  highLowDice,
}

class CasinoSessionResult {
  const CasinoSessionResult({
    required this.gameName,
    required this.finalCash,
    required this.netDelta,
    required this.roundsPlayed,
  });

  final String gameName;
  final int finalCash;
  final int netDelta;
  final int roundsPlayed;
}

/// Interactive Casino Dialog supporting Slot Machine, Blackjack 21,
/// Neon Roulette, and High-Low Dice with live cash sync.
class CasinoGameDialog extends StatefulWidget {
  const CasinoGameDialog({
    super.key,
    required this.gameType,
    required this.startingCash,
    required this.hasLuckTrait,
    this.onCashChanged,
  });

  final CasinoGameType gameType;
  final int startingCash;
  final bool hasLuckTrait;
  final void Function(int newCash)? onCashChanged;

  @override
  State<CasinoGameDialog> createState() => _CasinoGameDialogState();
}

class _CasinoGameDialogState extends State<CasinoGameDialog> {
  final Random _random = Random();

  late int _cash;
  int _bet = 100;
  int _roundsPlayed = 0;
  bool _busy = false;
  String _statusMessage = 'Place your bet and play!';
  Color _statusColor = AppTheme.mutedText;

  // Slot Machine state
  static const List<String> _slotSymbols = ['🍒', '🍋', '🔔', '💎', '7️⃣', '👑'];
  List<String> _reels = ['💎', '7️⃣', '👑'];

  // Blackjack state
  List<_PlayingCard> _playerHand = [];
  List<_PlayingCard> _dealerHand = [];
  bool _bjInRound = false;
  bool _bjDealerRevealed = false;
  int _bjActiveBet = 0;

  // Roulette state
  String _rouletteChoice = 'RED';
  int _rouletteNumber = 0;
  String _rouletteColorLabel = 'GREEN';

  // Dice state
  String _diceChoice = 'HIGH';
  int _die1 = 4;
  int _die2 = 3;

  String get _gameTitle => switch (widget.gameType) {
        CasinoGameType.slots => 'Starlight Slot Machine',
        CasinoGameType.blackjack => 'Blackjack 21',
        CasinoGameType.roulette => 'Neon Roulette',
        CasinoGameType.highLowDice => 'High-Low Dice',
      };

  IconData get _gameIcon => switch (widget.gameType) {
        CasinoGameType.slots => Icons.casino_rounded,
        CasinoGameType.blackjack => Icons.style_rounded,
        CasinoGameType.roulette => Icons.donut_large_rounded,
        CasinoGameType.highLowDice => Icons.grid_view_rounded,
      };

  Color get _accent => switch (widget.gameType) {
        CasinoGameType.slots => const Color(0xFFFFD166),
        CasinoGameType.blackjack => const Color(0xFF5CF2C7),
        CasinoGameType.roulette => AppTheme.exitCoral,
        CasinoGameType.highLowDice => AppTheme.accentCyan,
      };

  @override
  void initState() {
    super.initState();
    _cash = widget.startingCash;
    if (_cash < _bet && _cash >= 50) _bet = 50;
  }

  String _fmtCash(int amount) {
    final bool neg = amount < 0;
    final String digits = amount.abs().toString();
    final StringBuffer out = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final int fromRight = digits.length - i;
      out.write(digits[i]);
      if (fromRight > 1 && fromRight % 3 == 1) out.write(',');
    }
    return '${neg ? '-' : ''}\$$out';
  }

  void _syncCash() {
    widget.onCashChanged?.call(_cash);
  }

  void _closeTable() {
    SoundService.instance.playButton(ButtonSoundType.click, enabled: true);
    Navigator.of(context).pop(
      CasinoSessionResult(
        gameName: _gameTitle,
        finalCash: _cash,
        netDelta: _cash - widget.startingCash,
        roundsPlayed: _roundsPlayed,
      ),
    );
  }

  // ==================== SLOT MACHINE ====================
  Future<void> _spinSlots() async {
    if (_busy || _cash < _bet) return;
    SoundService.instance.playButton(ButtonSoundType.primary, enabled: true);
    setState(() {
      _busy = true;
      _cash -= _bet;
      _roundsPlayed++;
      _statusMessage = 'Spinning the reels...';
      _statusColor = const Color(0xFFFFD166);
    });
    _syncCash();

    for (int step = 0; step < 6; step++) {
      await Future<void>.delayed(const Duration(milliseconds: 70));
      if (!mounted) return;
      setState(() {
        _reels = List.generate(
          3,
          (_) => _slotSymbols[_random.nextInt(_slotSymbols.length)],
        );
      });
    }

    // Weighted final spin (slight luck boost if player has Luck trait)
    String pickSymbol() {
      final int r = _random.nextInt(100);
      if (r < 30) return '🍒';
      if (r < 55) return '🍋';
      if (r < 74) return '🔔';
      if (r < 87) return '💎';
      if (r < 95) return '7️⃣';
      return '👑';
    }

    final List<String> finalReels = [pickSymbol(), pickSymbol(), pickSymbol()];
    if (widget.hasLuckTrait &&
        finalReels[0] != finalReels[1] &&
        finalReels[1] != finalReels[2] &&
        _random.nextInt(100) < 18) {
      finalReels[2] = finalReels[0];
    }

    int payout = 0;
    String msg;
    Color col;

    if (finalReels[0] == finalReels[1] && finalReels[1] == finalReels[2]) {
      final int mult = switch (finalReels[0]) {
        '👑' => 20,
        '7️⃣' => 12,
        '💎' => 8,
        _ => 4,
      };
      payout = _bet * mult;
      msg = 'JACKPOT! ${finalReels.join(' ')} ($mult×) — Won ${_fmtCash(payout)}!';
      col = const Color(0xFF5CF2C7);
    } else if (finalReels[0] == finalReels[1] ||
        finalReels[1] == finalReels[2] ||
        finalReels[0] == finalReels[2]) {
      payout = (_bet * 1.5).round();
      msg = 'Pair Match! Won ${_fmtCash(payout)} (1.5×)!';
      col = const Color(0xFFFFD166);
    } else {
      msg = 'No match — Lost ${_fmtCash(_bet)}. Try again!';
      col = AppTheme.exitCoral;
    }

    setState(() {
      _reels = finalReels;
      _cash += payout;
      _statusMessage = msg;
      _statusColor = col;
      _busy = false;
    });
    SoundService.instance.playButton(
      payout > 0 ? ButtonSoundType.chest : ButtonSoundType.danger,
      enabled: true,
    );
    _syncCash();
  }

  // ==================== BLACKJACK 21 ====================
  _PlayingCard _drawCard() {
    const List<String> ranks = [
      'A',
      '2',
      '3',
      '4',
      '5',
      '6',
      '7',
      '8',
      '9',
      '10',
      'J',
      'Q',
      'K',
    ];
    const List<String> suits = ['♠', '♥', '♦', '♣'];
    return _PlayingCard(
      rank: ranks[_random.nextInt(ranks.length)],
      suit: suits[_random.nextInt(suits.length)],
    );
  }

  int _handValue(List<_PlayingCard> hand) {
    int total = 0;
    int aces = 0;
    for (final c in hand) {
      if (c.rank == 'A') {
        total += 11;
        aces++;
      } else if (c.rank == 'K' || c.rank == 'Q' || c.rank == 'J') {
        total += 10;
      } else {
        total += int.parse(c.rank);
      }
    }
    while (total > 21 && aces > 0) {
      total -= 10;
      aces--;
    }
    return total;
  }

  void _dealBlackjack() {
    if (_bjInRound || _cash < _bet) return;
    SoundService.instance.playButton(ButtonSoundType.primary, enabled: true);
    final List<_PlayingCard> pHand = [_drawCard(), _drawCard()];
    final List<_PlayingCard> dHand = [_drawCard(), _drawCard()];
    final int pVal = _handValue(pHand);

    setState(() {
      _cash -= _bet;
      _bjActiveBet = _bet;
      _roundsPlayed++;
      _playerHand = pHand;
      _dealerHand = dHand;
      _bjInRound = true;
      _bjDealerRevealed = false;
      _statusMessage = 'Your hand: $pVal — Hit, Stand, or Double Down!';
      _statusColor = AppTheme.accentCyan;
    });
    _syncCash();

    if (pVal == 21) {
      final int payout = (_bjActiveBet * 2.5).round();
      setState(() {
        _bjInRound = false;
        _bjDealerRevealed = true;
        _cash += payout;
        _statusMessage = 'BLACKJACK 21! Won ${_fmtCash(payout)} (2.5×)!';
        _statusColor = const Color(0xFF5CF2C7);
      });
      _syncCash();
    }
  }

  void _hitBlackjack() {
    if (!_bjInRound) return;
    SoundService.instance.playButton(ButtonSoundType.click, enabled: true);
    setState(() {
      _playerHand.add(_drawCard());
      final int val = _handValue(_playerHand);
      if (val > 21) {
        _bjInRound = false;
        _bjDealerRevealed = true;
        _statusMessage = 'BUST ($val)! Dealer wins ${_fmtCash(_bjActiveBet)}.';
        _statusColor = AppTheme.exitCoral;
      } else if (val == 21) {
        _standBlackjack();
      } else {
        _statusMessage = 'Your hand: $val — Hit or Stand?';
        _statusColor = AppTheme.accentCyan;
      }
    });
  }

  void _doubleDownBlackjack() {
    if (!_bjInRound || _playerHand.length != 2 || _cash < _bjActiveBet) return;
    setState(() {
      _cash -= _bjActiveBet;
      _bjActiveBet *= 2;
      _playerHand.add(_drawCard());
    });
    _syncCash();
    if (_handValue(_playerHand) > 21) {
      setState(() {
        _bjInRound = false;
        _bjDealerRevealed = true;
        _statusMessage =
            'DOUBLE DOWN BUST (${_handValue(_playerHand)})! Lost ${_fmtCash(_bjActiveBet)}.';
        _statusColor = AppTheme.exitCoral;
      });
    } else {
      _standBlackjack();
    }
  }

  void _standBlackjack() {
    if (!_bjInRound) return;
    while (_handValue(_dealerHand) < 17) {
      _dealerHand.add(_drawCard());
    }
    final int pVal = _handValue(_playerHand);
    final int dVal = _handValue(_dealerHand);

    int payout = 0;
    String msg;
    Color col;
    if (dVal > 21 || pVal > dVal) {
      payout = _bjActiveBet * 2;
      msg = dVal > 21
          ? 'Dealer busts ($dVal)! You win ${_fmtCash(payout)}!'
          : 'You win ($pVal vs $dVal)! Paid ${_fmtCash(payout)}!';
      col = const Color(0xFF5CF2C7);
    } else if (pVal == dVal) {
      payout = _bjActiveBet;
      msg = 'Push ($pVal vs $dVal) — Bet returned.';
      col = const Color(0xFFFFD166);
    } else {
      msg = 'Dealer wins ($dVal vs $pVal). Lost ${_fmtCash(_bjActiveBet)}.';
      col = AppTheme.exitCoral;
    }

    setState(() {
      _bjInRound = false;
      _bjDealerRevealed = true;
      _cash += payout;
      _statusMessage = msg;
      _statusColor = col;
    });
    SoundService.instance.playButton(
      payout > _bjActiveBet
          ? ButtonSoundType.chest
          : payout == _bjActiveBet
              ? ButtonSoundType.click
              : ButtonSoundType.danger,
      enabled: true,
    );
    _syncCash();
  }

  // ==================== NEON ROULETTE ====================
  static const Set<int> _redNumbers = {
    1, 3, 5, 7, 9, 12, 14, 16, 18, 19, 21, 23, 25, 27, 30, 32, 34, 36,
  };

  Future<void> _spinRoulette() async {
    if (_busy || _cash < _bet) return;
    SoundService.instance.playButton(ButtonSoundType.primary, enabled: true);
    setState(() {
      _busy = true;
      _cash -= _bet;
      _roundsPlayed++;
      _statusMessage = 'Wheel spinning...';
      _statusColor = const Color(0xFFFFD166);
    });
    _syncCash();

    for (int i = 0; i < 6; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 65));
      if (!mounted) return;
      final int n = _random.nextInt(37);
      setState(() {
        _rouletteNumber = n;
        _rouletteColorLabel =
            n == 0 ? 'GREEN' : (_redNumbers.contains(n) ? 'RED' : 'BLACK');
      });
    }

    final int landed = _random.nextInt(37);
    final String colorLabel =
        landed == 0 ? 'GREEN' : (_redNumbers.contains(landed) ? 'RED' : 'BLACK');

    bool won = false;
    int mult = 2;
    if (_rouletteChoice == 'GREEN') {
      won = landed == 0;
      mult = 14;
    } else if (_rouletteChoice == 'RED') {
      won = colorLabel == 'RED';
    } else if (_rouletteChoice == 'BLACK') {
      won = colorLabel == 'BLACK';
    } else if (_rouletteChoice == 'EVEN') {
      won = landed != 0 && landed.isEven;
    } else if (_rouletteChoice == 'ODD') {
      won = landed != 0 && landed.isOdd;
    }

    final int payout = won ? _bet * mult : 0;
    setState(() {
      _rouletteNumber = landed;
      _rouletteColorLabel = colorLabel;
      _cash += payout;
      _statusMessage = won
          ? 'Landed on $landed ($colorLabel)! Won ${_fmtCash(payout)} ($mult×)!'
          : 'Landed on $landed ($colorLabel). Lost ${_fmtCash(_bet)}.';
      _statusColor = won ? const Color(0xFF5CF2C7) : AppTheme.exitCoral;
      _busy = false;
    });
    SoundService.instance.playButton(
      won ? ButtonSoundType.chest : ButtonSoundType.danger,
      enabled: true,
    );
    _syncCash();
  }

  // ==================== HIGH-LOW DICE ====================
  Future<void> _rollDice() async {
    if (_busy || _cash < _bet) return;
    SoundService.instance.playButton(ButtonSoundType.primary, enabled: true);
    setState(() {
      _busy = true;
      _cash -= _bet;
      _roundsPlayed++;
      _statusMessage = 'Rolling the dice...';
      _statusColor = AppTheme.accentCyan;
    });
    _syncCash();

    for (int i = 0; i < 5; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 65));
      if (!mounted) return;
      setState(() {
        _die1 = 1 + _random.nextInt(6);
        _die2 = 1 + _random.nextInt(6);
      });
    }

    final int d1 = 1 + _random.nextInt(6);
    final int d2 = 1 + _random.nextInt(6);
    final int sum = d1 + d2;
    bool won = false;
    int mult = 2;
    if (_diceChoice == 'LOW') {
      won = sum <= 6;
    } else if (_diceChoice == 'HIGH') {
      won = sum >= 8;
    } else {
      won = sum == 7;
      mult = 5;
    }

    final int payout = won ? _bet * mult : 0;
    setState(() {
      _die1 = d1;
      _die2 = d2;
      _cash += payout;
      _statusMessage = won
          ? 'Rolled $d1 + $d2 = $sum! Won ${_fmtCash(payout)} ($mult×)!'
          : 'Rolled $d1 + $d2 = $sum. Lost ${_fmtCash(_bet)}.';
      _statusColor = won ? const Color(0xFF5CF2C7) : AppTheme.exitCoral;
      _busy = false;
    });
    SoundService.instance.playButton(
      won ? ButtonSoundType.chest : ButtonSoundType.danger,
      enabled: true,
    );
    _syncCash();
  }

  Widget _buildBetSelector() {
    final bool locked = _busy || _bjInRound;
    final List<int> presets = [100, 500, 1000, 5000, 10000];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${AppStrings.t('Bet:')} ${_fmtCash(_bet)}',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: _accent,
              ),
            ),
            Text(
              '${AppStrings.t('Balance:')} ${_fmtCash(_cash)}',
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF5CF2C7),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final int amount in presets)
              ChoiceChip(
                label: Text(_fmtCash(amount)),
                selected: _bet == amount,
                onSelected: locked || _cash < amount
                    ? null
                    : (_) => setState(() => _bet = amount),
                selectedColor: _accent.withValues(alpha: 0.28),
                backgroundColor: AppTheme.deepNight.withValues(alpha: 0.6),
                labelStyle: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: _bet == amount ? _accent : AppTheme.mutedText,
                ),
                side: BorderSide(
                  color: _bet == amount ? _accent : Colors.white12,
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildGameBody() {
    switch (widget.gameType) {
      case CasinoGameType.slots:
        return Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: AppTheme.deepNight,
                border: Border.all(color: _accent.withValues(alpha: 0.55)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: _reels.map((sym) {
                  return Container(
                    width: 68,
                    height: 68,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: AppTheme.midnightIndigo,
                      border: Border.all(color: Colors.white24),
                    ),
                    child: Text(sym, style: const TextStyle(fontSize: 34)),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '👑×3 = 20×  •  7️⃣×3 = 12×  •  💎×3 = 8×  •  Pair = 1.5×',
              style: TextStyle(fontSize: 10.5, color: AppTheme.mutedText),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: _accent,
                  foregroundColor: AppTheme.deepNight,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: !_busy && _cash >= _bet ? _spinSlots : null,
                icon: const Icon(Icons.casino_rounded),
                label: Text(
                  _busy ? 'Spinning...' : 'SPIN (${_fmtCash(_bet)})',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        );

      case CasinoGameType.blackjack:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: AppTheme.deepNight,
                border: Border.all(color: _accent.withValues(alpha: 0.45)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _dealerHand.isEmpty
                        ? 'Dealer'
                        : _bjDealerRevealed
                            ? 'Dealer (${_handValue(_dealerHand)})'
                            : 'Dealer (?)',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.mutedText,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: _dealerHand.isEmpty
                        ? const [Text('—', style: TextStyle(color: AppTheme.mutedText))]
                        : List.generate(_dealerHand.length, (i) {
                            final bool hide = i == 1 && !_bjDealerRevealed;
                            return _CardTile(
                              label: hide ? '?' : _dealerHand[i].label,
                              isRed: !hide && _dealerHand[i].isRed,
                              hidden: hide,
                            );
                          }),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Divider(color: Colors.white12, height: 1),
                  ),
                  Text(
                    _playerHand.isEmpty
                        ? 'Your Hand'
                        : 'Your Hand (${_handValue(_playerHand)})',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: _accent,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: _playerHand.isEmpty
                        ? const [Text('—', style: TextStyle(color: AppTheme.mutedText))]
                        : _playerHand
                            .map((c) => _CardTile(label: c.label, isRed: c.isRed))
                            .toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (!_bjInRound)
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: _accent,
                  foregroundColor: AppTheme.deepNight,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: _cash >= _bet ? _dealBlackjack : null,
                icon: const Icon(Icons.style_rounded),
                label: Text(
                  'DEAL (${_fmtCash(_bet)})',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.accentCyan,
                        foregroundColor: AppTheme.deepNight,
                      ),
                      onPressed: _hitBlackjack,
                      child: const Text('HIT',
                          style: TextStyle(fontWeight: FontWeight.w800)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFFFD166),
                        foregroundColor: AppTheme.deepNight,
                      ),
                      onPressed: _standBlackjack,
                      child: const Text('STAND',
                          style: TextStyle(fontWeight: FontWeight.w800)),
                    ),
                  ),
                  if (_playerHand.length == 2 && _cash >= _bjActiveBet) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.exitCoral,
                          side: const BorderSide(color: AppTheme.exitCoral),
                        ),
                        onPressed: _doubleDownBlackjack,
                        child: const Text('2×',
                            style: TextStyle(fontWeight: FontWeight.w800)),
                      ),
                    ),
                  ],
                ],
              ),
          ],
        );

      case CasinoGameType.roulette:
        final Color pocketColor = _rouletteColorLabel == 'GREEN'
            ? const Color(0xFF5CF2C7)
            : _rouletteColorLabel == 'RED'
                ? AppTheme.exitCoral
                : Colors.white70;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: AppTheme.deepNight,
                border: Border.all(color: pocketColor.withValues(alpha: 0.6)),
              ),
              child: Column(
                children: [
                  Container(
                    width: 66,
                    height: 66,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: pocketColor.withValues(alpha: 0.2),
                      border: Border.all(color: pocketColor, width: 2.2),
                    ),
                    child: Text(
                      '$_rouletteNumber',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: pocketColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _rouletteColorLabel,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: pocketColor,
                      letterSpacing: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: [
                for (final (String key, String label) in const [
                  ('RED', 'RED (2×)'),
                  ('BLACK', 'BLACK (2×)'),
                  ('EVEN', 'EVEN (2×)'),
                  ('ODD', 'ODD (2×)'),
                  ('GREEN', '0 GREEN (14×)'),
                ])
                  ChoiceChip(
                    label: Text(label),
                    selected: _rouletteChoice == key,
                    onSelected: _busy
                        ? null
                        : (_) => setState(() => _rouletteChoice = key),
                    selectedColor: _accent.withValues(alpha: 0.25),
                    backgroundColor: AppTheme.deepNight,
                    labelStyle: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: _rouletteChoice == key
                          ? _accent
                          : AppTheme.mutedText,
                    ),
                    side: BorderSide(
                      color:
                          _rouletteChoice == key ? _accent : Colors.white12,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: _accent,
                foregroundColor: AppTheme.deepNight,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              onPressed: !_busy && _cash >= _bet ? _spinRoulette : null,
              icon: const Icon(Icons.donut_large_rounded),
              label: Text(
                _busy ? 'Spinning...' : 'SPIN WHEEL (${_fmtCash(_bet)})',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        );

      case CasinoGameType.highLowDice:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: AppTheme.deepNight,
                border: Border.all(color: _accent.withValues(alpha: 0.5)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _DieTile(value: _die1, accent: _accent),
                  const SizedBox(width: 14),
                  _DieTile(value: _die2, accent: _accent),
                  const SizedBox(width: 14),
                  Text(
                    '= ${_die1 + _die2}',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: _accent,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: [
                for (final (String key, String label) in const [
                  ('LOW', 'LOW 2–6 (2×)'),
                  ('SEVEN', 'LUCKY 7 (5×)'),
                  ('HIGH', 'HIGH 8–12 (2×)'),
                ])
                  ChoiceChip(
                    label: Text(label),
                    selected: _diceChoice == key,
                    onSelected: _busy
                        ? null
                        : (_) => setState(() => _diceChoice = key),
                    selectedColor: _accent.withValues(alpha: 0.25),
                    backgroundColor: AppTheme.deepNight,
                    labelStyle: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color:
                          _diceChoice == key ? _accent : AppTheme.mutedText,
                    ),
                    side: BorderSide(
                      color: _diceChoice == key ? _accent : Colors.white12,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: _accent,
                foregroundColor: AppTheme.deepNight,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              onPressed: !_busy && _cash >= _bet ? _rollDice : null,
              icon: const Icon(Icons.casino_rounded),
              label: Text(
                _busy ? 'Rolling...' : 'ROLL DICE (${_fmtCash(_bet)})',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: AlertDialog(
        backgroundColor: AppTheme.midnightIndigo,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: _accent.withValues(alpha: 0.6)),
        ),
        title: Row(
          children: [
            Icon(_gameIcon, color: _accent, size: 22),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                AppStrings.t(_gameTitle),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.softWhite,
                ),
              ),
            ),
            if (widget.hasLuckTrait)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  color: const Color(0xFFFFD166).withValues(alpha: 0.18),
                  border: Border.all(
                    color: const Color(0xFFFFD166).withValues(alpha: 0.5),
                  ),
                ),
                child: const Text(
                  'LUCK+',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFFFFD166),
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
                _buildBetSelector(),
                const SizedBox(height: 12),
                _buildGameBody(),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: AppTheme.deepNight.withValues(alpha: 0.75),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: Text(
                    _statusMessage,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: _statusColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _busy || _bjInRound ? null : _closeTable,
            child: Text(
              AppStrings.t('Leave Table'),
              style: const TextStyle(color: AppTheme.mutedText),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayingCard {
  const _PlayingCard({required this.rank, required this.suit});
  final String rank;
  final String suit;

  String get label => '$rank$suit';
  bool get isRed => suit == '♥' || suit == '♦';
}

class _CardTile extends StatelessWidget {
  const _CardTile({
    required this.label,
    required this.isRed,
    this.hidden = false,
  });

  final String label;
  final bool isRed;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: hidden ? const Color(0xFF2A2454) : const Color(0xFFF8FAFC),
        border: Border.all(color: Colors.white30),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w900,
          color: hidden
              ? AppTheme.mutedText
              : isRed
                  ? const Color(0xFFE11D48)
                  : const Color(0xFF0F172A),
        ),
      ),
    );
  }
}

class _DieTile extends StatelessWidget {
  const _DieTile({required this.value, required this.accent});

  final int value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: AppTheme.midnightIndigo,
        border: Border.all(color: accent, width: 1.8),
      ),
      child: Text(
        '$value',
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w900,
          color: accent,
        ),
      ),
    );
  }
}
