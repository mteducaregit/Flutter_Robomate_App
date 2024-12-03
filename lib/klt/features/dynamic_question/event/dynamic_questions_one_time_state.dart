part of 'dynamic_questions_one_time_bloc.dart';

sealed class DynamicQuestionsOneTimeState {}

final class DynamicQuestionsOneTimeInitial extends DynamicQuestionsOneTimeState {}
final class DynamicQuestionsOneTimeResetTime extends DynamicQuestionsOneTimeState {}
final class DynamicQuestionsOneTimeAutoSubmit extends DynamicQuestionsOneTimeState {}

final class DynamicQuestionsOneTimeNavigate extends DynamicQuestionsOneTimeState {
  final String route;
  Map<String, String>? arguments;

  DynamicQuestionsOneTimeNavigate({required this.route, required this.arguments});
}
final class DynamicQuestionsOneTimePassSummary extends DynamicQuestionsOneTimeState {
  final DynamicSummaryModel model;

  DynamicQuestionsOneTimePassSummary({required this.model});
}

final class DynamicQuestionsOneTimeEndDialog extends DynamicQuestionsOneTimeState {
  final int totalSkippedCount;
  final bool shouldShow;

  DynamicQuestionsOneTimeEndDialog(
      {required this.shouldShow,
        required this.totalSkippedCount,
      });
}

final class DynamicQuestionsOneTimeLoadingDialog extends DynamicQuestionsOneTimeState {
  final bool shouldShow;

  DynamicQuestionsOneTimeLoadingDialog({required this.shouldShow});
}

final class DynamicQuestionsOneTimeSnack extends DynamicQuestionsOneTimeState {
  final String message;

  DynamicQuestionsOneTimeSnack({required this.message});
}

final class DynamicQuestionsOneTimeFIBDialog extends DynamicQuestionsOneTimeState {
  final bool shouldShow;
final int index;
  DynamicQuestionsOneTimeFIBDialog({required this.shouldShow, required this.index});
}

final class DynamicQuestionsOneTimeMatchColumnDialog extends DynamicQuestionsOneTimeState {
  final bool shouldShow;
  final int index;
  final String initAnswer;
  DynamicQuestionsOneTimeMatchColumnDialog({required this.shouldShow, required this.index , required this.initAnswer});
}

final class DynamicQuestionsOneTimeOrderDialog extends DynamicQuestionsOneTimeState {
  final bool shouldShow;
  final int index;
  final  QuestionModel model;
  DynamicQuestionsOneTimeOrderDialog({required this.shouldShow, required this.index, required this.model});
}
final class DynamicQuestionsTimerSet extends DynamicQuestionsOneTimeState {
  final int totalSecond;
  DynamicQuestionsTimerSet({ required this.totalSecond});
}
final class DynamicQuestionsAlertDialog extends DynamicQuestionsOneTimeState {
  final String title;

  final String message;
  DynamicQuestionsAlertDialog({
    required this.title,
    required this.message
  });
}

