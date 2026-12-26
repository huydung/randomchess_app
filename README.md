# Random Chess

A chess board with mixed starting positions, for two players on one device.
Free, with no ads, no purchases and no data collection. I made it for my son :)

- **Random Board**: all 16 pieces of each side are mixed. The king is never in the
  front row, and the bishops are on different colors. A pawn on the first rank can
  move two squares.
- **Chess960** (without castling) and **Standard**.

## Build

The game is a web app, hosted with the other games in
[cute-zombies](https://github.com/huydung/cute-zombies). Flutter 3.50.4.

    flutter test
    bash tool/build_web.sh

The Android project still builds, but it is not in use.

The rules in `lib/chess.dart` are a modified copy of
[chess.dart](https://github.com/davecom/chess.dart) (MIT, David Kopec), based on
[chess.js](https://github.com/jhlywa/chess.js) (BSD, Jeff Hlywa).
See `assets/chess_license.txt`.

Fonts: Merriweather and Be Vietnam Pro (SIL Open Font License, in `assets/fonts`).
