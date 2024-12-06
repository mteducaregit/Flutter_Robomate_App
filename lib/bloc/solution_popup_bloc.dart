import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:robomate/bloc/dynamic_test/dynamic_test_welcome_bloc.dart';
import 'package:robomate/helpers/app_message.dart';
import 'package:robomate/models/dynamic_test_tile_model.dart';
import 'package:robomate/models/questiom_image_model.dart';
import 'package:robomate/models/question_model.dart';
import 'package:robomate/utils/html_datas.dart';
import 'package:robomate/utils/session_manager.dart';
import 'package:robomate/utils/utils.dart';
import 'package:sprintf/sprintf.dart';

import '../../helpers/app_common.dart';
import '../helpers/db_helper/course_db_helper.dart';
import '../helpers/db_helper/test_db_helper.dart';
import '../klt/core/types/question_type.dart';
import '../klt/features/dynamic_answer/bloc/dynamic_answer_bloc.dart';
import '../klt/features/dynamic_answer/model/dynamic_answer_model.dart';
import '../klt/features/dynamic_summary/bloc/dynamic_summary_bloc.dart';
import '../klt/features/dynamic_summary/event/dynamic_summary_one_time_bloc.dart';
import '../klt/features/dynamic_welcome/bloc/dynamic_welcome_bloc.dart';
import '../klt/features/dynamic_welcome/model/dynamic_welcome_model.dart';
import '../klt/features/summary/model/dyanmic_summary_model.dart';
import '../klt/features/upload/answer_rearrange.dart';
import '../klt/features/welcome/bloc/welcome_bloc.dart';
import '../klt/features/welcome/model/welcome_model.dart';
import '../models/app_config_model.dart';
import '../models/dynamic_test_activity_model.dart';
import '../repository/auth_repo.dart';
import '../repository/test_repo.dart';
import '../routes/routes.dart';
import 'base_bloc.dart';

enum SolutionPopUpStatus {
  invalid,
  valid,
}

// State
class SolutionPopUpState {
  SolutionPopUpStatus status;

  SolutionPopUpState({
    this.status = SolutionPopUpStatus.invalid,
  });

  SolutionPopUpState copyWith({
    SolutionPopUpStatus? status,
  }) {
    return SolutionPopUpState(
      status: status ?? this.status,
    );
  }

  @override
  String toString() {
    return 'SolutionPopUpState { status: $status }';
  }
}

class SolutionPopUpBloc extends BaseCubit<SolutionPopUpState> {
  SolutionPopUpBloc() : super(initialValue: SolutionPopUpState());
  final TestRepository _testRepository = TestRepository();
  final connectivityResult = Connectivity().checkConnectivity();
  final AuthRepository _authRepository = AuthRepository();
  DateFormat formatYYYYMMDD = DateFormat("yyyy-MM-dd HH:mm");
  DateFormat formatYYYMMDDTHH = DateFormat("yyyy-MM-dd'T'HH:mm:ss");

  List<TestTileModel>? arrTestList;

  late BuildContext context;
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
      hideWithErrorMessage(e.toString());

