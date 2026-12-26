// ignore_for_file: constant_identifier_names, non_constant_identifier_names
library;

/*  Copyright (c) 2014, David Kopec (my first name at oaksnow dot com)
 *  Released under the MIT license
 *  https://github.com/davecom/chess.dart/blob/master/LICENSE
 *
 *  Based on chess.js
 *  Copyright (c) 2013, Jeff Hlywa (jhlywa@gmail.com)
 *  Released under the BSD license
 *  https://github.com/jhlywa/chess.js/blob/master/LICENSE
 */

class Chess {
  // Constants/Class Variables
  static const Color BLACK = Color.BLACK;
  static const Color WHITE = Color.WHITE;

  static const int EMPTY = -1;

  static const PieceType PAWN = PieceType.PAWN;
  static const PieceType KNIGHT = PieceType.KNIGHT;
  static const PieceType BISHOP = PieceType.BISHOP;
  static const PieceType ROOK = PieceType.ROOK;
  static const PieceType QUEEN = PieceType.QUEEN;
  static const PieceType KING = PieceType.KING;

  static const Map<String, PieceType> PIECE_TYPES = {
    'p': PieceType.PAWN,
    'n': PieceType.KNIGHT,
    'b': PieceType.BISHOP,
    'r': PieceType.ROOK,
    'q': PieceType.QUEEN,
    'k': PieceType.KING,
  };

  static const String DEFAULT_POSITION =
      'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1';

  static const Map<Color, List<int>> PAWN_OFFSETS = {
    BLACK: [16, 32, 17, 15],
    WHITE: [-16, -32, -17, -15],
  };

  static const Map<PieceType, List<int>> PIECE_OFFSETS = {
    KNIGHT: [-18, -33, -31, -14, 18, 33, 31, 14],
    BISHOP: [-17, -15, 17, 15],
    ROOK: [-16, 1, 16, -1],
    QUEEN: [-17, -16, -15, 1, 17, 16, 15, -1],
    KING: [-17, -16, -15, 1, 17, 16, 15, -1],
  };

  static const List<int> ATTACKS = [
    20,
    0,
    0,
    0,
    0,
    0,
    0,
    24,
    0,
    0,
    0,
    0,
    0,
    0,
    20,
    0,
    0,
    20,
    0,
    0,
    0,
    0,
    0,
    24,
    0,
    0,
    0,
    0,
    0,
    20,
    0,
    0,
    0,
    0,
    20,
    0,
    0,
    0,
    0,
    24,
    0,
    0,
    0,
    0,
    20,
    0,
    0,
    0,
    0,
    0,
    0,
    20,
    0,
    0,
    0,
    24,
    0,
    0,
    0,
    20,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    20,
    0,
    0,
    24,
    0,
    0,
    20,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    20,
    2,
    24,
    2,
    20,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    2,
    53,
    56,
    53,
    2,
    0,
    0,
    0,
    0,
    0,
    0,
    24,
    24,
    24,
    24,
    24,
    24,
    56,
    0,
    56,
    24,
    24,
    24,
    24,
    24,
    24,
    0,
    0,
    0,
    0,
    0,
    0,
    2,
    53,
    56,
    53,
    2,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    20,
    2,
    24,
    2,
    20,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    20,
    0,
    0,
    24,
    0,
    0,
    20,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    20,
    0,
    0,
    0,
    24,
    0,
    0,
    0,
    20,
    0,
    0,
    0,
    0,
    0,
    0,
    20,
    0,
    0,
    0,
    0,
    24,
    0,
    0,
    0,
    0,
    20,
    0,
    0,
    0,
    0,
    20,
    0,
    0,
    0,
    0,
    0,
    24,
    0,
    0,
    0,
    0,
    0,
    20,
    0,
    0,
    20,
    0,
    0,
    0,
    0,
    0,
    0,
    24,
    0,
    0,
    0,
    0,
    0,
    0,
    20,
  ];

