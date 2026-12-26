import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:random_chess/chess.dart' as ch;
import 'package:random_chess/game_data.dart';
import 'package:random_chess/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> start(WidgetTester tester, Map<String, Object> saved) async {
  SharedPreferences.setMockInitialValues({'config': jsonEncode(saved)});
  final game = await SavedGame.load();
  await tester.pumpWidget(RandomChessApp(key: UniqueKey(), saved: game));
}

Finder square(String label) => find.bySemanticsLabel(label);

Future<String> savedFen() async => (await SavedGame.load()).fen;

void main() {
  const playing = {
    'fen': ch.Chess.DEFAULT_POSITION,
    'lastSelectedMode': 2,
    'isPlaying': true,
  };

  testWidgets('tap, drag, undo and resume', (tester) async {
    await start(tester, playing);
    await tester.tap(square('e2 white pawn'));
    await tester.pump();
    await tester.tap(square('e4'));
    await tester.pump();
    expect(square('e4 white pawn'), findsOneWidget);

    final from = tester.getCenter(square('d7 black pawn'));
    await tester.dragFrom(from, tester.getCenter(square('d5')) - from);
    await tester.pump();
    expect(square('d5 black pawn'), findsOneWidget);
    expect(await savedFen(), contains('/3p4/4P3/'));

    await tester.tap(find.text('UNDO').first);
    await tester.pump();
    expect(square('d7 black pawn'), findsOneWidget);

    // An illegal move does nothing.
    await tester.tap(square('d7 black pawn'));
    await tester.pump();
    await tester.tap(square('d3'));
    await tester.pump();
    expect(square('d7 black pawn'), findsOneWidget);
  });

  testWidgets('shows checkmate and draw', (tester) async {
    await start(tester, {
      ...playing,
      'fen': 'rnb1kbnr/pppp1ppp/8/4p3/6Pq/5P2/PPPPP2P/RNBQKBNR w KQkq - 1 3',
    });
    expect(find.text('YOU LOSE!'), findsOneWidget);
    expect(find.text('YOU WON!'), findsOneWidget);
    await start(tester, {...playing, 'fen': '7k/5Q2/6K1/8/8/8/8/8 b - - 0 1'});
    expect(find.text('DRAW'), findsNWidgets(2));
  });

  testWidgets('does not redraw all the time while a player thinks', (
    tester,
  ) async {
    await start(tester, playing);
    await tester.pump(const Duration(seconds: 1));
    expect(tester.binding.transientCallbackCount, 0);
  });

  testWidgets('counts each game once', (tester) async {
    final events = <String>[];
    final before = track;
    track = (event, data) => events.add('$event $data');
    addTearDown(() => track = before);

    Future<void> move(String from, String to) async {
      await tester.tap(square(from));
      await tester.pump();
      await tester.tap(square(to));
      await tester.pump();
    }

    await start(tester, {});
    await tester.tap(find.text('Standard'));
    await tester.pump();
    expect(events, isEmpty);

    await move('f2 white pawn', 'f3');
    expect(events, ['game_start {mode: standard}']);
    await move('e7 black pawn', 'e5');
    await move('g2 white pawn', 'g4');
    await move('d8 black queen', 'h4');
    await tester.tap(find.text('UNDO').first);
    await tester.pump();
    await move('d8 black queen', 'h4');
    expect(events, [
      'game_start {mode: standard}',
      'game_finish {mode: standard, result: checkmate}',
    ]);

    await tester.tap(find.text('Standard'));
    await tester.pump();
    await move('e2 white pawn', 'e4');
    expect(events.last, 'game_start {mode: standard}');
    expect(events, hasLength(3));

    // A game that continues after a restart is not a new game.
    await start(tester, playing);
    await move('e2 white pawn', 'e4');
    expect(events, hasLength(3));
  });

  testWidgets('damaged saved data starts a new board', (tester) async {
    await start(tester, {'fen': 'broken', 'lastSelectedMode': 9});
    expect(find.text('Random Board'), findsOneWidget);
  });

  // Sizes in dp. Each one is tested upright and sideways, with the system bars
  // of a phone, at normal and at very large text.
  const screens = {
    'very small phone': Size(320, 568),
    'small phone': Size(360, 640),
    'normal phone': Size(360, 800),
    'large phone': Size(412, 915),
    'Fold 8 folded': Size(475, 751),
    'Fold 8 open': Size(704, 933),
    '7 inch tablet': Size(600, 960),
    '10 inch tablet': Size(800, 1280),
    '13 inch tablet': Size(1024, 1366),
  };
  for (final MapEntry(key: name, value: upright) in screens.entries) {
    for (final size in [upright, upright.flipped]) {
      for (final textScale in [1.0, 2.0]) {
        testWidgets('$name $size, text x$textScale', (tester) async {
          const bars = FakeViewPadding(top: 24, bottom: 24);
          tester.view
            ..physicalSize = size
            ..devicePixelRatio = 1
            ..padding = bars
            ..viewPadding = bars;
          tester.platformDispatcher.textScaleFactorTestValue = textScale;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await start(tester, playing);
          expect(tester.takeException(), isNull);

          final board = tester
              .getRect(square('a8 black rook'))
              .expandToInclude(tester.getRect(square('h1 white rook')));
          expect(board.width, moreOrLessEquals(board.height, epsilon: 0.01));
          // Everything is on the screen, without scrolling.
          final screen = const EdgeInsets.symmetric(vertical: 24)
              .deflateRect(Offset.zero & size);
          for (final rect in [
            board,
            for (final found in [
              find.text('UNDO').first,
              find.text('UNDO').last,
              find.text('Random Board'),
              find.text('Standard'),
            ])
              tester.getRect(found),
          ]) {
            expect(screen.expandToInclude(rect), screen);
          }
          // The board uses most of the short side of the screen.
          expect(
            board.width / size.shortestSide,
            greaterThan(size.shortestSide < 360 ? 0.65 : 0.7),
          );
        });
      }
    }
  }

  // Split screen and other small windows: the board scrolls.
  for (final size in const [Size(400, 380), Size(220, 220)]) {
    testWidgets('small window $size', (tester) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await start(tester, playing);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip('About and privacy'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.textContaining('without names or cookies'), findsOneWidget);
      expect(find.text('A Gamimato game'), findsOneWidget);
    });
  }
}
