import 'package:appstore/appstore/repository/roboappstore_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../helpers/app_message.dart';
import '../../../repository/roboappstore_repositoryimpl.dart';
import '../event/board_one_time_bloc.dart';
import '../event/board_one_time_event.dart';
import 'board_event.dart';
import 'board_state.dart';

class BoardBloc extends Bloc<BoardEvent, BoardreState> {
  final RoboAppstoreRepositoryImpl repository;

  BoardBloc({required this.repository}) : super(BoardreState.initial()) {
    on<BoardEvent>((event, emit) async {
      switch (event) {
        case getBoard():
          await getBoardId(
              boardCode: event.boardCode,
              oneTimeBloc: event.oneTimeBloc,
              emitter: emit);
          break;
      }
    });
  }

  Future getBoardId({
    required BoardOneTimeBloc oneTimeBloc,
    required String boardCode,
    required Emitter<BoardreState> emitter,
  }) async {
    oneTimeBloc.add(BoardOneTimeShowLoaderEvent());
    try {
      final boardName = await repository.fetchBoardName(boardCode: boardCode);
      if (boardName.isEmpty) {
        emit(state.copyWith(
          uiState: BoardEmpty(),
          boardName: [],
        ));
      } else {
        emit(state.copyWith(
          uiState: BoardHasData(),
          boardName: boardName,
        ));
      }
    } catch (e) {
      oneTimeBloc.add(BoardOneTimeHideLoaderEvent());
      AppMessage.errorMessage(e.toString());
      rethrow;
    }
  }
}
