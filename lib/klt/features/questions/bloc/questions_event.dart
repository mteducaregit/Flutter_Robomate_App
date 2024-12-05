part of 'questions_bloc.dart';

sealed class KTQuestionsEvent {}

final class KTQuestionsSetDataEvent extends KTQuestionsEvent {
  final KTQuestionsModel data;

  KTQuestionsSetDataEvent({required this.data});
}

final class KTQuestionsNavigateEvent extends KTQuestionsEvent {
  final QuestionsOneTimeBloc oneTimeBloc;

  KTQuestionsNavigateEvent({required this.oneTimeBloc});
}

final class KTQuestionsTabIndexEvent extends KTQuestionsEvent {
  final int index;

  KTQuestionsTabIndexEvent({required this.index});
}

final class KTQuestionsGetSubjectEvent extends KTQuestionsEvent {}

final class KTQuestionsClickNextEvent extends KTQuestionsEvent {}

final class KTQuestionsSetSkipAnswerEvent extends KTQuestionsEvent {}

final class KTQuestionsClickEndEvent extends KTQuestionsEvent {
  final QuestionsOneTimeBloc oneTimeBloc;

  KTQuestionsClickEndEvent({required this.oneTimeBloc});
}

final class KTQuestionsLoadQuestionsFromDbEvent extends KTQuestionsEvent {}
final class KTQuestionsLoadRefreshEvent extends KTQuestionsEvent {}

final class KTQuestionsSetUserSelectedAnswerEvent extends KTQuestionsEvent {
  final int index;
  final String? userSelectedAnswer;

  KTQuestionsSetUserSelectedAnswerEvent(
      {required this.index, required this.userSelectedAnswer});
}

final class KTQuestionsSetUserSelectedMultiAnswerEvent extends KTQuestionsEvent {
  final int index;
  final String? userSelectedAnswer;

  KTQuestionsSetUserSelectedMultiAnswerEvent(
      {required this.index, required this.userSelectedAnswer});
}

final class KTQuestionsSaveResultsEvent extends KTQuestionsEvent {
  final QuestionsOneTimeBloc questionOneTime;
  final KTWelcomeBloc welcomeBloc;
  final int spentTimeSecond;

  KTQuestionsSaveResultsEvent({
    required this.questionOneTime,
    required this.welcomeBloc,
    required this.spentTimeSecond,
  });
}

final class KTQuestionsSelectFIBDialogEvent extends KTQuestionsEvent {
  final QuestionsOneTimeBloc oneTimeBloc;
  final int index;
  KTQuestionsSelectFIBDialogEvent({required this.oneTimeBloc,required this.index});
}
final class KTQuestionsSelectMatchColumnDialogEvent extends KTQuestionsEvent {
  final QuestionsOneTimeBloc oneTimeBloc;
  final String initAnswer;
  final int index;
  KTQuestionsSelectMatchColumnDialogEvent({required this.oneTimeBloc,required this.initAnswer,required this.index});
}

final class KTQuestionsSelectOrderDialogEvent extends KTQuestionsEvent {
  final QuestionsOneTimeBloc oneTimeBloc;
  final int index;
  final QuestionModel question;
  KTQuestionsSelectOrderDialogEvent({required this.oneTimeBloc,required this.index, required this.question});
}

