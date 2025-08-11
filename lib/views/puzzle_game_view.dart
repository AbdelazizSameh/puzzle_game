import 'dart:async';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:puzzle_game/models/puzzle_item_model.dart';
import 'package:puzzle_game/widgets/alert_dialog_widget.dart';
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
  late ConfettiController _centerController;
  final List<PuzzleItemModel> puzzleTiles = List.generate(
    9,
    (i) => PuzzleItemModel(content: '$i'),
  );
  List<int> selectedIndexes = [];
  bool hasWon = false;
  bool startTimer = false;
  bool resetTimer = false;
  int countdown = 3;
  int movesCount = 0;
  bool countdownVisible = true;
  Timer? _countdownTimer;
  Duration elapsedTime = Duration.zero;

  @override
  void initState() {
    super.initState();
    shuffleTiles(start: false);
    _startCountdown();
    _centerController = ConfettiController(
      duration: const Duration(seconds: 10),
    );
  }

  void _startCountdown() {
    setState(() {
      countdownVisible = true;
      startTimer = false;
      countdown = 3;
    });
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (countdown == 1) {
        timer.cancel();
        setState(() {
          countdownVisible = false;
          startTimer = true;
        });
      } else {
        setState(() => countdown--);
      }
    });
  }

  void shuffleTiles({bool start = true}) {
    setState(() {
      puzzleTiles.shuffle();
      for (var tile in puzzleTiles) {
        tile.tapped = false;
      }
      hasWon = false;
      selectedIndexes.clear();
      resetTimer = true;
      startTimer = false;
    });

    Future.delayed(const Duration(milliseconds: 1), () {
      setState(() {
        resetTimer = false;
        if (start) _startCountdown();
      });
    });
  }

  bool checkWin() =>
      puzzleTiles.asMap().entries.every((e) => e.value.content == '${e.key}');

  void handleTap(int index) {
    if (hasWon || countdownVisible) return;

    setState(() {
      puzzleTiles[index].tapped = !puzzleTiles[index].tapped;
      selectedIndexes.add(index);

      if (selectedIndexes.length == 2) {
        if (selectedIndexes[0] != selectedIndexes[1]) {
          _swapTiles(selectedIndexes[0], selectedIndexes[1]);
        } else {
          puzzleTiles[selectedIndexes[0]].tapped = false;
        }
        selectedIndexes.clear();

        if (checkWin()) {
          _onWin();
        }
      }
    });
  }

  void _swapTiles(int first, int second) {
    final temp = puzzleTiles[first];
    puzzleTiles[first] = puzzleTiles[second];
    puzzleTiles[second] = temp;
    puzzleTiles[first].tapped = false;
    puzzleTiles[second].tapped = false;
    setState(() {
      movesCount++;
    });
  }

  void _onWin() {
    setState(() {
      hasWon = true;
      resetTimer = true;
    });

    Future.delayed(const Duration(milliseconds: 50), () {
      setState(() => resetTimer = false);
    });

    int bursts = 0;
    _centerController.play();

    Timer.periodic(const Duration(milliseconds: 700), (timer) {
      bursts++;
      if (bursts >= 3) {
        _centerController.stop();
        timer.cancel();
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.green,
        content: Text(
          '🎉 Puzzle Solved!\n'
          'Number of moves: $movesCount\n'
          'Time elapsed: ${_formatDuration(elapsedTime)}',
          style: TextStyle(fontSize: 14),
        ),
      ),
    );
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final h = twoDigits(d.inHours);
    final m = twoDigits(d.inMinutes.remainder(60));
    final s = twoDigits(d.inSeconds.remainder(60));
    return '$h:$m:$s';
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _centerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade600, // match StartScreen background
      appBar: AppBar(
        backgroundColor: Colors.grey.shade800,
        foregroundColor: Colors.white,
        elevation: 2,
        centerTitle: true,
        title: TextButton(
          onPressed: shuffleTiles,
          child: const Text(
            'Shuffle the puzzle',
            style: TextStyle(fontSize: 18, color: Colors.white),
          ),
        ),
        actions: [
          IconButton(
            onPressed: shuffleTiles,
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
                startTimer: startTimer,
                fontSize: 48,
                reset: resetTimer,
                color: Colors.white,
                onElapsedTimeChanged: (duration) {
                  setState(() {
                    elapsedTime = duration;
                  });
                },
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GridView.builder(
                    itemCount: puzzleTiles.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                        ),
                    itemBuilder: (_, index) => PuzzleTileWidget(
                      item: puzzleTiles[index],
                      index: index,
                      handleTap: handleTap,
                      isDisabled: hasWon,
                    ),
                  ),
                ),
              ),
              Text(
                "Number of moves: $movesCount",
                style: TextStyle(color: Colors.white, fontSize: 20),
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
                    shuffleTiles(start: false);
                    _startCountdown();
                    _centerController.stop();

                    setState(() {
                      movesCount = 0;
                    });
                  },
                ),
              ),
              const SizedBox(height: 80),
            ],
          ),
          if (countdownVisible) CountDownWidget(countdown: countdown),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _centerController,
              blastDirectionality:
                  BlastDirectionality.explosive, // انفجار من كل الجهات
              shouldLoop: false,
              colors: const [
                Colors.green,
                Colors.blue,
                Colors.pink,
                Colors.orange,
                Colors.purple,
                Colors.yellow,
                Colors.red,
                Colors.cyan,
              ],
              emissionFrequency: 0.5,
              numberOfParticles: 20,
              maxBlastForce: 30,
              minBlastForce: 20,
              gravity: 0.5,
              particleDrag: 0.05,
            ),
          ),
        ],
      ),
    );
  }
}
