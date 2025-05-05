import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/klt/features/questions/event/questions_one_time_bloc.dart';
import 'package:robomate/klt/features/welcome/bloc/welcome_bloc.dart';
import 'package:robomate/klt/features/welcome/model/welcome_model.dart';
import 'package:mtcomman/models/question_model.dart';
import 'package:mtcomman/models/test_model.dart';

import '../../../../routes/routes.dart';
import 'package:mtcomman/utils/session_manager.dart';
import '../../../core/types/question_type.dart';
import '../../../repository/test_module_repo.dart';
import '../../../util/time_display_converter.dart';
import '../../summary/model/summary_model.dart';
import '../model/questions_model.dart';

part 'questions_event.dart';
part 'questions_state.dart';

class KTQuestionsBloc extends Bloc<KTQuestionsEvent, KTQuestionsState> {
  final TestModuleRepository repository;
  bool   isEmpty(String? str) {
    return str == null || str.isEmpty;
  }
  KTQuestionsBloc({required this.repository})
      : super(KTQuestionsState.initial()) {
    on<KTQuestionsEvent>((event, emit) async {
      switch (event) {
        case KTQuestionsSetDataEvent():
          emit(state.passData(data: event.data));
          break;
        case KTQuestionsTabIndexEvent():
          emit(state.updateCurrentPage(index: event.index));
          break;
        case KTQuestionsClickNextEvent():
          await _onPageIncrease(emitter: emit);
          break;
        case KTQuestionsClickEndEvent():
          await _onEnd(oneTimeBloc: event.oneTimeBloc);
          break;
        case KTQuestionsGetSubjectEvent():
          await _getSubject(emitter: emit);
          break;
        case KTQuestionsNavigateEvent():
          await _navigate(oneTimeBloc: event.oneTimeBloc);
          break;
        case KTQuestionsLoadQuestionsFromDbEvent():
          await _loadQuestionsFromDb(emitter: emit);
          break;
        case KTQuestionsSetUserSelectedAnswerEvent():
          await _selectAnswer(
            emitter: emit,
            index: event.index,
            userSelectedAnswer: event.userSelectedAnswer,
          );
          break;
        case KTQuestionsSetSkipAnswerEvent():
          await _setHasSkipped(emitter: emit);
          break;
        case KTQuestionsSaveResultsEvent():
          await _saveResults(
              oneTimeBloc: event.questionOneTime,
              welcomeBloc: event.welcomeBloc,
              spentTimeSecond: event.spentTimeSecond);
          break;
        case KTQuestionsSelectFIBDialogEvent():
          await _showFIBDialog(oneTimeBloc: event.oneTimeBloc,index: event.index);
          break;

        case KTQuestionsSelectMatchColumnDialogEvent():
          await _showMatchColumnDialog(oneTimeBloc: event.oneTimeBloc,index: event.index,initAnswer: event.initAnswer);
          break;
        case KTQuestionsSelectOrderDialogEvent():
          await _showOrderDialog(oneTimeBloc: event.oneTimeBloc,index: event.index, question: event.question);
          break;
        case KTQuestionsSetUserSelectedMultiAnswerEvent():
          await _selectAnswer(
            emitter: emit,
            index: event.index,
            userSelectedAnswer: event.userSelectedAnswer,
          );
          break;
        case KTQuestionsLoadRefreshEvent():
          await _onPageRefresh(emitter: emit, isRefresh:true);
          break;
      }
    });
  }

  Future<void> _onPageIncrease(
      {required Emitter<KTQuestionsState> emitter}) async {
    final newPage = state.currentIndex + 1;
    emitter(state.updateCurrentPage(index: newPage));
  }
  Future<void> _onPageRefresh(
      {required Emitter<KTQuestionsState> emitter , required bool isRefresh}) async {
    emitter(state.setRefresh(isRefresh: isRefresh));
  }

  Future<void> _loadQuestionsFromDb(
      {required Emitter<KTQuestionsState> emitter}) async {
    String questionCode = state.data.questionCode;

    List<QuestionModel> questions =
    await repository.loadQuestionsFromDb(questionCode: questionCode);
    final hasData = QuestionsUiHasData(questions: questions);
    final errorState = QuestionsUiError();

    questions.isNotEmpty
        ? emitter(state.setState(state: hasData))
        : emitter(state.setState(state: errorState));
  }

  Future<void> _navigate({required QuestionsOneTimeBloc oneTimeBloc}) async {
    oneTimeBloc.add(QuestionsOneTimeNavigateEvent(
        route: Routes.testSummaryScreen, arguments: null));
  }

  Future<void> _getSubject({required Emitter<KTQuestionsState> emitter}) async {
    final session = SessionManager.instance;
    final color = session.selectedSubject?.subjectColor ?? "";
    final name = session.selectedSubject?.subjectDisplayName ?? "";
    emitter(state.setSubject(name: name, color: color));
    add(KTQuestionsLoadQuestionsFromDbEvent());
  }

  Future<void> _selectAnswer(
      {required Emitter<KTQuestionsState> emitter,
        required int index,
        required String? userSelectedAnswer}) async {
    emitter(
        state.setAnswer(index: index, userSelectedAnswer: userSelectedAnswer));
  }

