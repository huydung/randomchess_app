import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import 'chess.dart';
import 'consts.dart';

enum BoardMode { random, chess960, standard }

/// The game that is saved on the device.
class SavedGame {
  String fen = Chess.DEFAULT_POSITION;
  BoardMode mode = BoardMode.random;
  bool isPlaying = false;

  SavedGame();

  // The key and the field names are the same as in version 1.0.0.
  static const _key = 'config';

  static Future<SavedGame> load() async {
    final game = SavedGame();
    try {
      final prefs = await SharedPreferences.getInstance();
      final json = jsonDecode(prefs.getString(_key) ?? '{}') as Map;
      final fen = json['fen'];
      game.mode = BoardMode.values[json['lastSelectedMode'] ?? 0];
      if (fen is String && Chess.is_valid_fen(fen)) {
        game.fen = fen;
        game.isPlaying = json['isPlaying'] == true;
      }
    } catch (_) {
      // Damaged data must not stop the app: start with a new board.
    }
    return game;
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode({
        'fen': fen,
        'lastSelectedMode': mode.index,
        'isPlaying': isPlaying,
      }),
    );
  }
}

String startPosition(BoardMode mode, [Random? random]) {
  random ??= Random();
  switch (mode) {
    case BoardMode.standard:
      return Chess.DEFAULT_POSITION;
    case BoardMode.chess960:
      return K_FEN960_LIST[random.nextInt(K_FEN960_LIST.length)];
    case BoardMode.random:
      final black = _shuffledPieces(random).join();
      final white = _shuffledPieces(random).reversed.join().toUpperCase();
      return '${_twoRows(black)}/8/8/8/8/${_twoRows(white)} w - - 0 1';
  }
}

String _twoRows(String pieces) =>
    '${pieces.substring(0, 8)}/${pieces.substring(8)}';

/// 16 mixed pieces. The first 8 are the row nearest to the player.
List<String> _shuffledPieces(Random random) {
  final pieces = 'rnbqkbnrpppppppp'.split('');
  do {
    pieces.shuffle(random);
  } while (!_isFair(pieces));
  return pieces;
}

bool _isFair(List<String> pieces) {
  // The king must not be in the front row.
  if (pieces.indexOf('k') > 7) return false;

  // The two bishops must be on squares of different colors.
  int color(int i) => (i ~/ 8 + i % 8) % 2;
  return color(pieces.indexOf('b')) != color(pieces.lastIndexOf('b'));
}
