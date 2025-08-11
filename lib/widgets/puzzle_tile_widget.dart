import 'package:flutter/material.dart';
import 'package:puzzle_game/models/puzzle_item_model.dart';

class PuzzleTileWidget extends StatelessWidget {
  const PuzzleTileWidget({
    super.key,
    required this.item,
    required this.index,
    required this.handleTap,
    required this.isDisabled,
  });
  final PuzzleItemModel item;
  final int index;
  final Function(int) handleTap;
  final bool isDisabled;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isDisabled ? null : () => handleTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: isDisabled
              ? Colors.green
              : item.tapped
              ? Colors.orangeAccent
              : Colors.grey.shade300,
        ),

        child: Text(
          item.content,
          style: const TextStyle(fontSize: 30, color: Colors.black),
        ),
      ),
    );
  }
}
