import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:islamic_quiz/models/timer_model.dart';

class TimerState {
  final int secondsLeft;
  final bool isRunning;

  TimerState({required this.isRunning, required this.secondsLeft});

  TimerState copyWith({int? secondsLeft, bool? isRunning}) {
    return TimerState(
      isRunning: isRunning ?? this.isRunning,
      secondsLeft: secondsLeft ?? this.secondsLeft,
    );
  }
}

class TimerController extends StateNotifier<TimerState> {
  TimerController() : super(TimerState(isRunning: false, secondsLeft: 15)) {
    _init();
  }

  Timer? _timer;

  Future<void> _init() async {
    final seconds = await TimerModel.getTimer();
    state = state.copyWith(secondsLeft: seconds);
  }

  Future<void> start({int? from}) async {
    _timer?.cancel();
    final seconds = from ?? await TimerModel.getTimer();
    state = TimerState(isRunning: true, secondsLeft: seconds);

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.secondsLeft <= 1) {
        timer.cancel();
        state = state.copyWith(secondsLeft: 0, isRunning: false);
      } else {
        state = state.copyWith(secondsLeft: state.secondsLeft - 1);
      }
    });
  }

  void stop() {
    _timer?.cancel();
    state = state.copyWith(isRunning: false);
  }

  Future<void> reset() async {
    _timer?.cancel();
    final seconds = await TimerModel.getTimer();
    state = TimerState(isRunning: false, secondsLeft: seconds);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final timerProvider = StateNotifierProvider<TimerController, TimerState>(
  (ref) => TimerController(),
);
