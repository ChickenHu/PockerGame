#pragma once
#include "card.hpp"

class Player {
	public:
	enum PlayerState {
		Waiting,
		Discard,
		Betting
	} state;
	bool isAI = false;
	std::vector<PockerCard> handCards;
	int playerID;
	int money;
	Player(PlayerState initialState, int id, bool isAI, int initialMoney = 1000) {
		this->state = initialState;
		this->playerID = id;
		this->money = initialMoney;
		this->isAI = isAI;
			this->handCards.reserve(5);
	}

	~Player() { this->handCards.clear(); }

	private:
};

struct LeaderboardEntry {
	int rank;
	int playerID;
	int money;
	bool isAI;
};

class Game {
	public:
	Game(int playerNum, int round, int initialMoney = 1000) {
		this->playerCount = playerNum;
		this->roundCount = round;
		this->currentRound = 0;
		this->pool = 0;
		this->players.reserve(playerNum);
		int playerSeat = std::uniform_int_distribution<int>(0, playerNum - 1)(rng);
		for (int i = 0; i < playerNum; i++) {
			this->players.emplace_back(Player::Waiting, i, i != playerSeat, initialMoney);
		}
	}
	bool InitRound();
	void ResetCards();
	void ShuffleDeck();
	void DealTo(Player &player);
	int32_t DeckCount() const;
	Player &GetPlayer(std::size_t index);
	void ClearHands();
	bool PlaceBet(Player &player, int amount);
	bool DealAIPlayer();
	int CurrentPlayer() const { return roundActive && currentPlayer < playerCount ? currentPlayer : -1; }
	int SettleRound();
	int PlayerCount() const { return playerCount; }
	int Pool() const { return pool; }
	bool RoundActive() const { return roundActive; }
	bool Finished() const { return currentRound >= roundCount && !roundActive; }
	const std::vector<LeaderboardEntry> &Leaderboard() const { return leaderboard; }
	int CurrentRound() const { return currentRound; }
	bool Discard(Player &player);

	private:
	void BuildLeaderboard();
	std::vector<LeaderboardEntry> leaderboard;
	int playerCount;
	int roundCount;
	int currentRound;
	int pool;
	bool roundActive = false;
	int currentPlayer = 0;
	std::vector<Player> players;
	std::vector<PockerCard> deck;
	std::vector<PockerCard> trash_deck;
	std::mt19937 rng{std::random_device{}()};
};

extern Game *GameInstance;
void InitGame(int playerNum, int round, int initialMoney);
void DestroyGame();
