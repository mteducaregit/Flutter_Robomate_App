import '../event/board_one_time_bloc.dart';

sealed class BoardEvent {}

final class getBoard extends BoardEvent {
  final BoardOneTimeBloc oneTimeBloc;
  final String boardCode;
  getBoard({required this.oneTimeBloc, required this.boardCode});
}

