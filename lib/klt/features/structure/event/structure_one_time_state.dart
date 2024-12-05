part of 'structure_one_time_bloc.dart';

sealed class StructureOneTimeState {}

final class StructureOneTimeInitial extends StructureOneTimeState {}

final class StructureOneTimeDownloadDialog extends StructureOneTimeState {
  final bool shouldShow;

  StructureOneTimeDownloadDialog({required this.shouldShow});
}
final class StructureOneTimeRateDialog extends StructureOneTimeState {
  final bool shouldShow;
  final RateIconSelection rate;

  StructureOneTimeRateDialog({required this.shouldShow,required this.rate});
}

final class StructureOneTimePassAnswers extends StructureOneTimeState {
  final KTAnswerModel model;

  StructureOneTimePassAnswers({required this.model});
}

final class StructureOneTimePassUpload extends StructureOneTimeState {
  final KTAnswerUploadModel model;

  StructureOneTimePassUpload({required this.model});
}

final class StructureOneTimePassWelcome extends StructureOneTimeState {
  final KTWelcomeModel model;
  final String color;

  StructureOneTimePassWelcome({required this.model, required this.color});
}

final class StructureOneTimeNavigate extends StructureOneTimeState {
  final String route;
  Map<String, dynamic>? arguments;

  StructureOneTimeNavigate({required this.route, required this.arguments});
}

final class StructureOneTimeSnackBar extends StructureOneTimeState {
  final String message;

  StructureOneTimeSnackBar({required this.message});
}
