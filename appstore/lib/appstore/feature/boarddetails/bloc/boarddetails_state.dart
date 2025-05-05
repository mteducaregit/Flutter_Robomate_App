import 'package:equatable/equatable.dart';
import 'package:mtcomman/models/boarddetails_model.dart';


abstract class BoardDetailsState extends Equatable {
  const BoardDetailsState();
  @override
  List<Object?> get props => [];
}

class BoardDetailsInitial extends BoardDetailsState {}

class BoardDetailsLoading extends BoardDetailsState {}

class BoardDetailsLoaded extends BoardDetailsState {
  final List<BoardDetailsModel> boards;

  const BoardDetailsLoaded(this.boards);

  @override
  List<Object?> get props => [boards];
}

class BoardDetailsError extends BoardDetailsState {
  final String message;

  const BoardDetailsError(this.message);

  @override
  List<Object?> get props => [message];
}
