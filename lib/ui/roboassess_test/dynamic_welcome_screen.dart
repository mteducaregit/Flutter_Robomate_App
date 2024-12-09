import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:robomate/bloc/dynamic_test/dynamic_test_welcome_bloc.dart';
import 'package:robomate/helpers/app_message.dart';
import 'package:robomate/models/dynamic_test_tile_model.dart';
import 'package:robomate/utils/utils.dart';
import 'package:sprintf/sprintf.dart';
import 'package:app_settings/app_settings.dart';
import '../../bloc/subject_details/test_list_bloc.dart';
import '../../helpers/app_common.dart';
import '../../klt/features/dynamic_question/bloc/dynamic_questions_bloc.dart';
import '../../klt/features/dynamic_question/model/dynamic_questions_model.dart';
import '../../klt/features/dynamic_welcome/event/dynamic_welcome_one_time_bloc.dart';
import '../../klt/features/dynamic_welcome/model/dynamic_welcome_model.dart';
import '../../routes/routes.dart';
import '../../utils/enums/dynamic_test_navigation_type.dart';
import '../../utils/enums/switch_test.dart';
import '../../utils/session_manager.dart';
import '../base/base_page.dart';

class DynamicTestWelcomeScreen extends BasePage {
  const DynamicTestWelcomeScreen({super.key});

  @override
  State<DynamicTestWelcomeScreen> createState() =>
      _DynamicTestWelcomeScreenState();
}

