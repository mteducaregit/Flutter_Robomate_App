import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/helpers/app_message.dart';
import '../../../repository/roboappstore_repository.dart';
import 'courselist_event.dart';
import 'courselist_state.dart';

class CourseListBloc extends Bloc<CourseListEvent, CourseListState> {
  final RoboAppstoreRepository repository;

  CourseListBloc(this.repository) : super(CourseListInitial()) {
    on<FetchCourses>(_onFetchCourses);
  }

  Future<void> _onFetchCourses(
      FetchCourses event, Emitter<CourseListState> emit) async {
   // emit(CourseListLoading());
    try {
      final courses = await repository.fetchCourseList(event.boardCode);
      emit(CourseListLoaded(courses: courses));
    } catch (e) {
      AppMessage.errorMessage(e.toString());
    }finally{
    }
  }
}
