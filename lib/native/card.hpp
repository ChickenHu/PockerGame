#pragma once
#include <cstdint>
#include <vector>
#include <string>


using Suits = enum : std::uint8_t {
  Spades = 0,     // 黑桃
  Hearts = 1,     // 红桃
  Diamonds = 2,   // 方块
  Clubs = 3,      // 梅花
  BigJocker = 4,  // 大王
  SmallJocker = 5 // 小王
}; // 花色

using CardsStruct = enum : std::uint8_t {
  StraightFlush = UINT8_C(0), // 同花顺
  Four = UINT8_C(1),          // 四炸
  FullHouse = UINT8_C(2),     // 三拖二
  Flush = UINT8_C(3),         // 同花
  Straight = UINT8_C(4),      // 顺子
  Three = UINT8_C(5),         // 三炸
  TwoPairs = UINT8_C(6),      // 两对
  Pair = UINT8_C(7),          // 一对
  HighCard = UINT8_C(8)       // 散牌
};

using PockerCard = struct {
  Suits suit;
  int number; // 1-13
  // 当suit为BigJocker或者SmallJocker时，number没有意义
};

extern int random(int limit);
extern void InitCards();
extern void ShuffleCards();
extern void DrawCards();
extern int32_t GetDeckCount();
extern const std::vector<PockerCard> &GetHandCards();
extern void ClearHandCards();
extern std::string GetString(Suits suit);
extern std::string GetString(int number);
extern std::string GetString(CardsStruct cardType);
extern std::string GetCard(PockerCard const &card);
extern CardsStruct AnalyzeCards(std::vector<PockerCard> cards);
extern const char *String2Char(std::string &str);