  static const List<int> RAYS = [
    17,
    0,
    0,
    0,
    0,
    0,
    0,
    16,
    0,
    0,
    0,
    0,
    0,
    0,
    15,
    0,
    0,
    17,
    0,
    0,
    0,
    0,
    0,
    16,
    0,
    0,
    0,
    0,
    0,
    15,
    0,
    0,
    0,
    0,
    17,
    0,
    0,
    0,
    0,
    16,
    0,
    0,
    0,
    0,
    15,
    0,
    0,
    0,
    0,
    0,
    0,
    17,
    0,
    0,
    0,
    16,
    0,
    0,
    0,
    15,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    17,
    0,
    0,
    16,
    0,
    0,
    15,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    17,
    0,
    16,
    0,
    15,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    17,
    16,
    15,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    1,
    1,
    1,
    1,
    1,
    1,
    1,
    0,
    -1,
    -1,
    -1,
    -1,
    -1,
    -1,
    -1,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    -15,
    -16,
    -17,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    -15,
    0,
    -16,
    0,
    -17,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    -15,
    0,
    0,
    -16,
    0,
    0,
    -17,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    -15,
    0,
    0,
    0,
    -16,
    0,
    0,
    0,
    -17,
    0,
    0,
    0,
    0,
    0,
    0,
    -15,
    0,
    0,
    0,
    0,
    -16,
    0,
    0,
    0,
    0,
    -17,
    0,
    0,
    0,
    0,
    -15,
    0,
    0,
    0,
    0,
    0,
    -16,
    0,
    0,
    0,
    0,
    0,
    -17,
    0,
    0,
    -15,
    0,
    0,
    0,
    0,
    0,
    0,
    -16,
    0,
    0,
    0,
    0,
    0,
    0,
    -17,
  ];

  static const int BITS_NORMAL = 1;
  static const int BITS_CAPTURE = 2;
  static const int BITS_BIG_PAWN = 4;
  static const int BITS_EP_CAPTURE = 8;
  static const int BITS_PROMOTION = 16;
  static const int BITS_KSIDE_CASTLE = 32;
  static const int BITS_QSIDE_CASTLE = 64;

  static const int RANK_1 = 7;
  static const int RANK_2 = 6;
  static const int RANK_3 = 5;
  static const int RANK_4 = 4;
  static const int RANK_5 = 3;
  static const int RANK_6 = 2;
  static const int RANK_7 = 1;
  static const int RANK_8 = 0;

  static const Map<String, int> SQUARES = {
    'a8': 0,
    'b8': 1,
    'c8': 2,
    'd8': 3,
    'e8': 4,
    'f8': 5,
    'g8': 6,
    'h8': 7,
    'a7': 16,
    'b7': 17,
    'c7': 18,
    'd7': 19,
    'e7': 20,
    'f7': 21,
    'g7': 22,
    'h7': 23,
    'a6': 32,
    'b6': 33,
    'c6': 34,
    'd6': 35,
    'e6': 36,
    'f6': 37,
    'g6': 38,
    'h6': 39,
    'a5': 48,
    'b5': 49,
    'c5': 50,
    'd5': 51,
    'e5': 52,
    'f5': 53,
    'g5': 54,
    'h5': 55,
    'a4': 64,
    'b4': 65,
    'c4': 66,
    'd4': 67,
    'e4': 68,
    'f4': 69,
    'g4': 70,
    'h4': 71,
    'a3': 80,
    'b3': 81,
    'c3': 82,
    'd3': 83,
    'e3': 84,
    'f3': 85,
    'g3': 86,
    'h3': 87,
    'a2': 96,
    'b2': 97,
    'c2': 98,
    'd2': 99,
    'e2': 100,
    'f2': 101,
    'g2': 102,
    'h2': 103,
    'a1': 112,
    'b1': 113,
    'c1': 114,
    'd1': 115,
    'e1': 116,
    'f1': 117,
    'g1': 118,
    'h1': 119,
  };

  static const int SQUARES_A1 = 112;
  static const int SQUARES_A8 = 0;
  static const int SQUARES_H1 = 119;
  static const int SQUARES_H8 = 7;

  static final Map<Color, List<Map<String, int>>> ROOKS = {
    WHITE: [
      {'square': SQUARES_A1, 'flag': BITS_QSIDE_CASTLE},
      {'square': SQUARES_H1, 'flag': BITS_KSIDE_CASTLE},
    ],
    BLACK: [
      {'square': SQUARES_A8, 'flag': BITS_QSIDE_CASTLE},
      {'square': SQUARES_H8, 'flag': BITS_KSIDE_CASTLE},
    ],
  };

  // Instance Variables
  List<Piece?> board = List.filled(128, null);
  ColorMap<int> kings = ColorMap(EMPTY);
  Color turn = WHITE;
  String get playerToMove => turn == WHITE ? 'w' : 'b';

