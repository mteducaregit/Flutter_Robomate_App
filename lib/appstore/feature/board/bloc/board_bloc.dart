import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/appstore/repository/roboappstore_repository.dart';

import 'board_event.dart';
import 'board_state.dart';

class BoardBlocName extends Bloc<BoardNameEvent, BoardNameState> {
  final RoboAppstoreRepository repository;

  BoardBlocName(this.repository) : super(BoardNameInitial()) {
    on<FetchBoardName>((event, emit) async {
      emit(BoardNameLoading());
      try {
        final boards = await repository.fetchBoardName(event.boardCode);
        emit(BoardNameLoaded(boards));
      } catch (e) {
        emit(BoardNameError(e.toString()));
      }
    });
  }
}
