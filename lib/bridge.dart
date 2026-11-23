import 'dart:ffi';

import 'package:ffi/ffi.dart';

final _lib = DynamicLibrary.open('native.dll');
final gameIsFinished = _lib.lookupFunction<Int32 Function(), int Function()>(
  'game_is_finished',
);
final gameGetRankingCount = _lib
    .lookupFunction<Int32 Function(), int Function()>('game_get_ranking_count');
final gameGetRankingEntry = _lib
    .lookupFunction<RankingData Function(Int32), RankingData Function(int)>(
      'game_get_ranking_entry',
    );

final class RankingData extends Struct {
  @Int32()
  external int rank;
  @Int32()
  external int playerID;
  @Int32()
  external int money;
  @Int32()
  external int isAI;
}

final gameReset = _lib.lookupFunction<Void Function(), void Function()>(
  'game_reset',
);
final gameConfigure = _lib
    .lookupFunction<
      Int32 Function(Int32, Int32, Int32),
      int Function(int, int, int)
    >('game_configure');
final gameDestroy = _lib.lookupFunction<Void Function(), void Function()>(
  'game_destroy',
);
final gameStartRound = _lib.lookupFunction<Int32 Function(), int Function()>(
  'game_start_round',
);
final gameGetCurrentPlayer = _lib
    .lookupFunction<Int32 Function(), int Function()>(
      'game_get_current_player',
    );
final gameGetIsAI = _lib
    .lookupFunction<Int32 Function(Int32), int Function(int)>('game_get_is_ai');
final gameDealAIPlayer = _lib.lookupFunction<Int32 Function(), int Function()>(
  'game_deal_ai_player',
);
final gameSettleRound = _lib.lookupFunction<Int32 Function(), int Function()>(
  'game_settle_round',
);
final gameGetDeckCount = _lib.lookupFunction<Int32 Function(), int Function()>(
  'game_get_deck_count',
);
final gameGetPool = _lib.lookupFunction<Int32 Function(), int Function()>(
  'game_get_pool',
);
final gameGetRound = _lib.lookupFunction<Int32 Function(), int Function()>(
  'game_get_round',
);
final gameGetMoney = _lib
    .lookupFunction<Int32 Function(Int32), int Function(int)>('game_get_money');
final gameGetState = _lib
    .lookupFunction<Int32 Function(Int32), int Function(int)>('game_get_state');
final gameGetHandCount = _lib
    .lookupFunction<Int32 Function(Int32), int Function(int)>(
      'game_get_hand_count',
    );
final gameDiscard = _lib
    .lookupFunction<Int32 Function(Int32), int Function(int)>('game_discard');
final gamePlaceBet = _lib
    .lookupFunction<Int32 Function(Int32, Int32), int Function(int, int)>(
      'game_place_bet',
    );
final gameGetHandCard = _lib
    .lookupFunction<
      CardData Function(Int32, Int32),
      CardData Function(int, int)
    >('game_get_hand_card');
final _cardLabel = _lib
    .lookupFunction<
      Pointer<Utf8> Function(CardData),
      Pointer<Utf8> Function(CardData)
    >('game_get_card_string');

String gameGetCardString(CardData card) =>
    _cardLabel(card).toDartString().trim();

final _handType = _lib
    .lookupFunction<Pointer<Utf8> Function(Int32), Pointer<Utf8> Function(int)>(
      'game_get_hand_type',
    );

String gameGetHandType(int player) => _handType(player).toDartString();

final class CardData extends Struct {
  @Int32()
  external int suit;
  @Int32()
  external int number;
}
