import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';
import '../utils/app_strings.dart';

enum ChessWarDifficulty { easy, hard, insane, imperial }

extension ChessWarDifficultyMeta on ChessWarDifficulty {
  String get label => switch (this) {
        ChessWarDifficulty.easy => 'Easy • Border Skirmish',
        ChessWarDifficulty.hard => 'Hard • Royal Campaign',
        ChessWarDifficulty.insane => 'Insane • Grand Siege (6×6)',
        ChessWarDifficulty.imperial => 'Imperial • World Conquest (6×6)',
      };

  int get boardSize => switch (this) {
        ChessWarDifficulty.easy => 5,
        ChessWarDifficulty.hard => 5,
        ChessWarDifficulty.insane => 6,
        ChessWarDifficulty.imperial => 6,
      };

  int get winReward => switch (this) {
        ChessWarDifficulty.easy => 3000,
        ChessWarDifficulty.hard => 6000,
        ChessWarDifficulty.insane => 12000,
        ChessWarDifficulty.imperial => 22000,
      };

  Color get color => switch (this) {
        ChessWarDifficulty.easy => const Color(0xFF5CF2C7),
        ChessWarDifficulty.hard => const Color(0xFFFFD166),
        ChessWarDifficulty.insane => const Color(0xFFFF9F68),
        ChessWarDifficulty.imperial => AppTheme.exitCoral,
      };
}

enum _PieceType { king, queen, rook, knight, bishop, pawn }

class _ChessPiece {
  const _ChessPiece({
    required this.type,
    required this.isPlayer,
  });

  final _PieceType type;
  final bool isPlayer;

  String get symbol => switch (type) {
        _PieceType.king => isPlayer ? '♔' : '♚',
        _PieceType.queen => isPlayer ? '♕' : '♛',
        _PieceType.rook => isPlayer ? '♖' : '♜',
        _PieceType.knight => isPlayer ? '♘' : '♞',
        _PieceType.bishop => isPlayer ? '♗' : '♝',
        _PieceType.pawn => isPlayer ? '♙' : '♟',
      };

  int get value => switch (type) {
        _PieceType.king => 1000,
        _PieceType.queen => 9,
        _PieceType.rook => 5,
        _PieceType.bishop => 4,
        _PieceType.knight => 4,
        _PieceType.pawn => 2,
      };
}

class _BoardPos {
  const _BoardPos(this.row, this.col);

  final int row;
  final int col;

  @override
  bool operator ==(Object other) =>
      other is _BoardPos && other.row == row && other.col == col;

  @override
  int get hashCode => Object.hash(row, col);
}

/// Multi-difficulty Tactical Chess War Mini-Game for Royalty battling rival countries.
/// Supports 5x5 (Easy/Hard) and 6x6 with Queens (Insane/Imperial).
/// Returns `true` for victory, `false` for defeat, or `null` if retreated before turn 1.
class RoyalWarChessDialog extends StatefulWidget {
  const RoyalWarChessDialog({
    super.key,
    required this.enemyCountry,
    required this.difficulty,
  });

  final String enemyCountry;
  final ChessWarDifficulty difficulty;

  @override
  State<RoyalWarChessDialog> createState() => _RoyalWarChessDialogState();
}

class _RoyalWarChessDialogState extends State<RoyalWarChessDialog> {
  final Random _random = Random();

  int get _size => widget.difficulty.boardSize;

  late List<List<_ChessPiece?>> _board;
  _BoardPos? _selected;
  List<_BoardPos> _validMoves = [];
  int _turns = 0;
  late String _status;

  @override
  void initState() {
    super.initState();
    _status = 'Select a gold piece to attack ${widget.enemyCountry}!';
    _initBoard();
  }

