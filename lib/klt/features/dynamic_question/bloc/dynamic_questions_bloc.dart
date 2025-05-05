import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/klt/features/questions/event/questions_one_time_bloc.dart';
import 'package:robomate/klt/features/welcome/bloc/welcome_bloc.dart';
import 'package:robomate/klt/features/welcome/model/welcome_model.dart';
import 'package:mtcomman/models/dynamic_test_question_details_model.dart';
import 'package:mtcomman/models/question_model.dart';
import 'package:mtcomman/models/test_model.dart';

import '../../../../repository/test_repo.dart';
import '../../../../routes/routes.dart';
import 'package:mtcomman/utils/session_manager.dart';
import '../../../core/types/question_type.dart';
import '../../../repository/roboassess_test_module_repository.dart';
import '../../../repository/test_module_repo.dart';
import '../../../util/time_display_converter.dart';
import '../../dynamic_welcome/bloc/dynamic_welcome_bloc.dart';
import '../../dynamic_welcome/model/dynamic_welcome_model.dart';
import '../../summary/model/dyanmic_summary_model.dart';
import '../../summary/model/summary_model.dart';
import '../event/dynamic_questions_one_time_bloc.dart';
import '../model/dynamic_questions_model.dart';

part 'dynamic_questions_event.dart';
part 'dynamic_questions_state.dart';

class KTDynamicQuestionsBloc extends Bloc<KTDynamicQuestionsEvent, KTDynamicQuestionsState> {
  final RoboAssessTestModuleRepository repository;
  bool   isEmpty(String? str) {
    return str == null || str.isEmpty;
  }
  KTDynamicQuestionsBloc({required this.repository})
      : super(KTDynamicQuestionsState.initial()) {
    on<KTDynamicQuestionsEvent>((event, emit) async {
      switch (event) {
        case KTDynamicQuestionsGetSectionEvent():
          _loadSectionFromDb(emitter: emit ,oneTimeBloc:event.oneTimeBloc );
          break;
        case KTDynamicQuestionsSetDataEvent():
          emit(state.passData(data: event.data,onlineAssignmentId: event.onlineAssignmentId));
          break;
        case KTDynamicQuestionsTabIndexEvent():
          emit(state.updateQuestionCurrentPage(
            spendTime: event.spentTime,
              index: event.index , newIndex: event.newIndex));
          break;
        case KTDynamicQuestionsClickNextEvent():
          await _onPageIncrease(oneTimeBloc: event.oneTimeBloc, spendTime:event.spendTime ,emitter: emit);
          break;
        case KTDynamicQuestionsClickEndEvent():
          await _onEnd(oneTimeBloc: event.oneTimeBloc);
          break;
        case KTDynamicQuestionsGetSubjectEvent():
          await _getSubject(emitter: emit);
          break;
        case KTDynamicQuestionsNavigateEvent():
          await _navigate(oneTimeBloc: event.oneTimeBloc);
          break;
        case KTDynamicQuestionsLoadQuestionsFromDbEvent():
          await _loadQuestionsFromDb(emitter: emit);
          break;
        case KTDynamicQuestionsSetUserSelectedAnswerEvent():
          await _selectAnswer(
            emitter: emit,
            index: event.index,
            userSelectedAnswer: event.userSelectedAnswer,
          );
          break;
        case KTDynamicQuestionsSetSkipAnswerEvent():
          await _setHasSkipped(oneTimeBloc :event.oneTimeBloc,spendTime:event.spendTime ,emitter: emit);
          break;
        case KTDynamicQuestionsSaveResultsEvent():
          await _saveResults(
              oneTimeBloc: event.questionOneTime,
              spentTimeSecond: event.spentTimeSecond);
          break;
        case KTDynamicQuestionsSelectFIBDialogEvent():
          await _showFIBDialog(oneTimeBloc: event.oneTimeBloc,index: event.index);
          break;

        case KTDynamicQuestionsSelectMatchColumnDialogEvent():
          await _showMatchColumnDialog(oneTimeBloc: event.oneTimeBloc,index: event.index,initAnswer: event.initAnswer);
          break;
        case KTDynamicQuestionsSelectOrderDialogEvent():
          await _showOrderDialog(oneTimeBloc: event.oneTimeBloc,index: event.index, question: event.question);
          break;
        case KTDynamicQuestionsSetUserSelectedMultiAnswerEvent():
          await _selectAnswer(
            emitter: emit,
            index: event.index,
            userSelectedAnswer: event.userSelectedAnswer,
          );
          break;
        case KTDynamicQuestionsLoadRefreshEvent():
          await _onPageRefresh(emitter: emit, isRefresh:true);
          break;
        case KTDynamicQuestionsClickOnMarkEvent():
          _markOrUnmarkQuestion( emitter: emit, index: event.index);
          break;
        case KTDynamicQuestionsSectionSelectEvent():
        await  _onPageSectionSelect(emitter: emit);
          break;

        case KTDynamicSectionTabIndexEvent():
          emit(state.updateSectionCurrentPage(index: event.index));

          break;
        case KTUpdateDynamicQuestionStatusEvent():
           _updateSectionCurrentPage(emitter: emit,status:  event.status);
          break;

        case KTDynamicQuestionsClickDrawerEvent():
          _updateDrawerOpen(isDrawerOpen:event.isOpen , emitter:emit);
          break;
      }
    });
  }
   Future<void> _updateDrawerOpen({required bool isDrawerOpen , required Emitter<KTDynamicQuestionsState> emitter})async{
     emitter(state.drawerOpen(isDrawerOpen: isDrawerOpen));
   }

