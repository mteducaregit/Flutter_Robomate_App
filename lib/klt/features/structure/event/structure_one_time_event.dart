part of 'structure_one_time_bloc.dart';

sealed class StructureOneTimeEvent {}

final class StructureOneTimeDownloadDialogEvent extends StructureOneTimeEvent {
  final bool shouldShow;

  StructureOneTimeDownloadDialogEvent({required this.shouldShow});
}
final class StructureOneTimeRateDialogEvent extends StructureOneTimeEvent {
  final bool shouldShow;
  final RateIconSelection rate;

  StructureOneTimeRateDialogEvent({required this.shouldShow, required this.rate});
}
final class StructureOneTimePassAnswersEvent extends StructureOneTimeEvent {
  final KTAnswerModel model;

  StructureOneTimePassAnswersEvent({required this.model});
}

final class StructureOneTimePassUploadEvent extends StructureOneTimeEvent {
  final KTAnswerUploadModel model;

  StructureOneTimePassUploadEvent({required this.model});
}

final class StructureOneTimePassWelcomeEvent extends StructureOneTimeEvent {
  final KTWelcomeModel model;
  final String color;

  StructureOneTimePassWelcomeEvent({required this.model, required this.color});
}

final class StructureOneTimeNavigateEvent extends StructureOneTimeEvent {
  final String route;
  Map<String, String>? arguments;

  StructureOneTimeNavigateEvent({required this.route, required this.arguments});
}

final class StructureOneTimeSnackBarEvent extends StructureOneTimeEvent {
  final String message;

  StructureOneTimeSnackBarEvent({required this.message});
}
