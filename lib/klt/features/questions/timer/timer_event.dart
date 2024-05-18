part of 'timer_bloc.dart';

sealed class TimerEvent {}

final class StartTimerEvent extends TimerEvent {
  final int minute;

  StartTimerEvent({required this.minute});
}

final class EndTimerEvent extends TimerEvent {}

final class RunTimerEvent extends TimerEvent {
  int currentSeconds;
  int remainingSeconds;

  RunTimerEvent({required this.currentSeconds, required this.remainingSeconds});
}
