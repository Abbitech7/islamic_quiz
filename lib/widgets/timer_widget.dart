import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:islamic_quiz/provider/timer_provider.dart';

class TimerWidget extends ConsumerStatefulWidget {
  final VoidCallback onFinished;
  final int totalSeconds;

  const TimerWidget({
    super.key,
    required this.onFinished,
    required this.totalSeconds,
  });

  @override
  ConsumerState<TimerWidget> createState() => _TimerWidgetState();
}

class _TimerWidgetState extends ConsumerState<TimerWidget> {
  @override
  Widget build(BuildContext context) {
    final timer = ref.watch(timerProvider);
    final secondsLeft = timer.secondsLeft;

    ref.listen<TimerState>(timerProvider, (previous, next) {
      if (next.secondsLeft == 0 && previous?.secondsLeft != 0) {
        widget.onFinished();
      }
    });

    final progress = secondsLeft / widget.totalSeconds;
    final color = secondsLeft <= 5
        ? Colors.red.shade300
        : Colors.green.shade300;

    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 50,
          height: 50,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 1.0, end: progress),
            duration: const Duration(seconds: 1),
            curve: Curves.easeIn,
            builder: (context, animatedProgress, _) {
              return CircularProgressIndicator(
                value: secondsLeft == 0 ? 1 : animatedProgress,
                strokeWidth: 6,
                backgroundColor: Colors.grey.shade300,
                valueColor: AlwaysStoppedAnimation<Color>(color),
              );
            },
          ),
        ),
        Text(
          secondsLeft == 0 ? 'Off' : secondsLeft.toString().padLeft(2, '0'),
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}