   Future<void> _updateSectionCurrentPage({required Emitter<KTDynamicQuestionsState> emitter ,required String status})async{
     int onlineAssignmentId = state.onlineAssignmentId;
     await repository.updateTestStatus(status: status, onlineAssignmentId: onlineAssignmentId);
   }
  Future<void> _markOrUnmarkQuestion({required Emitter<KTDynamicQuestionsState> emitter, required index})
  async{
    emitter(state.updateQuestionMarkOrUnmark(index: index));
  }
Future<void> _onPageSectionSelect({required Emitter<KTDynamicQuestionsState> emitter})
async{
  final newPage = state.sectionCurrentIndex + 1;
  emitter(state.updateSectionCurrentPage(index: newPage));
}

  Future<void> _onPageIncrease({
     required int spendTime,
    required  DynamicQuestionsOneTimeBloc oneTimeBloc,
    required Emitter<KTDynamicQuestionsState> emitter}) async {

    final newPage = state.questionCurrentIndex + 1;
    emitter(state.updateQuestionCurrentPage(
        spendTime:spendTime,
        index: state.questionCurrentIndex, newIndex:newPage ));

    oneTimeBloc.add(DynamicQuestionsOneTimePassResetTimerEvent());
  }
  Future<void> _onPageRefresh(
      {required Emitter<KTDynamicQuestionsState> emitter , required bool isRefresh}) async {
    emitter(state.setRefresh(isRefresh: isRefresh));
  }
  Future<void> _loadSectionFromDb(
      {required Emitter<KTDynamicQuestionsState> emitter ,required  DynamicQuestionsOneTimeBloc oneTimeBloc }) async {
    int onlineAssignmentId = state.onlineAssignmentId;
    String questionCode = state.data.questionCode;

    List<QuestionModel> sectionList =
    await repository.loadQuestionSectionFromDb(onlineAssignmentId: onlineAssignmentId);
    List<QuestionModel> questions = await repository.loadQuestionsFromDb(testCode: state.data.testCode,testStudentAssignmentId: state.data.testStartedPaperId??"" , onlineAssignmentId:state.onlineAssignmentId,isOMR: false,isRandom: state.data.isRandom );

    if(questions.isNotEmpty)
    {

      await  repository.updateTestStatedStatus(deviceUniqueId:state.data.deviceUniqueId);
    }

    await repository.insertDynTestDetailIfRecordNotExists(question: questions, deviceUniqueId: state.data.deviceUniqueId??"", testStudentAssignmentPaperID: state.data.testStartedPaperId??"", isUpdate: false);
    await repository.updateTestStatus(status: "started", onlineAssignmentId: onlineAssignmentId);


    String questionProperties  =   await  repository.getQuestionProperties(deviceUniqueId: state.data.testStartedPaperId??"");
    int tempDuration = state.data.duration;

    if(!isEmpty(questionProperties))
    {
List<String> strArr = questionProperties.split('_');
try {
  if (int.parse(strArr[0]) != 0) {
    tempDuration = state.data.duration - int.parse(strArr[0]);
  }
} catch (e) {
}}

    oneTimeBloc.add(DynamicQuestionsOneTimeSetTimerEvent(totalSecond: tempDuration ));

    final hasData = QuestionsUiHasQuestionData( section: sectionList, questions: questions , onlineAssignmentId:onlineAssignmentId);
    final errorState = QuestionsUiError();

    questions.isNotEmpty
        ? emitter(state.setState(state: hasData))
        : emitter(state.setState(state: errorState));
  }
  Future<void> _loadQuestionsFromDb(
      {required Emitter<KTDynamicQuestionsState> emitter}) async {
    String questionCode = state.data.questionCode;
    int onlineAssignmentId = state.onlineAssignmentId;

    List<QuestionModel> sectionList =
    await repository.loadQuestionSectionFromDb(onlineAssignmentId: onlineAssignmentId);
    List<QuestionModel> questions =
    await repository.loadQuestionsFromDb(testCode: state.data.testCode,testStudentAssignmentId: state.data.testStartedPaperId??"" , onlineAssignmentId:state.onlineAssignmentId,isOMR: false,isRandom: state.data.isRandom );
    final hasData = QuestionsUiHasQuestionData(section: sectionList, questions: questions , onlineAssignmentId:onlineAssignmentId);
    final errorState = QuestionsUiError();

    questions.isNotEmpty
        ? emitter(state.setState(state: hasData))
        : emitter(state.setState(state: errorState));
  }

