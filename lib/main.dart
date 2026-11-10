import 'package:flutter/material.dart';

import 'bridge.dart';

void main() => runApp(const MainApp());

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal),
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
  int _remaining = 0;
  List<({int suit, String label})> _hand = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _update(() => gameInitCards());
  }

  void _update(VoidCallback action) {
    try {
      action();
      final remaining = gameGetDeckCount();
      final hand = List.generate(gameGetHandCount(), (index) {
        final card = gameGetHandCard(index);
        return (suit: card.suit, label: gameGetCardString(card));
      });
      setState(() {
        _remaining = remaining;
        _hand = hand;
        _error = null;
      });
    } catch (error) {
      setState(() => _error = '无法读取游戏内核：$error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final canDraw = _error == null && _remaining > 0;
    return Scaffold(
      appBar: AppBar(title: const Text('扑克牌桌')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_error case final error?)
                Text(error, textAlign: TextAlign.center)
              else ...[
                Text('剩余 $_remaining 张 · 手牌 ${_hand.length} 张'),
                const SizedBox(height: 20),
                if (_hand.isEmpty)
                  const Text('点击「发牌」抽取最多五张牌')
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      for (final card in _hand)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 28,
                            ),
                            child: Text(
                              card.label,
                              style: TextStyle(
                                fontSize: 18,
                                color: card.suit == 1 || card.suit == 2
                                    ? Colors.red.shade800
                                    : null,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                if (_remaining == 0) const Text('牌堆已空，请重置牌堆'),
              ],
              const SizedBox(height: 24),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  OutlinedButton(
                    onPressed: () => _update(gameInitCards),
                    child: const Text('重置牌堆'),
                  ),
                  OutlinedButton(
                    onPressed: canDraw && _remaining > 1
                        ? () => _update(gameShuffleCards)
                        : null,
                    child: const Text('洗牌'),
                  ),
                  FilledButton(
                    onPressed: canDraw ? () => _update(gameDrawCards) : null,
                    child: const Text('发牌'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
