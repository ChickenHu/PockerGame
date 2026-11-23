import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'bridge.dart';

void main() => runApp(const MainApp());

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Noto Sans SC',
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF808000)),
      ),
      home: const _PokerTable(),
    );
  }
}

class _PokerTable extends StatefulWidget {
  const _PokerTable();

  @override
  State<_PokerTable> createState() => _PokerTableState();
}

class _PokerTableState extends State<_PokerTable> {
  int _playerCount = 2;
  int _roundLimit = 10;
  int _initialMoney = 1000;
  final _betController = TextEditingController(text: '100');
  String? _betError;
  bool _inGame = false;
  bool _active = false;
  Timer? _turnTimer;
  bool _betweenTurns = false;
  String? _error;
  String _result = '';

  void _update(VoidCallback action) {
    setState(() {
      try {
        action();
        _error = null;
      } catch (error) {
        _error = '游戏内核操作失败：$error';
      }
    });
  }

  void _createGame() => _update(() {
    if (gameConfigure(_playerCount, _roundLimit, _initialMoney) != 1) {
      throw StateError('无法创建牌局');
    }
    _inGame = true;
  });

  void _returnToSetup() => _update(() {
    _turnTimer?.cancel();
    _betweenTurns = false;
    gameDestroy();
    _inGame = false;
    _active = false;
    _result = '';
  });

  void _start() => _update(() {
    if (gameStartRound() != 1) throw StateError('无法开始回合');
    _active = true;
    _betError = null;
    _result = '';
    _runCurrentTurn();
  });

  void _act(int Function() action) => _update(() {
    if (!_active || _betweenTurns) return;
    if (action() != 1) throw StateError('操作被拒绝');
    _scheduleNextTurn();
  });

  void _placeBet(int index) {
    final amount = int.tryParse(_betController.text);
    final money = gameGetMoney(index);
    if (amount == null || amount <= 0 || amount > money) {
      setState(() => _betError = '请输入 1～$money 的整数');
      return;
    }
    setState(() => _betError = null);
    _act(() => gamePlaceBet(index, amount));
  }

  void _runCurrentTurn() {
    final current = gameGetCurrentPlayer();
    if (current >= 0 && gameGetIsAI(current) == 1) {
      if (gameDealAIPlayer() != 1) throw StateError('AI 操作失败');
      _scheduleNextTurn();
    }
  }

  void _scheduleNextTurn() {
    _turnTimer?.cancel();
    _betweenTurns = gameGetCurrentPlayer() >= 0;
    if (!_betweenTurns) return;
    _turnTimer = Timer(const Duration(seconds: 1), () {
      if (!mounted || !_inGame || !_active) return;
      _update(() {
        _betweenTurns = false;
        _runCurrentTurn();
      });
    });
  }

  void _settle() => _update(() {
    final winner = gameSettleRound();
    if (winner < -1) throw StateError('无法结算回合');
    _active = false;
    _result = winner == -1 ? '所有玩家弃牌' : '玩家 ${winner + 1} 赢得底池';
  });

  @override
  void dispose() {
    _turnTimer?.cancel();
    _betController.dispose();
    if (_inGame) gameDestroy();
    super.dispose();
  }