  ColorMap<int> castling = ColorMap(0);
  int ep_square = EMPTY;
  int half_moves = 0;
  int move_number = 1;
  List<State> history = [];

  void clear() {
    board = List.filled(128, null);
    kings = ColorMap(EMPTY);
    turn = WHITE;
    castling = ColorMap(0);
    ep_square = EMPTY;
    half_moves = 0;
    move_number = 1;
    history = [];
  }

  /// Load a position from a FEN String. Returns false, and changes nothing,
  /// if the FEN is not valid.
  bool load(String fen) {
    if (!is_valid_fen(fen)) return false;
    List<String> tokens = fen.split(RegExp(r"\s+"));

    clear();

    int square = 0;
    for (final piece in tokens[0].split('')) {
      if (piece == '/') {
        square += 8;
      } else if (is_digit(piece)) {
        square += int.parse(piece);
      } else {
        Color color = (piece == piece.toUpperCase()) ? WHITE : BLACK;
        PieceType type = PIECE_TYPES[piece.toLowerCase()]!;
        board[square] = Piece(type, color);
        if (type == KING) kings[color] = square;
        square++;
      }
    }

    turn = tokens[1] == 'w' ? WHITE : BLACK;

    if (tokens[2].contains('K')) castling[WHITE] |= BITS_KSIDE_CASTLE;
    if (tokens[2].contains('Q')) castling[WHITE] |= BITS_QSIDE_CASTLE;
    if (tokens[2].contains('k')) castling[BLACK] |= BITS_KSIDE_CASTLE;
    if (tokens[2].contains('q')) castling[BLACK] |= BITS_QSIDE_CASTLE;

    ep_square = (tokens[3] == '-') ? EMPTY : SQUARES[tokens[3]]!;
    half_moves = int.parse(tokens[4]);
    move_number = int.parse(tokens[5]);
    return true;
  }

  static bool is_valid_fen(String fen) {
    List<String> tokens = fen.split(RegExp(r"\s+"));
    if (tokens.length != 6) return false;

    if ((int.tryParse(tokens[5]) ?? 0) <= 0) return false;
    if ((int.tryParse(tokens[4]) ?? -1) < 0) return false;

    /* On a random board a pawn can make a double move from the first rank, so
     * the en passant square can also be on rank 2 or 7. */
    if (!RegExp(r"^(-|[a-h][2367])$").hasMatch(tokens[3])) return false;
    if (!RegExp(r"^(KQ?k?q?|Qk?q?|kq?|q|-)$").hasMatch(tokens[2])) return false;
    if (!RegExp(r"^(w|b)$").hasMatch(tokens[1])) return false;

    /* the app needs exactly one king for each side */
    if ('K'.allMatches(tokens[0]).length != 1) return false;
    if ('k'.allMatches(tokens[0]).length != 1) return false;

    List<String> rows = tokens[0].split('/');
    if (rows.length != 8) return false;
    for (final row in rows) {
      if (!RegExp(r"^[prnbqkPRNBQK1-8]+$").hasMatch(row)) return false;
      if (RegExp(r"\d\d").hasMatch(row)) return false;
      int sum = 0;
      for (final c in row.split('')) {
        sum += int.tryParse(c) ?? 1;
      }
      if (sum != 8) return false;
    }
    return true;
  }

  /// Returns a FEN String representing the current position
  String generate_fen() {
    int empty = 0;
    String fen = '';

    for (int i = SQUARES_A8; i <= SQUARES_H1; i++) {
      final piece = board[i];
      if (piece == null) {
        empty++;
      } else {
        if (empty > 0) {
          fen += empty.toString();
          empty = 0;
        }
        fen += (piece.color == WHITE)
            ? piece.type.toUpperCase()
            : piece.type.toLowerCase();
      }

      if (((i + 1) & 0x88) != 0) {
        if (empty > 0) {
          fen += empty.toString();
        }

        if (i != SQUARES_H1) {
          fen += '/';
        }

        empty = 0;
        i += 8;
      }
    }

    String cflags = '';
    if ((castling[WHITE] & BITS_KSIDE_CASTLE) != 0) cflags += 'K';
    if ((castling[WHITE] & BITS_QSIDE_CASTLE) != 0) cflags += 'Q';
    if ((castling[BLACK] & BITS_KSIDE_CASTLE) != 0) cflags += 'k';
    if ((castling[BLACK] & BITS_QSIDE_CASTLE) != 0) cflags += 'q';
    if (cflags == '') cflags = '-';

    String epflags = (ep_square == EMPTY) ? '-' : algebraic(ep_square);
    return [
      fen,
      playerToMove,
      cflags,
      epflags,
      half_moves,
      move_number,
    ].join(' ');
  }

