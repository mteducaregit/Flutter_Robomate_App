import '../event/boardDetails_one_time_bloc.dart';

sealed class BoardDetailsEvent {}

final class fetchBoardDetails extends BoardDetailsEvent {
  final BoardDetailsOneTimeBloc oneTimeBloc;
  final String courseCode;
  fetchBoardDetails({required this.oneTimeBloc, required this.courseCode});
}
