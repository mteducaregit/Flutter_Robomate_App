import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/models/dynamic_test_summary_model.dart';
import 'package:sprintf/sprintf.dart';
import 'package:mtcomman/helpers/app_message.dart';
import 'package:mtcomman/helpers/db_helper/test_db_helper.dart';
import 'package:mtcomman/klt/types/question_type.dart';
import 'package:mtcomman/models/app_config_model.dart';
import 'package:mtcomman/models/dynamic_test_Individual_model.dart';
import 'package:mtcomman/models/dynamic_test_activity_model.dart';
import 'package:mtcomman/models/dynamic_test_question_details_model.dart';
import 'package:mtcomman/models/dynamic_test_tile_model.dart';
import 'package:mtcomman/models/product_content_details_model.dart';
import 'package:mtcomman/models/questiom_image_model.dart';
import 'package:mtcomman/models/question_model.dart';
import '../../repository/auth_repo.dart';
import '../../repository/test_repo.dart';
import 'package:mtcomman/utils/enums/dynamic_test_navigation_type.dart';
import 'package:mtcomman/utils/session_manager.dart';
import 'package:mtcomman/utils/utils.dart';
import 'package:mtcomman/bloc/base_bloc.dart';

enum DynamicTestWelcomeStatus {
  invalid,
  valid,
}

// State
class DynamicTestWelcomeState {
  DynamicTestWelcomeStatus status;
  List<bool>? testTabList;
  List<ProductContentDetailModel>? testList;
  List<String>? testDataList;
  String? testType;
  String? btnStartText;
  String? testTimeMessage ;

  String? attempt ;
  String? totalMarks ;
  String? noOfQuestion ;
  String? testCode ;
  String? bestAttempt ;

  bool? isVisibleTestTimeMessage;
  bool? enableBtnStart;
  bool? isShowEOMR;
  bool? isRandom;

  int? testTotalDuration ;
  int? testPaperId;
  int? testId;

  DynamicTestWelcomeState({
    this.status = DynamicTestWelcomeStatus.invalid,
    this.testTabList,
    this.testList,
    this.testDataList,
    this.testType,
    this.testTimeMessage,
    this.btnStartText,
    this.isVisibleTestTimeMessage,
    this.enableBtnStart,
    this.isShowEOMR,
    this.testTotalDuration,
    this.attempt,
    this.totalMarks ,
    this.noOfQuestion,
    this.testPaperId,
    this.isRandom,
    this.testCode,
    this.testId,
    this.bestAttempt,
  });

  DynamicTestWelcomeState copyWith({
    DynamicTestWelcomeStatus? status,
    List<bool>? testTabList,
    List<ProductContentDetailModel>? testList,
    List<String>? testDataList,
    String? testType,
    String? testTimeMessage,
    String? btnStartText,

    bool? isVisibleTestTimeMessage,
    bool? enableBtnStart,

    String? attempt ,
    String? totalMarks ,
    String? noOfQuestion ,
    String? testCode ,
    String? bestAttempt ,

    bool? isShowEOMR,
    bool? isRandom,

    int? testTotalDuration,
    int? testPaperId,
    int? testId
  }) {
    return DynamicTestWelcomeState(
      status: status ?? this.status,
      testTabList: testTabList ?? this.testTabList,
      testList: testList ?? this.testList,
      testDataList: testDataList ?? this.testDataList,
      testType: testType ?? this.testType,
      testTimeMessage:testTimeMessage ?? this.testTimeMessage,
      btnStartText:btnStartText ?? this.btnStartText,
      isVisibleTestTimeMessage : isVisibleTestTimeMessage ?? this.isVisibleTestTimeMessage,
      enableBtnStart: enableBtnStart ?? this.enableBtnStart,
        isShowEOMR:isShowEOMR ?? this.isShowEOMR,
        testTotalDuration:testTotalDuration ?? this.testTotalDuration,
        attempt:attempt ?? this.attempt,
        totalMarks: totalMarks ?? this.totalMarks,
        noOfQuestion: noOfQuestion ?? this.noOfQuestion,
        testPaperId:testPaperId ?? this.testPaperId ,
        isRandom: isRandom ?? this.isRandom,
        testCode: testCode ?? this.testCode,
        testId:testId ?? this.testId,
        bestAttempt: bestAttempt?? this.bestAttempt
    );
  }

