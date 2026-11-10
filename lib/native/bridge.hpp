#pragma once
#include <cstdint>

#ifdef __cplusplus
extern "C" {
#endif

typedef struct {
    int32_t suit;
    int32_t number;
} CardData;

__declspec(dllexport) void game_init_cards();
__declspec(dllexport) void game_shuffle_cards();
__declspec(dllexport) void game_draw_cards();

__declspec(dllexport) int32_t game_get_deck_count();
__declspec(dllexport) int32_t game_get_hand_count();
__declspec(dllexport) CardData game_get_hand_card(int32_t index);
__declspec(dllexport) const char* game_get_card_string(CardData card);

#ifdef __cplusplus
}
#endif