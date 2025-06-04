import 'package:flutter_bloc/flutter_bloc.dart';

import 'courseList_one_time_event.dart';
import 'courseList_one_time_state.dart';

class CourselistOneTimeBloc
    extends Bloc<CourselistOneTimeEvent, CourselistOneTimeState> {
  CourselistOneTimeBloc() : super(CourselistOneTimeInitial()) {
    on<CourselistOneTimeEvent>((event, emit) {
      switch (event) {
        case CourselistOneTimeShowLoaderEvent():
          emit(CourselistOneTimeShowLoader());
          break;
        case CourselistOneTimeHideLoaderEvent():
          emit(CourselistOneTimeHideLoader());
          break;
        case CourselistOneTimeErrorEvent():
          emit(CourselistOneTimeShowError(errorMessage: event.errorMessage));
          break;
        case CourselistOneTimeSuccessEvent():
          emit(CourselistOneTimeShowSuccess(message: event.message));
          break;
      }
    });
  }
}
