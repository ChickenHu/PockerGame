import 'dart:ffi';

import 'package:ffi/ffi.dart';

final lib = DynamicLibrary.open('native.dll');

final gameInitCards = lib.lookupFunction<Void Function(), void Function()>(
  'game_init_cards',
);
final gameShuffleCards = lib.lookupFunction<Void Function(), void Function()>(
  'game_shuffle_cards',
);
final gameDrawCards = lib.lookupFunction<Void Function(), void Function()>(
  'game_draw_cards',
);
final gameGetDeckCount = lib.lookupFunction<Int32 Function(), int Function()>(
  'game_get_deck_count',
);
final gameGetHandCount = lib.lookupFunction<Int32 Function(), int Function()>(
  'game_get_hand_count',
);
final gameGetHandCard = lib
    .lookupFunction<CardData Function(Int32), CardData Function(int)>(
      'game_get_hand_card',
    );
final _gameGetCardString = lib
    .lookupFunction<
      Pointer<Utf8> Function(CardData),
      Pointer<Utf8> Function(CardData)
    >('game_get_card_string');

String gameGetCardString(CardData card) =>
    _gameGetCardString(card).toDartString().trim();

final class CardData extends Struct {
  @Int32()
  external int suit;

  @Int32()
  external int number;
}