      rethrow;
    }
  }

  refresh(List<TestTileModel>? testList) {
    arrTestList = testList;
  }

  Future<void> handleViewSolution(TestTileModel? testTile) async {
    if (testTile?.testCategoryCode?.isNotEmpty == true &&
        !(testTile?.testCategoryCode?.equalsIgnoreCase("4") == true) &&
        (testTile?.lastAttemptNumber != 0) == true) {
      await checkSubjectiveStartAndEndTestTime(testTile, true);
    } else {
      if (!(testTile?.testCategoryCode?.equalsIgnoreCase("4") == true) &&
          testTile?.lastAttemptNumber == 0) {
        hideWithErrorMessage(
            "Hi, you have not attempted the Test. Please attempt the test and then view the solution.");
      } else {
        var isView = await getIsReportSolutionView(
            onlineStudentAssignmentID: testTile?.onlineStudentAssignmentID ?? 0,
            reportType: "viewsolution");
        if (isView) {
          if (testTile?.isShowQuestionInSinglePage == true) {
            if (testTile?.isDownloadQuestions == true) {
              await callFirstLastAttemptForOMR(testTile);
            } else {
              await downloadQuestionsForOMR(testTile);
            }
          } else {
            await openSolutionScreen(testTile, true, "");
          }
        } else {
          await setIsReportSolutionViewFromService(testTile, "ViewSolution");
        }
      }
    }
  }

  Future<void> checkSubjectiveStartAndEndTestTime(
      TestTileModel? testTile, bool? isViewSolution) async {
    if (connectivityResult != ConnectivityResult.none) {
      showLoader(context);
      await checkTestDatesToCurrentDate(testTile, isViewSolution);
    } else {
      hideWithErrorMessage("Internet connection unavailable.");
    }
  }

  Future<bool> getIsReportSolutionView(
      {required int onlineStudentAssignmentID,
      required String reportType}) async {
    return await TestDBHelper.getIsReportSolutionView(
        onlineStudentAssignmentID: onlineStudentAssignmentID,
        reportType: reportType);
  }

  Future<void> callFirstLastAttemptForOMR(TestTileModel? testTile) async {
    if (connectivityResult != ConnectivityResult.none) {
      onSignInRequest().then((value) async {
        if (value) {
          await _testRepository
              .getAttemptedTestData(
                  userCode: SessionManager.instance.userModel.userCode,
                  onlineAssignmentID:
                      testTile?.onlineStudentAssignmentID.toString(),
                  isFirst: true,
                  isLast: true,
                  isSolution: 1)
              .then((value) async {
            if (value.statusCode == 200) {
              pref.testAttemptAPICalled = false;
              pref.isSolution = 0;
              await setAnyExistingData(
                      data: value.data,
                      deviceCode: pref.deviceCode ?? '',
                      isShowQuestionInSinglePage: false)
                  .then((value) async {
                await openSolutionScreen(testTile, true, "");
              });
            }
          });
        }
      });
    } else {
      await openSolutionScreen(testTile, true, "");
    }
  }

  Future<void> downloadQuestionsForOMR(TestTileModel? testTile) async {
    if (connectivityResult != ConnectivityResult.none) {
      onSignInRequest().then((value) async {
        if (value) {
          await _testRepository
              .getDynamicTestQuestionDetails(testCode: testTile?.testCode ?? "")
              .then((value) async {
            if (value.statusCode == 200) {
              await TestDBHelper.setUserTestQuestionData(
                  data: value.data[0],
                  testCode: testTile?.testCode ?? "",
                  onlineStudentAssignmentID:
                      testTile?.onlineStudentAssignmentID,
                  isQuestionRandom: testTile?.isRandom);

              await updateIsDownloadQuestionState(
                  testTile?.onlineStudentAssignmentID);

              await onSignInRequest().then((value) async {
                if (value) {
                  await _testRepository
                      .getAttemptedTestData(
                          userCode: SessionManager.instance.userModel.userCode,
                          onlineAssignmentID:
                              testTile?.onlineStudentAssignmentID.toString(),
                          isFirst: true,
                          isLast: true,
                          isSolution: 1)
                      .then((value) async {
                    if (value.statusCode == 200) {
                      pref.testAttemptAPICalled = false;
                      pref.isSolution = 0;
                      await setAnyExistingData(
                              data: value.data,
                              deviceCode: pref.deviceCode ?? '',
                              isShowQuestionInSinglePage: false)
                          .then((value) async {
                        await openSolutionScreen(testTile, true, "");
                      });
                    }
                  });
                }
              });
            }
          });
        }
      });
    } else {
      await openSolutionScreen(testTile, true, "");
    }
  }

  Future<void> updateIsDownloadQuestionState(
      int? onlineStudentAssignmentID) async {
    await TestDBHelper.updateIsDownloadQuestionState(onlineStudentAssignmentID);
  }

  Future<String> setAnyExistingData(
      {required Map<String, dynamic> data,
      required String deviceCode,
      required bool isShowQuestionInSinglePage}) async {
    return await TestDBHelper.setAnyExistingData(
        data: data,
        deviceCode: deviceCode,
        isShowQuestionInSinglePage: isShowQuestionInSinglePage);
  }

  Future<void> deleteQuestionDetails(String questionCode) async {
    await TestDBHelper.deleteQuestionDetails(questionCode);
  }

  Future<void> openSolutionScreen(
      TestTileModel? testTile, bool isView, String viewMessage) async {
    if (isView) {
      if (testTile?.testCategoryCode?.equalsIgnoreCase("4") == true) {
        String startedDeviceID =
            await TestDBHelper.getCompletedTestAssignmentPaperID(
                testTile?.lastAttemptNumber,
                testTile?.onlineStudentAssignmentID);

        bool isSolutionAvailable = false;

        if (startedDeviceID.isNotEmpty == true) {
          isSolutionAvailable =
              await TestDBHelper.checkIfSolutionAvailableOrNot(startedDeviceID);
        }

        if (!isSolutionAvailable) {
          if (connectivityResult != ConnectivityResult.none) {
            await dynamicTestQuestionDetails(testTile);
          }
        } else {
          await goToSolutionScreen(testTile, startedDeviceID);
        }
      } else {
        String subjectivePaperSolutionData =
            await TestDBHelper.getSubjectiveSolutionData(
                testTile?.onlineStudentAssignmentPaperId ?? "");

        if (subjectivePaperSolutionData.isEmpty == true) {
          await _testRepository
              .getDynamicSubjectiveTestSolutionHtml(testTile?.testCode)
              .then((value) async {
            Map<String, dynamic> content = value.data;

            if (content.containsKey("SubjectiveSolutionHtml")) {
              String data = content["SubjectiveSolutionHtml"];

              await TestDBHelper.insertSubjectiveSolutionData(
                  data, testTile?.onlineStudentAssignmentPaperId);

              await createAndShowHtmlPaper(data, testTile?.testName);
            }
          });
        } else {
          await createAndShowHtmlPaper(
              subjectivePaperSolutionData, testTile?.testName);
        }
      }
    } else {
      if (viewMessage.isNotEmpty == true) {
        hideWithErrorMessage("Solution not activated");
      } else {
        hideWithErrorMessage(viewMessage);
      }
    }
  }

  Future<void> createAndShowHtmlPaper(String data, String? testName) async {
    bool isScreenTypeMobile = context.deviceType() == ScreenType.mobile;

    String delimeter = "\$#";

    var htmlData = await loadData(data, isScreenTypeMobile, delimeter);

    /*   HTMLDatas.createTestHtmlFile(htmlData,"test.html");

    final directory = await getExternalPath();
    final url = 'file:///${directory?.path}/TEST/test.html';*/
    await goToWebView(htmlData, testName ?? "", true);
  }

  dynamicTestQuestionDetails(TestTileModel? testTile) async {
    onSignInRequest().then((value) async {
      if (value) {
        await _testRepository
            .getDynamicTestQuestionDetails(testCode: testTile?.testCode ?? "")
            .then((value) async {
          if (value.statusCode == 200) {
            try {
              await TestDBHelper.setUserTestQuestionData(
                  data: value.data,
                  testCode: testTile?.testCode ?? "",
                  onlineStudentAssignmentID:
                      testTile?.onlineStudentAssignmentID,
                  isQuestionRandom: testTile?.isRandom);

              await updateIsDownloadQuestionState(
                  testTile?.onlineStudentAssignmentID);

              await dynamicExistingFirstLastData(testTile);
            } catch (e) {
              AppLogger.log(e.toString());
            }
          }
        });
      }
    });
  }

  Future<void> dynamicExistingFirstLastData(TestTileModel? testTile) async {
    await _testRepository
        .getAttemptedTestData(
            userCode: SessionManager.instance.userModel.userCode,
            onlineAssignmentID: testTile?.onlineStudentAssignmentID.toString(),
            isFirst: true,
            isLast: true,
            isSolution: 1)
        .then((value) async {
      if (value.statusCode == 200) {
        pref.testAttemptAPICalled = false;
        pref.isSolution = 0;
        await setAnyExistingData(
                data: value.data,
                deviceCode: pref.deviceCode ?? '',
                isShowQuestionInSinglePage: false)
            .then((value) async {
          String startedDeviceID =
              await TestDBHelper.getCompletedTestAssignmentPaperID(
                  testTile?.lastAttemptNumber,
                  testTile?.onlineStudentAssignmentID);

          if (startedDeviceID.isNotEmpty == true) {
            hideWithErrorMessage("Solution not activated.");
          } else {
            await goToSolutionScreen(testTile, startedDeviceID);
          }
        });
      }
    });
  }

  Future<void> viewReportSolutionScreen(
      TestTileModel? testTile, String reportType) async {
    if (testTile?.testCategoryCode?.isNotEmpty == true &&
        !(testTile?.testCategoryCode?.equalsIgnoreCase("4") == true) &&
        (testTile?.lastAttemptNumber != 0) == true) {
      hideWithErrorMessage("View is not available.");
    } else {
      if (!(testTile?.testCategoryCode?.equalsIgnoreCase("4") == true) &&
          testTile?.lastAttemptNumber == 0) {
        hideWithErrorMessage(
            "Hi, you have not attempted the Test. Please attempt the test and then view the report.");
      } else {
        var isView = await getIsReportSolutionView(
            onlineStudentAssignmentID: testTile?.onlineStudentAssignmentID ?? 0,
            reportType: reportType);
        if (isView) {
          await setReportsSerivceCall(testTile, reportType, true, "");
        } else {
          await setIsReportSolutionViewFromService(testTile, reportType);
        }
      }
    }
  }

  Future<void> setReportsSerivceCall(TestTileModel? testTile, String reportType,
      bool isView, String viewMessage) async {
    if (isView) {
      try {
        await _testRepository
            .getDynamicTestReport(
                userID: SessionManager.instance.userModel.userCode,
                testID: testTile?.testID,
                onlineAssignmentTestID: testTile?.onlineAssignedTestId,
                onlineAssignmentStudentID:
                    testTile?.onlineStudentAssignmentID.toString(),
                reportType: reportType)
            .then((value) {
          Map<String, dynamic> content = value.data;

          if (content.containsKey("Success")) {
            String url = content["Success"];

            if (reportType.equalsIgnoreCase("download")) {
            } else if (reportType.equalsIgnoreCase("email")) {
              hideWithErrorMessage(url);
            } else {
              goToWebView(url, testTile?.testName ?? "", false);
            }
          }
        });
      } catch (e) {
        hideWithErrorMessage(e.toString());
      }
    } else {
      if (viewMessage.isNotEmpty) {
        hideWithErrorMessage(viewMessage);
      } else {
        hideWithErrorMessage("Report not activated.");
      }
    }
  }

  Future<void> setIsReportSolutionViewFromService(
      TestTileModel? testTile, String reportType) async {
    if (connectivityResult != ConnectivityResult.none) {
      await _testRepository
          .getDynamicTestInfo(
              userCode: SessionManager.instance.userModel.userCode,
              onlineAssignmentTestID: testTile?.onlineAssignedTestId)
          .then((value) async {
        try {
          Map<String, dynamic> content = value.data;

          testTile?.isViewSolution = content["IsViewSolution"];

          testTile?.viewSolution = content["ViewSolution"];

          testTile?.isViewReport = content["IsViewReport"];

          testTile?.viewReport = content["ViewReport"];

          testTile?.isViewDiagnostic = content["IsViewDiagnostic"];

          testTile?.viewDiagnostic = content["ViewDiagnostic"];

          testTile?.isEmailDiagnostic = content["IsEmailDiagnostic"];

          testTile?.emailDiagnostic = content["EmailDiagnostic"];

          testTile?.isDownloadDiagnostic = content["IsDownloadDiagnostic"];

          testTile?.downloadDiagnostic = content["DownloadDiagnostic"];

          await updateReportSolutionViewStatus(testTile);

          bool isView = false;
          String viewMessage = "";

          if (reportType.equalsIgnoreCase("viewsolution")) {
            isView = testTile?.isViewSolution ?? false;
            viewMessage = testTile?.viewSolution ?? "";
          } else if (reportType.equalsIgnoreCase("viewdiagnostic")) {
            isView = testTile?.isViewDiagnostic ?? false;
            viewMessage = testTile?.viewDiagnostic ?? "";
          } else if (reportType.equalsIgnoreCase("email")) {
            isView = testTile?.isEmailDiagnostic ?? false;
            viewMessage = testTile?.emailDiagnostic ?? "";
          } else if (reportType.equalsIgnoreCase("download")) {
            isView = testTile?.isDownloadDiagnostic ?? false;
            viewMessage = testTile?.downloadDiagnostic ?? "";
          } else if (reportType.equalsIgnoreCase("view")) {
            isView = testTile?.isViewReport ?? false;
            viewMessage = testTile?.viewReport ?? "";
          }
          if (reportType.equalsIgnoreCase("viewsolution")) {
            if (testTile?.isShowQuestionInSinglePage == true &&
                testTile?.isShowEOMR == true) {
              if (isView) {
                if (testTile?.isDownloadQuestions == true) {
                  await callFirstLastAttemptForOMR(testTile);
                } else {
                  await downloadQuestionsForOMR(testTile);
                }
              } else {
                if (viewMessage.isNotEmpty == true) {
                  hideWithErrorMessage(viewMessage);
                } else {
                  hideWithErrorMessage("Solution not activated.");
                }
              }
            } else {
              await openSolutionScreen(testTile, isView, viewMessage);
            }
          } else {
            await setReportsSerivceCall(
                testTile, reportType, isView, viewMessage);
          }
        } catch (e) {
          AppLogger.log(e.toString());
        }
      });
    }
  }

  Future<void> updateReportSolutionViewStatus(TestTileModel? testTile) async {
    await TestDBHelper.updateReportSolutionViewStatus(testTile);
  }

  Future checkTestDatesToCurrentDate(
      TestTileModel? testTile, bool? isViewSolution) async {
    try {
      await _authRepository.getConfigurations().then((response) async {
        AppConfigurationResponse appConfigurationResponse =
            AppConfigurationResponse.fromJson(response.data);
        final config = appConfigurationResponse.config;

        if (config?.today != null) {
          try {
            DateFormat format1 = DateFormat("yyyy-MM-dd HH:mm:ss");

            DateTime? currentDate = format1.tryParse(config!.today.toString());
            DateTime? startDate = formatYYYMMDDTHH
                .tryParse(testTile!.testAssignStartDate.toString());
            DateTime? endDate = formatYYYMMDDTHH
                .tryParse(testTile.testAssignSEndDate.toString());
            DateFormat formatMMMyyy = DateFormat("dd MMM yyyy HH:mm:ss");

            if (isViewSolution == true) {
              if (currentDate!.isBefore(endDate!)) {
                // todo: openSolutionScreen
                await openSolutionScreen(testTile, true, "");
              } else {
                hideWithErrorMessage("Solution not activated.");
              }
            } else {
              if (currentDate!.isAfter(endDate!)) {
                hideWithErrorMessage(sprintf(
                    "This test has expired on %1\$s. Now, this test cannot be taken.",
                    [formatMMMyyy.format(endDate)]));
              } else if (currentDate.isBefore(startDate!)) {
                hideWithErrorMessage(sprintf(
                    "Your test will start from %1\$s. Please come back.",
                    [formatMMMyyy.format(endDate)]));
              } else {
                if (Utils.isDeviceDateDiffer(DateTime.now(), currentDate)) {
                  hideLoader(context);
                  AppMessage.showAlertDialog(context,
                      title: "Date Conflicts",
                      content:
                          "${sprintf("Server date : %1\$s\nDevice date : %2\$s. Please correct your device date and relaunch the test.", [
                            formatMMMyyy.format(currentDate),
                            formatMMMyyy.format(DateTime.now())
                          ])} ",
                      positiveButtonText: "OK");
                } else {
                  if (testTile.isShowQuestionInSinglePage == true) {
                    await getDynamicTestOMRQuestionDetails(testTile);
                  } else {
                    // todo:subjectivePaperCall
                    await subjectivePaperCall(testTile);
                  }
                }
              }
            }
          } catch (e) {
            hideWithErrorMessage(e.toString());
            AppLogger.log(e.toString());
          }
        }
      });
    } catch (e) {
      hideWithErrorMessage(e.toString());
    }
  }

  Future<void> subjectivePaperCall(TestTileModel? testTile) async {
    String subjectivePaperData = await TestDBHelper.getSubjectivePaperData(
        testTile?.onlineStudentAssignmentPaperId);
    if (subjectivePaperData.isEmpty) {
      if (connectivityResult != ConnectivityResult.none) {
        await _testRepository
            .getDynamicSubjectiveTestHtml(testTile?.testCode)
            .then((value) async {
          Map<String, dynamic> content = value.data;
          try {
            if (content.containsKey("SubjectiveTestHtml")) {
              String data = content["SubjectiveTestHtml"];
              await TestDBHelper.insertSubjectivePaperData(
                  data, testTile?.onlineStudentAssignmentPaperId);
              await createAndShowHtmlPaper(data, testTile?.testName);
            }
          } catch (e) {
            hideWithErrorMessage(e.toString());
          }
        });
      } else {
        hideWithErrorMessage("Internet connection unavailable.");
      }
    } else {
      await createAndShowHtmlPaper(subjectivePaperData, testTile?.testName);
    }
  }

  Future<void> getDynamicTestOMRQuestionDetails(TestTileModel? testTile) async {
    await _testRepository
        .getDynamicTestOMRQuestionDetails(testTile?.testCode ?? "")
        .then((value) async {
      String strURL = await TestDBHelper.setUserTestQuestionData(
          data: value.data[0],
          testCode: testTile?.testCode ?? "",
          onlineStudentAssignmentID: testTile?.onlineStudentAssignmentID,
          isQuestionRandom: testTile?.isRandom);

      File pdfFile = await Utils.getPdfFile(
          SessionManager.instance.userModel.userCode ?? "",
          testTile?.onlineStudentAssignmentID ?? -1);

      bool isPdfDownloaded = await TestDBHelper.getIsDownloadOmrPdf(
          testTile?.onlineStudentAssignmentID);

      if (!(pdfFile.exists() == true)) {
        isPdfDownloaded = false;
      }
      if (!(isPdfDownloaded)) {
        final directory = await getExternalPath();
        final destFile =
            '$directory/${SessionManager.instance.userModel.userCode}/${testTile?.onlineStudentAssignmentID}.pdf';

        await Utils.getPdfFile(SessionManager.instance.userModel.userCode ?? "",
            testTile?.onlineStudentAssignmentID ?? -1);

        String msg = await Utils.downloadFileWithAuth(
            strURL,
            " ${testTile?.onlineStudentAssignmentID ?? -1}.pdf",
            destFile ?? "",
            "");

        if (!(msg.equalsIgnoreCase("fail"))) {
          await TestDBHelper.updateIsDownloadOmrPdf(
              testTile?.onlineStudentAssignmentID);
        }

        goToOMRTestScreen(testTile);
      }
    });
  }

  Future<String> loadData(
      String datas, bool screenTypeMobile, String delimiter) async {
    var rData = datas.replaceAll("\$\$", "\$#");

    final StringBuffer str = StringBuffer();
    str.write('<!DOCTYPE html>');
    str.write('<html>');
    str.write('<head>');
    str.write('<meta charset="UTF-8">');
    if (screenTypeMobile) {
      str.write(
          '<link rel="stylesheet" href="${_getAssetPath()}/mt_template.css">');
    } else {
      str.write(
          '<link rel="stylesheet" href="${_getAssetPath()}/mt_template_tablet.css">');
    }
    str.write('<link rel="stylesheet" href="assets/style.css">');
    if (rData.toLowerCase().contains("akrutidevnatraj") ||
        rData.toLowerCase().contains("akruti_marathi")) {
      str.write('<style>');
      str.write(
          '@font-face {font-family: "Akruti"; src: "${_getAssetPath()}/fonts/AakritiRegular.ttf";}');
      str.write(
          '@font-face {font-family: "Akruti_Marathi"; src: "${_getAssetPath()}/fonts/AKRUTI_L.ttf";}');
      str.write(
          '@font-face {font-family: "akrutidevnatraj"; src: "${_getAssetPath()}/fonts/akrutidevnatrajnormal.ttf";}');
      str.write(applySymbolFont());
      str.write('p { margin: 0 0 10px; }');
      str.write(
          '#questionTemplateQuestion > table > tbody > tr:first-child > td:first-child { min-width: 30px; }');
      str.write(
          '#questionTemplateQuestion > table > tbody > tr > td:last-child { min-width: 15px; text-align: left !important; }');
      str.write('</style>');
    }
    if (rData.contains(delimiter)) {
      str.write(getMathJaxData(
          delimiter)); // Assuming getMathJaxData() returns a String
    }
    str.write(
        '<script src="${_getAssetPath()}/appjs/jquery-2.2.0.min.js"></script>');
    str.write('</head>');
    str.write('<body>');
    str.write(rData);
    str.write('</body></html>');
    return str.toString();
  }

  String _getAssetPath() {
    if (Platform.isAndroid) {
      return "file:///android_asset/";
    } else if (Platform.isIOS) {
      return "file:///flutter_assets/assets/";
    } else {
      return "file:///flutter_assets/assets/";
    }
  }

  String applySymbolFont() {
    final strReturn = StringBuffer();
    // No need for API level check in Flutter, fonts are loaded from assets
    strReturn.write(
        '@font-face {font-family: "symbol"; src: "${_getAssetPath()}/fonts/symbol.ttf";}');
    strReturn.write(
        '@font-face {font-family: "Renfrew"; src: "${_getAssetPath()}/fonts/RENFREWN.ttf";}');
    strReturn.write(
        '@font-face {font-family: "Rupee Foradian"; src: "${_getAssetPath()}/fonts/Rupee_Foradian_0.ttf";}');
    return strReturn.toString();
  }

