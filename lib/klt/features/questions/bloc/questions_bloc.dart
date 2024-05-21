import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/helpers/db_helper/course_db_helper.dart';
import 'package:robomate/klt/features/questions/event/questions_one_time_bloc.dart';
import 'package:robomate/klt/features/welcome/bloc/welcome_bloc.dart';
import 'package:robomate/klt/features/welcome/model/welcome_model.dart';
import 'package:robomate/models/question_model.dart';
import 'package:robomate/models/test_model.dart';
import 'package:robomate/storage/app_shared_pref.dart';

import '../../../../helpers/app_logger.dart';
import '../../../../routes/routes.dart';
import '../../../../utils/session_manager.dart';
import '../../../repository/test_module_repo.dart';
import '../model/questions_model.dart';

part 'questions_event.dart';

part 'questions_state.dart';

class KTQuestionsBloc extends Bloc<KTQuestionsEvent, KTQuestionsState> {
  final TestModuleRepository repository;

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
              userSelectedAnswer: event.userSelectedAnswer);
          break;
        case KTQuestionsSetSkipAnswerEvent():
          await _setHasSkipped(emitter: emit, index: event.index);
          break;
        case KTQuestionsSaveResultsEvent():
          await _saveResults(
              oneTimeBloc: event.oneTimeBloc, welcomeBloc: event.welcomeBloc);
          break;
      }
    });
  }

  Future<void> _onPageIncrease(
      {required Emitter<KTQuestionsState> emitter}) async {
    final newPage = state.currentIndex + 1;
    emitter(state.updateCurrentPage(index: newPage));
  }

  Future<void> _loadQuestionsFromDb(
      {required Emitter<KTQuestionsState> emitter}) async {
    AppLogger.d(tag: "lee.bal.question.bloc", data: state.data.questionCode);

    List<QuestionModel> questions = await repository.loadQuestionsFromDb(
        questionCode: state.data.questionCode);

    AppLogger.d(tag: "lee.bal.question.shala", data: questions.length);
    emitter(state.setQuestions(questions: questions));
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

  Future<void> _setHasSkipped({
    required Emitter<KTQuestionsState> emitter,
    required int index,
  }) async {
    QuestionModel current = state.questions[index];
    bool hasAnswered = current.userSelectedOption?.isNotEmpty ?? false;

    emitter(state.setSkip(
      index: index,
      hasSkipped: !hasAnswered,
    ));
    add(KTQuestionsClickNextEvent());
  }

  Future<void> _saveResults(
      {required QuestionsOneTimeBloc oneTimeBloc,
      required KTWelcomeBloc welcomeBloc}) async {
    AppLogger.d(tag: "kth.save.start", data: "started");
    oneTimeBloc.add(QuestionsOneTimeEndDialogEvent(
      shouldShow: false,
      totalSkippedCount: 0,
    ));
    final skipQuestions = state.questions
        .where((element) => element.isSkip ?? false == true)
        .toList();

    final answerQuestions = state.questions
        .where((element) => (element.isSkip ?? false) == false)
        .toList();

    final rightAnswerQuestions = answerQuestions
        .where((element) => element.answerText == element.userSelectedOption)
        .toList();

    int skipQuestionCount = skipQuestions.length;
    int rightAnswerCount = rightAnswerQuestions.length;
    int wrongAnswerCount = answerQuestions.length - rightAnswerCount;
    double percentage = rightAnswerCount / state.questions.length * 100;

    /* vo.setTestCode(mTestCode);
    vo.setTestTypeCode(mTestTypeCode);
    vo.setStudentUserCode(Utility.getUserCode(TestDisplayActivity.this));
    vo.setCenterCode(strCenterCode);
    vo.setBatchCode(strBatchCode);
    vo.setProductCode(Utility.getProductCode(TestDisplayActivity.this));
    vo.setProductContentCode(mProductContentCode);
    vo.setPaperTotalQuestion(mNoofQuestion);
    vo.setPaperTotalMarks(mTotalMarks);
    vo.setPaperTotalDuration(Duration);
    vo.setTestAttemptDuration(attemptedTime);
    vo.setTestAttemptDate(mFormatYYYYMMDD.format(new Date()));
    vo.setSkipQuestionCount(finalSkipQuestionCount1);
    vo.setRightAnswerCount(finalRightAnswerCount1);
    vo.setObtainedMarks(finalObtainedMarks1);
    vo.setQuestionList(MTGlobalDataManager.getInstance().getQuestionList());
    vo.setTimeTableId(timeTableId);
    vo.setWrongAnswerCount((Integer.parseInt(mNoofQuestion) - finalRightAnswerCount1) - finalSkipQuestionCount1);
    vo.setPercentage(finalRightAnswerCount1 / (Float.parseFloat(mTotalMarks) * 100));*/
    KTWelcomeModel welcomeData = welcomeBloc.state.data;
    final pref = AppSharedPref.instance;

/*    final int noOfQuestion;
    final String testCategory;
    final String chapterCode;
    final String testDisplayName;
    final String contentTypeCode;
    final String testCode;
    final String productContentCode;
    final int duration;
    final String testTypeCode;
    final String solutionStatus;
    final bool isQuestionChanged;*/
    final userCode = SessionManager.instance.userModel.userCode;
    final productCode = SessionManager.instance.selectedProduct.productCode;
    String? batchCode = '0';
    String? centerCode = '0';

    for (var batch in SessionManager.instance.listBatchModel) {
      if (batch.productCode.toString().equalsIgnoreCase(
          SessionManager.instance.selectedProduct.productCode)) {
        batchCode = batch.batchCode;
        centerCode = batch.centerCode;

        String? batchCodeFromDB;
        if (batchCodeFromDB?.isNotEmpty == true) {
          batchCode = batchCodeFromDB;
        }
      }
    }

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
        testAttemptDuration: '',
        // todo : get from timer
        timeTableId: '',
        // todo : get time table id for test from db
        testAttemptDate: DateFormat("yyyy-MM-dd HH:mm").format(DateTime.now()),
        questionList: state.questions,
        skipQuestionCount: skipQuestionCount,
        rightAnswerCount: rightAnswerCount,
        wrongAnswerCount: wrongAnswerCount,
        percentage: percentage);

    AppLogger.d(tag: "kth.save.testCode", data: testModel.testCode);
    AppLogger.d(tag: "kth.save.testTypeCode", data: testModel.testTypeCode);
    AppLogger.d(
        tag: "kth.save.studentUserCode", data: testModel.studentUserCode);
    AppLogger.d(tag: "kth.save.centerCode", data: testModel.centerCode);
    AppLogger.d(tag: "kth.save.batchCode", data: testModel.batchCode);
    AppLogger.d(tag: "kth.save.productCode", data: testModel.productCode);
    AppLogger.d(
        tag: "kth.save.productContentCode", data: testModel.productContentCode);
    AppLogger.d(
        tag: "kth.save.paperTotalQuestion", data: testModel.paperTotalQuestion);
    AppLogger.d(
        tag: "kth.save.paperTotalMarks", data: testModel.paperTotalMarks);
    AppLogger.d(
        tag: "kth.save.paperTotalDuration", data: testModel.paperTotalDuration);
    AppLogger.d(
        tag: "kth.save.testAttemptDuration",
        data: testModel.testAttemptDuration);
    AppLogger.d(
        tag: "kth.save.testAttemptDate", data: testModel.testAttemptDate);
    AppLogger.d(
        tag: "kth.save.questionList", data: testModel.questionList.toString());
    AppLogger.d(tag: "kth.save.timeTableId", data: testModel.timeTableId);
    AppLogger.d(
        tag: "kth.save.skipQuestionCount",
        data: testModel.skipQuestionCount.toString());
    AppLogger.d(
        tag: "kth.save.rightAnswerCount",
        data: testModel.rightAnswerCount.toString());
    AppLogger.d(
        tag: "kth.save.wrongAnswerCount",
        data: testModel.wrongAnswerCount.toString());
    AppLogger.d(
        tag: "kth.save.percentage", data: testModel.percentage.toString());
    /*  oneTimeBloc.add(QuestionsOneTimeLoadingDialogEvent(shouldShow: true));
    //todo : save TestModel

    oneTimeBloc.add(QuestionsOneTimeLoadingDialogEvent(shouldShow: false));

    // if success => navigate to summary
    // if fail
    oneTimeBloc.add(QuestionsOneTimeSnackEvent(
      message: 'Saving Result got an error!',
    ));*/
  }

  Future<void> _onEnd({required QuestionsOneTimeBloc oneTimeBloc}) async {
    final totalCount = state.questions
        .where((element) => element.isSkip ?? false == true)
        .toList();
    oneTimeBloc.add(QuestionsOneTimeEndDialogEvent(
        shouldShow: true, totalSkippedCount: totalCount.length));
  }
}
