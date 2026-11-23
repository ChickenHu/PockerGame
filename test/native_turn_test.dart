// Run with native.dll on PATH: dart run test/native_turn_test.dart
import 'dart:io';

import 'package:pocker_game/bridge.dart';

void check(bool condition, String message) {
  if (!condition) throw StateError(message);
}

void main() {
  for (final count in [2, 5, 10]) {
    for (final money in [1, 9, 10, 25, 1000]) {
      check(gameConfigure(count, 50, money) == 1, 'configure');
      check(gameIsFinished() == 0, 'new game not finished');
      check(gameGetRankingCount() == 0, 'new game clears ranking');
      check(gameGetRankingEntry(0).playerID == -1, 'ranking unavailable');
      final humanCount = List.generate(
        count,
        gameGetIsAI,
      ).where((isAI) => isAI == 0).length;
      check(humanCount == 1, 'exactly one human, all other players are AI');
      check(gameGetCurrentPlayer() == -1, 'no turn before round');
      for (var round = 0; round < 50; round++) {
        check(gameStartRound() == 1, 'start round');
        check(gameIsFinished() == 0, 'active final round is not finished');
        check(gameGetRankingCount() == 0, 'no ranking before settlement');
        check(gameStartRound() == 0, 'cannot restart active round');
        for (var seat = 0; seat < count; seat++) {
          check(gameGetHandCount(seat) == 5, 'five fresh cards');
          check(gameGetState(seat) == 0, 'new round resets action');
          if (gameGetIsAI(seat) == 1) {
            check(gameGetHandCard(seat, 0).suit == -1, 'AI cards hidden');
            check(gameGetHandType(seat).isEmpty, 'AI type hidden');
          }
        }
        for (var index = 0; index < count; index++) {
          check(gameGetCurrentPlayer() == index, 'seat order');
          check(gameSettleRound() == -2, 'cannot settle early');
          if (index + 1 < count) {
            check(gameDiscard(index + 1) == 0, 'reject out-of-turn fold');
            check(gamePlaceBet(index + 1, 10) == 0, 'reject out-of-turn bet');
          }
          if (gameGetIsAI(index) == 1) {
            check(gameDiscard(index) == 0, 'no manual AI fold');
            check(gamePlaceBet(index, 1) == 0, 'no manual AI bet');
            check(gameDealAIPlayer() == 1, 'AI acts');
          } else {
            check(gameDealAIPlayer() == 0, 'AI cannot act for human');
            check(gamePlaceBet(index, 0) == 0, 'reject zero bet');
            check(gameGetCurrentPlayer() == index, 'rejection keeps turn');
            final result = round.isEven && gameGetMoney(index) > 0
                ? gamePlaceBet(index, 7)
                : gameDiscard(index);
            check(result == 1, 'human acts');
          }
          check(gameGetState(index) != 0, 'action updates state');
          check(gameDiscard(index) == 0, 'reject repeated action');
          var total = gameGetPool();
          for (var seat = 0; seat < count; seat++) {
            check(gameGetMoney(seat) >= 0, 'nonnegative balance');
            total += gameGetMoney(seat);
          }
          check(total == count * money, 'chips conserved');
        }
        check(gameGetCurrentPlayer() == -1, 'all turns complete');
        check(gameDealAIPlayer() == 0, 'no AI action after turns');
        check(gameSettleRound() >= -1, 'settle');
        final seenCards = <String>{};
        for (var seat = 0; seat < count; seat++) {
          check(gameGetHandCount(seat) == 5, 'settlement retains hands');
          check(gameGetHandType(seat).isNotEmpty, 'settlement shows type');
          for (var cardIndex = 0; cardIndex < 5; cardIndex++) {
            final card = gameGetHandCard(seat, cardIndex);
            check(card.suit >= 0, 'settlement reveals all cards');
            check(
              seenCards.add('${card.suit}:${card.number}'),
              'no duplicate cards',
            );
          }
        }
        check(gameSettleRound() == -2, 'cannot settle twice');
        check(
          gameIsFinished() == (round == 49 ? 1 : 0),
          'finish after final settlement',
        );
      }
      check(gameGetRankingCount() == count, 'all players ranked');
      final rankedPlayers = <int>{};
      for (var row = 0; row < count; row++) {
        final entry = gameGetRankingEntry(row);
        check(rankedPlayers.add(entry.playerID), 'each player ranked once');
        check(
          entry.money == gameGetMoney(entry.playerID),
          'final balance ranked',
        );
        check(entry.isAI == gameGetIsAI(entry.playerID), 'ranked player type');
        if (row == 0) {
          check(entry.rank == 1, 'first rank');
        } else {
          final previous = gameGetRankingEntry(row - 1);
          check(previous.money >= entry.money, 'descending balance');
          check(
            entry.rank ==
                (previous.money == entry.money ? previous.rank : row + 1),
            'tie ranks',
          );
          if (previous.money == entry.money) {
            check(previous.playerID < entry.playerID, 'stable tied seats');
          }
        }
      }
      check(gameGetRankingEntry(-1).rank == 0, 'negative ranking index');
      check(gameGetRankingEntry(count).playerID == -1, 'ranking bounds');
      check(gameStartRound() == 0, 'round limit');
      gameDestroy();
      check(
        gameIsFinished() == 0 && gameGetRankingCount() == 0,
        'destroy clears ranking',
      );
      check(gameGetCurrentPlayer() == -1, 'destroy clears turn');
    }
  }
  stdout.writeln(
    'Passed 750 rounds: turn order, AI, short stacks, chip conservation.',
  );
}
