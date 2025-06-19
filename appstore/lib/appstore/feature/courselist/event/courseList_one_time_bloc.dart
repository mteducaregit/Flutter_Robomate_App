import 'package:flutter_bloc/flutter_bloc.dart';

import 'courseList_one_time_event.dart';
import 'courseList_one_time_state.dart';

class CourseListOneTimeBloc
    extends Bloc<CourseListOneTimeEvent, CourseListOneTimeState> {
  CourseListOneTimeBloc() : super(CourseListOneTimeInitial()) {
    on<CourseListOneTimeEvent>((event, emit) {
      switch (event) {
        case CourseListOneTimeShowLoaderEvent():
          emit(CourseListOneTimeShowLoader());
          break;
        case CourseListOneTimeHideLoaderEvent():
          emit(CourseListOneTimeHideLoader());
          break;
        case CourseListOneTimeErrorEvent():
          emit(CourseListOneTimeShowError(errorMessage: event.errorMessage));
          break;
        case CourseListOneTimeSuccessEvent():
          emit(CourseListOneTimeShowSuccess(message: event.message));
          break;
      }
    });
  }
}