class _DynamicTestWelcomeScreenState
    extends BaseState<DynamicTestWelcomeScreen> {
  late DynamicTestWelcomeBloc _bloc;
  var connectivityResult = Connectivity().checkConnectivity();

  String? testType;

  String? attempt,
      bestAttempt,
      firstAttempt,
      lastAttempt,
      totalMarks,
      testStartDate,
      testEndDate;
  int? onlineStudentAssignmentID, testPaperID, testID, maxAttempt;
  bool? isAppliedTemplate, isShowEOMR, isShowQuestionInSinglePage, isRandom;

  String? testDisPlayName,
      chapterCode,
      contentTypeCode,
      testCode,
      productContentCode,
      noOfQuestion,
      testCategory,
      testTypeCode,
      timeTableId,
      solutionStatus;
  int? testTotalDuration = 0;
  bool? isTest = false, isQuestionChanged = false;

  String? appName, isAvSol, isTestSol;

  @override
  void initState() {
    _bloc = DynamicTestWelcomeBloc();
    Future.delayed(const Duration(milliseconds: 10)).then((value) async {
      setupData();
      appName = await Utils.initPackageInfo();
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar(context),
      body: BlocBuilder<DynamicTestWelcomeBloc, DynamicTestWelcomeState>(
          bloc: _bloc,
          builder: (context, state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 2, child: buildHeaderTitle(state)),
                Expanded(flex: 7, child: buildBodyContainer(state)),
                vSpace(20.0),
              ],
            );
          }),
    );
  }

  AppBar buildAppBar(BuildContext context) {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.redAccent,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
        onPressed: () {
          Navigator.pop(context);
        },
      ),
      title: Text(
        "Select your Category",
        style: const PoppinsTextStyle.medium(color: Colors.white).size16(),
      ),
    );
  }

  Widget buildHeaderTitle(DynamicTestWelcomeState state) {
    return Container(
      width: 100.w,
      padding: const EdgeInsets.all(10.0),
      color: HexColor.fromHex("#553DB67A"),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Best of Luck!",
            style: const PoppinsTextStyle.bold().size18(),
          ),
          vSpace(1.h),
          Text(
            "You are attempting$testDisPlayName.\n Every test launch is considered as one attempt.\nFinish the assessment in given time.It is recommended to complete the test on the same device.",
            style: const PoppinsTextStyle.medium().size14(),
          )
        ],
      ),
    );
  }

  Widget buildBodyContainer(DynamicTestWelcomeState state) {
    return Container(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (state.isVisibleTestTimeMessage == true)
            Center(
              child: Text(
                state.testTimeMessage ?? "",
                style: const PoppinsTextStyle.bold(color: Colors.redAccent)
                    .size18(),
              ),
            ),
          RichText(
            text: TextSpan(
              style: DefaultTextStyle.of(context).style,
              children: [
                TextSpan(
                  text: 'Type : ',
                  style: const PoppinsTextStyle.medium().size18(),
                ),
                TextSpan(
                  text: "$testCategory",
                  style: const PoppinsTextStyle.semiBold().size18(),
                ),
              ],
            ),
          ),
          vSpace(1.h),
          buildQuestionContainer(state),
          Text(
            "Attempts",
            style: const PoppinsTextStyle.bold().size18(),
          ),
          vSpace(1.h),
          buildAttemptsContainer(state),
          vSpace(1.h),
          buildInfoContainer(),
          const Spacer(),
          buildButtonContainer(state)
        ],
      ),
    );
  }

  Widget buildAttemptsContainer(DynamicTestWelcomeState state) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        buildAttemptsContainerItems(
            "Best",
            state.testDataList?.elementAt(0) == null
                ? bestAttempt ?? "N/A"
                : "N/A"),
        buildAttemptsContainerItems(
            "First",
            state.testDataList?.elementAt(1) == null
                ? firstAttempt ?? "N/A"
                : "N/A"),
        buildAttemptsContainerItems(
            "Last",
            state.testDataList?.elementAt(2) == null
                ? lastAttempt ?? "N/A"
                : "N/A")
      ],
    );
  }

  Widget buildAttemptsContainerItems(String title, String? value) {
    return Container(
      margin: const EdgeInsets.all(15.0),
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(15)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(title, style: const PoppinsTextStyle.medium().size16()),
          vSpace(1.h),
          Text(value ?? "N/A", style: const PoppinsTextStyle.medium().size16())
        ],
      ),
    );
  }

  Widget buildQuestionContainer(DynamicTestWelcomeState state) {
    return Container(
      margin: const EdgeInsets.all(15.0),
      padding: const EdgeInsets.all(10.0),
      decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(15)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          buildQuestionContainerItem("Question", noOfQuestion.toString()),
          buildQuestionContainerItem("Time", " $testTotalDuration min"),
          buildQuestionContainerItem(
              "Marks", double.tryParse(totalMarks ?? "0")?.toInt().toString()),
        ],
      ),
    );
  }

  Widget buildQuestionContainerItem(String title, String? value) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(title, style: const PoppinsTextStyle.medium().size16()),
        vSpace(1.h),
        Text(value ?? "N/A", style: const PoppinsTextStyle.bold().size16())
      ],
    );
  }

  Widget buildInfoContainer() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: RichText(
        text: TextSpan(
          style: DefaultTextStyle.of(context).style,
          children: [
            const TextSpan(
              text: 'ũ ',
              style: TextStyle(fontFamily: "Robo", color: Colors.blueAccent),
            ),
            TextSpan(
              text:
                  '*Before starting this test it is strongly recommended that you close all other apps running on this device except $appName app.',
              style: const PoppinsTextStyle.medium().size14(),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildButtonContainer(DynamicTestWelcomeState state) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        OutlinedButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text("Cancel")),
        _buildStartButton(state)
      ],
    );
  }

  Widget _buildStartButton(DynamicTestWelcomeState state) {
    return ElevatedButton(
      onPressed: state.enableBtnStart == false ? null : _handleStartTest,
      style: ElevatedButton.styleFrom(
          shape: const StadiumBorder(),
          backgroundColor: HexColor.fromHex("#FCA808")),
      child: const Text("START TEST"),
    );
  }

  Future<void> _handleStartTest() async {
    if (connectivityResult != ConnectivityResult.none) {
      DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
      int sdkVersion = androidInfo.version.sdkInt;
      if (sdkVersion > 19) {
        // Check if usage access is granted
        if (await isUsageAccessGranted()) {
          callDynamicTest();
        } else {
          // Open the usage access settings if not granted
          //   openUsageAccessSettings();
          callDynamicTest();
        }
      } else {
        callDynamicTest();
      }
    } else {
      AppMessage.errorMessage("Internet connection unavailable.");
    }
  }

  Future<void> callDynamicTest() async {
    try {
      showLoader(context);
      if (isShowQuestionInSinglePage == true) {
        var testType =
            await _bloc.getDynamicTestOMRQuestionDetails(testCode, isRandom);
        navigateToTestScreen(testType);
      } else {
        var testType =
            await _bloc.dynamicTestQuestionDetails(testCode, isRandom);
        navigateToTestScreen(testType);
      }
    } catch (e) {
      AppLogger.log('error in callDynamicTest : ${e.toString()}');
    }
  }

  Future<void> openUsageAccessSettings() async {
    // Open the usage access settings page
    // await openAppSettings();
    await AppSettings.openAppSettings(
        type: AppSettingsType.accessibility, asAnotherTask: false);
    // await  Permission.activityRecognition.request();
  }

  Future<void> navigateToTestScreen(DynamicTestNavigationType? testType) async {
    final directory = await getExternalPath();
    hideLoader(context);
    switch (testType.runtimeType) {
      case TestDisplayScreen:
        {
          TestDisplayScreen screen = testType as TestDisplayScreen;
          // Access TestWelcomeScreen's parameters
          String? deviceID = screen.testStartedDeviceID;
          String? paperID = screen.testStartedPaperID;
          int? lapsedTime = screen.lapsedTime;
          final filePath =
              "$directory/${SessionManager.instance.userModel.userCode}/$onlineStudentAssignmentID/$onlineStudentAssignmentID.pdf";
          Uri? fileUri;
          if (isShowQuestionInSinglePage == true) {
            fileUri = Uri.file(filePath);
          } else {
            fileUri = Uri.file("mnt/sdcard/2016.pdf");
          }

          Map<String, dynamic> argument = {
            "fileUri": fileUri,
            "questionCode": null,
            "duration": testTotalDuration ?? 0 * 60,
            "isTest": isTest,
            "testCode": testCode,
            "productContentCode": productContentCode,
            "noOfQuestion": noOfQuestion,
            "totalMarks": totalMarks,
            "testTypeCode": testTypeCode,
            "isAvSolution": isAvSol,
            "isTextSolution": true,
            "testDisplayName": testDisPlayName,
            "solutionStatus": solutionStatus,
            "noOfAttempts": int.parse(attempt ?? "0") + 1,
            "app": attempt,
            "appliedTemplate": isAppliedTemplate,
            "testStartedDeviceID": deviceID,
            "testStartedPaperID": paperID,
            "onlineAssignmentId": onlineStudentAssignmentID,
            "lapsedTime": lapsedTime,
            "isShowOMR": isShowEOMR,
          };

          if (isShowQuestionInSinglePage == true) {
            // todo:  navigate dynamicTestOMR
          } else {
            // todo:  navigate dynamicTestDisplay
            BlocProvider.of<KTDynamicQuestionsBloc>(context).add(
              KTDynamicQuestionsSetDataEvent(
                  data: KTDynamicQuestionsModel(
                      questionCode: "",
                      duration: (testTotalDuration ?? 0) * 60,
                      testCode: testCode ?? "",
                      noOfQuestion: int.tryParse(noOfQuestion ?? "0") ?? 0,
                      productContentCode: productContentCode ?? "",
                      totalMarks: totalMarks ?? "",
                      testTypeCode: testTypeCode ?? "",
                      isAvSolution: true,
                      isTestSolution: true,
                      testDisplayName: testDisPlayName ?? "",
                      solutionStatus: solutionStatus ?? "",
                      noOfAttempts: int.tryParse(lastAttempt ?? "0") ?? 0,
                      isRandom: isRandom ?? false,
                      testStartedPaperId: paperID,
                      deviceUniqueId: deviceID ?? ''),
                  onlineAssignmentId: onlineStudentAssignmentID),
            );

            await Navigator.of(context)
                .pushNamed(Routes.dynamicTestQuestionsScreen);
          }
          break;
        }

      case ShowGenericPopUp:
        {
          ShowGenericPopUp screen = testType as ShowGenericPopUp;
          int? duration = screen.duration;
          String? deviceID = screen.deviceID;
          String? paperID = screen.startedTestAssignmentPaperID;
          String? answered = screen.answered;
          String? unanswered = screen.unanswered;
          String? timeRemaining = screen.strTimeRemaining;
          int? lapsedTime = screen.lapsedTime;

          AppMessage.showResumeDialog(
              context,
              answered ?? "0",
              unanswered ?? "0",
              timeRemaining ?? "0",
              ((int.tryParse(answered!) ?? 0) + 1 == maxAttempt) ? false : true,
              () {
// resume
            navigateToTestScreen(
                TestDisplayScreen(deviceID, paperID, lapsedTime));
          }, () async {
// start
            var testType = await _bloc.handleGenericStartOver(
                TestTileModel(
                  onlineStudentAssignmentID: onlineStudentAssignmentID,
                ),
                deviceID ?? "",
                lapsedTime);
            navigateToTestScreen(testType);
          });
          break;
        }

      case TestDisplayOMRScreen:
        {
          break;
        }

      default:
        {
          print("Unknown test screen type");
        }
    }
  }

  Future<bool> isUsageAccessGranted() async {
    return await Permission.activityRecognition.isGranted;
  }

  void setupData() {
    testType = pref.testType;
    final arg = context.arguments as Map?;
    testDisPlayName = arg?["testDisplayName"];
    testCategory = arg?["testCategory"];
    chapterCode = arg?["chapterCode"];
    contentTypeCode = arg?["contentTypeCode"];
    testCode = arg?["testCode"];
    productContentCode = arg?["productContentCode"];
    testTotalDuration = arg?["duration"];
    isTest = arg?["isTest"];
    noOfQuestion = arg?["noOfQuestion"];
    attempt = arg?["attempts"];
    bestAttempt = arg?["bestAttempt"];
    firstAttempt = arg?["firstAttempt"];
    lastAttempt = arg?["lastAttempt"];
    isAppliedTemplate = arg?["appliedTemplate"];
    totalMarks = arg?["totalMarks"];
    onlineStudentAssignmentID = arg?["onlineStudentAssignmentID"];
    testPaperID = arg?["testPaperID"];
    testID = int.tryParse(arg?["testID"]) ?? 0;
    testStartDate = arg?["startDateTime"];
    testEndDate = arg?["endDateTime"];
    maxAttempt = arg?["maxAttemptNum"];
    isShowEOMR = arg?["isShowEOMR"];
    isShowQuestionInSinglePage = arg?["isShowQuestionInSinglePage"];
    isRandom = arg?["isRandom"];
    isAvSol = arg?["isAvSolution"];
    isTestSol = arg?["isTextSolution"];
    solutionStatus = arg?["solutionStatus"];

    _bloc.loadInitData(
        noOfQuestion: noOfQuestion,
        bestAttempt: bestAttempt,
        testId: testID,
        testCode: testCode,
        totalMarks: totalMarks,
        testPaperId: testPaperID,
        attempt: attempt,
        isShowEOMR: isShowEOMR,
        testTotalDuration: testTotalDuration,
        testStartDate: testStartDate,
        testEndDate: testEndDate,
        onlineStudentAssignmentID: onlineStudentAssignmentID,
        isShowQuestionInSinglePage: isShowQuestionInSinglePage,
        isRandom: isRandom);
    _bloc.isDownloadQuestion(onlineStudentAssignmentID);
    _bloc.setStartAndEndTestTime(context);
  }
}
