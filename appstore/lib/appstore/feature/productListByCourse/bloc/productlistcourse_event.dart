abstract class ProductListCourseEvent {}

class FetchProducts extends ProductListCourseEvent {
  final String courseCode;

  FetchProducts(this.courseCode);

  @override
  List<Object> get props => [courseCode];
}