  @override
  String toString() {
    return 'DynamicTestWelcomeState { status: $status }';
  }
}

class DynamicTestWelcomeBloc extends BaseCubit<DynamicTestWelcomeState> {
  DynamicTestWelcomeBloc() : super(initialValue: DynamicTestWelcomeState());
  final TestRepository _testRepository = TestRepository();
     bool? isDownloadQuestions;
  final DateFormat formatter = DateFormat('yyyy-MM-dd');
  final connectivityResult = Connectivity().checkConnectivity();
  final AuthRepository _authRepository = AuthRepository();
  DateFormat formatYYYYMMDD = DateFormat("yyyy-MM-dd HH:mm");
  DateFormat formatYYYMMDDTHH = DateFormat("yyyy-MM-dd'T'HH:mm:ss");
  DateFormat formatDDMMYY = DateFormat("dd/MM/yyyy hh:mm aa");

  String? testStartDate;
  String? testEndDate;
  bool? isShowQuestionInSinglePage=false;
  int?  onlineStudentAssignmentID=0;

  Timer? _timer;

  DateTime? currentDate;
  DateTime? startDate;

  Future<bool> onSignInRequest() async {
    try {
      return await _authRepository
          .onSignInRequest(
          email: pref.userEmail.toString(),
          password: pref.userPassword.toString())
          .then((response) {
        Map<String, List<String>> headers = response.headers.map;
        pref.token = headers["token"]?.first;
        return true;
      });
    } catch (e) {
      AppMessage.errorMessage(e.toString());
      return false;
    }
  }
   loadInitData({  required String? noOfQuestion,required String? bestAttempt ,required int? testId, required String? testCode ,required int? testPaperId, required String? totalMarks , required String? attempt ,required int? testTotalDuration,required String? testStartDate,required String? testEndDate,required int? onlineStudentAssignmentID,required bool? isShowQuestionInSinglePage, required bool? isShowEOMR , required bool? isRandom})
   {
     this.testStartDate=testStartDate;
     this.testEndDate=testEndDate;
     this.onlineStudentAssignmentID=onlineStudentAssignmentID;
     this.isShowQuestionInSinglePage=isShowQuestionInSinglePage;
     commit(state.copyWith(noOfQuestion:noOfQuestion, bestAttempt:bestAttempt,testId:testId, testCode:testCode,testPaperId:testPaperId,totalMarks:totalMarks,attempt:attempt,isShowEOMR:isShowEOMR,testTotalDuration:testTotalDuration,isRandom:isRandom ));
   }
  Future<void> isDownloadQuestion(int? onlineStudentAssignmentID)
async{
  isDownloadQuestions= await  TestDBHelper.getIsDownloadQuestions(onlineStudentAssignmentID);
}
  Future<void> setStartAndEndTestTime(BuildContext context) async{
if(connectivityResult != ConnectivityResult.none) {
  commit(
      state.copyWith(isVisibleTestTimeMessage: false, enableBtnStart: false));

  onSignInRequest().then((value) async {
    if (value) {
      checkTestDatesToCurrentDate(context);
    }
  });
}else
  {
    commit(
        state.copyWith(testTimeMessage: "Internet connection unavailable."));
    await _authRepository.getConfigurations().then((response) {
      AppConfigurationResponse appConfigurationResponse = AppConfigurationResponse.fromJson(response.data);

    });
  }
  }
  checkTestDatesToCurrentDate(BuildContext context)async
  {
    await _authRepository.getConfigurations().then((response) async{
      AppConfigurationResponse appConfigurationResponse =
      AppConfigurationResponse.fromJson(response.data);
      final config = appConfigurationResponse.config;
      SessionManager.instance.appConfigurationModel =
          appConfigurationResponse.config;
      //save configuration to preference
      pref.appConfiguration = appConfigurationResponse;

      var isVisibleTestTimeMessage ;
      var mTestTimeMessage ;
      var enableStartButton;
      var startButtonText;

      if(config?.today!=null)
      {

        try {
          DateFormat format1 = DateFormat("yyyy-MM-dd HH:mm:ss");

           currentDate = format1.parse(
              config?.today.toString() ?? DateTime.now().toString());
           startDate = formatYYYMMDDTHH.parse(
              testStartDate.toString());
          DateTime endDate = formatYYYMMDDTHH.parse( testEndDate.toString());
          DateFormat formatMMMyyy = DateFormat("dd MMM yyyy HH:mm:ss");


            if(currentDate?.isAfter(endDate)==true)
            {
              isVisibleTestTimeMessage=true;
              mTestTimeMessage=sprintf("This test has expired on %1\$s. Now, this test cannot be taken.",[formatDDMMYY.format(endDate)]);

            }else if(currentDate?.isBefore(startDate!)==true)
            {
            if(isShowQuestionInSinglePage==true)
              {
               var isPdfDownloaded=   await checkIfPdfDownloaded(userCode:SessionManager.instance.userModel.userCode,assignmentId:onlineStudentAssignmentID.toString());

               if(!isPdfDownloaded){
                 isVisibleTestTimeMessage=true;
                 final DateFormat dateFormat = DateFormat('dd/MM/yyyy', 'en');
                 final DateFormat timeFormat = DateFormat('hh:mm a', 'en');

                 final String formattedDate = '${dateFormat.format(startDate!)} at ${timeFormat.format(startDate!)}';
                 mTestTimeMessage=sprintf("The test will open on %1\$s. You can download the test now and keep it ready but you can attempt the test as per its start date \&amp; time.",[formattedDate]);
                 enableStartButton=true;
                 startButtonText="Download Test";

               }else
                 {
                   //todo: startTimer
                   startTimer(startDate,startDate!.millisecond-currentDate!.millisecond);

                   enableStartButton=false;
                 }
              }else
                {
                  if(!(isDownloadQuestions==true))
                    {
                      isVisibleTestTimeMessage=true;
                      final DateFormat dateFormat = DateFormat('dd/MM/yyyy', 'en');
                      final DateFormat timeFormat = DateFormat('hh:mm a', 'en');

                      final String formattedDate = '${dateFormat.format(startDate!)} at ${timeFormat.format(startDate!)}';
                      mTestTimeMessage=sprintf("The test will open on %1\$s. You can download the test now and keep it ready but you can attempt the test as per its start date \&amp; time.",[formattedDate]);
                      enableStartButton=true;
                      startButtonText="Download Test";
                    }else
                      {
                        // todo: startTimer
                        startTimer(startDate,startDate!.millisecond-currentDate!.millisecond);

                        enableStartButton=false;
                      }
                }

            }else
            {
              if(Utils.isDeviceDateDiffer(DateTime.now(),currentDate!)) {

                AppMessage.showAlertDialog(context, title: "Date Conflicts",
                    content: "${sprintf(
                        "Server date : %1\$s\nDevice date : %2\$s. Please correct your device date and relaunch the test.",
                        [
                          formatMMMyyy.format(currentDate!),
                          formatMMMyyy.format(DateTime.now())
                        ])} ",
                    positiveButtonText: "OK");
              }
              else
              {
                enableStartButton=true;

              }
            }

    commit(state.copyWith(testTimeMessage: mTestTimeMessage,isVisibleTestTimeMessage:isVisibleTestTimeMessage,enableBtnStart:enableStartButton,btnStartText:startButtonText ));

        }catch(e)
        {

        }
      }
    });
  }
  Future<bool> checkIfPdfDownloaded({required String? userCode, required String assignmentId}) async {
    final directory = await getExternalStorageDirectory();

    final filePath = '${directory!.path}/$userCode/$assignmentId/$assignmentId.pdf';
    final pdfFile = File(filePath);

    // Check if file exists
    bool isPdfDownloaded = pdfFile.existsSync();

    // Replace this with actual database check if needed
    // Example: await RoboAssesDatabaseController.instance.getIsDownloadOmrPdf(assignmentId);
    if (!isPdfDownloaded) {
      isPdfDownloaded = false;
    }

    return isPdfDownloaded;
  }
  Future<DynamicTestNavigationType?> getDynamicTestOMRQuestionDetails(String? testCode,bool? isRandom) async{
     var isNavigateToOMR=false;
    try {
      return   await _testRepository.getDynamicTestOMRQuestionDetails(testCode ?? "")
          .then((value) async {
             try{
        String strURL = await TestDBHelper.setUserTestQuestionData(
            data: value.data[0],
            testCode: testCode ?? "",
            onlineStudentAssignmentID: onlineStudentAssignmentID,
            isQuestionRandom: isRandom);

        File pdfFile = await Utils.getPdfFile(
            SessionManager.instance.userModel.userCode ?? "",
            onlineStudentAssignmentID ?? -1);

        bool isPdfDownloaded = await TestDBHelper.getIsDownloadOmrPdf(
            onlineStudentAssignmentID);

        if (!(pdfFile.exists() == true)) {
          isPdfDownloaded = false;
        }
        if (!(isPdfDownloaded)) {
          final directory = await getExternalStorageDirectory();
          final destFile = '${directory?.path}/${SessionManager.instance
              .userModel.userCode}/${onlineStudentAssignmentID}.pdf';

          await Utils.getPdfFile(
              SessionManager.instance.userModel.userCode ?? "",
             onlineStudentAssignmentID ?? -1);

          String msg = await Utils.downloadFileWithAuth(
              strURL, " ${onlineStudentAssignmentID ?? -1}.pdf",
              destFile ?? "", "");

          if (!(msg.equalsIgnoreCase("fail"))) {
            await TestDBHelper.updateIsDownloadOmrPdf(
                onlineStudentAssignmentID);
          }
          if(state.btnStartText?.equalsIgnoreCase("Download Test")==true)
            {

              commit(state.copyWith(enableBtnStart: false,btnStartText: "Start Test"));
         // todo: startTimer
              startTimer(startDate,startDate!.millisecond-currentDate!.millisecond);

            }else
              {
                // todo:checkAndStartOrResumeTest
              return   checkAndStartOrResumeTest();
              }
        }
             }catch(e)
             {}
      }


      );
    }catch(e)
    {

    }
  }
  Future<DynamicTestNavigationType?> dynamicTestQuestionDetails(String? testCode,bool? isRandom)
  async{
    return  await onSignInRequest().then((value) async{
      if(value)
      {
        return    await _testRepository.getDynamicTestQuestionDetails(testCode: testCode??"").then((value) async{
            try{
              String strURL = await TestDBHelper.setUserTestQuestionData(
                  data: value.data,
                  testCode:testCode ?? "",
                  onlineStudentAssignmentID: onlineStudentAssignmentID,
                  isQuestionRandom: isRandom);

              File pdfFile = await Utils.getPdfFile(
                  SessionManager.instance.userModel.userCode ?? "",
                  onlineStudentAssignmentID ?? -1);

              bool isPdfDownloaded = await TestDBHelper.getIsDownloadOmrPdf(
                  onlineStudentAssignmentID);

              if (!(pdfFile.exists() == true)) {
                isPdfDownloaded = false;
              }
              if (!(isPdfDownloaded)) {
                final directory = await getExternalStorageDirectory();
                final destFile = '${directory?.path}/${SessionManager.instance
                    .userModel.userCode}/${onlineStudentAssignmentID}.pdf';

                await Utils.getPdfFile(
                    SessionManager.instance.userModel.userCode ?? "",
                    onlineStudentAssignmentID ?? -1);

                String msg = await Utils.downloadFileWithAuth(
                    strURL, " ${onlineStudentAssignmentID ?? -1}.pdf",
                    destFile ?? "", "");

                if (!(msg.equalsIgnoreCase("fail"))) {
                  await TestDBHelper.updateIsDownloadOmrPdf(
                      onlineStudentAssignmentID);
                }
                await TestDBHelper.updateIsDownloadQuestionState(onlineStudentAssignmentID);

                if(state.btnStartText?.equalsIgnoreCase("Download Test")==true)
                {

                  commit(state.copyWith(enableBtnStart: false,btnStartText: "Start Test"));
                  // todo: startTimer
                  startTimer(startDate,startDate!.millisecond-currentDate!.millisecond);

                }else
                {
                  // todo:checkAndStartOrResumeTest
                  return   checkAndStartOrResumeTest();
                }
              }
            }catch(e)
            {
              AppLogger.log("error in  dynamicTestQuestionDetails  : ${e.toString()}");
            }


        });

      }
    });
  }

  Future<DynamicTestNavigationType?>  checkAndStartOrResumeTest() async {

    String testStartedDeviceID=  await  TestDBHelper.checkAnyStartedTest(onlineStudentAssignmentID);
    if(testStartedDeviceID.isNotEmpty)
    {
      String startedTestAssignmentPaperID=  await TestDBHelper.getCompletedTestAssignmentPaperID( (int.tryParse(state?.attempt??"0")??0)+1,onlineStudentAssignmentID);

      String questionProperties  = await TestDBHelper.getQuestionProperties(testStartedDeviceID);

      if(!isEmpty(questionProperties))
      {
        int  tempDuration=0;
        List<String> strArr=questionProperties.split("_");
        if(int.tryParse(strArr[0])!=0)
        {
          tempDuration= ((state.testTotalDuration??0) * 60)-(int.tryParse(strArr[0]??"0")??0);
        }else {
          tempDuration= ((state.testTotalDuration??0) * 60);
        }
        String timeRemaining = "${((tempDuration / 60).toInt()).toString().padLeft(2, '0')}:${(tempDuration % 60).toString().padLeft(2, '0')}";

        if(isShowQuestionInSinglePage==true && !(state.isShowEOMR==true) )
        {
          // todo startTestScreen
           return TestDisplayScreen(testStartedDeviceID, startedTestAssignmentPaperID, 0);

        }else
        {
          // todo: showGenericPopup
          return  ShowGenericPopUp(tempDuration,testStartedDeviceID,startedTestAssignmentPaperID,strArr[1],strArr[2],timeRemaining, int.tryParse(strArr[0]));

        }
      }
    }else {
      String? deviceCode= pref.deviceCode;

      DynamicTestIndividualModel testIndividualModel=DynamicTestIndividualModel();

      testIndividualModel.onlineStudentAssignmentID=onlineStudentAssignmentID;
      testIndividualModel.deviceUniqueID='ADT${SessionManager.instance.userModel.userCode}-${Utils. getRandomString(10)}_$deviceCode';
      testIndividualModel.attemptNumber=(int.tryParse(state.attempt.toString())??0) + 1;
      testIndividualModel.totalMarks=double.tryParse(state.totalMarks??"0")??0;
      testIndividualModel.marksObtained=0;
      testIndividualModel.totalQuestion=int.tryParse(state.noOfQuestion??"0")??0;
      testIndividualModel.skipQuestionCount=0;
      testIndividualModel.rightAnswerCount=0;
      testIndividualModel.wrongAnswerCount=0;
      testIndividualModel.attemptedDate=formatYYYYMMDD.format(DateTime.now());
      testIndividualModel.completedDate="";
      testIndividualModel.isSolutionViewed=false;
      testIndividualModel.isTestSubmitted=false;
      testIndividualModel.testTime=((state.testTotalDuration??0) *60);
      testIndividualModel.totalTimeConsume=0;
      testIndividualModel.testPaperId=state.testPaperId;
      testIndividualModel.isStartedByUser=true;
if(state.isRandom==true)
  {
bool?  isCreateNewRandomSeq=pref.getIsGenerateNewRandomSequence(onlineStudentAssignmentID.toString());

if(isCreateNewRandomSeq==true)
  {
    await  TestDBHelper.generateRandomOrder(onlineStudentAssignmentID!,true);
    pref.setIsGenerateNewRandomSequence(onlineStudentAssignmentID.toString(), false);
  }
testIndividualModel.randomSequence=await  TestDBHelper.getRandomQuestionSequence(onlineStudentAssignmentID);

  }

if(isShowQuestionInSinglePage==true)
  {
// omr dynamic test details
    return   await handleSendOMRDynamicTestDetails(  individualTest: testIndividualModel,
        question: []);
  }else
    {
// dynamic test details
  return  await  handleSendDynamicTestDetails( individualTest: testIndividualModel,
      question: []);
    }

    }
  }

   Future<DynamicTestNavigationType?> handleSendDynamicTestDetails(  {DynamicTestIndividualModel? individualTest,
     List<DynamicTestQuestionDetailModel>? question})
   async{
     var response = await _testRepository.sendDynamicTestDetails(
         individualTest: individualTest,
         question: question);


     List<DynamicTestIndividualModel?> dynamicTestQuestionDetailModelList = [];

     Map<String?, dynamic> json = response.data;
     if (json.containsKey("OnlineStudentAssignmentPaperID")) {
       DynamicTestIndividualModel? dynamicTestQuestionDetailModel =individualTest;

       var uniquePaperID = json["OnlineStudentAssignmentPaperID"];
       dynamicTestQuestionDetailModel?.onlineStudentAssignmentPaperID = uniquePaperID;
       dynamicTestQuestionDetailModel?.isShowQuestionInSinglePage = isShowQuestionInSinglePage;
       dynamicTestQuestionDetailModelList.add(dynamicTestQuestionDetailModel);

       DynamicTestSummaryModel summaryModel = DynamicTestSummaryModel();
       summaryModel.onlineStudentAssignmentId = onlineStudentAssignmentID;
       summaryModel.testCode = state.testCode;
       summaryModel.testId = state.testId;
       summaryModel.bestAttemptMarks = !isEmpty(state.bestAttempt) ? state.bestAttempt : "0";
       summaryModel.firstAttemptMarks = !isEmpty(state.bestAttempt) ? state.bestAttempt : "0";
       var questionList = await TestDBHelper.getDynamicQuestionDetailList(
         state.testCode, individualTest?.deviceUniqueID, uniquePaperID,
       );

       await TestDBHelper.insertDynamicTestData(
         summaryModel, dynamicTestQuestionDetailModelList, questionList,
       );
     }

     // Retrieve values and return TestWelcomeScreen.
     String startedDeviceID = await TestDBHelper.getCompletedTestUniqueID(
       (int.tryParse(state.attempt ?? "0") ?? 0) + 1,
       onlineStudentAssignmentID,
     );
     String startedTestAssignmentPaperID = await TestDBHelper.getCompletedTestAssignmentPaperID(
       (int.tryParse(state.attempt ?? "0") ?? 0) + 1,
       onlineStudentAssignmentID,
     );

     return TestDisplayScreen(startedDeviceID, startedTestAssignmentPaperID, 0);
   }
   
   
  Future<DynamicTestNavigationType?> handleSendOMRDynamicTestDetails({
    DynamicTestIndividualModel? individualTest,
    List<DynamicTestQuestionDetailModel>? question,
  }) async {
    var response = await _testRepository.sendOMRDynamicTestDetails(
      individualTest: individualTest,
      question: question,
    );

    List<DynamicTestIndividualModel> dynamicTestQuestionDetailModelList = [];

    Map<String?, dynamic> json = response.data;
    if (json.containsKey("OnlineStudentAssignmentPaperID")) {
      DynamicTestIndividualModel dynamicTestQuestionDetailModel = DynamicTestIndividualModel();
      var uniquePaperID = json["OnlineStudentAssignmentPaperID"];
      dynamicTestQuestionDetailModel.onlineStudentAssignmentPaperID = uniquePaperID;
      dynamicTestQuestionDetailModel.isShowQuestionInSinglePage = isShowQuestionInSinglePage;
      dynamicTestQuestionDetailModelList.add(dynamicTestQuestionDetailModel);

      DynamicTestSummaryModel summaryModel = DynamicTestSummaryModel();
      summaryModel.onlineStudentAssignmentId = onlineStudentAssignmentID;
      summaryModel.testCode = state.testCode;
      summaryModel.testId = state.testId;
      summaryModel.bestAttemptMarks = !isEmpty(state.bestAttempt) ? state.bestAttempt : "0";
      summaryModel.firstAttemptMarks = !isEmpty(state.bestAttempt) ? state.bestAttempt : "0";
      var questionList = await TestDBHelper.getDynamicQuestionDetailList(
        state.testCode, individualTest?.deviceUniqueID, uniquePaperID,
      );

      await TestDBHelper.insertDynamicTestData(
        summaryModel, dynamicTestQuestionDetailModelList, questionList,
      );
    }

    // Retrieve values and return TestWelcomeScreen.
    String startedDeviceID = await TestDBHelper.getCompletedTestUniqueID(
      (int.tryParse(state.attempt ?? "0") ?? 0) + 1,
      onlineStudentAssignmentID,
    );
    String startedTestAssignmentPaperID = await TestDBHelper.getCompletedTestAssignmentPaperID(
      (int.tryParse(state.attempt ?? "0") ?? 0) + 1,
      onlineStudentAssignmentID,
    );

    return TestDisplayScreen(startedDeviceID, startedTestAssignmentPaperID, 0);
  }

  Future<DynamicTestNavigationType?> handleGenericStartOver(TestTileModel? testTile,String deviceId, int? lapsedTime)
