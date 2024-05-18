import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

part 'timer_event.dart';
part 'timer_state.dart';

class TimerBloc extends Bloc<TimerEvent, TimerState> {
  Timer? _timer;
  StreamSubscription? _subscription;

  TimerBloc() : super(TimerInitial()) {
    on<TimerEvent>((event, emit) async {
      switch (event) {
        case StartTimerEvent():
          _start(inputMinute: event.minute, emitter: emit);
          break;
        case EndTimerEvent():
          await _end(emitter: emit);
          break;
        case RunTimerEvent():
          emit(TimerRunning(
              currentSeconds: event.currentSeconds,
              remainingSeconds: event.remainingSeconds));
          break;
      }
    });
  }

  Future<void> _start(
      {required int inputMinute, required Emitter<TimerState> emitter}) async {
    int limit = inputMinute * 60;
    const oneSecond = Duration(seconds: 1);
    _timer = Timer.periodic(oneSecond, (countDown) {
      int second = countDown.tick;
      if (second < limit) {
        add(RunTimerEvent(
            currentSeconds: second, remainingSeconds: limit - second));
      } else {
        add(EndTimerEvent());
      }
    });
  }

  Future<void> _end({required Emitter<TimerState> emitter}) async {
    _timer?.cancel();
    emitter(TimerEnd());
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    _timer?.cancel();
    return super.close();
  }
}
