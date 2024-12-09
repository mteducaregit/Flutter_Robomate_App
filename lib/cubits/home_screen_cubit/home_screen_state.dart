// ignore_for_file: public_member_api_docs, sort_constructors_first
part of 'home_screen_cubit.dart';

class HomeScreenState {}

class HomeScreenInitial extends HomeScreenState {}

class TopBannerState extends HomeScreenState {}

class BannerPicsInitState extends HomeScreenState {}

class BannerPicsState extends HomeScreenState {
  final BannerModelResponse response;
  BannerPicsState({
    required this.response,
  });
}
class BannerPicsLocalState extends HomeScreenState {
  final BannerModelResponse response;
  BannerPicsLocalState({
    required this.response,
  });
}
class SyncDataState extends HomeScreenState {
  final bool syncIsVisible;
  final String syncCount;
  SyncDataState({
    required this.syncIsVisible,
    required this.syncCount,
  });
}

class SubscriptionDetailsInitState extends HomeScreenState {}

class SubscriptionDetailsState extends HomeScreenState {
  bool subscribeButton;
  String subscribeButtonText;
  String? subscriptionRemaining;
  bool isSubscriptionExpired;
  bool qrScannerEnable;
  String courseName;
  SubscriptionDetailsState({
    required this.subscribeButton,
    required this.subscribeButtonText,
    this.subscriptionRemaining,
    required this.isSubscriptionExpired,
    required this.qrScannerEnable,
    required this.courseName,
  });
}

class SubjectsListInitState extends HomeScreenState {}

class SubjectsListState extends HomeScreenState {
  final HomeStatus status;
  final List<SubjectListModel>? subjectList;

  SubjectsListState({
    required this.status,
    this.subjectList,
  });
}

class FreeCourseListInitState extends HomeScreenState {}

class FreeCourseListState extends HomeScreenState {
  HomeStatus? status;
  List<Tblst>? tblistList;
  List<Tbcnt>? tbcntList;
  FreeCourseListState({
    this.status,
    this.tblistList,
    this.tbcntList,
  });
}

class SubscribeBannerState extends HomeScreenState {
  final bool show;
  SubscribeBannerState({
    required this.show,
  });
}

class PostLoginStarted extends HomeScreenState {}

class GetALLLMSCourseListSuccessState extends HomeScreenState {
  final List<CourseCategory> categories;
  GetALLLMSCourseListSuccessState({
    required this.categories,
  });
}

class GetALLLMSCourseListFailedState extends HomeScreenState {
  final String errorMessage;
  GetALLLMSCourseListFailedState({
    required this.errorMessage,
  });
}

class GetALLLMSCourseListInitState extends HomeScreenState {}

class PostLoginCompleted extends HomeScreenState {}

class DownloadInitiated extends HomeScreenState {}

class DownloadProgress extends HomeScreenState {
  final double progress;

  DownloadProgress({
    required this.progress,
  });
}

class DownloadCompleted extends HomeScreenState {
  String destinationFileName;
  String directory;
  DownloadCompleted({
    required this.destinationFileName,
    required this.directory,
  });
}

class DownloadFailed extends HomeScreenState {
  final String errorMessage;
  DownloadFailed({
    required this.errorMessage,
  });
}

class UnzippingInitiated extends HomeScreenState {}

class UnzippingCompleted extends HomeScreenState {}

class GetCouresePathInitState extends HomeScreenState {}

class GetCouresePathCompletedState extends HomeScreenState {
  String coursePath;
  String destinationFileName;
  GetCouresePathCompletedState({
    required this.coursePath,
    required this.destinationFileName,
  });
}

class GetCouresePathFailedState extends HomeScreenState {
  final String errorMessage;
  GetCouresePathFailedState({
    required this.errorMessage,
  });
}

class AllSet extends HomeScreenState {}

class GetProductModelInitState extends HomeScreenState {}

class GetProductModelSuccessState extends HomeScreenState {
  final List<ProductModel> products;
  GetProductModelSuccessState({
    required this.products,
  });
}

class GetProductModelFailedState extends HomeScreenState {}
