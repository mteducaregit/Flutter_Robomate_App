import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../repository/roboappstore_repository.dart';
import 'boarddetails_event.dart';
import 'boarddetails_state.dart';

class BoardDetailsBloc extends Bloc<BoardDetailsEvent, BoardDetailsState> {
  final RoboAppstoreRepository repository;

  BoardDetailsBloc(this.repository) : super(BoardDetailsInitial()) {
    on<FetchBoardDetails>(_onFetchBoardDetails);
  }

  Future<void> _onFetchBoardDetails(
      FetchBoardDetails event, Emitter<BoardDetailsState> emit) async {
    emit(BoardDetailsLoading());
    try {
      final boards = await repository.fetchBoardDetails(event.courseCode);
      emit(BoardDetailsLoaded(boards));
    } catch (e) {
      emit(BoardDetailsError(e.toString()));
    }
  }
}
