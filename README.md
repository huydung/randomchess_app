# Random Chess

A chess board with mixed starting positions, for two players on one device.
Free, with no ads, no purchases and no data collection. I made it for my son :)

- **Random Board**: all 16 pieces of each side are mixed. The king is never in the
  front row, and the bishops are on different colors. A pawn on the first rank can
  move two squares.
- **Chess960** (without castling) and **Standard**.

## Build

Flutter 3.50.4 and JDK 17.

    flutter test
    flutter build apk --release --target-platform android-arm64
    flutter build appbundle

Package name on Google Play: `com.huydung.randomchesshdi`.

The rules in `lib/chess.dart` are a modified copy of
[chess.dart](https://github.com/davecom/chess.dart) (MIT, David Kopec), based on
[chess.js](https://github.com/jhlywa/chess.js) (BSD, Jeff Hlywa).
See `assets/chess_license.txt`.