  void _initBoard() {
    _board = List.generate(_size, (_) => List<_ChessPiece?>.filled(_size, null));

    if (_size == 5) {
      // Enemy 5x5 (stronger across Easy & Hard)
      _board[0][0] = const _ChessPiece(type: _PieceType.rook, isPlayer: false);
      _board[0][1] = const _ChessPiece(type: _PieceType.knight, isPlayer: false);
      _board[0][2] = const _ChessPiece(type: _PieceType.king, isPlayer: false);
      _board[0][3] = const _ChessPiece(type: _PieceType.bishop, isPlayer: false);
      _board[0][4] = widget.difficulty == ChessWarDifficulty.hard
          ? const _ChessPiece(type: _PieceType.queen, isPlayer: false)
          : const _ChessPiece(type: _PieceType.rook, isPlayer: false);
      for (int c = 0; c < 5; c++) {
        _board[1][c] = const _ChessPiece(type: _PieceType.pawn, isPlayer: false);
      }

      // Player 5x5
      _board[4][0] = const _ChessPiece(type: _PieceType.rook, isPlayer: true);
      _board[4][1] = const _ChessPiece(type: _PieceType.knight, isPlayer: true);
      _board[4][2] = const _ChessPiece(type: _PieceType.king, isPlayer: true);
      _board[4][3] = const _ChessPiece(type: _PieceType.bishop, isPlayer: true);
      _board[4][4] = const _ChessPiece(type: _PieceType.rook, isPlayer: true);
      _board[3][1] = const _ChessPiece(type: _PieceType.pawn, isPlayer: true);
      _board[3][2] = const _ChessPiece(type: _PieceType.pawn, isPlayer: true);
      _board[3][3] = const _ChessPiece(type: _PieceType.pawn, isPlayer: true);
    } else {
      // 6x6 Grand Siege / Imperial World Conquest
      _board[0][0] = const _ChessPiece(type: _PieceType.rook, isPlayer: false);
      _board[0][1] = const _ChessPiece(type: _PieceType.knight, isPlayer: false);
      _board[0][2] = const _ChessPiece(type: _PieceType.queen, isPlayer: false);
      _board[0][3] = const _ChessPiece(type: _PieceType.king, isPlayer: false);
      _board[0][4] = widget.difficulty == ChessWarDifficulty.imperial
          ? const _ChessPiece(type: _PieceType.queen, isPlayer: false)
          : const _ChessPiece(type: _PieceType.bishop, isPlayer: false);
      _board[0][5] = const _ChessPiece(type: _PieceType.rook, isPlayer: false);
      for (int c = 0; c < 6; c++) {
        _board[1][c] = const _ChessPiece(type: _PieceType.pawn, isPlayer: false);
      }

      // Player 6x6
      _board[5][0] = const _ChessPiece(type: _PieceType.rook, isPlayer: true);
      _board[5][1] = const _ChessPiece(type: _PieceType.knight, isPlayer: true);
      _board[5][2] = const _ChessPiece(type: _PieceType.queen, isPlayer: true);
      _board[5][3] = const _ChessPiece(type: _PieceType.king, isPlayer: true);
      _board[5][4] = const _ChessPiece(type: _PieceType.bishop, isPlayer: true);
      _board[5][5] = const _ChessPiece(type: _PieceType.rook, isPlayer: true);
      for (int c = 0; c < 6; c++) {
        _board[4][c] = const _ChessPiece(type: _PieceType.pawn, isPlayer: true);
      }
    }
  }

  bool _inBounds(int r, int c) => r >= 0 && r < _size && c >= 0 && c < _size;

