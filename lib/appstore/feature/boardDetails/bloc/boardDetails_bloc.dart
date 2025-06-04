import 'package:appstore/appstore/repository/roboappstore_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../helpers/app_message.dart';
import '../../../repository/roboappstore_repositoryimpl.dart';
import '../event/boardDetails_one_time_bloc.dart';
import '../event/boardDetails_one_time_event.dart';
import 'boardDetails_event.dart';
import 'boardDetails_state.dart';

class BoardDetailsBloc extends Bloc<BoardDetailsEvent, BoardDetailsState> {
  final RoboAppstoreRepositoryImpl repository;

  BoardDetailsBloc({required this.repository}) : super(BoardDetailsState()) {
    on<BoardDetailsEvent>((event, emit) async {
      switch (event) {
        case fetchBoardDetails():
          await getBoardDetails(
            courseCode: event.courseCode,
            oneTimeBloc: event.oneTimeBloc,
          );
          break;
      }
    });
  }
  Future getBoardDetails({
    required String courseCode,
    required BoardDetailsOneTimeBloc oneTimeBloc,
  }) async {
    oneTimeBloc.add(BoardDetailsOneTimeShowLoaderEvent());
    try {
      repository.fetchBoardDetails(courseCode: courseCode);
      oneTimeBloc.add(BoardDetailsOneTimeHideLoaderEvent());
    } catch (e) {
      oneTimeBloc.add(BoardDetailsOneTimeHideLoaderEvent());
      AppMessage.errorMessage(e.toString());
      rethrow;
    }
  }
}
