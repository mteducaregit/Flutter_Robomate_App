import '../boardName_model.dart';

abstract class BoardNameState {}

class BoardNameInitial extends BoardNameState {}

/*
class BoardNameLoading extends BoardNameState {}
*/

class BoardNameLoaded extends BoardNameState {
  final List<BoardNameModel> boards;
  BoardNameLoaded(this.boards);
}

/*class BoardNameError extends BoardNameState {
  final String message;
  BoardNameError(this.message);
}*/
