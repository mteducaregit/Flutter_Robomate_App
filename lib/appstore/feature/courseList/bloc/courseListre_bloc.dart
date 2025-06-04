import 'package:appstore/appstore/repository/roboappstore_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../helpers/app_message.dart';
import '../../../repository/roboappstore_repositoryimpl.dart';
import '../event/courseList_one_time_bloc.dart';
import '../event/courseList_one_time_event.dart';
import 'courseListre_event.dart';

import 'courseListre_state.dart';

class CourseListReBloc extends Bloc<CourseListReEvent, CourseListReState> {
  final RoboAppstoreRepositoryImpl repository;

  CourseListReBloc({required this.repository})
      : super(CourseListReState.initial()) {
    on<CourseListReEvent>((event, emit) async {
      switch (event) {
        case getCourseList():
          await fetchCourseListsRe(
              oneTimeBloc: event.oneTimeBloc,
              boardCode: event.boardCode,
              emitter: emit);
          break;
      }
    });
  }

  Future fetchCourseListsRe({
    required String boardCode,
    required CourselistOneTimeBloc oneTimeBloc,
    required Emitter<CourseListReState> emitter,
  }) async {
    oneTimeBloc.add(CourselistOneTimeShowLoaderEvent());
    try {
      final courseList = await repository.fetchCourseList(boardCode: boardCode);
      if (courseList.isEmpty) {
        emit(state.copyWith(
          uiState: CourseListReEmpty(),
          courseList: [],
        ));
      } else {
        emit(state.copyWith(
          uiState: CourseListReHasData(),
          courseList: courseList,
        ));
      }
      oneTimeBloc.add(CourselistOneTimeHideLoaderEvent());
    } catch (e) {
      oneTimeBloc.add(CourselistOneTimeHideLoaderEvent());
      AppMessage.errorMessage(e.toString());
      emit(state.copyWith(
        uiState: CourseListReError(e.toString()),
        courseList: [],
      ));
      rethrow;
    }
  }
}
