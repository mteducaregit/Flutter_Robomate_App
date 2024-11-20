import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/models/subjective_answer_sheet_model.dart';
import 'package:sprintf/sprintf.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../../../models/subject_test_summary_model.dart';
import '../../../../routes/routes.dart';
import '../../../../storage/app_shared_pref.dart';
import '../../../../utils/mt_constants.dart';
import '../../../../utils/session_manager.dart';
import '../../../../utils/utils.dart';
import '../../../repository/test_module_repo.dart';
import '../model/upload_model.dart';
import 'package:disk_space/disk_space.dart';
import 'event/answer_upload_bloc.dart';

part 'upload_event.dart';
part 'upload_state.dart';

class KTAnswerUploadBloc
    extends Bloc<KTAnswerUploadEvent, KTAnswerUploadState> {
  TestModuleRepository repository;
  AppSharedPref pref = AppSharedPref.instance;
  final connectivityResult = Connectivity().checkConnectivity();

  List< SubjectiveAnswerSheetModel> answerSheetModelList = [];

  KTAnswerUploadBloc({required this.repository})
      : super(KTAnswerUploadState.initial()) {
    on<KTAnswerUploadEvent>((event, emit) async {
      switch (event) {
        case KTAnswerUploadPassDataEvent():
          await _setupData(answerUpload: event.answerUpload , emitter: emit, data: event.data);
          break;
        case KTAnswerUploadLoadDataEvent():
          await _getDataForWebView(answerUpload: event.answerUpload , emitter: emit);
          break;
        case KTAnswerUploadSettingTapEvent():
          _settingTap(answerUpload: event.answerUpload);
          break;
        case KTAnswerUploadAddImageTapEvent():
          _addImageTap(answerUpload: event.answerUpload,emitter: emit);
          break;
        case KTAnswerUploadAnswerSheetTapEvent():
          _tapAnswerSheet(answerUpload: event.answerUpload,emitter: emit, index : event.index);
          break;
        case KTAnswerUploadAnswerSheetLongTapEvent():
         break;
      }
    });
  }
Future<void> _tapAnswerSheet({
  required AnswerUploadBloc answerUpload ,
  required Emitter<KTAnswerUploadState> emitter ,
 required int  index
})async{
  if(!(state.isAlreadySubmitted==true)){
    var  item =state.imageList?[index];
    answerUpload.add(AnswerUploadPassPreviewEvent(data:item));
    answerUpload.add(AnswerUploadNavigateEvent(route: Routes.testAnswerUploadScreen, arguments: null));
    
  }
    
}
  Future<void> _setupData(
      {
        required AnswerUploadBloc answerUpload,
        required Emitter<KTAnswerUploadState> emitter,
      required KTAnswerUploadModel data}) async {
    emitter(state.setData(data: data));
    add(KTAnswerUploadLoadDataEvent(answerUpload:answerUpload ));
  }

  Future<void> _getDataForWebView(
  {
    required AnswerUploadBloc answerUpload,
    required Emitter<KTAnswerUploadState> emitter}) async {
    final controller = WebViewController();

    final data =
        await repository.getSubjectiveTest(testCode: state.data.testCode);
    AppLogger.debug(tag: 'sym.bloc', message: data);

    try {
      var answerSheet =await repository.getSubjectiveAnswerSheetList(testTypeCode: state.data.testTypeCode, testCode: state.data.testCode, userCode: SessionManager.instance.userModel.userCode??"");
if(answerSheet?.isNotEmpty==true){
  for( var model in answerSheet??[]){
    if((state.mMaxSequenceNo??0)< (model.sheetSequenceNo)){
      emitter(state.setMaxSequenceNo( data :((model.sheetSequenceNo ??0)  + 1)));

    }else if((state.mMaxSequenceName??0)< (model.mMaxSequenceName)){
      emitter(state.setMaxSequenceName( data :((model.mMaxSequenceName ??0)  + 1)));
    }

    if(model.isSynced==1){
      emitter(state.setIsAlreadySubmitted( data : true));
    }

    if(model.isSynced==0){
      emitter(state.setIsCompleteSubmitted( data : false));
    }
  }
}else{
  emitter(state.setIsCompleteSubmitted( data : false));
}
      // Get total disk space in bytes
    double totalSpace = await DiskSpace.getTotalDiskSpace ?? 0;

    // Get free disk space in bytes
    double freeSpace = await DiskSpace.getFreeDiskSpace ?? 0;

    // Convert to GB for better readability
    double totalGB = totalSpace / (1024);
    double freeGB = freeSpace / (1024);


    emitter(state.updateUiState(uiState: UploadUiLoaded(controller: controller,
        freeSpace: freeGB,
        diskSpace: totalGB)));
  }catch(e){
      AppLogger.log(e.toString());
    }


if(data.isEmpty){
  if (connectivityResult != ConnectivityResult.none) {
    String baseUrl =
        SessionManager.instance.appConfigurationModel?.apiRootUrl ??
            MtConstants.baseUrl;
    String url = sprintf(
        "${baseUrl}product/getLMSTestDetails?TestCode=%1\$s", [state.data.testCode]);

    final data = await repository.getServiceData(url: url);
 if(data){
   add(KTAnswerUploadLoadDataEvent(answerUpload:answerUpload ));

 }else{
   answerUpload.add(AnswerUploadOkDialogEvent(message: "Subjective paper details not available." ,  title:":Network" ));
 }
  }else{
    answerUpload.add(AnswerUploadOkDialogEvent(message: "Internet connection unavailable." ,  title:":Network" ));
  }
}else{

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
  emitter(state.updateUiState(uiState: UploadUiLoaded(controller: controller,   freeSpace: 0,
      diskSpace: 0)));

  _settingForAlreadyUploadStarts(emitter: emitter);
  _sendTestAttemptStatusToServer();


}}

  Future<void> _settingForAlreadyUploadStarts( {required Emitter<KTAnswerUploadState> emitter}) async{

if(state.isAlreadySubmitted==true){
  emitter(state.setCancelContainer(data: false));
  emitter(state.setCameraContainer(data: false));
if(state.isCompleteSubmitted==true){
  emitter(state.setAlreadyUploadContainerText(data: "You have already submitted the paper. Please click on \'View Solution\' to see corrected papers."));
}else{
  emitter(state.setAlreadyUploadContainerText(data: "You have already submitted the paper. Please click on \'Resume Upload\' to complete submission."));
}

  emitter(state.setSubmitContainerText(data: "Resume Upload"));

}

  }

  Future<void> _sendTestAttemptStatusToServer()async{
    if (connectivityResult != ConnectivityResult.none) {
      String validityType=pref.courseValidityFilter??"D";
      if(validityType.equalsIgnoreCase("v")){
         var data = await repository.sendVideoAccessCountDetails(courseCode: SessionManager.instance.selectedProduct.productCode??"", isAv: false, userCode: SessionManager.instance.userModel.userCode??"");

         int testViewCount =pref.userTestCount??0 ;

         if(testViewCount>0){
           testViewCount+=1;
           pref.userTestCount=testViewCount;

         }
      }
    }

    }
  Future<void>_addImageTap({
    required AnswerUploadBloc answerUpload , 
    required Emitter<KTAnswerUploadState> emitter })async{


    final ImagePicker picker = ImagePicker();
    final XFile? photo =
    await picker.pickImage(source: ImageSource.camera);
     var compressImage ;

    if (photo != null) {
      compressImage =  await compressFile(file: photo);

      SubjectiveTestSummaryModel model = SubjectiveTestSummaryModel();
      model.studentUserCode = SessionManager.instance.userModel.userCode;
      String strBatchCode = "0";
      String strCenterCode = "0";

      try {
        strBatchCode = SessionManager.instance.listBatchModel
            .elementAtOrNull(0)
            ?.batchCode ?? "";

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

      SubjectiveAnswerSheetModel answerSheetModel = SubjectiveAnswerSheetModel();
      answerSheetModel.subjPaperCorrectionSummaryId = summaryId;
      answerSheetModel.testTypeCode = state.data.testTypeCode;
      answerSheetModel.testCode = state.data.testCode;

       /* emitter(state.setMaxSequenceNo( data :((state.mMaxSequenceNo ??0)  + 1)));
        emitter(state.setMaxSequenceName( data :((state.mMaxSequenceName ??0)  + 1)));*/

      answerSheetModel.sheetSequenceNo = state.mMaxSequenceNo;
      answerSheetModel.sheetSequenceName = state.mMaxSequenceName;
      answerSheetModel.answerSheetImagePath = compressImage;
      answerSheetModel.answerSheetImageName = 'Sheet_${state.mMaxSequenceName}';
      answerSheetModel.createdOn =
          DateFormat("yyyy-MM-dd HH:mm").format(DateTime.now());
      answerSheetModel.createdBy = SessionManager.instance.userModel.userCode;

      var id = await repository.manipulateIndSubjectiveAnswerSheetPaper(
          model: answerSheetModel);
      if (id != -1) {
        answerSheetModel.answerSheetId = id.toString();
      }
      answerSheetModelList.add(answerSheetModel);
      } catch (e) {
        AppLogger.log(e.toString());
      }
     emitter(state.setImageData(data: answerSheetModelList));

    }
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

  Future<void> _settingTap({required AnswerUploadBloc answerUpload})async{
    final subjectTestList = await repository.getSubjectiveTestDeleteSummaryDetails();
    if(subjectTestList.isNotEmpty){
      for(var subjectTest in subjectTestList){
        double totalFileSize=0;


        var answerSheetList= await repository.getSubjectivePaperImageDetails(
            testTypeCode: subjectTest.testTypeCode ?? "" ,
            summaryID: subjectTest.subjPaperCorrectionSummaryId??""
        );
        subjectTest.answersheetList=answerSheetList;
        for( var answerModel in  answerSheetList){
          if(answerModel.answerSheetImagePath!=null){
            File f=File(answerModel.answerSheetImagePath??"");

            if(f.existsSync()){
              totalFileSize+=f.lengthSync();

            }
          }
        }
        if(totalFileSize==0){
          subjectTest.size='-';
        }else{
          subjectTest.size=Utils.formatFileSize(totalFileSize);

        }
      }
    }
    if(subjectTestList.isNotEmpty){
      answerUpload.add(AnswerUploadClearMemoryDialogEvent(answerSheetList:subjectTestList));
    }else{
      answerUpload.add(AnswerUploadSnackEvent(message: 'No Test found for deletion.'));
    }


  }
  Future<void> checkMemory({required Emitter<KTAnswerUploadState> emitter}) async {
    emitter(state.updateUiState(uiState:
    UploadUiLoading()
    ));

    final data = await repository.getSubjectiveTest(testCode: state.data.testCode);


  }

}

String loadData(String data, bool screenTypeMobile, String delimiter) {
  final StringBuffer str = StringBuffer();
  str.write('<!DOCTYPE html>');
  str.write('<html>');
  str.write('<head>');
  str.write('<meta charset="UTF-8">');
  if (screenTypeMobile) {
    str.write(
        '<link rel="stylesheet" href="packages/your_app/assets/mt_template.css">');
  } else {
    str.write(
        '<link rel="stylesheet" href="packages/your_app/assets/mt_template_tablet.css">');
  }
  str.write(
      '<link rel="stylesheet" href="packages/your_app/assets/style.css">');
  if (data.toLowerCase().contains("akrutidevnatraj") ||
      data.toLowerCase().contains("akruti_marathi")) {
    str.write('<style>');
    str.write(
        '@font-face {font-family: "Akruti"; src: "packages/your_app/assets/fonts/AakritiRegular.ttf";}');
    str.write(
        '@font-face {font-family: "Akruti_Marathi"; src: "packages/your_app/assets/fonts/AKRUTI_L.ttf";}');
    str.write(
        '@font-face {font-family: "akrutidevnatraj"; src: "packages/your_app/assets/fonts/akrutidevnatrajnormal.ttf";}');
    // Assuming applySymbolFont() returns a String with CSS styles
    str.write(applySymbolFont());
    str.write('p { margin: 0 0 10px; }');
    str.write(
        '#questionTemplateQuestion > table > tbody > tr:first-child > td:first-child { min-width: 30px; }');
    str.write(
        '#questionTemplateQuestion > table > tbody > tr > td:last-child { min-width: 15px; text-align: left !important; }');
    str.write('</style>');
  }
  if (data.contains(delimiter)) {
    str.write(getMathJaxData(
        delimiter)); // Assuming getMathJaxData() returns a String
  }
  str.write(
      '<script src="packages/your_app/assets/appjs/jquery-2.2.0.min.js"></script>');
  str.write('</head>');
  str.write('<body>');
  str.write(data);
  str.write('</body></html>');
  return str.toString();
}

String applySymbolFont() {
  final strReturn = StringBuffer();
  // No need for API level check in Flutter, fonts are loaded from assets
  strReturn.write(
      '@font-face {font-family: "symbol"; src: "packages/your_app/assets/fonts/symbol.ttf";}');
  strReturn.write(
      '@font-face {font-family: "Renfrew"; src: "packages/your_app/assets/fonts/RENFREWN.ttf";}');
  strReturn.write(
      '@font-face {font-family: "Rupee Foradian"; src: "packages/your_app/assets/fonts/Rupee_Foradian_0.ttf";}');
  return strReturn.toString();
}

String getMathJaxData(String delimeter) {
  final StringBuffer str = StringBuffer();
  str.write(
      '<script type="text/x-mathjax-config">MathJax.Hub.Config({\n  tex2jax: {inlineMath: [["$delimeter","$delimeter"], ["\\\\(","\\\\)"]]},  webFont: "STIX-Web",  imageFont: null,  MathMenu: { showRenderer: false },  showMathMenu: false});</script>');
  str.write(
      '<script type="text/javascript" src="packages/your_app/assets/MathJax/MathJax.js?config=TeX-AMS_HTML-full"></script>');
  return str.toString();
}