  List<_BoardPos> _legalMovesFor(
    List<List<_ChessPiece?>> board,
    _BoardPos pos,
  ) {
    final _ChessPiece? piece = board[pos.row][pos.col];
    if (piece == null) return const [];
    final List<_BoardPos> moves = [];

    void addSlide(int dr, int dc) {
      int r = pos.row + dr;
      int c = pos.col + dc;
      while (_inBounds(r, c)) {
        final _ChessPiece? target = board[r][c];
        if (target == null) {
          moves.add(_BoardPos(r, c));
        } else {
          if (target.isPlayer != piece.isPlayer) {
            moves.add(_BoardPos(r, c));
          }
          break;
        }
        r += dr;
        c += dc;
      }
    }

    switch (piece.type) {
      case _PieceType.king:
        for (int dr = -1; dr <= 1; dr++) {
          for (int dc = -1; dc <= 1; dc++) {
            if (dr == 0 && dc == 0) continue;
            final int r = pos.row + dr;
            final int c = pos.col + dc;
            if (_inBounds(r, c) && board[r][c]?.isPlayer != piece.isPlayer) {
              moves.add(_BoardPos(r, c));
            }
          }
        }
      case _PieceType.queen:
        addSlide(-1, 0);
        addSlide(1, 0);
        addSlide(0, -1);
        addSlide(0, 1);
        addSlide(-1, -1);
        addSlide(-1, 1);
        addSlide(1, -1);
        addSlide(1, 1);
      case _PieceType.rook:
        addSlide(-1, 0);
        addSlide(1, 0);
        addSlide(0, -1);
        addSlide(0, 1);
      case _PieceType.bishop:
        addSlide(-1, -1);
        addSlide(-1, 1);
        addSlide(1, -1);
        addSlide(1, 1);
      case _PieceType.knight:
        const offsets = [
          [-2, -1],
          [-2, 1],
          [-1, -2],
          [-1, 2],
          [1, -2],
          [1, 2],
          [2, -1],
          [2, 1],
        ];
        for (final o in offsets) {
          final int r = pos.row + o[0];
          final int c = pos.col + o[1];
          if (_inBounds(r, c) && board[r][c]?.isPlayer != piece.isPlayer) {
            moves.add(_BoardPos(r, c));
          }
        }
      case _PieceType.pawn:
        final int dir = piece.isPlayer ? -1 : 1;
        final int fr = pos.row + dir;
        if (_inBounds(fr, pos.col) && board[fr][pos.col] == null) {
          moves.add(_BoardPos(fr, pos.col));
        }
        for (final int dc in [-1, 1]) {
          final int fc = pos.col + dc;
          if (_inBounds(fr, fc) &&
              board[fr][fc] != null &&
              board[fr][fc]!.isPlayer != piece.isPlayer) {
            moves.add(_BoardPos(fr, fc));
          }
        }
    }
    return moves;
  }

  void _onSquareTap(int row, int col) {
    final _BoardPos tapped = _BoardPos(row, col);
    final _ChessPiece? piece = _board[row][col];

    if (_selected != null && _validMoves.contains(tapped)) {
      final _ChessPiece moving = _board[_selected!.row][_selected!.col]!;
      final _ChessPiece? captured = _board[row][col];

      setState(() {
        _board[row][col] = moving;
        _board[_selected!.row][_selected!.col] = null;
        if (moving.type == _PieceType.pawn && row == 0) {
          _board[row][col] =
              const _ChessPiece(type: _PieceType.queen, isPlayer: true);
        }
        _selected = null;
        _validMoves = [];
        _turns++;
      });

      if (captured?.type == _PieceType.king) {
        Navigator.of(context).pop(true);
        return;
      }

      _performEnemyTurn();
      return;
    }

    if (piece != null && piece.isPlayer) {
      setState(() {
        _selected = tapped;
        _validMoves = _legalMovesFor(_board, tapped);
        _status = _validMoves.isEmpty
            ? 'That piece has no legal moves — pick another.'
            : 'Tap a glowing tile to move ${piece.symbol}.';
      });
    }
  }

  int _evaluateBoard(List<List<_ChessPiece?>> board) {
    int score = 0;
    for (int r = 0; r < _size; r++) {
      for (int c = 0; c < _size; c++) {
        final _ChessPiece? p = board[r][c];
        if (p == null) continue;
        final int base = p.value * 100;
        final int centerBonus =
            (c >= 1 && c <= _size - 2 && r >= 1 && r <= _size - 2) ? 12 : 0;
        final int advanceBonus = p.type == _PieceType.pawn
            ? (p.isPlayer ? (_size - 1 - r) * 18 : r * 18)
            : 0;
        final int pieceScore = base + centerBonus + advanceBonus;
        score += p.isPlayer ? -pieceScore : pieceScore;
      }
    }
    return score;
  }