  /// Returns the piece at the square in question or null
  /// if there is none
  Piece? get(String square) {
    return board[SQUARES[square]!];
  }

  Move build_move(
    List<Piece?> board,
    int from,
    int to,
    int flags, [
    PieceType? promotion,
  ]) {
    if (promotion != null) {
      flags |= BITS_PROMOTION;
    }

    PieceType? captured;
    Piece? toPiece = board[to];
    if (toPiece != null) {
      captured = toPiece.type;
    } else if ((flags & BITS_EP_CAPTURE) != 0) {
      captured = PAWN;
    }
    return Move(turn, from, to, flags, board[from]!.type, captured, promotion);
  }

  List<Move> generate_moves({bool legal = true}) {
    void add_move(
      List<Piece?> board,
      List<Move> moves,
      int from,
      int to,
      int flags,
    ) {
      /* if pawn promotion */
      if (board[from]!.type == PAWN &&
          (rank(to) == RANK_8 || rank(to) == RANK_1)) {
        List<PieceType> pieces = [QUEEN, ROOK, BISHOP, KNIGHT];
        for (var i = 0, len = pieces.length; i < len; i++) {
          moves.add(build_move(board, from, to, flags, pieces[i]));
        }
      } else {
        moves.add(build_move(board, from, to, flags));
      }
    }

    List<Move> moves = [];
    Color us = turn;
    Color them = swap_color(us);
    ColorMap<int> second_rank = ColorMap(0);
    second_rank[BLACK] = RANK_7;
    second_rank[WHITE] = RANK_2;
    ColorMap<int> first_rank = ColorMap(0);
    first_rank[BLACK] = RANK_8;
    first_rank[WHITE] = RANK_1;

    var first_sq = SQUARES_A8;
    var last_sq = SQUARES_H1;
    for (int i = first_sq; i <= last_sq; i++) {
      /* did we run off the end of the board */
      if ((i & 0x88) != 0) {
        i += 7;
        continue;
      }

      Piece? piece = board[i];
      if (piece == null || piece.color != us) {
        continue;
      }

      if (piece.type == PAWN) {
        /* single square, non-capturing */
        int square = i + PAWN_OFFSETS[us]![0];
        if (board[square] == null) {
          add_move(board, moves, i, square, BITS_NORMAL);

          /* double square */
          var square2 = i + PAWN_OFFSETS[us]![1];
          if (second_rank[us] == rank(i) && board[square2] == null) {
            add_move(board, moves, i, square2, BITS_BIG_PAWN);
          }

          /* huydung add double square on random board */
          var square2plus = i + PAWN_OFFSETS[us]![1];
          if (first_rank[us] == rank(i) && board[square2plus] == null) {
            add_move(board, moves, i, square2plus, BITS_BIG_PAWN);
          }
          /* end of huydung add */
        }

        /* pawn captures */
        for (int j = 2; j < 4; j++) {
          int square = i + PAWN_OFFSETS[us]![j];
          if ((square & 0x88) != 0) continue;

          if (board[square] != null && board[square]!.color == them) {
            add_move(board, moves, i, square, BITS_CAPTURE);
          } else if (square == ep_square) {
            add_move(board, moves, i, ep_square, BITS_EP_CAPTURE);
          }
        }
      } else {
        for (int j = 0, len = PIECE_OFFSETS[piece.type]!.length; j < len; j++) {
          var offset = PIECE_OFFSETS[piece.type]![j];
          var square = i;

          while (true) {
            square += offset;
            if ((square & 0x88) != 0) break;

            if (board[square] == null) {
              add_move(board, moves, i, square, BITS_NORMAL);
            } else {
              if (board[square]!.color == us) {
                break;
              }
              add_move(board, moves, i, square, BITS_CAPTURE);
              break;
            }

            /* break, if knight or king */
            if (piece.type == KNIGHT || piece.type == KING) break;
          }
        }
      }
    }

    /* king-side castling */
    if ((castling[us] & BITS_KSIDE_CASTLE) != 0) {
      var castling_from = kings[us];
      var castling_to = castling_from + 2;

      if (board[castling_from + 1] == null &&
          board[castling_to] == null &&
          !attacked(them, kings[us]) &&
          !attacked(them, castling_from + 1) &&
          !attacked(them, castling_to)) {
        add_move(board, moves, kings[us], castling_to, BITS_KSIDE_CASTLE);
      }
    }

    /* queen-side castling */
    if ((castling[us] & BITS_QSIDE_CASTLE) != 0) {
      var castling_from = kings[us];
      var castling_to = castling_from - 2;

      if (board[castling_from - 1] == null &&
          board[castling_from - 2] == null &&
          board[castling_from - 3] == null &&
          !attacked(them, kings[us]) &&
          !attacked(them, castling_from - 1) &&
          !attacked(them, castling_to)) {
        add_move(board, moves, kings[us], castling_to, BITS_QSIDE_CASTLE);
      }
    }
    /* return all pseudo-legal moves (this includes moves that allow the king
     * to be captured)
     */
    if (!legal) {
      return moves;
    }

    /* filter out illegal moves */
    List<Move> legal_moves = [];
    for (int i = 0, len = moves.length; i < len; i++) {
      make_move(moves[i]);
      if (!king_attacked(us)) {
        legal_moves.add(moves[i]);
      }
      undo_move();
    }

    return legal_moves;
  }

