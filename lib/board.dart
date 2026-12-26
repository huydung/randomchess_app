import 'dart:math' as math;

import 'package:chess_vectors_flutter/chess_vectors_flutter.dart';
import 'package:material_ui/material_ui.dart';

import 'chess.dart' as ch;
import 'consts.dart';

const _pieceNames = {
  'p': 'pawn',
  'n': 'knight',
  'b': 'bishop',
  'r': 'rook',
  'q': 'queen',
  'k': 'king',
};

/// The board. Tap a piece and then a square, or drag the piece.
class Chessboard extends StatefulWidget {
  const Chessboard({
    super.key,
    required this.game,
    required this.fen,
    required this.size,
    required this.rotateBlack,
    required this.onMove,
  });

  final ch.Chess game;

  /// The position in [game]. A change of it clears the selected piece.
  final String fen;
  final double size;

  /// Black pieces face the player on the other side of the device.
  final bool rotateBlack;
  final bool Function(String from, String to) onMove;

  @override
  State<Chessboard> createState() => _ChessboardState();
}

class _ChessboardState extends State<Chessboard> {
  String? _selected;

  @override
  void didUpdateWidget(Chessboard old) {
    super.didUpdateWidget(old);
    if (old.fen != widget.fen) _selected = null;
  }

  void _tap(String square) {
    final piece = widget.game.get(square);
    if (piece != null && piece.color == widget.game.turn) {
      setState(() => _selected = _selected == square ? null : square);
    } else if (_selected != null) {
      widget.onMove(_selected!, square);
    }
  }

  @override
  Widget build(BuildContext context) {
    final checked = widget.game.in_check;
    final checkmate = widget.game.in_checkmate;
    return SizedBox.square(
      dimension: widget.size,
      child: Column(
        children: [
          for (var rank = 8; rank >= 1; rank--)
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var file = 0; file < 8; file++)
                    Expanded(child: _square(rank, file, checked, checkmate)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _square(int rank, int file, bool checked, bool checkmate) {
    final name = '${'abcdefgh'[file]}$rank';
    final piece = widget.game.get(name);
    final isKingInCheck =
        checked &&
        piece?.type == ch.Chess.KING &&
        piece?.color == widget.game.turn;
    final color = isKingInCheck
        ? const Color(0xffBE012A)
        : (rank + file).isEven
        ? K_HDI_LIGHT_GREY
        : K_HDI_DARK_RED;

    return DragTarget<String>(
      onWillAcceptWithDetails: (d) => d.data != name,
      onAcceptWithDetails: (d) => widget.onMove(d.data, name),
      builder: (context, _, _) => Semantics(
        button: true,
        selected: _selected == name,
        label: piece == null
            ? name
            : '$name ${piece.color == ch.Color.WHITE ? 'white' : 'black'} '
                  '${_pieceNames[piece.type.name]}',
        excludeSemantics: true,
        onTap: () => _tap(name),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _tap(name),
          child: ColoredBox(
            color: color,
            child: piece == null
                ? const SizedBox.expand()
                : _piece(name, piece, checkmate),
          ),
        ),
      ),
    );
  }

  Widget _piece(String name, ch.Piece piece, bool checkmate) {
    final size = widget.size / 8;
    Widget image = _image(piece, size);
    if (checkmate && piece.color == widget.game.turn) {
      image = Transform.rotate(angle: math.pi * 0.45, child: image);
    } else if (widget.rotateBlack && piece.color == ch.Color.BLACK) {
      image = Transform.rotate(angle: math.pi, child: image);
    }
    return Draggable<String>(
      data: name,
      maxSimultaneousDrags: piece.color == widget.game.turn ? 1 : 0,
      feedback: image,
      childWhenDragging: const SizedBox.expand(),
      child: _selected == name ? _Pulse(child: image) : image,
    );
  }

  Widget _image(ch.Piece piece, double size) {
    final white = piece.color == ch.Color.WHITE;
    switch (piece.type) {
      case ch.Chess.PAWN:
        return white ? WhitePawn(size: size) : BlackPawn(size: size);
      case ch.Chess.KNIGHT:
        return white ? WhiteKnight(size: size) : BlackKnight(size: size);
      case ch.Chess.BISHOP:
        return white ? WhiteBishop(size: size) : BlackBishop(size: size);
      case ch.Chess.ROOK:
        return white ? WhiteRook(size: size) : BlackRook(size: size);
      case ch.Chess.QUEEN:
        return white ? WhiteQueen(size: size) : BlackQueen(size: size);
      default:
        return white ? WhiteKing(size: size) : BlackKing(size: size);
    }
  }
}

class _Pulse extends StatefulWidget {
  const _Pulse({required this.child});
  final Widget child;

  @override
  State<_Pulse> createState() => _PulseState();
}

class _PulseState extends State<_Pulse> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    duration: const Duration(milliseconds: 350),
    vsync: this,
  )..repeat(reverse: true);
  late final _scale = Tween(
    begin: 0.9,
    end: 1.1,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      ScaleTransition(scale: _scale, child: widget.child);
}