  Future<void> _navigate({required DynamicQuestionsOneTimeBloc oneTimeBloc}) async {
    oneTimeBloc.add(DynamicQuestionsOneTimeNavigateEvent(
        route: Routes.dynamicTestSummaryScreen, arguments: null));
  }

  Future<void> _getSubject({required Emitter<KTDynamicQuestionsState> emitter}) async {
    final session = SessionManager.instance;
    final color = session.selectedSubject?.subjectColor ?? "";
    final name = session.selectedSubject?.subjectDisplayName ?? "";
    emitter(state.setSubject(name: name, color: color));
    add(KTDynamicQuestionsLoadQuestionsFromDbEvent());
  }

  Future<void> _selectAnswer(
      {required Emitter<KTDynamicQuestionsState> emitter,
        required int index,
        required String? userSelectedAnswer}) async {
    final questions = (state.uiState as QuestionsUiHasQuestionData).questions;

    emitter(
        state.setAnswer(index: index, userSelectedAnswer: userSelectedAnswer));
    await  updateQuestionDetailData(questions[state.questionCurrentIndex]);

  }

  Future<void> _setHasSkipped(
      {
        required DynamicQuestionsOneTimeBloc oneTimeBloc,
        required int spendTime,
        required Emitter<KTDynamicQuestionsState> emitter}) async {
    final questions = (state.uiState as QuestionsUiHasQuestionData).questions;

    QuestionModel current = questions[state.questionCurrentIndex];
    bool hasAnswered = current.userSelectedOption?.isNotEmpty ?? false;

    emitter(state.setSkip(
      index: state.questionCurrentIndex,
      hasSkipped: hasAnswered ? false : true,
    ));
    await  updateQuestionDetailData(questions[state.questionCurrentIndex]);

    add(KTDynamicQuestionsClickNextEvent(spendTime:spendTime,oneTimeBloc:oneTimeBloc ));
  }

