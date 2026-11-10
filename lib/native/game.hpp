#pragma once
#include "card.hpp"

class Player
{
public:
	std::vector<PockerCard> handCards;
	int playerID;
	Player(int id)
	{
		this->playerID = id;
		this->handCards.reserve(5);
	}

	~Player()
	{
		this->handCards.clear();
	}
private:

};


class GameStatus
{
public:
	int playerCount;
	int roundCount;
	std::vector<Player*> players;
	GameStatus(int playerNum, int round) {
		this->playerCount = playerNum;
		this->roundCount = round;
		this->players.reserve(playerNum);
		for (int i = 0; i < playerNum; i++) {
			this->players.push_back(new Player(i));
		}
	}
	~GameStatus() {
		for (auto player : players) {
			delete player;
		}
	}
private:

};
