import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:islamic_quiz/models/sound_model.dart';
import 'package:islamic_quiz/provider/sound_provider.dart';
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
  final SoundModel sound = SoundModel();
  double prevProgress = 1.0;

  @override
  void dispose() {
    sound.stopCountdown();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final timer = ref.watch(timerProvider);
    final secondsLeft = timer.secondsLeft;
    ref.listen<TimerState>(timerProvider, (previous, next) {
      if (next.secondsLeft <= 0 && (previous?.secondsLeft ?? 1) > 0) {
        sound.stopCountdown();
        widget.onFinished();
      }

      final soundEnabled = ref.read(soundProvider);
      if (soundEnabled &&
          next.secondsLeft > 0 &&
          next.secondsLeft <= 5 &&
          next.secondsLeft != previous?.secondsLeft) {
        sound.playCountdown();
      }
    });

    double progress = widget.totalSeconds > 0
        ? (secondsLeft / widget.totalSeconds).clamp(0.0, 1.0)
        : 0.0;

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
                value: animatedProgress,
                strokeWidth: 6,
                backgroundColor: Colors.grey.shade300,
                valueColor: AlwaysStoppedAnimation<Color>(color),
              );
            },
          ),
        ),
        Text(
          secondsLeft == 0 ? 'Off' : secondsLeft.toString().padLeft(2, '0'),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: secondsLeft == 0 ? Colors.red.shade300 : Colors.white,
          ),
        ),
      ],
    );
  }
}