  Widget _player(int index) {
    final money = gameGetMoney(index);
    final state = gameGetState(index);
    final isAI = gameGetIsAI(index) == 1;
    final isCurrent = _active && gameGetCurrentPlayer() == index;
    final canAct = isCurrent && !_betweenTurns && !isAI && state == 0;
    final status = switch (state) {
      1 => '已弃牌',
      2 => '已下注',
      _ => isCurrent && !_betweenTurns ? '正在操作' : '等待操作',
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '玩家 ${index + 1}（${isAI ? 'AI' : '人类'}） · 筹码 $money${_active || _result.isNotEmpty ? ' · $status' : ''}',
            ),
            if (_active || _result.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: List.generate(gameGetHandCount(index), (cardIndex) {
                  final card = gameGetHandCard(index, cardIndex);
                  return Chip(
                    label: Text(
                      gameGetCardString(card),
                      style: TextStyle(
                        color: card.suit == 1 || card.suit == 2
                            ? Colors.red.shade800
                            : null,
                      ),
                    ),
                  );
                }),
              ),
              if (!_active) Text('牌型：${gameGetHandType(index)}'),
              if (_active && !isAI) ...[
                const SizedBox(height: 8),
                SizedBox(
                  width: 240,
                  child: TextField(
                    controller: _betController,
                    enabled: canAct && money > 0,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      labelText: '下注金额',
                      helperText: '可用筹码：$money',
                      errorText: _betError,
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (_) => setState(() => _betError = null),
                    onSubmitted: (_) {
                      if (canAct && money > 0) _placeBet(index);
                    },
                  ),
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    FilledButton.tonal(
                      onPressed: canAct && money > 0
                          ? () => _placeBet(index)
                          : null,
                      child: const Text('下注'),
                    ),
                    TextButton(
                      onPressed: canAct
                          ? () => _act(() => gameDiscard(index))
                          : null,
                      child: const Text('弃牌'),
                    ),
                  ],
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _leaderboard() {
    final entries = List.generate(gameGetRankingCount(), gameGetRankingEntry);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('本局结束 · 排行榜', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            const Text('按最终筹码排名，筹码相同则并列'),
            for (final entry in entries)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Text('第 ${entry.rank} 名'),
                title: Text(
                  '玩家 ${entry.playerID + 1}（${entry.isAI == 1 ? 'AI' : '你'}）',
                ),
                trailing: Text('${entry.money} 筹码'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _setup() {
    return Scaffold(
      appBar: AppBar(title: const Text('开局设置')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(24),
            children: [
              _option('玩家人数', _playerCount, [
                2,
                3,
                4,
                5,
                6,
                7,
                8,
                9,
                10,
              ], (value) => _playerCount = value),
              _option('回合数', _roundLimit, [
                1,
                3,
                5,
                10,
                20,
                50,
              ], (value) => _roundLimit = value),
              _option('初始筹码', _initialMoney, [
                500,
                1000,
                2000,
                5000,
              ], (value) => _initialMoney = value),
              if (_error case final error?) Text(error),
              const SizedBox(height: 16),
              FilledButton(onPressed: _createGame, child: const Text('进入牌桌')),
            ],
          ),
        ),
      ),
    );
  }

  Widget _option(
    String label,
    int selected,
    List<int> values,
    ValueChanged<int> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<int>(
        initialValue: selected,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        items: [
          for (final value in values)
            DropdownMenuItem(value: value, child: Text('$value')),
        ],
        onChanged: (value) {
          if (value != null) setState(() => onChanged(value));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_inGame) return _setup();
    final ready = _error == null;
    final round = ready ? gameGetRound() : 0;
    final finished = ready && gameIsFinished() == 1;
    return Scaffold(
      appBar: AppBar(title: const Text('扑克游戏')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          if (ready) ...[
            Text(
              '回合 $round / $_roundLimit \t 底池 ${gameGetPool()} \t 牌堆 ${gameGetDeckCount()} 张',
            ),
            for (var index = 0; index < _playerCount; index++) _player(index),
            if (_active && _betweenTurns) const Text('操作完成'),
            if (_result.isNotEmpty) Text(_result),
            if (finished) _leaderboard(),
          ] else
            Text(_error!),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            children: [
              OutlinedButton(
                onPressed: _returnToSetup,
                child: const Text('返回开局设置'),
              ),
              if (_active)
                FilledButton(
                  onPressed:
                      ready &&
                          List.generate(
                            _playerCount,
                            gameGetState,
                          ).every((state) => state != 0)
                      ? _settle
                      : null,
                  child: const Text('结算回合'),
                )
              else
                FilledButton(
                  onPressed: ready && !finished ? _start : null,
                  child: const Text('开始回合'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