  Future<void> _saveResults({
    required DynamicQuestionsOneTimeBloc oneTimeBloc,
    required int spentTimeSecond,
  }) async {
    String totalTimeSpent = formatTime(seconds: spentTimeSecond);

    // show loading before saving to DB
    oneTimeBloc.add(DynamicQuestionsOneTimeLoadingDialogEvent(shouldShow: true));
    // convert to TestModel

    final questions = (state.uiState as QuestionsUiHasQuestionData).questions;
   final onlineAssignmentId=(state.uiState as QuestionsUiHasQuestionData).onlineAssignmentId;
    final skipQuestions =
    questions.where((element) => element.isSkip ?? false == true).toList();

    final answerQuestions = questions
        .where((element) => (element.isSkip ?? false) == false)
        .toList();

    //todo : implement answer check  function depend on test type
    final rightAnswerQuestions = answerQuestions
        .where((element)
    {
    QuestionType type = QuestionType.fromValue(element.questionType ?? '');
    switch (type) {
      case QuestionType.singleChoice:
        return   element.answerText == element.userSelectedOption;
      case QuestionType.multipleChoice:
        return   element.answerText?.trim() == element.userSelectedOption?.trim();
      case QuestionType.matchColumn:
        var rightOption=element.answerText?.trim();
        if(!isEmpty(element.userSelectedOption))
          {
             if((element.userSelectedOption?.length??0)>0) {
               var userAnswer = element.userSelectedOption;
               List<String>? rightSeq = rightOption?.split(",");
               List<String>? userOption = userAnswer?.split(",");
               var isUserAnswerRight = false;
for( var i=0;i < (rightSeq?.length?? 0);i++)
  {
   if(rightSeq![i].equalsIgnoreCase(userOption![i]))
     {
       isUserAnswerRight=true;
     }else
       {
         isUserAnswerRight=false;
       }
  }
 return  isUserAnswerRight ;
             }else
               {
                 return  false;
               }
          }else
            {
              return  false;
            }

      case QuestionType.booleanChoice:
        var  rightOption=element.answerText.toString().equalsIgnoreCase("True")?"1":"0";
     var userSelection=element.userSelectedOption.toString().equalsIgnoreCase("True")?"1":"0";
        return   rightOption == userSelection;

      case QuestionType.fib:
        return   element.answerText == element.userSelectedOption;
      case QuestionType.order:
        return   element.answerText == element.userSelectedOption;
      default:
        return   element.answerText == element.userSelectedOption;
    }
    }
    )
        .toList();



    double obtainedMark = 0;
    for (QuestionModel questionModel in rightAnswerQuestions) {
      QuestionType type = QuestionType.fromValue(questionModel.questionType ?? '');
      switch (type) {
        case QuestionType.singleChoice:
        case QuestionType.multipleChoice:
        case QuestionType.fib:
        case QuestionType.booleanChoice:
        case QuestionType.order:
        double mark = double.tryParse(questionModel.rightAns.toString()) ?? 0;
        obtainedMark += mark;
        break;

        case QuestionType.matchColumn:
          double totalMark=0;
          try {
            var rightAnswer = questionModel.answerText?.trim();
            List<String>? invidividualOption = rightAnswer?.split(",");
            double marksForIndividualColumn = (double.tryParse(
                questionModel.rightAns.toString()) ??
                0 / (invidividualOption?.length ?? 0));
            List<String>? individualOptionSelected = questionModel
                ?.userSelectedOption?.split(",");
            for (var i = 0; i < (invidividualOption?.length ?? 0); i++) {
              if (invidividualOption![i].toString().equalsIgnoreCase(
                  individualOptionSelected![i])) {
                totalMark += marksForIndividualColumn;
              }
            }
          }catch(e){

          }
          obtainedMark =totalMark;
          break;

        default:
          double mark = double.tryParse(questionModel.rightAns.toString()) ?? 0;
          obtainedMark += mark;

      }


    }

    int skipQuestionCount = skipQuestions.length;
    int rightAnswerCount = rightAnswerQuestions.length;
    int wrongAnswerCount = answerQuestions.length - rightAnswerCount;
    double percentage = rightAnswerCount / questions.length * 100;

    final session = SessionManager.instance;

    final userCode = session.userModel.userCode;
    final productCode = session.selectedProduct.productCode;
    String? batchCode = '0';
    String? centerCode = '0';

    for (var batch in session.listBatchModel) {
      if (batch.productCode
          .toString()
          .equalsIgnoreCase(session.selectedProduct.productCode)) {
        batchCode = batch.batchCode;
        centerCode = batch.centerCode;
      }
    }


    int newAttempt = state.data.noOfAttempts + 1;
    AppLogger.debug(tag: "linn.save.attempt.from.state", message: newAttempt);
    TestModel testModel = TestModel(
      testCode: state.data.testCode,
      testTypeCode: state.data.testTypeCode,
      productContentCode: state.data.productContentCode,
      paperTotalQuestion: state.data.noOfQuestion.toString(),
      paperTotalMarks: state.data.totalMarks,
      paperTotalDuration: state.data.duration,
      studentUserCode: userCode,
      centerCode: centerCode,
      batchCode: batchCode,
      productCode: productCode,
      testAttemptDuration: totalTimeSpent,
      obtainedMarks: obtainedMark.toDouble(),
      timeTableId: '',
      testAttemptDate: DateFormat("yyyy-MM-dd HH:mm").format(DateTime.now()),
      questionList: questions,
      skipQuestionCount: skipQuestionCount,
      rightAnswerCount: rightAnswerCount,
      wrongAnswerCount: wrongAnswerCount,
      percentage: percentage,
      paperQuestionCode: state.data.questionCode,
    );

    AppLogger.debug(tag: "linn.save.attempt", message: newAttempt);

    DynamicSummaryModel model = DynamicSummaryModel.setData(
        totalMarks: testModel.paperTotalMarks ?? '0',
        obtainedMarks: testModel.obtainedMarks ?? 0,
        numberOfQuestions: int.parse(testModel.paperTotalQuestion ?? '0'),
        numberOfAttempts: newAttempt,
        skippedCount: testModel.skipQuestionCount ?? 0,
        timeSpent: totalTimeSpent,
        rightAnswerCounts: testModel.rightAnswerCount ?? 0,
        wrongAnswerCounts: testModel.wrongAnswerCount ?? 0,
        testTypeCode: testModel.testTypeCode ?? "",
        testCode: testModel.testCode ?? "",
        solutionStatus: '',
        questionPaperCode: testModel.paperQuestionCode ?? '',
        duration: state.data.duration,
        productContentCode: testModel.productContentCode ?? '',
        testDisplayName: state.data.testDisplayName,
        isAvSolution: testModel.isAVSolution ?? false,
        isTextSolution: testModel.isTextSolution ?? false,
        onlineAssignmentId:onlineAssignmentId ,
        deviceUniqueId:state.data.deviceUniqueId,
        testStartedPaperId:state.data.testStartedPaperId??''
    );

    await  updateQuestionDetailData(questions[state.questionCurrentIndex]);


    final isSavingSuccess =
    await repository.insertTestResult(testModel: testModel , onlineAssignmentId:onlineAssignmentId , attempt:newAttempt);

    if (isSavingSuccess) {
      oneTimeBloc.add(DynamicQuestionsOneTimePassSummaryEvent(model: model));
      oneTimeBloc.add(DynamicQuestionsOneTimeLoadingDialogEvent(shouldShow: false));
      oneTimeBloc.add(DynamicQuestionsOneTimeNavigateEvent(
          route: Routes.dynamicTestSummaryScreen, arguments: null));
    } else {
      oneTimeBloc.add(DynamicQuestionsOneTimeLoadingDialogEvent(shouldShow: false));
      oneTimeBloc.add(DynamicQuestionsOneTimeSnackEvent(
        message: 'Saving Result got an error!',
      ));
    }
  }

