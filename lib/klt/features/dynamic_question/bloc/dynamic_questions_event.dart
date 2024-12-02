part of 'dynamic_questions_bloc.dart';

sealed class KTDynamicQuestionsEvent {}

final class KTDynamicQuestionsSetDataEvent extends KTDynamicQuestionsEvent {
  final KTDynamicQuestionsModel data;
final int? onlineAssignmentId;
  KTDynamicQuestionsSetDataEvent({required this.data,required this.onlineAssignmentId});
}

final class KTDynamicQuestionsNavigateEvent extends KTDynamicQuestionsEvent {
  final DynamicQuestionsOneTimeBloc oneTimeBloc;

  KTDynamicQuestionsNavigateEvent({required this.oneTimeBloc});
}

final class KTDynamicQuestionsTabIndexEvent extends KTDynamicQuestionsEvent {
  final int index;
  final int newIndex;
final int spentTime;
  KTDynamicQuestionsTabIndexEvent({
    required this.spentTime ,
    required this.index , required this.newIndex});
}
final class KTDynamicSectionTabIndexEvent extends KTDynamicQuestionsEvent {
  final int index;

  KTDynamicSectionTabIndexEvent({
    required this.index});
}
final class KTDynamicQuestionsGetSectionEvent extends KTDynamicQuestionsEvent {
  final DynamicQuestionsOneTimeBloc oneTimeBloc;
  KTDynamicQuestionsGetSectionEvent({required this.oneTimeBloc});


}

final class KTDynamicQuestionsGetSubjectEvent extends KTDynamicQuestionsEvent {}

final class KTDynamicQuestionsClickNextEvent extends KTDynamicQuestionsEvent {
  final spendTime  ;
  final DynamicQuestionsOneTimeBloc oneTimeBloc;

  KTDynamicQuestionsClickNextEvent({required this.spendTime,
    required this.oneTimeBloc
  });
}

final class KTDynamicQuestionsClickOnMarkEvent extends KTDynamicQuestionsEvent {
  final index  ;
  KTDynamicQuestionsClickOnMarkEvent({required this.index});

}

final class KTDynamicQuestionsSetSkipAnswerEvent extends KTDynamicQuestionsEvent {
  final spendTime  ;
  final DynamicQuestionsOneTimeBloc oneTimeBloc;

  KTDynamicQuestionsSetSkipAnswerEvent({
    required this.oneTimeBloc,
    required this.spendTime});
}

final class KTDynamicQuestionsClickEndEvent extends KTDynamicQuestionsEvent {
  final DynamicQuestionsOneTimeBloc oneTimeBloc;

  KTDynamicQuestionsClickEndEvent({required this.oneTimeBloc});
}


final class KTDynamicQuestionsLoadQuestionsFromDbEvent extends KTDynamicQuestionsEvent {}
final class KTDynamicQuestionsLoadRefreshEvent extends KTDynamicQuestionsEvent {}

final class KTDynamicQuestionsSetUserSelectedAnswerEvent extends KTDynamicQuestionsEvent {
  final int index;
  final String? userSelectedAnswer;

  KTDynamicQuestionsSetUserSelectedAnswerEvent(
      {required this.index, required this.userSelectedAnswer});
}

final class KTDynamicQuestionsSetUserSelectedMultiAnswerEvent extends KTDynamicQuestionsEvent {
  final int index;
  final String? userSelectedAnswer;

  KTDynamicQuestionsSetUserSelectedMultiAnswerEvent(
      {required this.index, required this.userSelectedAnswer});
}

final class KTDynamicQuestionsSaveResultsEvent extends KTDynamicQuestionsEvent {
  final DynamicQuestionsOneTimeBloc questionOneTime;
  final int spentTimeSecond;

  KTDynamicQuestionsSaveResultsEvent({
    required this.questionOneTime,
    required this.spentTimeSecond,
  });
}

final class KTDynamicQuestionsSelectFIBDialogEvent extends KTDynamicQuestionsEvent {
  final DynamicQuestionsOneTimeBloc oneTimeBloc;
  final int index;
  KTDynamicQuestionsSelectFIBDialogEvent({required this.oneTimeBloc,required this.index});
}
final class KTDynamicQuestionsSelectMatchColumnDialogEvent extends KTDynamicQuestionsEvent {
  final DynamicQuestionsOneTimeBloc oneTimeBloc;
  final String initAnswer;
  final int index;
  KTDynamicQuestionsSelectMatchColumnDialogEvent({required this.oneTimeBloc,required this.initAnswer,required this.index});
}

final class KTDynamicQuestionsSelectOrderDialogEvent extends KTDynamicQuestionsEvent {
  final DynamicQuestionsOneTimeBloc oneTimeBloc;
  final int index;
  final QuestionModel question;
  KTDynamicQuestionsSelectOrderDialogEvent({required this.oneTimeBloc,required this.index, required this.question});
}
final class KTDynamicQuestionsSectionSelectEvent extends KTDynamicQuestionsEvent {
  final DynamicQuestionsOneTimeBloc oneTimeBloc;
  final int? index;
  final int spentTime;

  KTDynamicQuestionsSectionSelectEvent({
    required this.spentTime,
    required this.oneTimeBloc,
    required this.index});
}
final class KTUpdateDynamicQuestionStatusEvent extends KTDynamicQuestionsEvent {
 final String status;
  KTUpdateDynamicQuestionStatusEvent({required this.status });
}

final class KTDynamicQuestionsClickDrawerEvent extends KTDynamicQuestionsEvent {
  final bool  isOpen  ;
  KTDynamicQuestionsClickDrawerEvent({required this.isOpen});

}

