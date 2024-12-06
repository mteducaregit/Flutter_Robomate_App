import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/models/subjective_answer_sheet_model.dart';
import 'package:sprintf/sprintf.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../../../models/subject_test_summary_model.dart';
import '../../../../routes/routes.dart';
import '../../../../storage/app_shared_pref.dart';
import '../../../../utils/course_db_table_column.dart';
import '../../../../utils/enums/sub_scription_type.dart';
import '../../../../utils/mt_constants.dart';
import '../../../../utils/session_manager.dart';
import '../../../../utils/utils.dart';
import '../../../repository/test_module_repo.dart';
import '../model/upload_model.dart';
import 'package:disk_space_2/disk_space_2.dart';
import 'event/answer_upload_bloc.dart';

part 'upload_event.dart';
part 'upload_state.dart';

class KTAnswerUploadBloc
    extends Bloc<KTAnswerUploadEvent, KTAnswerUploadState> {
  TestModuleRepository repository;
  AppSharedPref pref = AppSharedPref.instance;
  final connectivityResult = Connectivity().checkConnectivity();

  // List< SubjectiveAnswerSheetModel> answerSheetModelList = [];

  KTAnswerUploadBloc({required this.repository})
      : super(KTAnswerUploadState.initial()) {
    on<KTAnswerUploadEvent>((event, emit) async {
      switch (event) {
        case KTAnswerUploadPassDataEvent():
          await _setupData(
              answerUpload: event.answerUpload,
              emitter: emit,
              data: event.data);
          break;
        case KTAnswerUploadLoadDataEvent():
          await _getDataForWebView(
              answerUpload: event.answerUpload, emitter: emit);
          break;
        case KTAnswerUploadSettingTapEvent():
          _settingTap(answerUpload: event.answerUpload);
          break;
        case KTAnswerUploadAddImageTapEvent():
          _addImageTap(answerUpload: event.answerUpload, emitter: emit);
          break;
        case KTAnswerUploadAnswerSheetTapEvent():
          _tapAnswerSheet(
              answerUpload: event.answerUpload,
              emitter: emit,
              index: event.index);
          break;
        case KTAnswerUploadAnswerSheetLongTapEvent():
          break;
        case KTAnswerUploadLoadImageDataEvent():
          _loadImageData(answerUpload: event.answerUpload, emitter: emit);
          break;
        case KTAnswerUploadSubmitAnswerSheetDialogEvent():
          _showSubmitDialog(answerUpload: event.answerUpload);
          break;
        case KTAnswerUploadSubmitAnswerSheetEvent():
          _submitTestData(answerUpload: event.answerUpload);
          break;
      }
    });
  }
  Future<void> _submitTestData({
    required AnswerUploadBloc answerUpload,
  }) async {
    var mTotalListSizeFixed = 0;
    var mListSizeVariable = 0;

    answerUpload.add(AnswerUploadLoadingEvent(message: "please wait..."));

    // start  send Subjective TestDetails
    var imageList = await repository.getSubjectiveTestSummaryDetails(
        userCode: SessionManager.instance.userModel.userCode ?? "",
        productContentCode: state.data.productContentCode);

    for (SubjectiveTestSummaryModel image in imageList ?? []) {
      try {
        answerUpload.add(AnswerUploadLoadingEvent(
            message:
                "Answersheet upload process initialising. Please don't press back button till process completes."));
        var responseMessage =
            await repository.sendSubjectiveTestDetails(model: image);

        var summaryId = await repository.updateSummaryIdToPaperAnswerSheet(
            SummaryId: responseMessage,
            TestCode: state.data.testCode,
            TestTypeCode: image.testTypeCode ?? "",
            userCode: SessionManager.instance.userModel.userCode ?? "");

        var answerSheetList = await repository.getSubjectivePaperImageDetails(
            testTypeCode: image.testTypeCode ?? "", summaryID: summaryId ?? "");

        // end  send Subjective TestDetails

        // start  send Subjective TestDetails

        mTotalListSizeFixed = mListSizeVariable = answerSheetList.length;
        if (answerSheetList.isNotEmpty) {
          for (var model in answerSheetList) {
            try {
              var serverId = await repository.sendSubjectivePaperImageDetails(
                  model: model);
              mListSizeVariable--;
              answerUpload.add(AnswerUploadLoadingEvent(
                  message:
                      "${(mTotalListSizeFixed - mListSizeVariable)}  of $mTotalListSizeFixed Answersheet uploaded."));

              var serverSummaryId =
                  await repository.setServerAnswerSheetIdToPaper(
                      summaryId: summaryId,
                      answerId: model.answerSheetId,
                      answerServerId: serverId,
                      testTypeCode: state.data.testTypeCode);
              if (mListSizeVariable <= 0) {
                await repository.isSubjectiveTestUploadComplete(
                    serverSummaryId: serverSummaryId,
                    testTypeCode: state.data.testTypeCode);
                SubjectiveTestSummaryModel value = await repository
                    .getSummaryIdWiseSubjectiveTestSummaryDetails(
                        serverSummaryId: serverSummaryId);
                value.correctionStatus = "uploadcompleted";
                answerUpload.add(AnswerUploadLoadingEvent(
                    message: "Paper upload completed."));
                await repository.sendSubjectiveTestSummeryStatusDetails(
                    model: value);
                await repository.updateSyncStatus(
                    tableName:
                        CourseDBTableColumn.tableSubjectTestSummaryDetails,
                    columnName: CourseDBTableColumn.columnTestSummaryId,
                    columnValue: serverSummaryId ?? "",
                    coCoulumnIsSync:
                        CourseDBTableColumn.columnTestSummaryIsSynced);
                answerUpload.add(AnswerUploadSnackEvent(
                    message: "Answer sheet uploaded successfully.",
                    isSuccess: true));
                Completer<KTAnswerUploadState> completer1 =
                    Completer<KTAnswerUploadState>();

                completer1.complete(state.setIsCompleteSubmitted(data: true));
                var stateToRetern = await completer1.future;
                emit(stateToRetern);
              }
            } catch (e) {
              answerUpload.add(AnswerUploadSnackEvent(message: e.toString()));
            }
          }
        } else {
          answerUpload.add(AnswerUploadSnackEvent(message: "Empty List"));
        }
        // end  send Subjective TestDetails
      } catch (e) {
        answerUpload.add(AnswerUploadSnackEvent(message: e.toString()));
      }
    }
  }

  Future<void> _showSubmitDialog({
    required AnswerUploadBloc answerUpload,
  }) async {
    answerUpload.add(AnswerUploadDialogEvent(
        title: "Submit Answer Sheets",
        message:
            "Are you sure want to submit answer sheets?\nOnce submited you will not be able to re-submit. Tap on Yes, to proceed."));
  }

  Future<void> _tapAnswerSheet(
      {required AnswerUploadBloc answerUpload,
      required Emitter<KTAnswerUploadState> emitter,
      required int index}) async {
    if (!(state.isAlreadySubmitted == true)) {
      var item = state.imageList?[index];
      answerUpload.add(AnswerUploadPassPreviewEvent(data: item, index: index));
      answerUpload.add(AnswerUploadNavigateEvent(
          route: Routes.testAnswerPreviewScreen, arguments: null));
    }
  }

  Future<void> _setupData(
      {required AnswerUploadBloc answerUpload,
      required Emitter<KTAnswerUploadState> emitter,
      required KTAnswerUploadModel data}) async {
    emitter(state.setData(data: data));
    add(KTAnswerUploadLoadDataEvent(answerUpload: answerUpload));
  }

  Future<void> _getDataForWebView(
      {required AnswerUploadBloc answerUpload,
      required Emitter<KTAnswerUploadState> emitter}) async {
    final controller = WebViewController();
    controller
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (_) => {
            controller.runJavaScript("document.body.style.zoom = '2.0';"),
          },
          onPageStarted: (_) => {
            AppLogger.log("onPageStarted"),
            controller.runJavaScript("document.body.style.zoom = '2.0';"),
          },
          onWebResourceError: (_) => {
            AppLogger.log("onWebResourceError"),
            controller.runJavaScript("document.body.style.zoom = '2.0';"),
          },
        ),
      );

    controller.enableZoom(true);

    final data =
        await repository.getSubjectiveTest(testCode: state.data.testCode);
    AppLogger.debug(tag: 'sym.bloc', message: data);

    // Get total disk space in bytes
    double totalSpace = await DiskSpace.getTotalDiskSpace ?? 0;

    // Get free disk space in bytes
    double freeSpace = await DiskSpace.getFreeDiskSpace ?? 0;

    // Convert to GB for better readability
    double totalGB = totalSpace / (1024);
    double freeGB = freeSpace / (1024);

    try {
      Completer<KTAnswerUploadState> completer1 =
          Completer<KTAnswerUploadState>();
      Completer<KTAnswerUploadState> completer2 =
          Completer<KTAnswerUploadState>();

      add(KTAnswerUploadLoadImageDataEvent(answerUpload: answerUpload));

      completer1.complete(state.updateUiState(
          uiState: UploadUiLoaded(
              controller: controller, freeSpace: freeGB, diskSpace: totalGB)));

      var stateToRetern = await completer1.future;
      emit(stateToRetern);
      var inVisibleBottomSheet = false;
      if (!(SessionManager.instance.selectedProduct.isOnline == true)) {
        if (SessionManager
                .instance.selectedProduct.isSubjectivePaperUploadEnabled ??
            true) {
          var isMtClassRoom =
              SessionManager.instance.selectedProduct.subscriptionType ==
                  SubScriptionType.MTCLASSROOM.getValue;

          if (!(state.data.isTestUploaded) && isMtClassRoom) {
            answerUpload.add(AnswerUploadShowPopUpEvent());
          } else {
            inVisibleBottomSheet = true;
          }
        } else {
          inVisibleBottomSheet = true;
        }
      } else {
        inVisibleBottomSheet = true;
      }

      completer2
          .complete(state.setInVisibleBottomSheet(value: inVisibleBottomSheet));

      var completer2Return = await completer2.future;
      emit(completer2Return);
    } catch (e) {
      AppLogger.log(e.toString());
    }

    if (data.isEmpty) {
      if (connectivityResult != ConnectivityResult.none) {
        String baseUrl =
            SessionManager.instance.appConfigurationModel?.apiRootUrl ??
                MtConstants.baseUrl;
        String url = sprintf(
            "${baseUrl}product/getLMSTestDetails?TestCode=%1\$s",
            [state.data.testCode]);

        final data = await repository.getServiceData(url: url);
        if (data) {
          add(KTAnswerUploadLoadDataEvent(answerUpload: answerUpload));
        } else {
          answerUpload.add(AnswerUploadAlertOkDialogEvent(
              message: "Subjective paper details not available.",
              title: ":Network"));
        }
      } else {
        answerUpload.add(AnswerUploadAlertOkDialogEvent(
            message: "Internet connection unavailable.", title: ":Network"));
      }
    } else {
      final url = '''
    <!DOCTYPE html>
    <html>
    <head>
    </head>
    <body>
    $data
    </body></html>
    ''';

      await controller.loadHtmlString(url);
      emitter(state.updateUiState(
          uiState: UploadUiLoaded(
              controller: controller, freeSpace: freeGB, diskSpace: totalGB)));

      _settingForAlreadyUploadStarts(emitter: emitter);
      _sendTestAttemptStatusToServer();
    }
  }

  Future<void> _loadImageData(
      {required AnswerUploadBloc answerUpload,
      required Emitter<KTAnswerUploadState> emitter}) async {
    try {
      Completer<KTAnswerUploadState> completer3 =
          Completer<KTAnswerUploadState>();
      Completer<KTAnswerUploadState> completer4 =
          Completer<KTAnswerUploadState>();
      var answerSheet = await repository.getSubjectiveAnswerSheetList(
          testTypeCode: state.data.testTypeCode,
          testCode: state.data.testCode,
          userCode: SessionManager.instance.userModel.userCode ?? "");

      if (answerSheet?.isNotEmpty == true) {
        for (SubjectiveAnswerSheetModel model in answerSheet ?? []) {
          Completer<KTAnswerUploadState> completer2 =
              Completer<KTAnswerUploadState>();

          var incmMaxSequenceNo = ((state.mMaxSequenceNo ?? 0) + 1);
          var incmMaxSequenceName = ((state.mMaxSequenceName ?? 0) + 1);
          var incmSheetSequenceNo = ((model.sheetSequenceNo ?? 0) + 1);
          var incmSheetSequenceName = ((model.sheetSequenceName ?? 0) + 1);

          completer2.complete(state.setMaxSequenceNameNoWithSubmitted(
              no: (incmMaxSequenceNo < incmSheetSequenceNo)
                  ? incmSheetSequenceNo
                  : incmMaxSequenceNo,
              name: (incmMaxSequenceName < incmSheetSequenceName)
                  ? incmSheetSequenceName
                  : incmMaxSequenceName,
              isSubmitted: model.isSynced == 1 ? true : null,
              isCompleted: model.isSynced == 0 ? false : null));

          var stateToReturn = await completer2.future;
          emit(stateToReturn);
        }
        completer4.complete(state.setImageData(
            data: answerSheet, isNotEmptyImageList: answerSheet?.isNotEmpty));
        var stateToRetern = await completer4.future;
        emit(stateToRetern);
      } else {
        completer4.complete(state.setImageData(
            data: [], isNotEmptyImageList: answerSheet?.isNotEmpty));
        var stateToRetern = await completer4.future;
        emit(stateToRetern);

        completer3.complete(state.setIsCompleteSubmitted(data: false));

        var stateToRetern3 = await completer3.future;
        emit(stateToRetern3);
      }
    } catch (e) {
      AppLogger.log(e.toString());
    }
  }

  Future<void> _settingForAlreadyUploadStarts(
      {required Emitter<KTAnswerUploadState> emitter}) async {
    if (state.isAlreadySubmitted == true) {
      Completer<KTAnswerUploadState> completer1 =
          Completer<KTAnswerUploadState>();
      Completer<KTAnswerUploadState> completer2 =
          Completer<KTAnswerUploadState>();

      Completer<KTAnswerUploadState> completer3 =
          Completer<KTAnswerUploadState>();
      Completer<KTAnswerUploadState> completer4 =
          Completer<KTAnswerUploadState>();

      emitter(state.setCancelContainer(data: false));
      completer1.complete(state.setCancelContainer(data: false));

      var stateToRetern1 = await completer1.future;
      emit(stateToRetern1);

      completer2.complete(state.setCameraContainer(data: false));

      var stateToRetern2 = await completer2.future;
      emit(stateToRetern2);

      if (state.isCompleteSubmitted == true) {
        emitter(state.setAlreadyUploadContainerText(data: ""));
      } else {
        emitter(state.setAlreadyUploadContainerText(data: ""));
      }
      var text = state.isCompleteSubmitted == true
          ? "You have already submitted the paper. Please click on 'View Solution' to see corrected papers."
          : "You have already submitted the paper. Please click on 'Resume Upload' to complete submission.";
      completer3.complete(state.setAlreadyUploadContainerText(data: text));
      var stateToRetern3 = await completer3.future;
      emit(stateToRetern3);

      completer4.complete(state.setSubmitContainerText(data: "Resume Upload"));
      var stateToRetern4 = await completer4.future;
      emit(stateToRetern4);
    }
  }

  Future<void> _sendTestAttemptStatusToServer() async {
    if (connectivityResult != ConnectivityResult.none) {
      String validityType = pref.courseValidityFilter ?? "D";
      if (validityType.equalsIgnoreCase("v")) {
        var data = await repository.sendVideoAccessCountDetails(
            courseCode:
                SessionManager.instance.selectedProduct.productCode ?? "",
            isAv: false,
            userCode: SessionManager.instance.userModel.userCode ?? "");

        int testViewCount = pref.userTestCount ?? 0;

        if (testViewCount > 0) {
          testViewCount += 1;
          pref.userTestCount = testViewCount;
        }
      }
    }
  }

  Future<void> _addImageTap({
    required AnswerUploadBloc answerUpload,
    required Emitter<KTAnswerUploadState> emitter,
  }) async {
    Completer<KTAnswerUploadState> completer1 =
        Completer<KTAnswerUploadState>();
    Completer<KTAnswerUploadState> completer2 =
        Completer<KTAnswerUploadState>();

    final ImagePicker picker = ImagePicker();
    final XFile? photo = await picker.pickImage(source: ImageSource.camera);
    String compressImage;

    if (photo != null) {
      compressImage = await compressFile(file: photo);
      var destinyPath = getImageName();
      var destinyFullPath = await getDestinationFile(
          imageName: destinyPath,
          userCode: SessionManager.instance.userModel.userCode ?? "",
          testCode: state.data.testCode ?? "");

      var isCopied = await Utils.copyFileFromSourceToDestn(
          compressImage, destinyFullPath ?? "", true);

      SubjectiveTestSummaryModel model = SubjectiveTestSummaryModel();
      model.studentUserCode = SessionManager.instance.userModel.userCode;
      String strBatchCode = "0";
      String strCenterCode = "0";

      try {
        strBatchCode = SessionManager.instance.listBatchModel
                .elementAtOrNull(0)
                ?.batchCode ??
            "";

        strCenterCode = SessionManager.instance.userModel.centerCode ?? "";
        if (pref.lectureBatchCode != null ||
            pref.lectureBatchCode?.isNotEmpty == true) {
          strBatchCode = pref.lectureBatchCode ?? "";
        }

        model.centerCode = strCenterCode;
        model.batchCode = strBatchCode;
        model.productCode = SessionManager.instance.selectedProduct.productCode;
        model.productContentCode = state.data.productContentCode;
        model.testCode = state.data.testCode;
        model.testTypeCode = state.data.testTypeCode;
        model.totalPaperMark = state.data.testTotalMarks;
        model.totalPaperMark = state.data.testTotalMarks;
        model.submissionDate =
            DateFormat("yyyy-MM-dd HH:mm").format(DateTime.now());
        model.createdOn = DateFormat("yyyy-MM-dd HH:mm").format(DateTime.now());
        model.createdBy = SessionManager.instance.userModel.userCode;

        var summaryId = await repository.manipulateSubjectiveTestSummaryDetails(
            model: model);

        SubjectiveAnswerSheetModel answerSheetModel =
            SubjectiveAnswerSheetModel();
        answerSheetModel.subjPaperCorrectionSummaryId = summaryId;
        answerSheetModel.testTypeCode = state.data.testTypeCode;
        answerSheetModel.testCode = state.data.testCode;

        /*  emitter(state.setMaxSequenceNo( data :((state.mMaxSequenceNo ??0)  + 1)));
        emitter(state.setMaxSequenceName( data :((state.mMaxSequenceName ??0)  + 1)));*/
        var incmMaxSequenceNo = ((state.mMaxSequenceNo ?? 0) + 1);
        var incmMaxSequenceName = ((state.mMaxSequenceName ?? 0) + 1);

        answerSheetModel.sheetSequenceNo = incmMaxSequenceNo;
        answerSheetModel.sheetSequenceName = incmMaxSequenceName;
        answerSheetModel.answerSheetImagePath = destinyFullPath;
        answerSheetModel.answerSheetImageName =
            'Sheet_${incmMaxSequenceName ?? 0}';
        answerSheetModel.createdOn =
            DateFormat("yyyy-MM-dd HH:mm").format(DateTime.now());
        answerSheetModel.createdBy = SessionManager.instance.userModel.userCode;

        var id = await repository.manipulateIndSubjectiveAnswerSheetPaper(
            model: answerSheetModel);
        if (id != -1) {
          answerSheetModel.answerSheetId = id;
        }
        //   answerSheetModelList.add(answerSheetModel);
        completer1.complete(state.setMaxSequenceNameWithNo(
            no: incmMaxSequenceNo, name: incmMaxSequenceName));
        var stateToRetern = await completer1.future;
        emit(stateToRetern);

        add(KTAnswerUploadLoadImageDataEvent(answerUpload: answerUpload));

        /*  completer2.complete(state.setImageData(data: answerSheetModelList , isNotEmptyImageList:answerSheetModelList.isNotEmpty ));
      var imageStateToRetern=  await completer2.future;
      emit(imageStateToRetern);*/
      } catch (e) {
        AppLogger.log(e.toString());
      }
    }
  }

  Future<void> _settingTap({required AnswerUploadBloc answerUpload}) async {
    final subjectTestList =
        await repository.getSubjectiveTestDeleteSummaryDetails();
    if (subjectTestList.isNotEmpty) {
      for (var subjectTest in subjectTestList) {
        double totalFileSize = 0;

        var answerSheetList = await repository.getSubjectivePaperImageDetails(
            testTypeCode: subjectTest.testTypeCode ?? "",
            summaryID: subjectTest.subjPaperCorrectionSummaryId ?? "");
        subjectTest.answersheetList = answerSheetList;
        for (var answerModel in answerSheetList) {
          if (answerModel.answerSheetImagePath != null) {
            File f = File(answerModel.answerSheetImagePath ?? "");

            if (f.existsSync()) {
              totalFileSize += f.lengthSync();
            }
          }
        }
        if (totalFileSize == 0) {
          subjectTest.size = '-';
        } else {
          subjectTest.size = Utils.formatFileSize(totalFileSize);
        }
      }
    }
    if (subjectTestList.isNotEmpty) {
      answerUpload.add(
          AnswerUploadClearMemoryDialogEvent(answerSheetList: subjectTestList));
    } else {
      answerUpload
          .add(AnswerUploadSnackEvent(message: 'No Test found for deletion.'));
    }
  }

  Future<void> checkMemory(
      {required Emitter<KTAnswerUploadState> emitter}) async {
    emitter(state.updateUiState(uiState: UploadUiLoading()));

    final data =
        await repository.getSubjectiveTest(testCode: state.data.testCode);
  }

  // internal function's

  Future<String?> getDestinationFile(
      {required String imageName,
      required String userCode,
      required String testCode}) async {
    try {
      // Get the application's external files directory
      final Directory externalDir = await getExternalPath();

      // Construct the directory path
      final Directory appFilesDir =
          Directory('${externalDir.path}/$userCode/$testCode');

      // Create the directory if it doesn't exist
      if (!await appFilesDir.exists()) {
        await appFilesDir.create(recursive: true);

        // Create the .nomedia file
        final File nomediaFile = File('${appFilesDir.path}/.nomedia');
        await nomediaFile.create();
      }

      // Return the full path of the image file
      return '${appFilesDir.path}/$imageName';
    } catch (e) {
      print(
          "Can't create \".nomedia\" file in application external cache directory: $e");
      return null;
    }
  }

  String getImageName() {
    return '${Utils.getUniqueID(SessionManager.instance.userModel.userCode ?? "", "ACT-SUBJ-ID")}.jpeg';
  }

  Future<String> compressFile({required XFile? file}) async {
    final filePath = file!.path;

    final lastIndex = filePath.lastIndexOf(RegExp(r'.jp'));
    final splitted = filePath.substring(0, (lastIndex));
    final outPath = '${splitted}_out${filePath.substring(lastIndex)}';
    var result = await FlutterImageCompress.compressAndGetFile(
      file.path,
      outPath,
      quality: 80,
    );
    return result!.path;
  }
}