 Future<void> updateQuestionDetailData(QuestionModel question)async{

     var model=DynamicTestQuestionDetailModel(
       studentAnswer: question.userSelectedOption,
       answerSelected: question.userAnswerOrder,
       isQuestionSkipped: question.isSkip,
       isQuestonSubmitted: question.isSubmit,
       timeSpent: question.questionDuration,
       questionMarks: double.tryParse(question.rightAns??"0.0") ,
      questionMarksObtained:  _getQuestionWiseMarks(question) ,
       markforReview: question.isMarkForReview,
       isAnsweredCorrect:_getIsQuestionAttemptRight(question),
      answeredMarkedforReview: ( (question.isMarkForReview==true) && (question.selectedOptionNo!=null))?true :false,
       deviceUniqueID: state.data.deviceUniqueId,
       onlineStudentAssignmentPaperID: state.data.testStartedPaperId,
       paperQuestionId: question.paperQuestionId,
       questionId: question.questionId
     );

   await repository.updateDynamicTestQuestionDetails( model );

 }

  double _getQuestionWiseMarks(QuestionModel vo) {
    double obtainedMarks = 0.0;

    if (vo.questionType == QuestionType.singleChoice) {
      if (vo.selectedOptionNo?.toLowerCase() == vo.answerText?.toLowerCase()) {
        obtainedMarks = double.parse(vo.rightAns??"0") + obtainedMarks;
      } else {
        if (!isEmpty(vo.wrongAns)) {
          obtainedMarks = double.parse(vo.wrongAns??"0");
        }
      }
    } else if (vo.questionType ==QuestionType.booleanChoice) {
      String rightOption = vo.answerText?.toLowerCase() == "true" ? "1" : "0";
      if (rightOption == vo.selectedOptionNo) {
        obtainedMarks = double.parse(vo.rightAns??"0") + obtainedMarks;
      } else {
        if (!isEmpty(vo.wrongAns)) {
          obtainedMarks = double.parse(vo.wrongAns??"0");
        }
      }
    } else if (vo.questionType == QuestionType.multipleChoice) {
      String rightAnswer = vo.answerText?.trim()??"";
      if (rightAnswer == vo.selectedOptionNo) {
        obtainedMarks = double.parse(vo.rightAns??"0") + obtainedMarks;
      } else {
        if (!(vo.wrongAns?.isEmpty==true)) {
          obtainedMarks = double.parse(vo.wrongAns??"0");
        }
      }
    } else if (vo.questionType == QuestionType.matchColumn) {
      String rightAnswer = vo.answerText??"";
      double totalMarks = 0.0;
      if (!isEmpty(vo.selectedOptionNo)) {
        List<String> individualOptions = rightAnswer.split(',');
        double marksForIndividualColumn = double.parse(vo.rightAns??"0") / individualOptions.length;
        List<String> individualOptionsSelected = vo.selectedOptionNo!.split(',');

        for (int i = 0; i < individualOptions.length; i++) {
          if (i < individualOptionsSelected.length) {
            if (individualOptions[i].toLowerCase() == individualOptionsSelected[i].toLowerCase()) {
              totalMarks += marksForIndividualColumn;
            }
          }
        }
      }
      obtainedMarks = totalMarks;
    } else {
      String rightAnswer = vo.answerText?.trim()??"";
      if (rightAnswer == vo.selectedOptionNo?.trim()) {
        obtainedMarks = double.parse(vo.rightAns??"0") + obtainedMarks;
      } else {
        if (!isEmpty(vo.wrongAns)) {
          obtainedMarks = double.parse(vo.wrongAns??"0");
        }
      }
    }

    return obtainedMarks;
  }
  bool _getIsQuestionAttemptRight(QuestionModel vo) {
    if (vo.questionType ==  QuestionType.singleChoice) {
      if (vo.selectedOptionNo?.toLowerCase() == vo.answerText?.toLowerCase()) {
        return true;
      } else {
        return false;
      }
    } else if (vo.questionType == QuestionType.booleanChoice) {
      String rightOption = vo.answerText?.toLowerCase() == "true" ? "1" : "0";
      if (rightOption == vo.selectedOptionNo) {
        return true;
      } else {
        return false;
      }
    } else if (vo.questionType == QuestionType.matchColumn) {
      String rightOption = vo.answerText??"";
      if (!isEmpty(vo.selectedOptionNo)) {
        if (vo.selectedOptionNo?.isNotEmpty==true) {
          String userAnswer = vo.selectedOptionNo??"";
          List<String> rightSeq = rightOption.split(',');
          List<String> userOption = userAnswer.split(',');

          bool isUserAnswerRight = false;
          for (int i = 0; i < rightSeq.length; i++) {
            if (rightSeq[i].toLowerCase() == userOption[i].toLowerCase()) {
              isUserAnswerRight = true;
            } else {
              isUserAnswerRight = false;
              break;
            }
          }
          return isUserAnswerRight;
        } else {
          return false;
        }
      } else {
        return false;
      }
    } else {
      String rightAnswer = vo.answerText??"";
      if (rightAnswer == vo.selectedOptionNo?.trim()) {
        return true;
      } else {
        return false;
      }
    }
  }

