import 'dart:async';

import 'package:flutter/material.dart';

class TimerWidget extends StatefulWidget {
  const TimerWidget({
    super.key,
    required this.startTimer,
    required this.reset,
    this.fontSize = 16,
    this.fontWeight = FontWeight.bold,
    this.color = Colors.black,
    this.animationDuration = const Duration(milliseconds: 250),
    this.transitionBuilder,
    this.onElapsedTimeChanged,
  });
  final bool startTimer;
  final bool reset;
  final double fontSize;
  final FontWeight fontWeight;
  final Color color;
  final Duration animationDuration;
  final Widget Function(Widget, Animation<double>)? transitionBuilder;
  final void Function(Duration elapsed)? onElapsedTimeChanged;

  @override
  State<TimerWidget> createState() => _TimerWidgetState();
}

class _TimerWidgetState extends State<TimerWidget> {
  int hours = 0, minutes = 0, seconds = 0;
  Timer? _timer;

  @override
  void didUpdateWidget(TimerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.reset && !oldWidget.reset) _resetTimer();
    if (widget.startTimer != oldWidget.startTimer) {
      widget.startTimer ? _startTimer() : _stopTimer();
    }
  }

  void _startTimer() {
    if (_timer?.isActive ?? false) return;
    _timer = Timer.periodic(const Duration(seconds: 1), _onTick);
  }

  void _stopTimer() => _timer?.cancel();

  void _resetTimer() {
    _stopTimer();
    setState(() => hours = minutes = seconds = 0);
  }

  void _onTick(Timer timer) {
    setState(() {
      seconds++;
      if (seconds >= 60) {
        seconds = 0;
        minutes++;
      }
      if (minutes >= 60) {
        minutes = 0;
        hours++;
      }
      widget.onElapsedTimeChanged?.call(
        Duration(hours: hours, minutes: minutes, seconds: seconds),
      );
    });
  }

  String _twoDigits(int n) => n.toString().padLeft(2, '0');

  @override
  void dispose() {
    _stopTimer();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final transition =
        widget.transitionBuilder ??
        (child, animation) => ScaleTransition(
          scale: CurvedAnimation(parent: animation, curve: Curves.easeInSine),
          child: FadeTransition(opacity: animation, child: child),
        );

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        DigitDisplay(
          text: _twoDigits(hours),
          id: 'h',
          fontSize: widget.fontSize,
          fontWeight: widget.fontWeight,
          color: widget.color,
          duration: widget.animationDuration,
          transitionBuilder: transition,
        ),
        SeparatorWidget(
          fontSize: widget.fontSize,
          fontWeight: widget.fontWeight,
          color: widget.color,
        ),
        DigitDisplay(
          text: _twoDigits(minutes),
          id: 'm',
          fontSize: widget.fontSize,
          fontWeight: widget.fontWeight,
          color: widget.color,
          duration: widget.animationDuration,
          transitionBuilder: transition,
        ),
        SeparatorWidget(
          fontSize: widget.fontSize,
          fontWeight: widget.fontWeight,
          color: widget.color,
        ),
        DigitDisplay(
          text: _twoDigits(seconds),
          id: 's',
          fontSize: widget.fontSize,
          fontWeight: widget.fontWeight,
          color: widget.color,
          duration: widget.animationDuration,
          transitionBuilder: transition,
        ),
      ],
    );
  }
}

class DigitDisplay extends StatelessWidget {
  final String text;
  final String id;
  final double fontSize;
  final FontWeight fontWeight;
  final Color color;
  final Duration duration;
  final Widget Function(Widget, Animation<double>) transitionBuilder;
  const DigitDisplay({
    super.key,
    required this.text,
    required this.id,
    required this.fontSize,
    required this.fontWeight,
    required this.color,
    required this.duration,
    required this.transitionBuilder,
  });
  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: duration,
      transitionBuilder: transitionBuilder,
      child: Text(
        text,
        key: ValueKey('$id-$text'),
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: color,
        ),
      ),
    );
  }
}

class SeparatorWidget extends StatelessWidget {
  final double fontSize;
  final FontWeight fontWeight;
  final Color color;
  const SeparatorWidget({
    super.key,
    required this.fontSize,
    required this.fontWeight,
    required this.color,
  });
  @override
  Widget build(BuildContext context) {
    return Text(
      ':',
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
      ),
    );
  }
}
