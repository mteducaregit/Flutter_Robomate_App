part of 'dynamic_questions_bloc.dart';

class KTDynamicQuestionsState {
  final KTDynamicQuestionsModel data;
  final int questionCurrentIndex;
  final int sectionCurrentIndex;

  final String subjectDisplayName;
  final String subjectColor;
  final QuestionUiState uiState;
  final bool? isRefresh;
  final int onlineAssignmentId;
  final bool? isDrawerOpen ;

  KTDynamicQuestionsState({
    required this.data,
    required this.onlineAssignmentId,
    required this.questionCurrentIndex,
    required this.sectionCurrentIndex,
    required this.subjectDisplayName,
    required this.subjectColor,
    required this.uiState,
    this.isRefresh ,
     this.isDrawerOpen
  });

  factory KTDynamicQuestionsState.initial() => KTDynamicQuestionsState(
        data: KTDynamicQuestionsModel.initial(),
    onlineAssignmentId:0,
    sectionCurrentIndex:0,
    questionCurrentIndex: 0,
        subjectDisplayName: '',
        subjectColor: '',
        uiState: QuestionsUiLoading(),
      );

  KTDynamicQuestionsState copyWith({
    KTDynamicQuestionsModel? data,
    int? questionCurrentIndex,
     int? sectionCurrentIndex,
    int? onlineAssignmentId,
    String? subjectDisplayName,
    String? subjectColor,
    QuestionUiState? uiState,
    bool? isRefresh,
    bool? isDrawerOpen
  }) =>
      KTDynamicQuestionsState(
        data: data ?? this.data,
          questionCurrentIndex: questionCurrentIndex ?? this.questionCurrentIndex,
          sectionCurrentIndex:sectionCurrentIndex ?? this.sectionCurrentIndex,
          onlineAssignmentId:onlineAssignmentId ?? this.onlineAssignmentId,
        subjectDisplayName: subjectDisplayName ?? this.subjectDisplayName,
        subjectColor: subjectColor ?? this.subjectColor,
        uiState: uiState ?? this.uiState,
          isRefresh:isRefresh ,
          isDrawerOpen:isDrawerOpen ?? this.isDrawerOpen
      );

  KTDynamicQuestionsState setSubject({required String name, required String color}) =>
      copyWith(subjectDisplayName: name, subjectColor: color);

  KTDynamicQuestionsState passData({required KTDynamicQuestionsModel data , required int? onlineAssignmentId}) =>
      copyWith(data: data, questionCurrentIndex: 0, onlineAssignmentId:onlineAssignmentId);

  KTDynamicQuestionsState drawerOpen({ required bool? isDrawerOpen}) =>
      copyWith(isDrawerOpen: isDrawerOpen);

  KTDynamicQuestionsState updateQuestionCurrentPage({
    required int spendTime,
    required int index , required int newIndex}) {
       final QuestionsUiHasQuestionData state = (uiState as QuestionsUiHasQuestionData);
       List<QuestionModel> newUpdatedQuestions = state.questions;

       if (newUpdatedQuestions[index].userSelectedOption == null) {
         newUpdatedQuestions[index].isSkip = true;
         newUpdatedQuestions[index].isSubmit = false;
         newUpdatedQuestions[index].userAnswerOrder = '';
         newUpdatedQuestions[index].selectedOptionNo = '';
         newUpdatedQuestions[index].userSelectedOption = '';
       }
       List<QuestionModel>? sectionList = state.section;

       newUpdatedQuestions = setQuestionDuration(
           spendTime: spendTime,
           currentIndex: index,
           listQuestion: newUpdatedQuestions
       );


    final onlineAssignmentId=state.onlineAssignmentId;
    final newState = QuestionsUiHasQuestionData(section:sectionList , questions: newUpdatedQuestions , onlineAssignmentId:onlineAssignmentId);
    return copyWith(
        questionCurrentIndex: newIndex,
        uiState: newState);

}

