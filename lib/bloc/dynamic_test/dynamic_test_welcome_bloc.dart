import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sprintf/sprintf.dart';
import '../../helpers/app_message.dart';
import '../../helpers/db_helper/test_db_helper.dart';
import '../../models/app_config_model.dart';
import '../../models/dynamic_test_tile_model.dart';
import '../../models/product_content_details_model.dart';
import '../../repository/auth_repo.dart';
import '../../repository/test_repo.dart';
import '../../utils/session_manager.dart';
import '../../utils/utils.dart';
import '../base_bloc.dart';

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
bool? isVisibleTestTimeMessage;
bool? enableBtnStart;
  DynamicTestWelcomeState({
    this.status = DynamicTestWelcomeStatus.invalid,
    this.testTabList,
    this.testList,
    this.testDataList,
    this.testType,
    this.testTimeMessage,
    this.btnStartText,
    this.isVisibleTestTimeMessage,
    this.enableBtnStart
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
    bool? enableBtnStart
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
      enableBtnStart: enableBtnStart ?? this.enableBtnStart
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
   loadInitData({required String? testStartDate,required String? testEndDate,required int? onlineStudentAssignmentID,required bool? isShowQuestionInSinglePage})
   {
     this.testStartDate=testStartDate;
     this.testEndDate=testEndDate;
     this.onlineStudentAssignmentID=onlineStudentAssignmentID;
     this.isShowQuestionInSinglePage=isShowQuestionInSinglePage;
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

          DateTime currentDate = format1.parse(
              config?.today.toString() ?? DateTime.now().toString());
          DateTime startDate = formatYYYMMDDTHH.parse(
              testStartDate.toString());
          DateTime endDate = formatYYYMMDDTHH.parse( testEndDate.toString());
          DateFormat formatMMMyyy = DateFormat("dd MMM yyyy HH:mm:ss");


            if(currentDate.isAfter(endDate))
            {
              isVisibleTestTimeMessage=true;
              mTestTimeMessage=sprintf("This test has expired on %1\$s. Now, this test cannot be taken.",[formatDDMMYY.format(endDate)]);

            }else if(currentDate.isBefore(startDate))
            {
            if(isShowQuestionInSinglePage==true)
              {
               var isPdfDownloaded=   await checkIfPdfDownloaded(userCode:SessionManager.instance.userModel.userCode,assignmentId:onlineStudentAssignmentID.toString());

               if(!isPdfDownloaded){
                 isVisibleTestTimeMessage=true;
                 final DateFormat dateFormat = DateFormat('dd/MM/yyyy', 'en');
                 final DateFormat timeFormat = DateFormat('hh:mm a', 'en');

                 final String formattedDate = '${dateFormat.format(startDate)} at ${timeFormat.format(startDate)}';
                 mTestTimeMessage=sprintf("The test will open on %1\$s. You can download the test now and keep it ready but you can attempt the test as per its start date \&amp; time.",[formattedDate]);
                 enableStartButton=true;
                 startButtonText="Download Test";

               }else
                 {
                   // todo: startTimer
                   enableStartButton=false;
                 }
              }else
                {
                  if(!(isDownloadQuestions==true))
                    {
                      isVisibleTestTimeMessage=true;
                      final DateFormat dateFormat = DateFormat('dd/MM/yyyy', 'en');
                      final DateFormat timeFormat = DateFormat('hh:mm a', 'en');

                      final String formattedDate = '${dateFormat.format(startDate)} at ${timeFormat.format(startDate)}';
                      mTestTimeMessage=sprintf("The test will open on %1\$s. You can download the test now and keep it ready but you can attempt the test as per its start date \&amp; time.",[formattedDate]);
                      enableStartButton=true;
                      startButtonText="Download Test";
                    }else
                      {
                        // todo: startTimer
                        enableStartButton=false;
                      }
                }

            }else
            {
              if(Utils.isDeviceDateDiffer(DateTime.now(),currentDate)) {

                AppMessage.showAlertDialog(context, title: "Date Conflicts",
                    content: "${sprintf(
                        "Server date : %1\$s\nDevice date : %2\$s. Please correct your device date and relaunch the test.",
                        [
                          formatMMMyyy.format(currentDate),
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
}
