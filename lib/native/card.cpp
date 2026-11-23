#include "card.hpp"
#include <algorithm>

void InitCards(std::vector<PockerCard> &deck) {
	deck.clear();
	deck.reserve(54);

	for (int num = 1; num <= 13; num++) {
		for (int suit = 0; suit < 4; suit++) {
			deck.push_back({.suit = Suits(suit),
							.number = num});
		}
	}
	deck.push_back({.suit = BigJocker,
					.number = 0});
	deck.push_back({.suit = SmallJocker,
					.number = 0});
}

// 原来的shuffle强度太高了，现在改成切牌的形式
void ShuffleCards(std::vector<PockerCard> &deck, std::mt19937 &rng) {
	auto random = [&rng](int limit) {
		return std::uniform_int_distribution<int>(0, limit - 1)(rng);
	};
	const int size = static_cast<int>(deck.size());
	if (size < 2)
		return;
	int cnt = random(3) + 10;
	while (cnt--) {
		int cutPos = random(size);
		std::vector<PockerCard> tempCards;
		tempCards.reserve(deck.size());
		for (int i = 0; i < size; i++) {
			tempCards.push_back(deck[(cutPos + i) % deck.size()]);
		}
		for (int i = 0; i < size; i++) {
			deck[i] = tempCards[i];
		}
	}
	cnt = 3;
	while (cnt--) {
		int l = random(size), r = random(size);
		if (l > r) {
			std::swap(l, r);
		}
		for (int i = r; i > l; i--) {
			std::swap(deck[i], deck[random(i - l + 1) + l]);
		}
	}
}

void DrawCards(std::vector<PockerCard> &deck, std::vector<PockerCard> &handCards) {
	handCards.clear();
	handCards.reserve(5);

	for (int i = 0; i < 5 && !deck.empty(); ++i) {
		handCards.push_back(deck.back());
		deck.pop_back();
	}
}

std::string GetString(Suits suit) {
	switch (suit) {
		case Spades:
			return "黑桃";
		case Hearts:
			return "红桃";
		case Diamonds:
			return "方块";
		case Clubs:
			return "梅花";
		case BigJocker:
			return "大王";
		case SmallJocker:
			return "小王";
		default:
			return "";
	}
}

std::string GetString(int number) {
	switch (number) {
		case 0:
			return "";
		case 1:
			return "A";
		case 2:
		case 3:
		case 4:
		case 5:
		case 6:
		case 7:
		case 8:
		case 9: {
			std::string str = std::to_string(number);
			return str;
		}
		case 10:
			return "10";
		case 11:
			return "J";
		case 12:
			return "Q";
		case 13:
			return "K";
		default:
			return "";
	}
}

std::string GetCard(PockerCard const &card) {
	std::string text = "";
	text = GetString(card.suit);
	text = text + " " + GetString(card.number);
	return text;
}

CardsStruct AnalyzeCards(std::vector<PockerCard> cards) {
	if (cards.size() != 5) {
		return CardsStruct(HighCard);
	}

	// 分析牌型
	// 返回值为CardsStruct类型，表示牌型
	// 如果牌型为同花，返回Flush
	// 如果牌型为顺子，返回Straight
	// 如果牌型为四炸，返回Four
	// 如果牌型为三拖二，返回FullHouse
	// 如果牌型为三炸，返回Three
	// 如果牌型为两对，返回TwoPairs
	// 如果牌型为一对，返回Pair
	// 如果牌型为散牌，返回-1

	std::sort(cards.begin(), cards.end(), [](PockerCard const &a, PockerCard const &b) {
		return a.number != b.number ? a.number < b.number : (a.suit < b.suit);
	});

	// 首先检查同花顺
	Suits firstSuit = cards[0].suit;
	bool checkFlag = true;
	for (auto i = cards.begin(); i != cards.end(); ++i) {
		if (i->suit != firstSuit) {
			checkFlag = false;
			break;
		}
		if (i->number != cards[0].number + (i - cards.begin())) {
			checkFlag = false;
			break;
		}
	}
	if (checkFlag) {
		return CardsStruct(StraightFlush);
	}
	// 检查四炸
	checkFlag = false;
	if (cards[0].number == cards[3].number || cards[1].number == cards[4].number) {
		checkFlag = true;
	}
	if (checkFlag) {
		return CardsStruct(Four);
	}
	// 检查三拖二
	checkFlag = false;
	if (cards[0].number == cards[2].number && cards[3].number == cards[4].number) {
		checkFlag = true;
	}
	if (cards[0].number == cards[1].number && cards[2].number == cards[4].number) {
		checkFlag = true;
	}
	if (checkFlag) {
		return CardsStruct(FullHouse);
	}
	// 检查同花
	checkFlag = true;
	for (auto i = cards.begin(); i != cards.end(); ++i) {
		if (i->suit != cards[0].suit) {
			checkFlag = false;
			break;
		}
	}
	if (checkFlag) {
		return CardsStruct(Flush);
	}
	// 检查顺子
	checkFlag = true;
	for (auto i = cards.begin(); i != cards.end(); ++i) {
		if (i->number != cards[0].number + (i - cards.begin())) {
			checkFlag = false;
			break;
		}
	}
	if (checkFlag) {
		return CardsStruct(Straight);
	}
	// 检查三炸
	checkFlag = false;
	if (cards[0].number == cards[2].number || cards[1].number == cards[3].number || cards[2].number == cards[4].number) {
		checkFlag = true;
	}
	if (checkFlag) {
		return CardsStruct(Three);
	}
	// 检查两对
	checkFlag = false;
	if (cards[0].number == cards[1].number && cards[2].number == cards[3].number) {
		checkFlag = true;
	}
	if (cards[0].number == cards[1].number && cards[3].number == cards[4].number) {
		checkFlag = true;
	}
	if (cards[1].number == cards[2].number && cards[3].number == cards[4].number) {
		checkFlag = true;
	}
	if (checkFlag) {
		return CardsStruct(TwoPairs);
	}
	// 检查一对
	checkFlag = false;
	for (int i = 0; i < 4; i++) {
		if (cards[i].number == cards[i + 1].number) {
			checkFlag = true;
			break;
		}
	}
	if (checkFlag) {
		return CardsStruct(Pair);
	}
	// 散牌
	return CardsStruct(HighCard);
}
std::string GetString(CardsStruct cardType) {
	switch (cardType) {
		case StraightFlush:
			return "同花顺";
		case Four:
			return "四炸";
		case FullHouse:
			return "三拖二";
		case Flush:
			return "同花";
		case Straight:
			return "顺子";
		case Three:
			return "三炸";
		case TwoPairs:
			return "两对";
		case Pair:
			return "一对";
		default:
			return "散牌";
	}
}
