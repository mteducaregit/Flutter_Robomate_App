import 'package:equatable/equatable.dart';

abstract class BoardDetailsEvent extends Equatable {
  const BoardDetailsEvent();
  @override
  List<Object?> get props => [];
}

class FetchBoardDetails extends BoardDetailsEvent {
  final String courseCode;

  const FetchBoardDetails(this.courseCode);

  @override
  List<Object?> get props => [courseCode];
}
