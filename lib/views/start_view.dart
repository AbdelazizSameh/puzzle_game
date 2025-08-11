import 'package:flutter/material.dart';
import 'package:puzzle_game/views/puzzle_game_view.dart';
import 'package:puzzle_game/widgets/alert_dialog_widget.dart';
import 'package:puzzle_game/widgets/custom_button.dart';

class StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade600,
      body: SafeArea(
        child: Center(
          child: Column(
            children: [
              const Spacer(),
              const Icon(Icons.extension, size: 120, color: Colors.white),
              const SizedBox(height: 20),
              const Text(
                "Puzzle Challenge",
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              const Text(
                "Test your mind & beat the clock!",
                style: TextStyle(fontSize: 18, color: Colors.white70),
                textAlign: TextAlign.center,
              ),
              const Spacer(),

              // Start Game Button
              CustomButton(
                text: "Start Game",
                color: Colors.orangeAccent,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PuzzleGame()),
                  );
                },
              ),
              const SizedBox(height: 20),

              // How to Play Button
              CustomButton(
                text: "How to Play",
                color: Colors.grey,
                onPressed: () => _showHowToPlayDialog(context),
              ),

              const SizedBox(height: 50),
            ],
          ),
        ),
      ),
    );
  }

  void _showHowToPlayDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialogWidget(
          title: "How to Play",
          content: """
1- Tap two tiles to swap them.  
2- Arrange tiles in the correct order.  
3- Beat the clock with min elapsed time! .
4- Use Shuffle to restart anytime.
    
💡Tip: Focus row by row for faster solving.
    """,
          buttonText: "Got it!",
          textColor: Colors.white,
          backgroundColor: Colors.grey.shade600,
        );
      },
    );
  }
}