  bool attacked(Color color, int square) {
    for (int i = SQUARES_A8; i <= SQUARES_H1; i++) {
      /* did we run off the end of the board */
      if ((i & 0x88) != 0) {
        i += 7;
        continue;
      }

      /* if empty square or wrong color */
      Piece? piece = board[i];
      if (piece == null || piece.color != color) continue;

      var difference = i - square;
      var index = difference + 119;
      PieceType type = piece.type;

      if ((ATTACKS[index] & (1 << type.shift)) != 0) {
        if (type == PAWN) {
          if (difference > 0) {
            if (color == WHITE) return true;
          } else {
            if (color == BLACK) return true;
          }
          continue;
        }

        /* if the piece is a knight or a king */
        if (type == KNIGHT || type == KING) return true;

        var offset = RAYS[index];
        var j = i + offset;

        var blocked = false;
        while (j != square) {
          if (board[j] != null) {
            blocked = true;
            break;
          }
          j += offset;
        }

        if (!blocked) return true;
      }
    }

    return false;
  }

  bool king_attacked(Color color) {
    return attacked(swap_color(color), kings[color]);
  }

  bool get in_check {
    return king_attacked(turn);
  }

  bool get in_checkmate {
    return in_check && generate_moves().isEmpty;
  }

  bool get in_stalemate {
    return !in_check && generate_moves().isEmpty;
  }

  bool get insufficient_material {
    Map<PieceType, int> pieces = {};
    List<int> bishops = [];
    int num_pieces = 0;
    var sq_color = 0;

    for (int i = SQUARES_A8; i <= SQUARES_H1; i++) {
      sq_color = (sq_color + 1) % 2;
      if ((i & 0x88) != 0) {
        i += 7;
        continue;
      }

      var piece = board[i];
      if (piece != null) {
        pieces[piece.type] = (pieces.containsKey(piece.type))
            ? pieces[piece.type]! + 1
            : 1;
        if (piece.type == BISHOP) {
          bishops.add(sq_color);
        }
        num_pieces++;
      }
    }

    /* k vs. k */
    if (num_pieces == 2) {
      return true;
    } /* k vs. kn .... or .... k vs. kb */ else if (num_pieces == 3 &&
        (pieces[BISHOP] == 1 || pieces[KNIGHT] == 1)) {
      return true;
    } /* kb vs. kb where any number of bishops are all on the same color */ else if (pieces
            .containsKey(BISHOP) &&
        num_pieces == (pieces[BISHOP]! + 2)) {
      var sum = 0;
      var len = bishops.length;
      for (int i = 0; i < len; i++) {
        sum += bishops[i];
      }
      if (sum == 0 || sum == len) {
        return true;
      }
    }

    return false;
  }

