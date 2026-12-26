import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:randomchesshdi/chess.dart' as ch;
import 'package:randomchesshdi/game_data.dart';
import 'package:randomchesshdi/main.dart';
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

  testWidgets('damaged saved data starts a new board', (tester) async {
    await start(tester, {'fen': 'broken', 'lastSelectedMode': 9});
    expect(find.text('Random Board'), findsOneWidget);
  });

  // Folded, open, both rotations, split screen, tablet, very small.
  for (final size in const [
    Size(360, 800),
    Size(411, 960),
    Size(960, 411),
    Size(750, 832),
    Size(832, 750),
    Size(400, 380),
    Size(1280, 800),
    Size(220, 220),
  ]) {
    testWidgets('fits $size', (tester) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await start(tester, playing);
      expect(tester.takeException(), isNull);
      if (size.shortestSide >= 360) {
        final a8 = tester.getRect(square('a8 black rook'));
        final h1 = tester.getRect(square('h1 white rook'));
        expect(a8.left, greaterThanOrEqualTo(0));
        expect(h1.right, lessThanOrEqualTo(size.width));
        expect(a8.width, moreOrLessEquals(a8.height));
      }
      await tester.tap(find.byTooltip('About and privacy'));
      await tester.pumpAndSettleSafe();
      expect(find.textContaining('does not collect any data'), findsOneWidget);
    });
  }
}

extension on WidgetTester {
  // The turn dot blinks forever, so pumpAndSettle never ends.
  Future<void> pumpAndSettleSafe() async {
    await pump();
    await pump(const Duration(seconds: 1));
  }
}
