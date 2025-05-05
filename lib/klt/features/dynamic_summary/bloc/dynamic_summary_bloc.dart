import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/klt/features/answers/model/answer_model.dart';
import 'package:robomate/klt/features/summary/event/summary_one_time_bloc.dart';
import 'package:robomate/klt/features/summary/model/summary_model.dart';
import 'package:robomate/klt/util/constants.dart';
import 'package:robomate/network/endpoints.dart';
import 'package:robomate/repository/test_repo.dart';
import 'package:robomate/routes/routes.dart';
import 'package:robomate/storage/app_shared_pref.dart';
import 'package:mtcomman/utils/session_manager.dart';
import 'package:sprintf/sprintf.dart';

import '../../../../ui/workmanager/work_manager_service.dart';
import '../../../../utils/enums/sub_scription_type.dart';
import '../../../repository/roboassess_test_module_repository.dart';
import '../../../repository/test_module_repo.dart';
import '../../dynamic_answer/model/dynamic_answer_model.dart';
import '../../summary/model/dyanmic_summary_model.dart';
import '../event/dynamic_summary_one_time_bloc.dart';

part 'dynamic_summary_event.dart';
part 'dynamic_summary_state.dart';

class KTDynamicSummaryBloc extends Bloc<KTDynamicSummaryEvent, KTDynamicSummaryState> {
  RoboAssessTestModuleRepository repository;

  KTDynamicSummaryBloc({required this.repository})
      : super(KTDynamicSummaryState(
            data: DynamicSummaryModel.initial(),
            username: '',
            enabledViewSolution: false)) {
    on<KTDynamicSummaryEvent>((event, emit) async {
      switch (event) {
        case KTDynamicSummarySetDataEvent():
          await _setData(emitter: emit, data: event.data);
          break;
        case KTDynamicSummarySyncDataEvent():
          await _syncData(emitter: emit, oneTimeBloc: event.oneTimeBloc);
          break;
        case KTDynamicSummaryClickViewEvent():
          await _onClickView(oneTimeBloc: event.oneTimeBloc);
          break;
      }
    });
  }

  Future<void> _setData(
      {required Emitter<KTDynamicSummaryState> emitter,
      required DynamicSummaryModel data}) async {
    String name = SessionManager.instance.userModel.firstName ?? '';
    emitter(state.setData(data: data));
    emitter(state.setUsername(name: name));
    emitter(state.setEnabledSolution(enabled: true));
  }

  Future<void> _syncData(
      {required Emitter<KTDynamicSummaryState> emitter,
      required DynamicSummaryOneTimeBloc oneTimeBloc}) async {
    final sharedPref = AppSharedPref.instance;
    final connection = await (Connectivity().checkConnectivity());
    bool hasConnection = connection != ConnectivityResult.none;

    if (hasConnection) {
      // todo : check with Android with log
      final testCode = state.data.testCode;
      final userCode = sharedPref.userModel?.userCode ?? '';

      // todo : start service
      WorkManagerService.instance.handleActionUploadUserTest(
        testCode: testCode,
        userCode: userCode,
      );
      var dynamicTestActivity=await repository.getCurrentAttemptedTestDataForSync(onlineAssignmentId:state.data.onlineAssignmentId, deviceUniqueId: state.data.deviceUniqueId);

      var isSuccess=await repository.sendDynamicTestDetails(dynamicTestActivity);

      if(isSuccess){
   await repository.updateSyncStatus(dynamicTestActivity.individualModel!);
 if(dynamicTestActivity.individualModel!.isTestSubmitted==true)
   {
     final info = await PackageInfo.fromPlatform();
     var isCompleted  = await repository.sendUserTestEventStatus(userCode: userCode, onlineStudentAssignmentID: dynamicTestActivity.individualModel!.onlineStudentAssignmentID.toString(), screenName: "Test", appName: info.appName, eventName: "COMPLETED");
 if(isCompleted)
   {
     await repository.updateTestStatus(status: "submitted", onlineAssignmentId:  dynamicTestActivity.individualModel!.onlineStudentAssignmentID!);
     var url =sharedPref.appConfiguration?.config?.apiRootUrl ??"https://roboapi.robomateplus.in/"+  sprintf(Endpoints.dynamicTestResult,[dynamicTestActivity.individualModel!.onlineStudentAssignmentID,dynamicTestActivity.individualModel!.onlineStudentAssignmentID]);
     var response  =   await repository.getServiceData(url: url);
try {
  if (response.statusCode == 200){
    var testResult = response.data["TestResult"];
    var statusCode = testResult["StatusCode"];
    var message = testResult["Message"];

    var questionValue=testResult["Questions"];
    var attemptValue=testResult["Attempts"];
    var skipValue=testResult["Skipped"];
    var totalMarks= testResult["TotalMarks"];
    var rightAnswer= testResult["RightAnswer"];
    var wrongAnswer= testResult["WrongAnswer"];
    var timeSpent= testResult["TimeSpent"];

  if (statusCode == "202") {

  } else {
    emitter(state.setData(data: DynamicSummaryModel(
      totalMarks: totalMarks, obtainedMarks: state.data.obtainedMarks,
      numberOfQuestions: state.data.numberOfQuestions,
      numberOfAttempts: attemptValue,
      skippedCount: skipValue,
      timeSpent: timeSpent,
      rightAnswerCounts: rightAnswer,
      wrongAnswerCounts: wrongAnswer,
      duration: state.data.duration,
      testTypeCode: state.data.testTypeCode,
      testCode: state.data.testCode,
      solutionStatus: state.data.solutionStatus,
      questionPaperCode: state.data.questionPaperCode,
      productContentCode: state.data.productContentCode,
      testDisplayName:state.data.testDisplayName,
      isAvSolution: state.data.isAvSolution,
      isTextSolution:  state.data.isTextSolution,
      onlineAssignmentId: state.data.onlineAssignmentId,
      deviceUniqueId: state.data.deviceUniqueId,
        testStartedPaperId:''
    )));
  }
}else{
    String message ="Please try again";
    oneTimeBloc
        .add(DynamicSummaryOneTimeOkDialogEvent(message: message, shouldShow: true));
  }
}catch(e){
  String message ="Please try again";
  oneTimeBloc.add(DynamicSummaryOneTimeOkDialogEvent(message: message, shouldShow: true));
}
}

   }else
     {
       final info = await PackageInfo.fromPlatform();
       await repository.sendUserTestEventStatus(userCode: userCode, onlineStudentAssignmentID: dynamicTestActivity.individualModel!.onlineStudentAssignmentID.toString(), screenName: "Test", appName: info.appName, eventName: "PARTIAL_COMPLETED");

     }
   }

 }else{
      String message =
          "It seems you not connected to internet. \nPlease connect to internet and logout &amp; login again to auto-sync your test details.";
      oneTimeBloc
          .add(DynamicSummaryOneTimeOkDialogEvent(message: message, shouldShow: true));
 }

  }

  Future<void> _onClickView({required DynamicSummaryOneTimeBloc oneTimeBloc}) async {

    KTDynamicAnswerModel model = KTDynamicAnswerModel.wrap(data: state.data);
    oneTimeBloc.add(DynamicSummaryOneTimePassAnswersEvent(model: model));
    oneTimeBloc.add(DynamicSummaryOneTimeNavigateEvent(route: Routes.dynamicTestAnswersScreen, arguments: null));

  }
}
