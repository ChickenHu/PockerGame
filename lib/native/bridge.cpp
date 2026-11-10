#include "bridge.hpp"
#include "card.hpp"

void game_init_cards() {
    InitCards();
}

void game_shuffle_cards() {
    ShuffleCards();
}

void game_draw_cards() {
    DrawCards();
}

int32_t game_get_deck_count() {
    return GetDeckCount();
}

int32_t game_get_hand_count() {
    return static_cast<int32_t>(GetHandCards().size());
}

CardData game_get_hand_card(int32_t index) {
    const auto& hand = GetHandCards();
    if (index < 0 || static_cast<std::size_t>(index) >= hand.size()) {
        return {-1, 0};
    }
    const auto& card = hand[index];
    return {card.suit, card.number};
}

const char* game_get_card_string(CardData card) {
    // Borrowed UTF-8 string, valid until the next call on this thread.
    thread_local std::string label;
    label = GetCard(PockerCard{Suits(card.suit), card.number});
    return label.c_str();
}
