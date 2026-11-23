#include "bridge.hpp"
#include "card.hpp"
#include "game.hpp"

namespace {
Player *FindPlayer(int32_t index) {
	if (!GameInstance || index < 0 || index >= GameInstance->PlayerCount())
		return nullptr;
	return &GameInstance->GetPlayer(index);
}
} // namespace

void game_reset() { game_configure(2, 10, 1000); }

int32_t game_configure(int32_t players, int32_t rounds, int32_t initialMoney) {
	if (players < 2 || players > 10 || rounds < 1 || rounds > 50 ||
		initialMoney < 1 || initialMoney > 5000)
		return 0;
	try {
		InitGame(players, rounds, initialMoney);
		return 1;
	} catch (...) {
		return 0;
	}
}
void game_destroy() { DestroyGame(); }

int32_t game_is_finished() { return GameInstance && GameInstance->Finished(); }

int32_t game_get_ranking_count() {
	return GameInstance && GameInstance->Finished()
		? static_cast<int32_t>(GameInstance->Leaderboard().size()) : 0;
}

RankingData game_get_ranking_entry(int32_t index) {
	if (index < 0 || index >= game_get_ranking_count())
		return {0, -1, 0, 0};
	const auto &entry = GameInstance->Leaderboard()[index];
	return {entry.rank, entry.playerID, entry.money, entry.isAI ? 1 : 0};
}

int32_t game_start_round() {
	return GameInstance && GameInstance->InitRound();
}

int32_t game_place_bet(int32_t index, int32_t amount) {
	auto *player = FindPlayer(index);
	return player && !player->isAI && GameInstance->PlaceBet(*player, amount);
}

int32_t game_discard(int32_t index) {
	auto *player = FindPlayer(index);
	return player && !player->isAI && GameInstance->Discard(*player);
}

int32_t game_get_current_player() {
	return GameInstance ? GameInstance->CurrentPlayer() : -1;
}

int32_t game_get_is_ai(int32_t index) {
	auto *player = FindPlayer(index);
	return player && player->isAI;
}

int32_t game_deal_ai_player() {
	return GameInstance && GameInstance->DealAIPlayer();
}

int32_t game_settle_round() {
	return GameInstance ? GameInstance->SettleRound() : -2;
}

int32_t game_get_deck_count() { return GameInstance ? GameInstance->DeckCount() : 0; }
int32_t game_get_pool() { return GameInstance ? GameInstance->Pool() : 0; }
int32_t game_get_round() { return GameInstance ? GameInstance->CurrentRound() : 0; }

int32_t game_get_money(int32_t index) {
	auto *player = FindPlayer(index);
	return player ? player->money : 0;
}

int32_t game_get_state(int32_t index) {
	auto *player = FindPlayer(index);
	return player ? player->state : -1;
}

int32_t game_get_hand_count(int32_t index) {
	auto *player = FindPlayer(index);
	return player ? static_cast<int32_t>(player->handCards.size()) : 0;
}

CardData game_get_hand_card(int32_t index, int32_t cardIndex) {
	auto *player = FindPlayer(index);
	if (player == nullptr || (player->isAI && GameInstance->RoundActive()) || cardIndex < 0 ||
		static_cast<std::size_t>(cardIndex) >= player->handCards.size()) {
		return {.suit = -1, .number = 0};
	}
	const auto &card = player->handCards[cardIndex];
	return {.suit = card.suit, .number = card.number};
}

const char *game_get_card_string(CardData card) {
	thread_local std::string label;
	if (card.suit == -1) {
		return "****";
	}
	label = GetCard(PockerCard{.suit = Suits(card.suit), .number = card.number});
	return label.c_str();
}

const char *game_get_hand_type(int32_t index) {
	thread_local std::string label;
	auto *player = FindPlayer(index);
	if (!player || player->handCards.size() != 5 ||
		(player->isAI && GameInstance->RoundActive()))
		return "";
	label = GetString(AnalyzeCards(player->handCards));
	return label.c_str();
}
