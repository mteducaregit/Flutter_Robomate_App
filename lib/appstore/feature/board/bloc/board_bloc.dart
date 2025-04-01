import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/appstore/repository/roboappstore_repository.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/helpers/app_message.dart';

import 'board_event.dart';
import 'board_state.dart';

class BoardBlocName extends Bloc<BoardNameEvent, BoardNameState> {
  final RoboAppstoreRepository repository;

  BoardBlocName(this.repository) : super(BoardNameInitial()) {
    on<FetchBoardName>((event, emit) async {
      showLoader(event.context);
      try {
        final boards = await repository.fetchBoardName(event.boardCode);
        emit(BoardNameLoaded(boards));
      } catch (e) {
        AppMessage.errorMessage(e.toString());
      } finally{
        hideLoader(event.context);
      }
    });
  }
}
