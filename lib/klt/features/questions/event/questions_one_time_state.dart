part of 'questions_one_time_bloc.dart';

sealed class QuestionsOneTimeState {}

final class QuestionsOneTimeInitial extends QuestionsOneTimeState {}
final class QuestionsOneTimeAutoSubmit extends QuestionsOneTimeState {}

final class QuestionsOneTimeNavigate extends QuestionsOneTimeState {
  final String route;
  Map<String, String>? arguments;

  QuestionsOneTimeNavigate({required this.route, required this.arguments});
}
final class QuestionsOneTimePassSummary extends QuestionsOneTimeState {
  final SummaryModel model;

  QuestionsOneTimePassSummary({required this.model});
}

final class QuestionsOneTimeEndDialog extends QuestionsOneTimeState {
  final int totalSkippedCount;
  final bool shouldShow;

  QuestionsOneTimeEndDialog(
      {required this.shouldShow,
        required this.totalSkippedCount,
      });
}

final class QuestionsOneTimeLoadingDialog extends QuestionsOneTimeState {
  final bool shouldShow;

  QuestionsOneTimeLoadingDialog({required this.shouldShow});
}

final class QuestionsOneTimeSnack extends QuestionsOneTimeState {
  final String message;

  QuestionsOneTimeSnack({required this.message});
}

final class QuestionsOneTimeFIBDialog extends QuestionsOneTimeState {
  final bool shouldShow;
final int index;
  QuestionsOneTimeFIBDialog({required this.shouldShow, required this.index});
}

final class QuestionsOneTimeMatchColumnDialog extends QuestionsOneTimeState {
  final bool shouldShow;
  final int index;
  final String initAnswer;
  QuestionsOneTimeMatchColumnDialog({required this.shouldShow, required this.index , required this.initAnswer});
}

final class QuestionsOneTimeOrderDialog extends QuestionsOneTimeState {
  final bool shouldShow;
  final int index;
  final  QuestionModel model;
  QuestionsOneTimeOrderDialog({required this.shouldShow, required this.index, required this.model});
}

final class QuestionsOneTimeAlertDialog extends QuestionsOneTimeState {
  final String title;
  final String message;

  QuestionsOneTimeAlertDialog({required this.title, required this.message});
}