/*  String getMathJaxData(String delimeter) {
    final StringBuffer str = StringBuffer();
    str.write(
        '<script type="text/x-mathjax-config">MathJax.Hub.Config({\n  tex2jax: {inlineMath: [["$delimeter","$delimeter"], ["\\\\(","\\\\)"]]},  webFont: "STIX-Web",  imageFont: null,  MathMenu: { showRenderer: false },  showMathMenu: false});</script>');
    str.write(
        '<script type="text/javascript" src="${_getAssetPath()}/MathJax/MathJax.js?config=TeX-AMS_HTML-full"></script>');
    return str.toString();
  }*/
  String getMathJaxData(String delimiter) {
    return """
      <script type="text/x-mathjax-config">
        MathJax.Hub.Config({
          tex2jax: {inlineMath: [["$delimiter","$delimiter"],["\\\\(","\\\\)"]]},
          webFont: "STIX-Web",
          imageFont: null,
          MathMenu: { showRenderer: false },
          showMathMenu: false
        });
      </script>
      <script type="text/javascript" src='${_getAssetPath()}MathJax/MathJax.js?config=TeX-AMS_HTML-full'></script>
    """;
  }

  Future<void> submitFinishedTest(
      TestTileModel? testTile, bool isLaunchTestWelcomeScreen) async {
    bool isForceFulSubmit = false;
    try {
      if (formatYYYMMDDTHH
          .parse(testTile?.testAssignSEndDate ?? "")
          .isBefore(DateTime.now())) {
        if (testTile?.testStatus != null) {
          if (testTile?.testStatus?.isNotEmpty == true &&
              testTile?.testStatus?.equalsIgnoreCase("started") == true) {
            isForceFulSubmit = true;
          }
        }
      } else {
        if (((testTile?.noOfAttempts ?? 0) > 0 == true) &&
            (testTile?.noOfAttempts == (testTile?.lastAttemptNumber == true))) {
          if (testTile?.testStatus != null) {
            if (testTile?.testStatus?.isNotEmpty == true &&
                testTile?.testStatus?.equalsIgnoreCase("started") == true) {
              isForceFulSubmit = true;
            }
          }
        }
      }
    } catch (e) {
      hideWithErrorMessage(e.toString());
    }

    bool finalIsForceFulSubmit = isForceFulSubmit;

    var userActivityTestDetailList =
        await getTestDetailsAfterCalculation(testTile, finalIsForceFulSubmit);

    if (userActivityTestDetailList.isNotEmpty) {
      for (int i = 0; i < userActivityTestDetailList.length; i++) {
        var userActivityTestDetail = userActivityTestDetailList[i];
        if (finalIsForceFulSubmit) {
          userActivityTestDetail.individualModel?.isTestSubmitted = true;
          userActivityTestDetail.individualModel?.completedDate =
              (formatYYYYMMDD.format(DateTime.now())).toString();
          userActivityTestDetail.individualModel?.isForcefulSubmit =
              finalIsForceFulSubmit;
        }

        var individualTest = userActivityTestDetail.individualModel;

        if (individualTest?.isShowQuestionInSinglePage == true) {
          try {
            var response = await _testRepository.sendOMRDynamicTestDetails(
                individualTest: userActivityTestDetail.individualModel,
                question: userActivityTestDetail.testList);

            if (response.statusCode == 200) {
              if (response.data.toString().contains("Success")) {
                await TestDBHelper.updateSyncStatus(
                    userActivityTestDetail.individualModel);

                if (userActivityTestDetail.individualModel?.isTestSubmitted ==
                    true) {
                  await TestDBHelper.updateTestStatus(
                      "submitted",
                      userActivityTestDetail
                              .individualModel?.onlineStudentAssignmentID ??
                          -1);
                }
              }

              if (i == (userActivityTestDetailList.length) - 1) {
                for (TestTileModel vo in arrTestList ?? []) {
                  if (vo.onlineStudentAssignmentID ==
                      testTile?.onlineStudentAssignmentID) {
                    vo.testStatus = "submitted";
                    if (finalIsForceFulSubmit) {
                      vo.lastAttemptNumber = (vo.lastAttemptNumber ?? 0 + 1);
                    }
                  }
                }

                if (isLaunchTestWelcomeScreen) {
                  goToTestWelcomeScreen(testTile);
                } else {
                  hideWithSuccessMessage(
                      "Your data has been successfully saved");
                }
              }
            }
          } catch (e) {
            hideWithErrorMessage(e.toString());
          }
        } else {
          try {
            var response = await _testRepository.sendDynamicTestDetails(
                individualTest: userActivityTestDetail.individualModel,
                question: userActivityTestDetail.testList);

            if (response.statusCode == 200) {
              if (response.data.toString().contains("Success")) {
                await TestDBHelper.updateSyncStatus(
                    userActivityTestDetail.individualModel);

                if (userActivityTestDetail.individualModel?.isTestSubmitted ==
                    true) {
                  await TestDBHelper.updateTestStatus(
                      "submitted",
                      userActivityTestDetail
                              .individualModel?.onlineStudentAssignmentID ??
                          -1);
                }
              }

              if (i == (userActivityTestDetailList.length) - 1) {
                for (TestTileModel vo in arrTestList ?? []) {
                  if (vo.onlineStudentAssignmentID ==
                      testTile?.onlineStudentAssignmentID) {
                    vo.testStatus = "submitted";
                    if (finalIsForceFulSubmit) {
                      vo.lastAttemptNumber = (vo.lastAttemptNumber ?? 0 + 1);
                    }
                  }
                }

                if (isLaunchTestWelcomeScreen) {
                  goToTestWelcomeScreen(testTile);
                } else {
                  hideWithSuccessMessage(
                      "Your data has been successfully saved");
                }
              }
            } else {
              if (response.statusMessage?.isNotEmpty == true) {
                hideWithErrorMessage(response.statusMessage.toString());
              } else {
                hideWithErrorMessage("Unknown Error");
              }
            }
          } catch (e) {
            hideWithErrorMessage(e.toString());
          }
        }
      }
    } else {
      if (isLaunchTestWelcomeScreen) {
        goToTestWelcomeScreen(testTile);
      } else {
        for (TestTileModel vo in arrTestList ?? []) {
          if (vo.onlineStudentAssignmentID ==
              testTile?.onlineStudentAssignmentID) {
            vo.testStatus = "submitted";
          }
        }

        refresh(arrTestList);
      }
    }
  }

  Future<List<DynamicTestActivityModel>> getTestDetailsAfterCalculation(
      TestTileModel? testTile, bool finalIsForceFulSubmit) async {
    List<DynamicTestActivityModel> activityList = [];

    if (finalIsForceFulSubmit) {
      //get device id
      String testStartedDeviceID = await TestDBHelper.checkAnyStartedTest(
          testTile?.onlineStudentAssignmentID);
      List<QuestionModel> questionList =
          await TestDBHelper.getDynamicQuestionListForSubmitNow(
              testStartedDeviceID,
              testTile?.testCode,
              testTile?.onlineStudentAssignmentID);

      double obtainedMarks = 0;
      int skipQuestionCount = 0, rightAnswerCount = 0;

      if (!(testTile?.isShowQuestionInSinglePage == true)) {
        for (QuestionModel question in questionList) {
          if (question.isSkip == true ||
              ((question.selectedOptionNo?.isEmpty == true) &&
                  !(question.isSkip == true)) ||
              (!(question.selectedOptionNo?.isEmpty == true) &&
                  (question.isSkip == true))) {
            skipQuestionCount = skipQuestionCount + 1;
            double skipMarks = 0;
            if (!(question.skipMarks?.isEmpty == true)) {
              skipMarks = (testTile?.skipQuestionCount ?? 0).toDouble();
            }
            obtainedMarks = obtainedMarks + skipMarks;
          }

          if (!(question.selectedOptionNo?.isEmpty == true) &&
              !(question.isSkip == true)) {
            obtainedMarks = obtainedMarks + getQuestionwiseMarks(question);

            bool isQuestionCorrect = getIsQuestionAttemptRight(question);
            if (isQuestionCorrect) {
              rightAnswerCount = rightAnswerCount + 1;
            }
          }
        }
      }

      final int finalRightAnswerCount = rightAnswerCount;
      final int finalSkipQuestionCount = skipQuestionCount;
      final double finalObtainedMarks = obtainedMarks;

      final int finalwrongAnsCount =
          (int.tryParse((testTile?.paperTotalQuestion ?? "0")) ?? 0) -
              finalRightAnswerCount;

      int attempts = (testTile?.lastAttemptNumber ?? 0) + 1;

      String lapsedTime = "";

      if (!isEmpty(testStartedDeviceID)) {
        //get total attempted duration of test
        String questionProperties =
            await TestDBHelper.getQuestionProperties(testStartedDeviceID);

        if (!isEmpty(questionProperties)) {
          List<String> strArr = questionProperties.split("_");
          lapsedTime = strArr[0];
        }
      }

      await TestDBHelper.updateDynamicTestData(
          finalRightAnswerCount: finalRightAnswerCount,
          finalSkipQuestionCount: finalSkipQuestionCount,
          finalObtainedMarks: finalObtainedMarks,
          finalwrongAnsCount: finalwrongAnsCount,
          mTestCode: testTile?.testCode ?? "",
          onlineStudentAssignmentID: testTile?.onlineStudentAssignmentID ?? -1,
          mDeviceUniqueId: testStartedDeviceID,
          oldBestAttempt: "0",
          noofAttempt: attempts,
          attemptedTime: lapsedTime,
          testAttemtedDate: formatYYYYMMDD.format(DateTime.now()),
          isAutoSubmitted: false);

      await TestDBHelper.updateTestStatus(
          "finished", testTile?.onlineStudentAssignmentID ?? -1);
    }

    activityList = await TestDBHelper.getDynamicTestActivityDataForSync(
        testTile?.onlineStudentAssignmentID);

    return activityList;
  }

  bool getIsQuestionAttemptRight(QuestionModel vo) {
    if (vo.questionType == QuestionType.singleChoice) {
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
      String rightOption = vo.answerText ?? "";
      if (!isEmpty(vo.selectedOptionNo)) {
        if (vo.selectedOptionNo?.isNotEmpty == true) {
          String userAnswer = vo.selectedOptionNo ?? "";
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
      String rightAnswer = vo.answerText ?? "";
      if (rightAnswer == vo.selectedOptionNo?.trim()) {
        return true;
      } else {
        return false;
      }
    }
  }

  @override
  bool isEmpty(String? str) {
    return str == null || str.isEmpty;
  }

  double getQuestionwiseMarks(QuestionModel vo) {
    double obtainedMarks = 0.0;

    if (vo.questionType == QuestionType.singleChoice) {
      if (vo.selectedOptionNo?.toLowerCase() == vo.answerText?.toLowerCase()) {
        obtainedMarks = double.parse(vo.rightAns ?? "0") + obtainedMarks;
      } else {
        if (!isEmpty(vo.wrongAns)) {
          obtainedMarks = double.parse(vo.wrongAns ?? "0");
        }
      }
    } else if (vo.questionType == QuestionType.booleanChoice) {
      String rightOption = vo.answerText?.toLowerCase() == "true" ? "1" : "0";
      if (rightOption == vo.selectedOptionNo) {
        obtainedMarks = double.parse(vo.rightAns ?? "0") + obtainedMarks;
      } else {
        if (!isEmpty(vo.wrongAns)) {
          obtainedMarks = double.parse(vo.wrongAns ?? "0");
        }
      }
    } else if (vo.questionType == QuestionType.multipleChoice) {
      String rightAnswer = vo.answerText?.trim() ?? "";
      if (rightAnswer == vo.selectedOptionNo) {
        obtainedMarks = double.parse(vo.rightAns ?? "0") + obtainedMarks;
      } else {
        if (!(vo.wrongAns?.isEmpty == true)) {
          obtainedMarks = double.parse(vo.wrongAns ?? "0");
        }
      }
    } else if (vo.questionType == QuestionType.matchColumn) {
      String rightAnswer = vo.answerText ?? "";
      double totalMarks = 0.0;
      if (!isEmpty(vo.selectedOptionNo)) {
        List<String> individualOptions = rightAnswer.split(',');
        double marksForIndividualColumn =
            double.parse(vo.rightAns ?? "0") / individualOptions.length;
        List<String> individualOptionsSelected =
            vo.selectedOptionNo!.split(',');

        for (int i = 0; i < individualOptions.length; i++) {
          if (i < individualOptionsSelected.length) {
            if (individualOptions[i].toLowerCase() ==
                individualOptionsSelected[i].toLowerCase()) {
              totalMarks += marksForIndividualColumn;
            }
          }
        }
      }
      obtainedMarks = totalMarks;
    } else {
      String rightAnswer = vo.answerText?.trim() ?? "";
      if (rightAnswer == vo.selectedOptionNo?.trim()) {
        obtainedMarks = double.parse(vo.rightAns ?? "0") + obtainedMarks;
      } else {
        if (!isEmpty(vo.wrongAns)) {
          obtainedMarks = double.parse(vo.wrongAns ?? "0");
        }
      }
    }

    return obtainedMarks;
  }

  Future<void> onTestClick(TestTileModel? testTile) async {
    String testCategoryCode = testTile?.testCategoryCode ?? "";
    if (testCategoryCode.equalsIgnoreCase("4")) {
      await submitFinishedTest(testTile, true);
    } else {
      await checkSubjectiveStartAndEndTestTime(testTile, false);
    }
  }

  Future<void> goToWebView(String url, String? title, bool isFile) async {
    hideLoader(context);
    Navigator.of(context).pushNamed(Routes.webViewScreen,
        arguments: {'url': url, 'title': title, "isFile": isFile});
  }

  // todo:Linn  navigate to SolutionScreen
  Future<void> goToSolutionScreen(
      TestTileModel? model, String startedDeviceID) async {
    hideLoader(context);

    /*    Map<String, dynamic>? arguments={
      "testDisplayName":model?.testName??"N/A",
      "testCategory":model?.categoryName ??"N/A",
      "chapterCode":model?.chapterCode??"",
      "contentTypeCode":"",
      "testCode":model?.testCode??"N/A",
      "productContentCode":"",
      "duration":model?.paperTotalDuration,
      "isTest":true,
      "noOfQuestion":model?.paperTotalQuestion,
      "attempts":model?.noOfAttempts.toString(),
      "bestAttempt":model?.bestAttempt,
      "firstAttempt":model?.firstAttempt,
      "lastAttempt":model?.lastAttempt,
      "totalMarks":model?.paperTotalMarks,
      "onlineStudentAssignmentID":model?.onlineStudentAssignmentID,
      "testPaperID":model?.testPaperID,
      "testID":model?.testID,
      "startDateTime":model?.testAssignStartDate,
      "endDateTime":model?.testAssignSEndDate,
      "isShowEOMR":model?.isShowEOMR,
      "isShowQuestionInSinglePage":model?.isShowQuestionInSinglePage,
      "IsDownloadQuestions":model?.isDownloadQuestions,
      "isRandom":model?.isRandom

    };

    // "appliedTemplate":true;
    BlocProvider.of<KTDynamicSummaryBloc>(context).add(
      KTDynamicSummaryClickViewEvent(
          oneTimeBloc:
          BlocProvider.of<DynamicSummaryOneTimeBloc>(context)),
    );
    Navigator.of(context).pushNamed(Routes.dynamicTestAnswersScreen, arguments: arguments);*/

    KTDynamicAnswerModel wrapModel = KTDynamicAnswerModel.wrap(
        data: DynamicSummaryModel(
            testTypeCode: '',
            testCode: model?.testCode ?? '',
            solutionStatus: 'R',
            questionPaperCode: '',
            productContentCode: '',
            testDisplayName: model?.testName ?? '',
            isAvSolution: false,
            isTextSolution: true,
            totalMarks: model?.paperTotalMarks ?? '',
            obtainedMarks: double.tryParse(model?.obtainedMarks ?? '0') ?? 0,
            numberOfQuestions:
                int.tryParse(model?.paperTotalQuestion ?? '0') ?? 0,
            numberOfAttempts: model?.noOfAttempts ?? 0,
            skippedCount: model?.skipQuestionCount ?? 0,
            timeSpent: '',
            rightAnswerCounts: model?.rightAnswerCount ?? 0,
            wrongAnswerCounts: model?.wrongAnswerCount ?? 0,
            duration: (model?.paperTotalDuration ?? 0) * 60,
            onlineAssignmentId: model?.onlineStudentAssignmentID ?? -1,
            deviceUniqueId: startedDeviceID,
            testStartedPaperId: startedDeviceID));
    //BlocProvider.of<DynamicSummaryOneTimeBloc>(context).add(DynamicSummaryOneTimePassAnswersEvent(model: wrapModel));
    // BlocProvider.of<DynamicSummaryOneTimeBloc>(context).add(DynamicSummaryOneTimeNavigateEvent(route: Routes.dynamicTestAnswersScreen, arguments: null));
    BlocProvider.of<KTDynamicAnswerBloc>(context).add(
      KTDynamicAnswerSetDataEvent(model: wrapModel),
    );
    Navigator.of(context)
        .pushNamed(Routes.dynamicTestAnswersScreen, arguments: null);
  }

  goToTestWelcomeScreen(TestTileModel? model) async {
    hideLoader(context);
    // todo : navigate to testwelcome screen

    /* BlocProvider.of<KTDynamicWelcomeBloc>(context).add(
      KTDynamicWelcomePassDataEvent(data: KTDynamicWelcomeModel(
        questionCode: "",
          duration:model?.paperTotalDuration??0,
          noOfQuestion:int.tryParse(??"0")??0,
          testCategory: model?.categoryName??"",
          chapterCode: model?.chapterCode??"",
          testDisplayName: model?.testName??"N/A",
          contentTypeCode: "",
          testCode: model?.testCode??"N/A",
          productContentCode: "",
          onlineStudentAssignmentId:model?.onlineStudentAssignmentID ,
          testTypeCode:"" ,
          solutionStatus:"",
          isQuestionChanged:false
      ), color: "#20b688"),
    );*/
    Map<String, dynamic>? arguments = {
      "testDisplayName": model?.testName ?? "N/A",
      "testCategory": model?.categoryName ?? "N/A",
      "chapterCode": model?.chapterCode ?? "",
      "contentTypeCode": "",
      "testCode": model?.testCode ?? "N/A",
      "productContentCode": "",
      "duration": model?.paperTotalDuration,
      "isTest": true,
      "noOfQuestion": model?.paperTotalQuestion,
      "attempts": model?.noOfAttempts.toString(),
      "bestAttempt": model?.bestAttempt,
      "firstAttempt": model?.firstAttempt,
      "lastAttempt": model?.lastAttempt,
      "totalMarks": model?.paperTotalMarks,
      "onlineStudentAssignmentID": model?.onlineStudentAssignmentID,
      "testPaperID": model?.testPaperID,
      "testID": model?.testID,
      "startDateTime": model?.testAssignStartDate,
      "endDateTime": model?.testAssignSEndDate,
      "isShowEOMR": model?.isShowEOMR,
      "isShowQuestionInSinglePage": model?.isShowQuestionInSinglePage,
      "IsDownloadQuestions": model?.isDownloadQuestions,
      "isRandom": model?.isRandom,
      "isAvSolution": "",
      "isTextSolution": "",
      "solutionStatus": "",
    };

    // "appliedTemplate":true;

    Navigator.of(context)
        .pushNamed(Routes.dynamicTestWelcomeScreen, arguments: arguments);
  }

// todo:Linn  navigate to testOMRTestScreen
  void goToOMRTestScreen(TestTileModel? testTile) {
    hideLoader(context);
  }

  void hideWithErrorMessage(String message) {
    hideLoader(context);
    AppMessage.errorMessage(message);
  }

  void hideWithSuccessMessage(String message) {
    hideLoader(context);
    AppMessage.successMessage(message);
  }
}
