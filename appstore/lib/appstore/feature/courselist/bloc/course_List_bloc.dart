import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../helper/app_message.dart';
import '../../../repository/roboappstore_repositoryimpl.dart';
import '../event/courseList_one_time_bloc.dart';
import '../event/courseList_one_time_event.dart';
import 'course_List_event.dart';

import 'course_List_state.dart';

class CourseListBloc extends Bloc<CourseListEvent, CourseListState> {
  final RoboAppstoreRepositoryImpl repository;

  CourseListBloc({required this.repository})
      : super(CourseListState.initial()) {
    on<CourseListEvent>((event, emit) async {
      switch (event) {
        case fetchCourseList():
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
    required CourseListOneTimeBloc oneTimeBloc,
    required Emitter<CourseListState> emitter,
  }) async {
    oneTimeBloc.add(CourseListOneTimeShowLoaderEvent());
    try {
      final courseList = await repository.fetchCourseList(boardCode: boardCode);
      if (courseList.isEmpty) {
        emit(state.copyWith(
          uiState: CourseListEmpty(),
          courseList: [],
        ));
      } else {
        emit(state.copyWith(
          uiState: CourseListHasData(),
          courseList: courseList,
        ));
      }
      oneTimeBloc.add(CourseListOneTimeHideLoaderEvent());
    } catch (e) {
      oneTimeBloc.add(CourseListOneTimeHideLoaderEvent());
      AppMessage.errorMessage(e.toString());
      emit(state.copyWith(
        uiState: CourseListError(e.toString()),
        courseList: [],
      ));
      rethrow;
    }
  }
}
