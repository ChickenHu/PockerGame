#include "game.hpp"
#include "bridge.hpp"
#include "card.hpp"
#include <algorithm>
#include <memory>

Game *GameInstance = nullptr;

void Game::ResetCards() {
	InitCards(deck);
	trash_deck.clear();
	ClearHands();
}

void Game::ShuffleDeck() { ShuffleCards(deck, rng); }
void Game::DealTo(Player &player) { DrawCards(deck, player.handCards); }
int32_t Game::DeckCount() const { return static_cast<int32_t>(deck.size()); }
Player &Game::GetPlayer(std::size_t index) { return players.at(index); }

void Game::ClearHands() {
	for (auto &player : players)
		player.handCards.clear();
}

void InitGame(int playerNum, int round, int initialMoney) {
	auto game = std::make_unique<Game>(playerNum, round, initialMoney);
	game->ResetCards();
	game->ShuffleDeck();
	DestroyGame();
	GameInstance = game.release();
}

void DestroyGame() {
	delete GameInstance;
	GameInstance = nullptr;
}

bool Game::InitRound() {
	if (roundActive || currentRound >= roundCount || players.empty())
		return false;
	for (auto &player : players) {
		trash_deck.insert(trash_deck.end(), player.handCards.begin(), player.handCards.end());
		player.handCards.clear();
		player.state = Player::Waiting;
	}

	const auto needed = players.size() * 5;
	if (deck.size() + trash_deck.size() < needed)
		return false;
	if (deck.size() < needed) {
		deck.insert(deck.end(), trash_deck.begin(), trash_deck.end());
		trash_deck.clear();
		ShuffleDeck();
	}

	for (auto &player : players)
		DealTo(player);
	++currentRound;
	currentPlayer = 0;
	roundActive = true;
	return true;
}

bool Game::PlaceBet(Player &player, int amount) {
	if (CurrentPlayer() < 0 || &player != &players[currentPlayer] || player.state != Player::Waiting || amount <= 0 ||
		player.money == 0)
		return false;

	amount = std::min(amount, player.money);
	player.money -= amount;
	pool += amount;
	player.state = Player::Betting;
	++currentPlayer;
	return true;
}

bool Game::Discard(Player &player) {
	if (CurrentPlayer() < 0 || &player != &players[currentPlayer] || player.state != Player::Waiting)
		return false;
	player.state = Player::Discard;
	++currentPlayer;
	return true;
}

int Game::SettleRound() {
	if (!roundActive || std::ranges::any_of(players, [](const Player &player) {
			return player.state == Player::Waiting;
		}))
		return -2;

	Player *winner = nullptr;
	for (auto &player : players) {
		if (player.state != Player::Discard &&
			(!winner || AnalyzeCards(player.handCards) < AnalyzeCards(winner->handCards))) {
			winner = &player;
		}
	}
	if (winner)
		winner->money += pool;
	pool = 0;

	roundActive = false;
	if (Finished())
		BuildLeaderboard();
	return winner ? winner->playerID : -1;
}

void Game::BuildLeaderboard() {
	leaderboard.clear();
	for (const auto &player : players)
		leaderboard.push_back({0, player.playerID, player.money, player.isAI});
	std::sort(leaderboard.begin(), leaderboard.end(), [](const auto &a, const auto &b) {
		return a.money != b.money ? a.money > b.money : a.playerID < b.playerID;
	});
	// Equal chip totals share a rank (1, 1, 3); seats order tied entries.
	for (std::size_t i = 0; i < leaderboard.size(); ++i)
		leaderboard[i].rank = i > 0 && leaderboard[i].money == leaderboard[i - 1].money
			? leaderboard[i - 1].rank : static_cast<int>(i) + 1;
}

bool Game::DealAIPlayer() {
	if (CurrentPlayer() < 0)
		return false;
	auto &player = players[currentPlayer];
	if (!player.isAI)
		return false;
	if (player.money <= 0 || std::uniform_int_distribution<int>(0, 9-AnalyzeCards(player.handCards))(rng) == 0)
		return Discard(player);
	const int bet = player.money < 10 ? player.money :
		std::uniform_int_distribution<int>(1, player.money / 10)(rng) * 10;
	return PlaceBet(player, bet);
}
