part of 'timer_bloc.dart';

sealed class TimerState {}

final class TimerInitial extends TimerState {}

final class TimerRunning extends TimerState {
   int currentSeconds;
   int remainingSeconds;

  TimerRunning({required this.currentSeconds, required this.remainingSeconds});
}

final class TimerEnd extends TimerState {}