  Future<void> _setHasSkipped(
      {required Emitter<KTQuestionsState> emitter}) async {
    final questions = (state.uiState as QuestionsUiHasData).questions;

    QuestionModel current = questions[state.currentIndex];
    bool hasAnswered = current.userSelectedOption?.isNotEmpty ?? false;

    emitter(state.setSkip(
      index: state.currentIndex,
      hasSkipped: hasAnswered ? false : true,
    ));
    add(KTQuestionsClickNextEvent());
  }

  Future<void> _saveResults({
    required QuestionsOneTimeBloc oneTimeBloc,
    required KTWelcomeBloc welcomeBloc,
    required int spentTimeSecond,
  }) async {
    String totalTimeSpent = formatTime(seconds: spentTimeSecond);

    // show loading before saving to DB
    oneTimeBloc.add(QuestionsOneTimeLoadingDialogEvent(shouldShow: true));
    // convert to TestModel

    final questions = (state.uiState as QuestionsUiHasData).questions;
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
        var  rightOption=element.answerText.toString().equalsIgnoreCase("1")?"1":"0";
     var userSelection=null;
     if(element.userSelectedOption.toString().equalsIgnoreCase("1")=="1")
       {
       userSelection="1";
       }else if(element.userSelectedOption.toString().equalsIgnoreCase("0")=="0")
         {
         userSelection="0";
         }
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

    KTWelcomeModel welcomeData = welcomeBloc.state.data;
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

    String timeTableId = await repository.getTimeTableIdForTest(
        productContentCode: state.data.productContentCode);

    int newAttempt = state.data.noOfAttempts + 1;
    AppLogger.debug(tag: "linn.save.attempt.from.state", message: newAttempt);
    TestModel testModel = TestModel(
      testCode: welcomeData.testCode,
      testTypeCode: welcomeData.testTypeCode,
      productContentCode: welcomeData.productContentCode,
      paperTotalQuestion: welcomeData.noOfQuestion.toString(),
      paperTotalMarks: welcomeBloc.state.totalMark,
      paperTotalDuration: welcomeData.duration,
      studentUserCode: userCode,
      centerCode: centerCode,
      batchCode: batchCode,
      productCode: productCode,
      testAttemptDuration: totalTimeSpent,
      obtainedMarks: obtainedMark.toDouble(),
      timeTableId: timeTableId,
      testAttemptDate: DateFormat("yyyy-MM-dd HH:mm").format(DateTime.now()),
      questionList: questions,
      skipQuestionCount: skipQuestionCount,
      rightAnswerCount: rightAnswerCount,
      wrongAnswerCount: wrongAnswerCount,
      percentage: percentage,
      paperQuestionCode: state.data.questionCode,
    );

    AppLogger.debug(tag: "linn.save.attempt", message: newAttempt);

    SummaryModel model = SummaryModel.setData(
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
        solutionStatus: state.data.solutionStatus,
        questionPaperCode: testModel.paperQuestionCode ?? '',
        duration: state.data.duration,
        productContentCode: testModel.productContentCode ?? '',
        testDisplayName: state.data.testDisplayName,
        isAvSolution: testModel.isAVSolution ?? false,
        isTextSolution: testModel.isTextSolution ?? false);

    final isSavingSuccess =
    await repository.insertTestResult(testModel: testModel);

    if (isSavingSuccess) {
      oneTimeBloc.add(QuestionsOneTimePassSummaryEvent(model: model));
      oneTimeBloc.add(QuestionsOneTimeLoadingDialogEvent(shouldShow: false));
      oneTimeBloc.add(QuestionsOneTimeNavigateEvent(
          route: Routes.testSummaryScreen, arguments: null));
    } else {
      oneTimeBloc.add(QuestionsOneTimeLoadingDialogEvent(shouldShow: false));
      oneTimeBloc.add(QuestionsOneTimeSnackEvent(
        message: 'Saving Result got an error!',
      ));
    }
  }

  Future<void> _onEnd({required QuestionsOneTimeBloc oneTimeBloc}) async {
    final questions = (state.uiState as QuestionsUiHasData).questions;
    final totalCount =
    questions.where((element) => element.isSkip ?? false == true).toList();
    oneTimeBloc.add(QuestionsOneTimeEndDialogEvent(
        shouldShow: true, totalSkippedCount: totalCount.length));
  }

  Future<void> _showFIBDialog({required QuestionsOneTimeBloc oneTimeBloc,required int index}) async {
    oneTimeBloc.add(QuestionsOneTimeFIBDialogEvent(
        shouldShow: true,
    index: index
    ));
  }
  Future<void> _showMatchColumnDialog({required QuestionsOneTimeBloc oneTimeBloc,required String  initAnswer,required int index}) async {
    oneTimeBloc.add(QuestionsOneTimeMatchColumnDialogEvent(
        shouldShow: true,
        initAnswer:initAnswer,
        index: index
    ));
  }

  Future<void> _showOrderDialog({required QuestionsOneTimeBloc oneTimeBloc,required int index, required QuestionModel question}) async {
    oneTimeBloc.add(QuestionsOneTimeOrderDialogEvent(
        shouldShow: true,
        index: index,
      model: question
    ));
  }
}