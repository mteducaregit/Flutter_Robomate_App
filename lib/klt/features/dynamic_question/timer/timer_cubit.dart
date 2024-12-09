import 'dart:async';
import 'dart:ui';

import 'package:flutter_bloc/flutter_bloc.dart';

part 'timer_cubic_state.dart';

class TimerCubit extends Cubit<TimerCubicState> {
  Timer? _timer;

  TimerCubit() : super(TimerCubicState(totalSecond: 0, countDownSecond: 0));

  void start({required int totalSecond, required VoidCallback onTimeUp}) {
    const oneSecond = Duration(seconds: 1);
    _timer?.cancel();
    emit(TimerCubicState(
        totalSecond: totalSecond, countDownSecond: totalSecond));
    _timer = Timer.periodic(oneSecond, (countDown) {
      int countDownSecond = countDown.tick;

      if (countDownSecond < totalSecond) {
        // update state
        emit(TimerCubicState(
            totalSecond: totalSecond,
            countDownSecond: totalSecond - countDownSecond));
      } else {
        _timer?.cancel();
        onTimeUp();
      }
    });
  }

  int end() {
    int spent = state.totalSecond - state.countDownSecond;
    _timer?.cancel();
    emit(TimerCubicState(totalSecond: 0, countDownSecond: 0));
    return spent;
  }
}