  Future<void> _onEnd({required DynamicQuestionsOneTimeBloc oneTimeBloc}) async {
    final questions = (state.uiState as QuestionsUiHasQuestionData).questions;
    final totalCount =
    questions.where((element) => element.isSkip ?? false == true).toList();
    oneTimeBloc.add(DynamicQuestionsOneTimeEndDialogEvent(
        shouldShow: true, totalSkippedCount: totalCount.length));
    await  updateQuestionDetailData(questions[state.questionCurrentIndex]);

  }

  Future<void> _showFIBDialog({required DynamicQuestionsOneTimeBloc oneTimeBloc,required int index}) async {
    oneTimeBloc.add(DynamicQuestionsOneTimeFIBDialogEvent(
        shouldShow: true,
    index: index
    ));
  }
  Future<void> _showMatchColumnDialog({required DynamicQuestionsOneTimeBloc oneTimeBloc,required String  initAnswer,required int index}) async {
    oneTimeBloc.add(DynamicQuestionsOneTimeMatchColumnDialogEvent(
        shouldShow: true,
        initAnswer:initAnswer,
        index: index
    ));
  }

  Future<void> _showOrderDialog({required DynamicQuestionsOneTimeBloc oneTimeBloc,required int index, required QuestionModel question}) async {
    oneTimeBloc.add(DynamicQuestionsOneTimeOrderDialogEvent(
        shouldShow: true,
        index: index,
      model: question
    ));
  }
}