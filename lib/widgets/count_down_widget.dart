import 'package:flutter/material.dart';

class CountDownWidget extends StatelessWidget {
  const CountDownWidget({super.key, required this.countdown});
  final int countdown;
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black54,
      child: Center(
        child: Text(
          "$countdown",
          style: const TextStyle(
            fontSize: 100,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
