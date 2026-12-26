import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:randomchesshdi/chess.dart';
import 'package:randomchesshdi/game_data.dart';

Chess at(String fen) {
  final game = Chess();
  expect(game.load(fen), isTrue, reason: fen);
  return game;
}

void main() {
  // Published move counts (perft). They cover castling, en passant,
  // promotion, pins and checks.
  test('standard chess move counts', () {
    expect(at(Chess.DEFAULT_POSITION).perft(4), 197281);
    expect(
      at('r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1')
          .perft(3),
      97862,
    );
    expect(at('8/2p5/3p4/KP5r/1R3p1k/8/4P1P1/8 w - - 0 1').perft(4), 43238);
    expect(
      at('r3k2r/Pppp1ppp/1b3nbN/nP6/BBP1P3/q4N2/Pp1P2PP/R2Q1RK1 w kq - 0 1')
          .perft(3),
      9467,
    );
  });

  test('checkmate, stalemate and draw', () {
    final mate = at(Chess.DEFAULT_POSITION);
    for (final m in ['f2f3', 'e7e5', 'g2g4', 'd8h4']) {
      expect(mate.move(m.substring(0, 2), m.substring(2)), isTrue);
    }
    expect(mate.in_checkmate, isTrue);
    expect(mate.turn, Color.WHITE);
    expect(at('7k/5Q2/6K1/8/8/8/8/8 b - - 0 1').in_stalemate, isTrue);
    expect(at('7k/8/6K1/8/8/8/8/8 b - - 0 1').in_draw, isTrue);
  });

  test('a pawn on the first rank can move 1 or 2 squares', () {
    const fen = '4k3/8/8/8/8/3p4/8/4P2K w - - 0 1';
    expect(at(fen).move('e1', 'e2'), isTrue);
    expect(at(fen).move('e1', 'e4'), isFalse);
    final game = at(fen);
    expect(game.move('e1', 'e3'), isTrue);

    // The saved position loads again, and en passant on rank 2 works.
    expect(game.fen, contains(' e2 '));
    final loaded = at(game.fen);
    expect(loaded.move('d3', 'e2'), isTrue);
    expect(loaded.get('e3'), isNull);
    loaded.undo_move();
    expect(loaded.fen, game.fen);
  });

  test('an illegal move or a bad position changes nothing', () {
    final game = at(Chess.DEFAULT_POSITION);
    expect(game.move('e2', 'e5'), isFalse);
    for (final bad in [
      '',
      'x',
      '8/8/8/8/8/8/8/8 w - - 0 1',
      'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBN w KQkq - 0 1',
    ]) {
      expect(game.load(bad), isFalse);
    }
    expect(game.fen, Chess.DEFAULT_POSITION);
  });

  test('random boards obey the start rules', () {
    var pawnInBackRow = false;
    for (var i = 0; i < 2000; i++) {
      final fen = startPosition(BoardMode.random, Random(i));
      final rows = at(fen).fen.split(' ').first.split('/');
      String sorted(String s) => (s.split('')..sort()).join();
      expect(sorted(rows[0] + rows[1]), sorted('rnbqkbnrpppppppp'));
      expect(sorted(rows[6] + rows[7]), sorted('RNBQKBNRPPPPPPPP'));
      expect(rows[0], contains('k'));
      expect(rows[7], contains('K'));
      pawnInBackRow |= rows[7].contains('P');
      for (final side in [
        (rows[0] + rows[1]).toLowerCase(),
        (rows[6] + rows[7]).toLowerCase(),
      ]) {
        int color(int i) => (i ~/ 8 + i % 8) % 2;
        expect(color(side.indexOf('b')), isNot(color(side.lastIndexOf('b'))));
      }
    }
    expect(pawnInBackRow, isTrue);
  });

  test('Chess960 list is complete', () {
    final seen = <String>{};
    for (var i = 0; i < 20000; i++) {
      seen.add(startPosition(BoardMode.chess960, Random(i)));
    }
    expect(seen.length, 960);
    for (final fen in seen) {
      final row = at(fen).fen.split('/').first;
      final rooks = [row.indexOf('r'), row.lastIndexOf('r')];
      expect(row.indexOf('k'), inInclusiveRange(rooks[0], rooks[1]));
      expect((row.indexOf('b') + row.lastIndexOf('b')).isOdd, isTrue);
      expect(fen.split('/').last, startsWith(row.toUpperCase()));
    }
  });

  test('random games: every position saves and loads, and undo returns', () {
    var finished = 0;
    for (var i = 0; i < 150; i++) {
      final random = Random(i);
      final mode = BoardMode.values[i % 3];
      final start = startPosition(mode, random);
      final game = at(start);
      for (var n = 0; n < 200; n++) {
        final moves = game.generate_moves();
        if (moves.isEmpty) {
          expect(game.in_checkmate || game.in_stalemate, isTrue);
          finished++;
          break;
        }
        final m = moves[random.nextInt(moves.length)];
        expect(game.move(m.fromAlgebraic, m.toAlgebraic), isTrue);
        final loaded = at(game.fen);
        expect(loaded.fen, game.fen);
        expect(loaded.generate_moves().length, game.generate_moves().length);
      }
      while (game.undo_move() != null) {}
      expect(game.fen, start);
    }
    expect(finished, greaterThan(0));
  });
}
