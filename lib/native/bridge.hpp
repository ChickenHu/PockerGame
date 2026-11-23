#pragma once
#include <cstdint>

extern "C" {
struct CardData {
    int32_t suit;
    int32_t number;
};

struct RankingData {
    int32_t rank;
    int32_t playerID;
    int32_t money;
    int32_t isAI;
};

__declspec(dllexport) int32_t game_is_finished();
__declspec(dllexport) int32_t game_get_ranking_count();
// Zero-based row; rank 0 / playerID -1 means unavailable or invalid index.
__declspec(dllexport) RankingData game_get_ranking_entry(int32_t index);

__declspec(dllexport) void game_reset();
__declspec(dllexport) int32_t game_configure(int32_t players, int32_t rounds, int32_t initialMoney);
__declspec(dllexport) void game_destroy();
__declspec(dllexport) int32_t game_start_round();
__declspec(dllexport) int32_t game_get_current_player();
__declspec(dllexport) int32_t game_get_is_ai(int32_t player);
__declspec(dllexport) int32_t game_deal_ai_player();
__declspec(dllexport) int32_t game_place_bet(int32_t player, int32_t amount);
__declspec(dllexport) int32_t game_discard(int32_t player);
__declspec(dllexport) int32_t game_settle_round();
__declspec(dllexport) int32_t game_get_deck_count();
__declspec(dllexport) int32_t game_get_pool();
__declspec(dllexport) int32_t game_get_round();
__declspec(dllexport) int32_t game_get_money(int32_t player);
__declspec(dllexport) int32_t game_get_state(int32_t player);
__declspec(dllexport) int32_t game_get_hand_count(int32_t player);
__declspec(dllexport) const char* game_get_hand_type(int32_t player);
__declspec(dllexport) CardData game_get_hand_card(int32_t player, int32_t index);
__declspec(dllexport) const char* game_get_card_string(CardData card);
}