  List<List<_ChessPiece?>> _applySimMove(
    List<List<_ChessPiece?>> board,
    _BoardPos from,
    _BoardPos to,
  ) {
    final List<List<_ChessPiece?>> next =
        board.map((row) => List<_ChessPiece?>.of(row)).toList();
    final _ChessPiece moving = next[from.row][from.col]!;
    next[to.row][to.col] = moving;
    next[from.row][from.col] = null;
    if (moving.type == _PieceType.pawn) {
      if (moving.isPlayer && to.row == 0) {
        next[to.row][to.col] =
            const _ChessPiece(type: _PieceType.queen, isPlayer: true);
      } else if (!moving.isPlayer && to.row == _size - 1) {
        next[to.row][to.col] =
            const _ChessPiece(type: _PieceType.queen, isPlayer: false);
      }
    }
    return next;
  }

  int _minimax(
    List<List<_ChessPiece?>> board,
    int depth,
    int alpha,
    int beta,
    bool maximizingEnemy,
  ) {
    bool playerKingAlive = false;
    bool enemyKingAlive = false;
    for (int r = 0; r < _size; r++) {
      for (int c = 0; c < _size; c++) {
        final _ChessPiece? p = board[r][c];
        if (p?.type == _PieceType.king) {
          if (p!.isPlayer) {
            playerKingAlive = true;
          } else {
            enemyKingAlive = true;
          }
        }
      }
    }
    if (!playerKingAlive) return 90000 + depth * 100;
    if (!enemyKingAlive) return -90000 - depth * 100;
    if (depth == 0) return _evaluateBoard(board);

    int best = maximizingEnemy ? -999999 : 999999;
    int a = alpha;
    int b = beta;

    for (int r = 0; r < _size; r++) {
      for (int c = 0; c < _size; c++) {
        final _ChessPiece? p = board[r][c];
        if (p == null || p.isPlayer == maximizingEnemy) continue;
        final _BoardPos from = _BoardPos(r, c);
        for (final _BoardPos to in _legalMovesFor(board, from)) {
          final next = _applySimMove(board, from, to);
          final int val =
              _minimax(next, depth - 1, a, b, !maximizingEnemy);
          if (maximizingEnemy) {
            if (val > best) best = val;
            if (best > a) a = best;
          } else {
            if (val < best) best = val;
            if (best < b) b = best;
          }
          if (b <= a) return best;
        }
      }
    }
    return best;
  }

