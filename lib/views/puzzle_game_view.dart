import 'dart:async';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:puzzle_game/models/puzzle_item_model.dart';
import 'package:puzzle_game/widgets/count_down_widget.dart';
import 'package:puzzle_game/widgets/custom_button.dart';
import 'package:puzzle_game/widgets/puzzle_tile_widget.dart';
import 'package:puzzle_game/widgets/timer_widget.dart';

class PuzzleGame extends StatefulWidget {
  const PuzzleGame({super.key});
  @override
  State<PuzzleGame> createState() => _PuzzleGameState();
}

class _PuzzleGameState extends State<PuzzleGame> {
  late ConfettiController _confettiController;
  final List<PuzzleItemModel> _puzzleTiles = List.generate(
    9,
    (i) => PuzzleItemModel(content: '$i'),
  );
  final List<int> _selectedIndexes = [];

  bool _hasWon = false;
  bool _startTimer = false;
  bool _resetTimer = false;
  bool _countdownVisible = true;

  int _countdown = 3;
  int _movesCount = 0;

  Duration _elapsedTime = Duration.zero;

  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 10),
    );
    _initializeGame(startCountdown: false);
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _confettiController.dispose();
    super.dispose();
  }

  void _initializeGame({bool startCountdown = true}) {
    setState(() {
      _puzzleTiles.shuffle();
      for (var tile in _puzzleTiles) {
        tile.tapped = false;
      }
      _hasWon = false;
      _selectedIndexes.clear();
      _resetTimer = true;
      _startTimer = false;
      _movesCount = 0;
      _elapsedTime = Duration.zero;
    });

    Future.delayed(const Duration(milliseconds: 1), () {
      setState(() {
        _resetTimer = false;
        if (startCountdown) _startCountdown();
      });
    });
  }

  void _startCountdown() {
    setState(() {
      _countdownVisible = true;
      _startTimer = false;
      _countdown = 3;
    });

    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown == 1) {
        timer.cancel();
        setState(() {
          _countdownVisible = false;
          _startTimer = true;
        });
      } else {
        setState(() => _countdown--);
      }
    });
  }

  bool _checkWin() {
    for (int i = 0; i < _puzzleTiles.length; i++) {
      if (_puzzleTiles[i].content != '$i') return false;
    }
    return true;
  }

  void _handleTap(int index) {
    if (_hasWon || _countdownVisible) return;

    setState(() {
      _puzzleTiles[index].tapped = !_puzzleTiles[index].tapped;
      _selectedIndexes.add(index);

      if (_selectedIndexes.length == 2) {
        final first = _selectedIndexes[0];
        final second = _selectedIndexes[1];

        if (first != second) {
          _swapTiles(first, second);
        } else {
          _puzzleTiles[first].tapped = false;
        }

        _selectedIndexes.clear();

        if (_checkWin()) {
          _onWin();
        }
      }
    });
  }

  void _swapTiles(int first, int second) {
    final temp = _puzzleTiles[first];
    _puzzleTiles[first] = _puzzleTiles[second];
    _puzzleTiles[second] = temp;

    _puzzleTiles[first].tapped = false;
    _puzzleTiles[second].tapped = false;

    setState(() {
      _movesCount++;
    });
  }

  void _onWin() {
    setState(() {
      _hasWon = true;
      _resetTimer = true;
      _startTimer = false;
    });

    Future.delayed(const Duration(milliseconds: 50), () {
      setState(() => _resetTimer = false);
    });

    _confettiController.play();

    int bursts = 0;
    Timer.periodic(const Duration(seconds: 1), (timer) {
      bursts++;
      if (bursts >= 3) {
        _confettiController.stop();
        timer.cancel();
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.green,
        content: Text(
          '🎉 Puzzle Solved!\n'
          'Number of moves: $_movesCount\n'
          'Time elapsed: ${_formatDuration(_elapsedTime)}',
          style: const TextStyle(fontSize: 14),
        ),
      ),
    );
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return '${twoDigits(d.inHours)}:${twoDigits(d.inMinutes.remainder(60))}:${twoDigits(d.inSeconds.remainder(60))}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade600,
      appBar: AppBar(
        backgroundColor: Colors.grey.shade800,
        foregroundColor: Colors.white,
        elevation: 2,
        centerTitle: true,
        title: TextButton(
          onPressed: () => _initializeGame(),
          child: const Text(
            'Shuffle the puzzle',
            style: TextStyle(fontSize: 18, color: Colors.white),
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => _initializeGame(),
            icon: const Icon(Icons.shuffle, color: Colors.white),
            tooltip: 'Shuffle',
          ),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              const SizedBox(height: 16),
              TimerWidget(
                startTimer: _startTimer,
                fontSize: 48,
                reset: _resetTimer,
                color: Colors.white,
                onElapsedTimeChanged: (duration) {
                  setState(() {
                    _elapsedTime = duration;
                  });
                },
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GridView.builder(
                    itemCount: _puzzleTiles.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                        ),
                    itemBuilder: (_, index) => PuzzleTileWidget(
                      item: _puzzleTiles[index],
                      index: index,
                      handleTap: _handleTap,
                      isDisabled: _hasWon,
                    ),
                  ),
                ),
              ),
              Text(
                "Number of moves: $_movesCount",
                style: const TextStyle(color: Colors.white, fontSize: 20),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 60,
                  vertical: 20,
                ),
                child: CustomButton(
                  color: Colors.orangeAccent,
                  textColor: Colors.white,
                  text: 'New Game',
                  onPressed: () {
                    _initializeGame();
                    _confettiController.stop();
                  },
                ),
              ),
              const SizedBox(height: 80),
            ],
          ),
          if (_countdownVisible) CountDownWidget(countdown: _countdown),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.directional,
              shouldLoop: false,
              colors: const [
                Colors.green,
                Colors.blue,
                Colors.pink,
                Colors.orange,
                Colors.purple,
                Colors.yellow,
              ],
              emissionFrequency: 0.2,
              numberOfParticles: 2,
              maxBlastForce: 10,
              minBlastForce: 2,
              gravity: 0.05,
            ),
          ),
        ],
      ),
    );
  }
}