  bool get in_threefold_repetition {
    /* TODO: while this function is fine for casual use, a better
     * implementation would use a Zobrist key (instead of FEN). the
     * Zobrist key would be maintained in the make_move/undo_move functions,
     * avoiding the costly that we do below.
     */
    List<Move> moves = [];
    Map<String, int> positions = {};
    bool repetition = false;

    while (true) {
      var move = undo_move();
      if (move == null) {
        break;
      }
      moves.add(move);
    }

    while (true) {
      /* remove the last two fields in the FEN string, they're not needed
       * when checking for draw by rep */
      var fen = generate_fen().split(' ').sublist(0, 4).join(' ');

      /* has the position occurred three or move times */
      positions[fen] = (positions.containsKey(fen)) ? positions[fen]! + 1 : 1;
      if (positions[fen]! >= 3) {
        repetition = true;
      }

      if (moves.isEmpty) {
        break;
      }
      make_move(moves.removeLast());
    }

    return repetition;
  }

  void push(Move move) {
    history.add(
      State(
        move,
        ColorMap.clone(kings),
        turn,
        ColorMap.clone(castling),
        ep_square,
        half_moves,
        move_number,
      ),
    );
  }

  void make_move(Move move) {
    Color us = turn;
    Color them = swap_color(us);
    push(move);

    board[move.to] = board[move.from];
    board[move.from] = null;

    /* if ep capture, remove the captured pawn */
    if ((move.flags & BITS_EP_CAPTURE) != 0) {
      if (turn == BLACK) {
        board[move.to - 16] = null;
      } else {
        board[move.to + 16] = null;
      }
    }

    /* if pawn promotion, replace with new piece */
    if ((move.flags & BITS_PROMOTION) != 0) {
      board[move.to] = Piece(move.promotion!, us);
    }

    /* if we moved the king */
    if (board[move.to]!.type == KING) {
      kings[board[move.to]!.color] = move.to;

      /* if we castled, move the rook next to the king */
      if ((move.flags & BITS_KSIDE_CASTLE) != 0) {
        var castling_to = move.to - 1;
        var castling_from = move.to + 1;
        board[castling_to] = board[castling_from];
        board[castling_from] = null;
      } else if ((move.flags & BITS_QSIDE_CASTLE) != 0) {
        var castling_to = move.to + 1;
        var castling_from = move.to - 2;
        board[castling_to] = board[castling_from];
        board[castling_from] = null;
      }

      /* turn off castling */
      castling[us] = 0;
    }

    /* turn off castling if we move a rook */
    if (castling[us] != 0) {
      for (int i = 0, len = ROOKS[us]!.length; i < len; i++) {
        if (move.from == ROOKS[us]![i]['square'] &&
            ((castling[us] & ROOKS[us]![i]['flag']!) != 0)) {
          castling[us] ^= ROOKS[us]![i]['flag']!;
          break;
        }
      }
    }

    /* turn off castling if we capture a rook */
    if (castling[them] != 0) {
      for (int i = 0, len = ROOKS[them]!.length; i < len; i++) {
        if (move.to == ROOKS[them]![i]['square'] &&
            ((castling[them] & ROOKS[them]![i]['flag']!) != 0)) {
          castling[them] ^= ROOKS[them]![i]['flag']!;
          break;
        }
      }
    }

    /* if big pawn move, update the en passant square */
    if ((move.flags & BITS_BIG_PAWN) != 0) {
      if (turn == BLACK) {
        ep_square = move.to - 16;
      } else {
        ep_square = move.to + 16;
      }
    } else {
      ep_square = EMPTY;
    }

    /* reset the 50 move counter if a pawn is moved or a piece is captured */
    if (move.piece == PAWN) {
      half_moves = 0;
    } else if ((move.flags & (BITS_CAPTURE | BITS_EP_CAPTURE)) != 0) {
      half_moves = 0;
    } else {
      half_moves++;
    }

    if (turn == BLACK) {
      move_number++;
    }
    turn = swap_color(turn);
  }

