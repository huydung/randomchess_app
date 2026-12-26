import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'board.dart';
import 'chess.dart' as ch;
import 'game_data.dart';
import 'views/blinking_dot.dart';

const _version = '1.1.0';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'chess.dart, chess.js',
    ], await rootBundle.loadString('assets/chess_license.txt'));
  });
  runApp(RandomChessApp(saved: await SavedGame.load()));
}

class RandomChessApp extends StatelessWidget {
  const RandomChessApp({super.key, required this.saved});
  final SavedGame saved;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Random Chess',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.red,
          brightness: Brightness.dark,
        ),
      ),
      home: GamePage(saved: saved),
      debugShowCheckedModeBanner: false,
    );
  }
}

class GamePage extends StatefulWidget {
  const GamePage({super.key, required this.saved});
  final SavedGame saved;

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  final _game = ch.Chess();
  SavedGame get _saved => widget.saved;

  /// On a phone or tablet, the players sit on opposite sides of the device.
  /// In a browser on a computer, they sit side by side.
  final _faceToFace =
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;

  @override
  void initState() {
    super.initState();
    if (!_saved.isPlaying) _saved.fen = startPosition(_saved.mode);
    _game.load(_saved.fen);
  }

  void _newBoard(BoardMode mode) {
    setState(() {
      _saved
        ..mode = mode
        ..fen = startPosition(mode)
        ..isPlaying = false;
      _game.load(_saved.fen);
    });
    _saved.save();
  }

  bool _move(String from, String to) {
    if (!_game.move(from, to)) return false;
    _positionChanged();
    return true;
  }

  void _undo() {
    if (_game.undo_move() != null) _positionChanged();
  }

  void _positionChanged() {
    setState(() {
      _saved
        ..fen = _game.fen
        ..isPlaying = true;
    });
    _saved.save();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Random Chess'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'About and privacy',
            onPressed: _showAbout,
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) {
            const turnRows = 2 * 48.0,
                buttonRow = 72.0,
                buttonColumn = 190.0,
                minBoard = 240.0;
            final below = math.min(
              box.maxWidth,
              box.maxHeight - turnRows - buttonRow,
            );
            final beside = math.min(
              box.maxWidth - buttonColumn,
              box.maxHeight - turnRows,
            );
            // Use the layout that gives the larger board. This also covers the
            // almost square screen of an open foldable phone.
            final vertical = beside > below && beside >= minBoard;
            // In a very small window, scroll instead of a board too small to tap.
            final size = math.max(
              math.min(minBoard, box.maxWidth),
              vertical ? beside : below,
            );
            final board = SizedBox(
              width: size,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _turnRow(ch.Color.BLACK),
                  Chessboard(
                    game: _game,
                    fen: _saved.fen,
                    size: size,
                    rotateBlack: _faceToFace,
                    onMove: _move,
                  ),
                  _turnRow(ch.Color.WHITE),
                ],
              ),
            );
            return Center(
              child: SingleChildScrollView(
                child: vertical
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: buttonColumn,
                            child: Center(child: _modeButtons(Axis.vertical)),
                          ),
                          board,
                        ],
                      )
                    : Column(
                        children: [
                          board,
                          SizedBox(
                            height: buttonRow,
                            child: Center(child: _modeButtons(Axis.horizontal)),
                          ),
                        ],
                      ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _modeButtons(Axis direction) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: ToggleButtons(
        direction: direction,
        borderRadius: BorderRadius.circular(10),
        fillColor: Colors.white70,
        selectedColor: Colors.black,
        textStyle: const TextStyle(fontSize: 18),
        isSelected: [for (final m in BoardMode.values) m == _saved.mode],
        onPressed: (i) => _newBoard(BoardMode.values[i]),
        children: [
          for (final name in ['Random Board', 'Chess960', 'Standard'])
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(name),
            ),
        ],
      ),
    );
  }

  /// "YOUR TURN", the result, and the undo button of one player.
  Widget _turnRow(ch.Color side) {
    final black = side == ch.Color.BLACK;
    final name = _faceToFace ? 'YOU' : (black ? 'BLACK' : 'WHITE');
    final toMove = side == _game.turn;

    final Color? dot;
    final String text;
    if (_game.in_checkmate) {
      dot = toMove ? Colors.red : Colors.green;
      text = toMove ? '$name LOSE!' : '$name WON!';
    } else if (_game.in_draw) {
      dot = Colors.amber;
      text = 'DRAW';
    } else if (toMove) {
      dot = Colors.white;
      text = _faceToFace ? 'YOUR TURN' : "$name'S TURN";
    } else {
      dot = null;
      text = '-- WAIT --';
    }

    return Visibility(
      // Keep the space, so that the board does not move after the first move.
      maintainSize: true,
      maintainAnimation: true,
      maintainState: true,
      visible: _saved.isPlaying,
      child: SizedBox(
        height: 48,
        child: RotatedBox(
          quarterTurns: black && _faceToFace ? 2 : 0,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Row(
              children: [
                if (dot != null) ...[
                  BlinkingDotIndicator(color: dot, size: 20),
                  const SizedBox(width: 5),
                ],
                Expanded(
                  child: Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 18,
                      color: dot == null ? Colors.grey : null,
                    ),
                  ),
                ),
                TextButton.icon(
                  icon: const Icon(Icons.undo),
                  label: const Text('UNDO'),
                  onPressed: _game.history.isEmpty ? null : _undo,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAbout() {
    showAboutDialog(
      context: context,
      applicationName: 'Random Chess',
      applicationVersion: _version,
      children: const [
        Text(
          'A chess game for two players on one device. Mix the pieces for a '
          'new start each time, or play Chess960 or standard chess.\n\n'
          'Privacy: this game is free. It has no ads and no purchases, does '
          'not use the internet, and does not collect any data. It saves your '
          'current game on this device only.',
        ),
      ],
    );
  }
}