  List<QuestionModel>setQuestionDuration({
    required int spendTime ,
    required int currentIndex ,
  required List<QuestionModel> listQuestion
   }){
    int myPreviousTimeSpend = 0;
    List<QuestionModel> newUpdatedQuestions =listQuestion ;
    if(newUpdatedQuestions[currentIndex].questionDuration!=0){
      myPreviousTimeSpend=newUpdatedQuestions[currentIndex].questionDuration??0;
    }
    var totalTimeSpend=myPreviousTimeSpend+spendTime;
    newUpdatedQuestions[currentIndex].questionDuration=totalTimeSpend;
    if( newUpdatedQuestions[currentIndex].questionType.toString().equalsIgnoreCase("QTY002")){
       var arrData=newUpdatedQuestions[currentIndex].multipleSelectedOption;

       if (arrData != null && arrData.isNotEmpty) {
         arrData.sort(); // Sort the list
         String strUserAnswerOrder = '';

         if (arrData.length > 1) {
           // Concatenate sorted options with a comma
           for (int x = 0; x < arrData.length; x++) {
             if (x == arrData.length - 1) {
               strUserAnswerOrder += arrData[x];
             } else {
               strUserAnswerOrder += '${arrData[x]},';
             }
           }
           newUpdatedQuestions[currentIndex].selectedOptionNo = strUserAnswerOrder.trim();
         } else {
           newUpdatedQuestions[currentIndex].selectedOptionNo = arrData[0];
         }
       } else {
         newUpdatedQuestions[currentIndex].selectedOptionNo = '';
       }
    }

     return newUpdatedQuestions;




  }
  KTDynamicQuestionsState updateQuestionMarkOrUnmark({required int index})
      {
        final QuestionsUiHasQuestionData state = (uiState as QuestionsUiHasQuestionData);
        List<QuestionModel> newUpdatedQuestions = state.questions;
        if( newUpdatedQuestions[index].isMarkForReview==true)
          {
            newUpdatedQuestions[index].isMarkForReview=false;
          }else{
          newUpdatedQuestions[index].isMarkForReview=true;
        }
        List<QuestionModel>? sectionList=state.section;

        final onlineAssignmentId=state.onlineAssignmentId;
        final newState = QuestionsUiHasQuestionData(section:sectionList , questions: newUpdatedQuestions , onlineAssignmentId:onlineAssignmentId);
        return copyWith(uiState: newState);

      }
  KTDynamicQuestionsState updateSectionCurrentPage({required int index}) {
    final QuestionsUiHasQuestionData state = (uiState as QuestionsUiHasQuestionData);
    List<QuestionModel>? sectionList=state.section;

    var selectedSection=sectionList?[index];
var questionIndex=((selectedSection?.questionNo??0)-1);

    return  copyWith(
      sectionCurrentIndex: index,
      questionCurrentIndex: questionIndex,
    );

  }
  KTDynamicQuestionsState setState({required QuestionUiState state}) =>
      copyWith(
        uiState: state
      );
  KTDynamicQuestionsState setRefresh({required bool isRefresh}) =>
      copyWith(
          isRefresh: isRefresh
      );

  KTDynamicQuestionsState setAnswer(
      {required int index, required String? userSelectedAnswer}) {
    final QuestionsUiHasQuestionData state = (uiState as QuestionsUiHasQuestionData);
    List<QuestionModel>? sectionList=state.section;
 final onlineAssignmentId=state.onlineAssignmentId;
    List<QuestionModel> newUpdatedQuestions = state.questions;
    newUpdatedQuestions[questionCurrentIndex].userSelectedOption = userSelectedAnswer;
    newUpdatedQuestions[questionCurrentIndex].isSkip = false;
    final newState = QuestionsUiHasQuestionData(section:sectionList , questions: newUpdatedQuestions , onlineAssignmentId:onlineAssignmentId);
    return copyWith(uiState: newState);
  }

  KTDynamicQuestionsState setSkip({required int index, required bool hasSkipped}) {
    final QuestionsUiHasQuestionData state = (uiState as QuestionsUiHasQuestionData);
    List<QuestionModel>? sectionList=state.section;

    final onlineAssignmentId=state.onlineAssignmentId;


    List<QuestionModel> newUpdatedQuestions = state.questions;
    newUpdatedQuestions[questionCurrentIndex].isSkip = hasSkipped;
    final newState = QuestionsUiHasQuestionData(section:sectionList , questions: newUpdatedQuestions , onlineAssignmentId:onlineAssignmentId);
    return copyWith(uiState: newState);
  }

  KTDynamicQuestionsState setSummited() {
    final QuestionsUiHasQuestionData state = (uiState as QuestionsUiHasQuestionData);
    List<QuestionModel> newUpdatedQuestions = state.questions;
    List<QuestionModel>? sectionList=state.section;
    for (var element in newUpdatedQuestions) {
      element.isSubmit = true;
    }
    final onlineAssignmentId=state.onlineAssignmentId;
    final newState = QuestionsUiHasQuestionData(section:sectionList , questions: newUpdatedQuestions , onlineAssignmentId:onlineAssignmentId);
    return copyWith(uiState: newState);
  }
}

sealed class QuestionUiState{}
final class QuestionsUiLoading extends QuestionUiState{}
final class QuestionsUiError extends QuestionUiState{}

final class QuestionsUiHasQuestionData extends QuestionUiState{
  final List<QuestionModel> questions;
  final List<QuestionModel>? section;
final int onlineAssignmentId;
  QuestionsUiHasQuestionData({ required this.section,required this.questions , required this.onlineAssignmentId});
}