  void _performEnemyTurn() {
    final int searchDepth = switch (widget.difficulty) {
      ChessWarDifficulty.easy => 1,
      ChessWarDifficulty.hard => 2,
      ChessWarDifficulty.insane => 3,
      ChessWarDifficulty.imperial => 3,
    };

    final List<({_BoardPos from, _BoardPos to, int score})> allEnemyMoves = [];

    for (int r = 0; r < _size; r++) {
      for (int c = 0; c < _size; c++) {
        final _ChessPiece? p = _board[r][c];
        if (p == null || p.isPlayer) continue;
        final _BoardPos from = _BoardPos(r, c);
        for (final _BoardPos to in _legalMovesFor(_board, from)) {
          final next = _applySimMove(_board, from, to);
          final int score = _minimax(
            next,
            searchDepth - 1,
            -999999,
            999999,
            false,
          );
          allEnemyMoves.add((from: from, to: to, score: score));
        }
      }
    }

    if (allEnemyMoves.isEmpty) {
      Navigator.of(context).pop(true);
      return;
    }

    allEnemyMoves.sort((a, b) => b.score.compareTo(a.score));

    final ({_BoardPos from, _BoardPos to, int score}) chosen;
    if (widget.difficulty == ChessWarDifficulty.easy &&
        allEnemyMoves.first.score < 80000 &&
        _random.nextInt(100) < 25) {
      final int poolSize = allEnemyMoves.length.clamp(1, 4);
      chosen = allEnemyMoves[_random.nextInt(poolSize)];
    } else {
      final int bestScore = allEnemyMoves.first.score;
      final topChoices =
          allEnemyMoves.where((m) => m.score >= bestScore - 5).toList();
      chosen = topChoices[_random.nextInt(topChoices.length)];
    }

    final _ChessPiece moving = _board[chosen.from.row][chosen.from.col]!;
    final _ChessPiece? captured = _board[chosen.to.row][chosen.to.col];

    setState(() {
      _board[chosen.to.row][chosen.to.col] = moving;
      _board[chosen.from.row][chosen.from.col] = null;
      if (moving.type == _PieceType.pawn && chosen.to.row == _size - 1) {
        _board[chosen.to.row][chosen.to.col] =
            const _ChessPiece(type: _PieceType.queen, isPlayer: false);
      }
      _status = captured != null
          ? '${widget.enemyCountry} captured your ${captured.symbol}!'
          : 'Your turn — capture the enemy King (♚)!';
    });

    if (captured?.type == _PieceType.king) {
      Navigator.of(context).pop(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool canCancel = _turns == 0;
    final Color diffColor = widget.difficulty.color;

    return PopScope(
      canPop: canCancel,
      child: AlertDialog(
        backgroundColor: AppTheme.midnightIndigo,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: diffColor.withValues(alpha: 0.65)),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(Icons.military_tech_rounded, color: diffColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'War vs ${widget.enemyCountry}',
                    style: const TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.softWhite,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              AppStrings.t(widget.difficulty.label),
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: diffColor,
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 300,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _status,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppTheme.mutedText,
                ),
              ),
              const SizedBox(height: 10),
              AspectRatio(
                aspectRatio: 1,
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: _size,
                    mainAxisSpacing: 3,
                    crossAxisSpacing: 3,
                  ),
                  itemCount: _size * _size,
                  itemBuilder: (context, index) {
                    final int row = index ~/ _size;
                    final int col = index % _size;
                    final _BoardPos pos = _BoardPos(row, col);
                    final _ChessPiece? piece = _board[row][col];
                    final bool isSelected = _selected == pos;
                    final bool isValid = _validMoves.contains(pos);
                    final bool isDarkSquare = (row + col).isOdd;

                    Color bg = isDarkSquare
                        ? AppTheme.deepNight.withValues(alpha: 0.92)
                        : AppTheme.midnightIndigo.withValues(alpha: 0.95);
                    if (isSelected) {
                      bg = const Color(0xFFFFD166).withValues(alpha: 0.35);
                    } else if (isValid) {
                      bg = piece != null
                          ? AppTheme.exitCoral.withValues(alpha: 0.38)
                          : AppTheme.accentCyan.withValues(alpha: 0.28);
                    }

                    return GestureDetector(
                      onTap: () => _onSquareTap(row, col),
                      child: Container(
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFFFFD166)
                                : isValid
                                    ? (piece != null
                                        ? AppTheme.exitCoral
                                        : AppTheme.accentCyan)
                                    : Colors.white12,
                            width: (isSelected || isValid) ? 1.6 : 0.8,
                          ),
                        ),
                        child: Center(
                          child: piece == null
                              ? (isValid
                                  ? Container(
                                      width: 7,
                                      height: 7,
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: AppTheme.accentCyan,
                                      ),
                                    )
                                  : null)
                              : Text(
                                  piece.symbol,
                                  style: TextStyle(
                                    fontSize: _size == 6 ? 24 : 28,
                                    color: piece.isPlayer
                                        ? const Color(0xFFFFD166)
                                        : AppTheme.exitCoral,
                                    height: 1.0,
                                  ),
                                ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Gold = Your Army • Red = ${widget.enemyCountry} • Turn $_turns',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11, color: AppTheme.mutedText),
              ),
            ],
          ),
        ),
        actions: canCancel
            ? [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(null),
                  child: const Text(
                    'Retreat',
                    style: TextStyle(color: AppTheme.mutedText),
                  ),
                ),
              ]
            : null,
      ),
    );
  }
}