async{
 var attemptText=state.attempt;
  var userActivityTestDetailList=  await getTestDetailsAfterCalculation(testTile,deviceId,lapsedTime);

  if(userActivityTestDetailList.isNotEmpty)
  {
    for( int i=0; i<userActivityTestDetailList.length;i++)
    {

      var   userActivityTestDetail=userActivityTestDetailList[i];
        userActivityTestDetail.individualModel?.isTestSubmitted=true;
        userActivityTestDetail.individualModel?.completedDate = (formatYYYYMMDD.format(DateTime.now())).toString();
      var individualTest=userActivityTestDetail.individualModel;

      if(individualTest?.isShowQuestionInSinglePage==true)
      {
        try {
          var response = await _testRepository.sendOMRDynamicTestDetails(
              individualTest: userActivityTestDetail.individualModel,
              question: userActivityTestDetail.testList);

          if(response.statusCode==200)
          {
            if(response.data.toString().contains("Success"))
            {
              await TestDBHelper.updateSyncStatus(userActivityTestDetail.individualModel);

              if(userActivityTestDetail.individualModel?.isTestSubmitted==true)
              {
                attemptText=((int.tryParse(attemptText??"0")??0) +1).toString();
              return  await checkAndStartOrResumeTest();
              }

            }

          }
        }catch(e)
        {

        }
      } else
      {
try{
  var response = await _testRepository.sendDynamicTestDetails( individualTest: userActivityTestDetail.individualModel,
      question: userActivityTestDetail.testList);
  var  isTestSubmitted=false;
  if(response.statusCode==200) {
    if (response.data.toString().contains("Success")) {
      this.onlineStudentAssignmentID=response.data["OnlineStudentAssignmentId"];
      await TestDBHelper.updateSyncStatus(userActivityTestDetail.individualModel);
      isTestSubmitted=true;
    }
  }

  if(isTestSubmitted)
    {
      attemptText=((int.tryParse(attemptText??"0")??0) +1).toString();
      return  await checkAndStartOrResumeTest();
    }

}catch(e)
  {

  }
      }

    }
  }
  emit(state.copyWith(status: DynamicTestWelcomeStatus.valid,attempt: attemptText));
  return null;

}


  Future<List<DynamicTestActivityModel>> getTestDetailsAfterCalculation(TestTileModel? testTile,String deviceId,int? lapsedTime) async{

    List<DynamicTestActivityModel> activityList=[];

      List<QuestionModel> questionList=  await TestDBHelper.getDynamicQuestionListForSubmitNow(deviceId,testTile?.testCode,testTile?.onlineStudentAssignmentID);

      double obtainedMarks = 0;
      int skipQuestionCount = 0, rightAnswerCount = 0;

      if(!(testTile?.isShowQuestionInSinglePage==true))
      {
        for(QuestionModel question in  questionList)
        {

          if(question.isSkip==true ||((question.selectedOptionNo?.isEmpty==true) && !(question.isSkip==true) ) ||   (!(question.selectedOptionNo?.isEmpty==true) && (question.isSkip==true)))
          {
            skipQuestionCount=skipQuestionCount+1;
            double skipMarks = 0;
            if(!(question.skipMarks?.isEmpty==true)){
              skipMarks= (testTile?.skipQuestionCount ??0).toDouble();
            }
            obtainedMarks=obtainedMarks+skipMarks;

          }

          if(!(question.selectedOptionNo?.isEmpty==true) && !(question.isSkip==true))
          {
            obtainedMarks=obtainedMarks+getQuestionWiseMarks(question);

            bool isQuestionCorrect =getIsQuestionAttemptRight(question);
            if(isQuestionCorrect)
            {
              rightAnswerCount=rightAnswerCount+1;
            }
          }
        }
      }

      final int finalRightAnswerCount = rightAnswerCount;
      final int finalSkipQuestionCount = skipQuestionCount;
      final double finalObtainedMarks = obtainedMarks;

      final int finalwrongAnsCount= (int.tryParse( ( testTile?.paperTotalQuestion??"0") )??0 ) - finalRightAnswerCount ;

      int attempts= (testTile?.lastAttemptNumber??0) +1;


      await TestDBHelper.updateDynamicTestData(finalRightAnswerCount:finalRightAnswerCount, finalSkipQuestionCount:finalSkipQuestionCount,
          finalObtainedMarks: finalObtainedMarks,finalwrongAnsCount: finalwrongAnsCount,mTestCode: testTile?.testCode??"", onlineStudentAssignmentID:testTile?.onlineStudentAssignmentID??-1, mDeviceUniqueId:deviceId,oldBestAttempt: "0",noofAttempt: attempts,
          attemptedTime: lapsedTime.toString(),testAttemtedDate: formatYYYYMMDD.format(DateTime.now()),isAutoSubmitted:false);

      await TestDBHelper.updateTestStatus("finished",testTile?.onlineStudentAssignmentID??-1);

    activityList = await TestDBHelper.getDynamicTestActivityDataForSync(testTile?.onlineStudentAssignmentID);

    return    activityList ;
  }
  double getQuestionWiseMarks(QuestionModel vo) {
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


  bool getIsQuestionAttemptRight(QuestionModel vo) {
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

  Future<void> startTimer(final DateTime? startDate,
  final int? totalTimeInMilliseconds) async{
    final formatterDate = DateFormat('dd/MM/yyyy').format(startDate!);
    final formatterTime = DateFormat('hh:mm aa').format(startDate);
    final formattedDate = "$formatterDate at $formatterTime";

    int elapsedTime = 0;
    _timer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      elapsedTime += 500;
      final leftTimeInMilliseconds = totalTimeInMilliseconds! - elapsedTime;

      if (leftTimeInMilliseconds <= 0) {
        _timer?.cancel();
      } else {
        final completedPercentage = (elapsedTime / totalTimeInMilliseconds) * 100;
        final totalSecs = leftTimeInMilliseconds ~/ 1000;
        final hours = totalSecs ~/ 3600;
        final minutes = (totalSecs % 3600) ~/ 60;
        final seconds = totalSecs % 60;

        final remainingTime = '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';

      }
    });
  }


@override
  Future<void> close() {
  _timer?.cancel();
    return super.close();
  }
}