  /// Undoes a move and returns it, or null if move history is empty
  Move? undo_move() {
    if (history.isEmpty) {
      return null;
    }
    State old = history.removeLast();

    Move move = old.move;
    kings = old.kings;
    turn = old.turn;
    castling = old.castling;
    ep_square = old.ep_square;
    half_moves = old.half_moves;
    move_number = old.move_number;

    Color us = turn;
    Color them = swap_color(turn);

    board[move.from] = board[move.to];
    board[move.from]!.type = move.piece; // to undo any promotions
    board[move.to] = null;

    if ((move.flags & BITS_CAPTURE) != 0) {
      board[move.to] = Piece(move.captured!, them);
    } else if ((move.flags & BITS_EP_CAPTURE) != 0) {
      int index;
      if (us == BLACK) {
        index = move.to - 16;
      } else {
        index = move.to + 16;
      }
      board[index] = Piece(PAWN, them);
    }

    if ((move.flags & (BITS_KSIDE_CASTLE | BITS_QSIDE_CASTLE)) != 0) {
      int castling_to, castling_from;
      if ((move.flags & BITS_KSIDE_CASTLE) != 0) {
        castling_to = move.to + 1;
        castling_from = move.to - 1;
      } else {
        castling_to = move.to - 2;
        castling_from = move.to + 1;
      }

      board[castling_to] = board[castling_from];
      board[castling_from] = null;
    }

    return move;
  }

  // Utility Functions
  static int rank(int i) {
    return i >> 4;
  }

  static int file(int i) {
    return i & 15;
  }

  static String algebraic(int i) {
    var f = file(i), r = rank(i);
    return 'abcdefgh'.substring(f, f + 1) + '87654321'.substring(r, r + 1);
  }

  static Color swap_color(Color c) {
    return c == WHITE ? BLACK : WHITE;
  }

  static bool is_digit(String c) {
    return '0123456789'.contains(c);
  }

  // debug utility
  int perft(int depth) {
    List<Move> moves = generate_moves(legal: false);
    var nodes = 0;
    var color = turn;

    for (var i = 0, len = moves.length; i < len; i++) {
      make_move(moves[i]);
      if (!king_attacked(color)) {
        if (depth - 1 > 0) {
          var child_nodes = perft(depth - 1);
          nodes += child_nodes;
        } else {
          nodes++;
        }
      }
      undo_move();
    }

    return nodes;
  }

  bool get in_draw {
    return half_moves >= 100 ||
        in_stalemate ||
        insufficient_material ||
        in_threefold_repetition;
  }

  bool get game_over {
    return in_draw || in_checkmate;
  }

  String get fen {
    return generate_fen();
  }

  /// Makes the move if it is legal. Returns false if it is not.
  bool move(String from, String to, {String promotion = 'q'}) {
    for (final m in generate_moves()) {
      if (m.fromAlgebraic == from &&
          m.toAlgebraic == to &&
          (m.promotion == null || m.promotion!.name == promotion)) {
        make_move(m);
        return true;
      }
    }
    return false;
  }
}

class Piece {
  PieceType type;
  final Color color;
  Piece(this.type, this.color);
}

class PieceType {
  final int shift;
  final String name;
  const PieceType._internal(this.shift, this.name);

  static const PieceType PAWN = PieceType._internal(0, 'p');
  static const PieceType KNIGHT = PieceType._internal(1, 'n');
  static const PieceType BISHOP = PieceType._internal(2, 'b');
  static const PieceType ROOK = PieceType._internal(3, 'r');
  static const PieceType QUEEN = PieceType._internal(4, 'q');
  static const PieceType KING = PieceType._internal(5, 'k');

  @override
  String toString() => name;
  String toLowerCase() => name;
  String toUpperCase() => name.toUpperCase();
}

enum Color { WHITE, BLACK }

class ColorMap<T> {
  T _white;
  T _black;
  ColorMap(T value) : _white = value, _black = value;
  ColorMap.clone(ColorMap<T> other)
    : _white = other._white,
      _black = other._black;

  T operator [](Color color) {
    return (color == Color.WHITE) ? _white : _black;
  }

  void operator []=(Color color, T value) {
    if (color == Color.WHITE) {
      _white = value;
    } else {
      _black = value;
    }
  }
}

class Move {
  final Color color;
  final int from;
  final int to;
  final int flags;
  final PieceType piece;
  final PieceType? captured;
  final PieceType? promotion;
  const Move(
    this.color,
    this.from,
    this.to,
    this.flags,
    this.piece,
    this.captured,
    this.promotion,
  );

  String get fromAlgebraic {
    return Chess.algebraic(from);
  }

  String get toAlgebraic {
    return Chess.algebraic(to);
  }
}

class State {
  final Move move;
  final ColorMap<int> kings;
  final Color turn;
  final ColorMap<int> castling;
  final int ep_square;
  final int half_moves;
  final int move_number;
  const State(
    this.move,
    this.kings,
    this.turn,
    this.castling,
    this.ep_square,
    this.half_moves,
    this.move_number,
  );
}
