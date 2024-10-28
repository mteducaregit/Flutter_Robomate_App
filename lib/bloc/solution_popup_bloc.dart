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
import '../helpers/db_helper/test_db_helper.dart';
import '../klt/core/types/question_type.dart';
import '../klt/features/dynamic_welcome/bloc/dynamic_welcome_bloc.dart';
import '../klt/features/dynamic_welcome/model/dynamic_welcome_model.dart';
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

  List<TestTileModel>? arrTestList ;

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
      AppMessage.errorMessage(e.toString());
      rethrow;
    }
  }

 refresh(List<TestTileModel>? testList)
 {
   arrTestList=testList;
 }

  Future<void>  handleViewSolution(TestTileModel? testTile)
   async{
     if(testTile?.testCategoryCode?.isNotEmpty==true && ! (testTile?.testCategoryCode?.equalsIgnoreCase("4")==true)  &&(testTile?.lastAttemptNumber!=0)==true)
     {
        await checkSubjectiveStartAndEndTestTime(testTile,true);
     }
     else
     {
if(!(testTile?.testCategoryCode?.equalsIgnoreCase("4")==true) && testTile?.lastAttemptNumber==0)
  {
    AppMessage.errorMessage("Hi, you have not attempted the Test. Please attempt the test and then view the solution.");
  }
else
  {

    var isView=  await getIsReportSolutionView(onlineStudentAssignmentID:testTile?.onlineStudentAssignmentID??0,reportType:"viewsolution");
if(isView) {
  if (testTile?.isShowQuestionInSinglePage == true) {
    if (testTile?.isDownloadQuestions == true) {
      await callFirstLastAttemptForOMR(testTile);
    }
    else {
      await downloadQuestionsForOMR(testTile);
    }
  }
  else {
    await openSolutionScreen(testTile, true, "");
  }
}
else
  {
    await setIsReportSolutionViewFromService(testTile,"ViewSolution");
  }
  }
     }
  }


 Future<void> checkSubjectiveStartAndEndTestTime(TestTileModel? testTile,bool? isViewSolution) async{
if(connectivityResult!=ConnectivityResult.none)
  {
    showLoader(context);
    await checkTestDatesToCurrentDate(testTile,isViewSolution);
  }
else
  {
    AppMessage.errorMessage("Internet connection unavailable.");
  }

  }

   Future<bool> getIsReportSolutionView({required int onlineStudentAssignmentID, required String reportType})  async{

     return await TestDBHelper.getIsReportSolutionView(onlineStudentAssignmentID:onlineStudentAssignmentID,reportType:reportType);

  }



 Future< void> callFirstLastAttemptForOMR(TestTileModel? testTile) async{
if(connectivityResult!=ConnectivityResult.none)
  {
    onSignInRequest().then((value) async{
      if(value)
        {
          await _testRepository.getAttemptedTestData(userCode: SessionManager.instance.userModel.userCode,onlineAssignmentID:testTile?.onlineStudentAssignmentID.toString() ,isFirst: true,isLast: true,isSolution: 1).then((value) async{
      if (value.statusCode == 200) {
        pref.testAttemptAPICalled =false;
        pref.isSolution=0;
        await setAnyExistingData(data: value.data,deviceCode: pref.deviceCode??'',isShowQuestionInSinglePage:false ).then(
                (value) async{
          await openSolutionScreen(testTile,true,"");
        });
      }});

        }
    });
  }
else
  {
   await  openSolutionScreen(testTile,true,"");
  }

  }

  Future<void> downloadQuestionsForOMR(TestTileModel? testTile)  async{
    if(connectivityResult!=ConnectivityResult.none)
    {
      onSignInRequest().then((value) async{
        if(value)
        {
          await _testRepository.getDynamicTestQuestionDetails(testCode: testTile?.testCode??"").then((value) async{
            if (value.statusCode == 200) {
             await  setUserTestQuestionData(data: value.data[0] ,testCode:testTile?.testCode??"" ,onlineStudentAssignmentID: testTile?.onlineStudentAssignmentID,isQuestionRandom: testTile?.isRandom);

             await updateIsDownloadQuestionState(testTile?.onlineStudentAssignmentID);

             await onSignInRequest().then((value) async{
               if(value)
               {

                 await _testRepository.getAttemptedTestData(userCode: SessionManager.instance.userModel.userCode,onlineAssignmentID:testTile?.onlineStudentAssignmentID.toString() ,isFirst: true,isLast: true,isSolution: 1).then((value) async{
                   if (value.statusCode == 200) {
                     pref.testAttemptAPICalled =false;
                     pref.isSolution=0;
                     await setAnyExistingData(data: value.data,deviceCode: pref.deviceCode??'',isShowQuestionInSinglePage:false ).then(
                             (value) async{
                           await openSolutionScreen(testTile,true,"");
                         });
                   }});

               }
             });

            }});

        }
      });


    } else
      {
        await  openSolutionScreen(testTile,true,"");
      }

  }

   Future<void>updateIsDownloadQuestionState(int? onlineStudentAssignmentID) async{
    await TestDBHelper.updateIsDownloadQuestionState(onlineStudentAssignmentID);
  }


   Future<String> setAnyExistingData({ required Map<String,dynamic> data, required String deviceCode, required bool isShowQuestionInSinglePage})
   async {
     return  await TestDBHelper.setAnyExistingData(data:data,deviceCode:deviceCode,isShowQuestionInSinglePage:isShowQuestionInSinglePage);
   }


  Future<String> setUserTestQuestionData({ required Map<String,dynamic> data ,String? testCode,int? onlineStudentAssignmentID,bool? isQuestionRandom }) async {
List<QuestionModel> questionList=[];
List<QuestionImageModel> questionImageList=[];
 String pdfUrl="";
 try{
   if(data.containsKey("TestPaperURL")) {
     pdfUrl = data["TestPaperURL"];
   }
   String key="qadd";

   if(data.containsKey(key))
   {
     List<Map<String,dynamic>>  qaddData=data["qadd"];

     for( var json in qaddData)
     {
       QuestionModel questionModel =QuestionModel();

       if(json.containsKey("QuestionCode"))
       {
         questionModel.questionCode= json["QuestionCode"] ;
       }

       if(json.containsKey("HasOptionalQuestions"))
       {
         questionModel.hasOptionalQuestion=json.containsKey("HasOptionalQuestions")==true? 1:0;
       }
       if(json.containsKey("MaxAnswerallow"))
       {
         questionModel.maxAnswers= json["MaxAnswerallow"] ;
       }
       if(json.containsKey("QuestionID"))
       {
         questionModel.questionId= json["QuestionID"] ;
       }

       if(json.containsKey("PaperQuestionID"))
       {
         questionModel.paperQuestionId= json["PaperQuestionID"] ;
       }

       if(json.containsKey("IncorrectMark"))
       {
         questionModel.wrongAns= json["IncorrectMark"] ;
       }
       if(json.containsKey("CorrectMark"))
       {
         questionModel.rightAns= json["CorrectMark"] ;
       }

       if(json.containsKey("QuestionTypeCode"))
       {
         questionModel.questionType= json["QuestionTypeCode"] ;
       }

       if (json.containsKey('Options')) {
         var objQuestionOption = json['Options'];
         try {
           if (objQuestionOption.containsKey('OptionItems')) {
             var arrQuestionOption = objQuestionOption['OptionItems'];
             for (int j = 0; j < arrQuestionOption.length; j++) {
               var objOption = arrQuestionOption[j];
               int id = int.parse(objOption['Id'].toString());
               switch (id) {
                 case 1:
                   if (objOption.containsKey('Value')) {
                     questionModel.option1 = objOption['Value'];
                   }
                   break;
                 case 2:
                   if (objOption.containsKey('Value')) {
                     questionModel.option2 = objOption['Value'];
                   }
                   break;
                 case 3:
                   if (objOption.containsKey('Value')) {
                     questionModel.option3 = objOption['Value'];
                   }
                   break;
                 case 4:
                   if (objOption.containsKey('Value')) {
                     questionModel.option4 = objOption['Value'];
                   }
                   break;
                 case 5:
                   if (objOption.containsKey('Value')) {
                     questionModel.option5 = objOption['Value'];
                   }
                   break;
                 case 6:
                   if (objOption.containsKey('Value')) {
                     questionModel.option6 = objOption['Value'];
                   }
                   break;
               }
             }
           }
         } catch (e) {
           print(e.toString());
         }
       }

       if (json.containsKey('SkipMark')) {
         questionModel.skipMarks = json['SkipMark'];
       }
       if (json.containsKey('QuestionText')) {
         questionModel.questionText = json['QuestionText'];
       }
       if (json.containsKey('Explanation')) {
         questionModel.explanation = json['Explanation'];
       }
       if (json.containsKey('IsAVSolution')) {
         questionModel.isAVSolnViewed = json['IsAVSolution'] ;
       }
       if (json.containsKey('IsTextSolution')) {
         questionModel.isTextualExpl = json['IsTextSolution'] ;
       }
       if (json.containsKey('Answer')) {
         if (questionModel.questionType == "QTY003") {
           String answer = json['Answer'];
           if (answer.isNotEmpty) {
             String sortedAnswer = generateSortedAnswer(answer);
             questionModel.answerText = sortedAnswer;
           }
         } else {
           questionModel.answerText = json['Answer'];
         }
       }
       if (json.containsKey('ProductContentCodeAV')) {
         questionModel.productContentCodeAV = json['ProductContentCodeAV'];
       }
       if (json.containsKey('ProductContentCodeTAT')) {
         questionModel.productContentCodeTAT = json['ProductContentCodeTAT'];
       }
       if (json.containsKey('StartTime')) {
         questionModel.startTime = json['StartTime'];
       }
       if (json.containsKey('EndTime')) {
         questionModel.endTime = json['EndTime'];
       }
       if (json.containsKey('ParagraphText')) {
         questionModel.paragraphText = json['ParagraphText'];
       }
       if (json.containsKey('ParagraphCode')) {
         questionModel.paragraphCode = json['ParagraphCode'];
       } else {
         questionModel.paragraphCode = '';
       }
       if (json.containsKey('Direction')) {
         questionModel.instructions = json['Direction'];
       }
       if (json.containsKey('ColumnA')) {
         questionModel.matchA = json['ColumnA'];
       }
       if (json.containsKey('ColumnB')) {
         questionModel.matchB = json['ColumnB'];
       }
       if (json.containsKey('MatchB')) {
         questionModel.matchB = json['MatchB'];
       }
       if (json.containsKey('ColumnC')) {
         questionModel.matchC = json['ColumnC'];
       }
       if (json.containsKey('PaperSectionID')) {
         questionModel.sectionId = json['PaperSectionID'];
       }
       if (json.containsKey('SectionName')) {
         questionModel.sectionName = json['SectionName'];
       }
       if (json.containsKey('SectionSequence')) {
         questionModel.sectionSequence = json['SectionSequence'];
       }
       if (json.containsKey('QuestionNo')) {
         questionModel.questionNo = json['QuestionNo'];
       }
       if (json.containsKey('PaperID')) {
         questionModel.paperId = json['PaperID'];
       }
       if (json.containsKey('IsIntegerType')) {
         questionModel.isFIBInteger = json['IsIntegerType'] ;
       }
       if (json.containsKey('OptionCount')) {
         questionModel.optionCount = json['OptionCount'];
       }
       if (json.containsKey('ColumnACount')) {
         questionModel.columnACount = json['ColumnACount'];
       }
       if (json.containsKey('ColumnBCount')) {
         questionModel.columnBCount = json['ColumnBCount'];
       }
       if (json.containsKey('ColumnCCount')) {
         questionModel.columnCCount = json['ColumnCCount'];
       }

       questionList.add(questionModel);
     }

   }


   for (var updObjQuestion in data["qupd"] ?? []) {
     QuestionModel question = QuestionModel();
     question.questionCode = updObjQuestion["QuestionCode"];
     question.hasOptionalQuestion =
         question.wrongAns = updObjQuestion["IncorrectMark"];
     question.rightAns = updObjQuestion["CorrectMark"];
     question.questionType = updObjQuestion["QuestionTypeCode"];
     var questionOption = updObjQuestion["Options"];

     for (var objOption in questionOption["OptionItems"]) {
       try {
         int? id = int.tryParse(objOption["Id"]);
         switch (id) {
           case 1:
             question.option1 = objOption["Value"];
             break;
           case 2:
             question.option2 = objOption["Value"];
             break;
           case 3:
             question.option3 = objOption["Value"];
             break;
           case 4:
             question.option4 = objOption["Value"];
             break;
           case 5:
             question.option5 = objOption["Value"];
             break;
           case 6:
             question.option6 = objOption["Value"];
             break;
         }
       } catch (e) {}
     }

     question.skipMarks = updObjQuestion["SkipMark"];
     question.questionText = updObjQuestion["QuestionText"];
     question.explanation = updObjQuestion["Explanation"];
     question.isAVExpl =
     updObjQuestion["IsAVSolution"] == true ? true : false;
     question.isTextualExpl =
     updObjQuestion["IsTextSolution"] == true ? true : false;

     question.answerText = updObjQuestion["Answer"];

     question.productContentCodeAV = updObjQuestion["ProductContentCodeAV"];
     question.productContentCodeTAT =
     updObjQuestion["ProductContentCodeTAT"];
     question.startTime = updObjQuestion["StartTime"];
     question.endTime = updObjQuestion["EndTime"];
     question.paragraphText = updObjQuestion["ParagraphText"];
     question.paragraphCode = updObjQuestion["ParagraphCode"] ?? "";
     question.instructions = updObjQuestion["Direction"];
     question.matchA = updObjQuestion["ColumnA"];
     question.matchB = updObjQuestion["ColumnB"];
     //added for handling question image issue for column B ,Because of bse 64 image containes comma.
     question.matchB = updObjQuestion["MatchB"];

     question.matchC = updObjQuestion["ColumnC"];
     question.sectionId = int.tryParse(updObjQuestion["PaperSectionID"]);
     question.sectionName = updObjQuestion["SectionName"];
     question.sectionSequence = updObjQuestion["SectionSequence"];
     question.questionNo = int.tryParse(updObjQuestion["QuestionNo"]);
     question.paperId = int.tryParse(updObjQuestion["PaperID"]);
     question.isFIBInteger =
     updObjQuestion["IsIntegerType"] == true ? true : false;
     questionList.add(question);
   }

   for( var questionCode in data["qdel"] ?? [])
   {
     await  deleteQuestionDetails(questionCode);

   }

   for (var imgAdd in data["qimgadd"] ?? []) {
     String? questionCode;
     questionCode = imgAdd["QuestionCode"];
     for (var addImageObj in imgAdd["ImageList"]) {
       QuestionImageModel questionImage = QuestionImageModel();
       questionImage.questionCode = addImageObj["ImageName"];
       if (addImageObj["DataUri"].toString().contains("base64")) {
         questionImage.imageName = addImageObj["DataUri"];
       }
       questionImageList.add(questionImage);
     }
   }

   for (var imgUpd in data["qimgupd"] ?? []) {
     String? questionCode;
     questionCode = imgUpd["QuestionCode"];
     for (var updImageObj in imgUpd["ImageList"]) {
       QuestionImageModel questionImage = QuestionImageModel();
       questionImage.questionCode = updImageObj["ImageName"];
       if (updImageObj["DataUri"].toString().contains("base64")) {
         questionImage.imageName = updImageObj["DataUri"];
       }
       questionImageList.add(questionImage);
     }
   }

 }catch(e)
    {

    }


    if(questionList.length>0)
      {
 await TestDBHelper.manipulateDynamicTestQuestionData(questionList,testCode??"", onlineStudentAssignmentID??-1, pdfUrl,isQuestionRandom??false);
      }

    if(questionImageList.length>0)
      {
        await TestDBHelper.manipulateQuestionImageDataRoboAssess(questionImageList);
      }

     return pdfUrl ;
 }

Future<void>  deleteQuestionDetails(String questionCode)
   async{
    await TestDBHelper.deleteQuestionDetails(questionCode);

  }
  Future< void> openSolutionScreen(TestTileModel? testTile,bool isView, String viewMessage) async{

if(isView)
  {
    if(testTile?.testCategoryCode?.equalsIgnoreCase("4")==true)
      {
        String startedDeviceID=  await TestDBHelper.getCompletedTestAssignmentPaperID(testTile?.lastAttemptNumber,testTile?.onlineStudentAssignmentID);

        bool isSolutionAvailable = false;

         if(startedDeviceID.isNotEmpty==true)
           {
             isSolutionAvailable= await   TestDBHelper.checkIfSolutionAvailableOrNot(startedDeviceID);
           }


          if(!isSolutionAvailable)
            {
              if(connectivityResult!=ConnectivityResult.none) {
             await  dynamicTestQuestionDetails(testTile);
              }
            }
          else
            {
              await goToSolutionScreen(testTile, startedDeviceID);
            }
      }
    else
      {
        String subjectivePaperSolutionData= await TestDBHelper.getSubjectiveSolutionData(testTile?.onlineStudentAssignmentPaperId??"");

    if(subjectivePaperSolutionData.isEmpty==true)
      {
 await _testRepository.getDynamicSubjectiveTestSolutionHtml(testTile?.testCode).then((value)async{
   Map<String,dynamic> content=value.data;
   
   if(content.containsKey("SubjectiveSolutionHtml"))
     {
       String data=content["SubjectiveSolutionHtml"];
       
       await  TestDBHelper.insertSubjectiveSolutionData(data,testTile?.onlineStudentAssignmentPaperId);

       await createAndShowHtmlPaper(data,testTile?.testName);
       
     }
 });
      }else {
          await  createAndShowHtmlPaper(subjectivePaperSolutionData,testTile?.testName);
        }
      }
  } else
   {
if(viewMessage.isNotEmpty==true)
  {
   AppMessage.errorMessage("Solution not activated") ;
  }else
    {
      AppMessage.errorMessage(viewMessage) ;
    }
   }
  }
   Future<void>createAndShowHtmlPaper(String data, String? testName)
   async{
    bool isScreenTypeMobile=context?.deviceType()==ScreenType.mobile;

   String delimeter="\$#";

   var htmlData=  await loadData(data,isScreenTypeMobile,delimeter);

    /*   HTMLDatas.createTestHtmlFile(htmlData,"test.html");

    final directory = await getExternalStorageDirectory();
    final url = 'file:///${directory?.path}/TEST/test.html';*/
    await goToWebView(htmlData,testName??"");

  }


   dynamicTestQuestionDetails(TestTileModel? testTile)
   async{
     onSignInRequest().then((value) async{
       if(value)
       {
         await _testRepository.getDynamicTestQuestionDetails(testCode: testTile?.testCode??"").then((value) async{
           if (value.statusCode == 200) {
             await  setUserTestQuestionData(data: value.data[0] ,testCode:testTile?.testCode??"" ,onlineStudentAssignmentID: testTile?.onlineStudentAssignmentID,isQuestionRandom: testTile?.isRandom);

             await updateIsDownloadQuestionState(testTile?.onlineStudentAssignmentID);

             await dynamicExistingFirstLastData(testTile);





           }});

       }
     });
   }


  dynamicExistingFirstLastData(TestTileModel? testTile)
   async{
     await _testRepository.getAttemptedTestData(userCode: SessionManager.instance.userModel.userCode,onlineAssignmentID:testTile?.onlineStudentAssignmentID.toString() ,isFirst: true,isLast: true,isSolution: 1).then((value) async{
       if (value.statusCode == 200) {
         pref.testAttemptAPICalled =false;
         pref.isSolution=0;
         await setAnyExistingData(data: value.data,deviceCode: pref.deviceCode??'',isShowQuestionInSinglePage:false ).then(
                 (value) async{

                   String startedDeviceID=  await TestDBHelper.getCompletedTestAssignmentPaperID(testTile?.lastAttemptNumber,testTile?.onlineStudentAssignmentID);

                   if(startedDeviceID.isNotEmpty==true)
                     {
                       AppMessage.errorMessage("Solution not activated.");
                     }
                   else
                     {
                        await goToSolutionScreen(testTile,startedDeviceID);
                     }
             });


       }});
  }
String generateSortedAnswer(String answer) {
  List<String> digits = answer.split(',');
  for (int i = 0; i < digits.length; i++) {
    List<String> list = digits[i].split(':');
    list.sort((a, b) => int.parse(a).compareTo(int.parse(b)));
    digits[i] = list.join(':').trim();
  }
  return digits.join(',');
}

  Future<void> viewReportSolutionScreen(TestTileModel? testTile,String reportType) async {
    if (testTile?.testCategoryCode?.isNotEmpty == true &&
        !(testTile?.testCategoryCode?.equalsIgnoreCase("4") == true) &&
        (testTile?.lastAttemptNumber != 0) == true) {
      AppMessage.errorMessage("View is not available.");
    }
    else {
      if (!(testTile?.testCategoryCode?.equalsIgnoreCase("4") == true) &&
          testTile?.lastAttemptNumber == 0) {
        AppMessage.errorMessage(
            "Hi, you have not attempted the Test. Please attempt the test and then view the report.");
      }
      else {
        var isView=  await getIsReportSolutionView(onlineStudentAssignmentID:testTile?.onlineStudentAssignmentID??0,reportType:"viewsolution");
        if(isView) {
          setReportsSerivceCall(testTile,reportType,true,"");
        }
        else
          {
            await setIsReportSolutionViewFromService(testTile,reportType);

          }
      }
    }
  }

  setReportsSerivceCall(TestTileModel? testTile,String reportType,bool isView,String viewMessage)
 async {
     if(isView) {
       await _testRepository.getDynamicTestReport(
           userID: SessionManager.instance.userModel.userCode,
           testID: testTile?.testID,
           onlineAssignmentTestID: testTile?.onlineAssignedTestId,
           onlineAssignmentStudentID: testTile?.onlineStudentAssignmentID
               .toString(),
           reportType: reportType).then((value){
           Map<String,dynamic>   content=value.data;
           
           if(content.containsKey("Success"))
             {
               String url=content["Success"];

                if(reportType.equalsIgnoreCase("download"))
                  {

                  } else if(reportType.equalsIgnoreCase("email"))
                    {
                      AppMessage.errorMessage(url);
                    }
                 else
                   {
                     goToWebView(url,testTile?.testName??"");
                   }

             }
           
       });
     }
     else
       {
          if(viewMessage.isNotEmpty) {
            AppMessage.errorMessage(viewMessage);
          }else
            {
              AppMessage.errorMessage("Report not activated.");

            }
       }
  }

 
  Future<void> setIsReportSolutionViewFromService(TestTileModel? testTile, String  reportType)  async{
    if(connectivityResult!=ConnectivityResult.none)
    {
      await _testRepository.getDynamicTestInfo().then((value)async {
         try{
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
        }
        else if (reportType.equalsIgnoreCase("viewdiagnostic")) {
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
              }
              else {
                await downloadQuestionsForOMR(testTile);
              }
            }
            else {
              if (viewMessage.isNotEmpty == true) {
                AppMessage.errorMessage(viewMessage);
              } else {
                AppMessage.errorMessage("Solution not activated.");
              }
            }
          }
          else {
            await openSolutionScreen(testTile, isView, viewMessage);
          }
        }
        else {
          await setReportsSerivceCall(
              testTile, reportType, isView, viewMessage);
        }
      }catch(e)
      {}
      });

    }

  }


   Future<void>updateReportSolutionViewStatus(TestTileModel? testTile)
   async{
     await TestDBHelper.updateReportSolutionViewStatus(testTile);
  }

  Future checkTestDatesToCurrentDate(TestTileModel? testTile,bool? isViewSolution) async {
    try {
      await _authRepository.getConfigurations().then((response) async{
        AppConfigurationResponse appConfigurationResponse = AppConfigurationResponse.fromJson(response.data);
        final config = appConfigurationResponse.config;

     if(config?.today!=null)
  {

     try {
       DateFormat format1 = DateFormat("yyyy-MM-dd HH:mm:ss");

       DateTime? currentDate = format1.tryParse(config!.today.toString());
       DateTime? startDate = formatYYYMMDDTHH.tryParse(testTile!.testAssignStartDate.toString());
       DateTime? endDate = formatYYYMMDDTHH.tryParse(testTile.testAssignSEndDate.toString());
       DateFormat formatMMMyyy = DateFormat("dd MMM yyyy HH:mm:ss");


       if(isViewSolution==true)
  {
    if( currentDate!.isBefore(endDate!))
        {
     // todo: openSolutionScreen
      await openSolutionScreen(testTile, true, "");

    }
    else
      {
        hideLoader(context);
         AppMessage.errorMessage("Solution not activated.");
      }
  }
else
  {
    if(currentDate!.isAfter(endDate!))
      {
        hideLoader(context);
        AppMessage.errorMessage(sprintf("This test has expired on %1\$s. Now, this test cannot be taken.",[formatMMMyyy.format(endDate)]));

      }else if(currentDate.isBefore(startDate!))
        {
          hideLoader(context);
          AppMessage.errorMessage(sprintf("Your test will start from %1\$s. Please come back.",[formatMMMyyy.format(endDate)]));
        }else
          {
             if(Utils.isDeviceDateDiffer(DateTime.now(),currentDate)) {
               hideLoader(context);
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
                 if(testTile?.isShowQuestionInSinglePage==true)
                   {
                   await   getDynamicTestOMRQuestionDetails(testTile);

                   }else
                     {
                       // todo:subjectivePaperCall
                      await   subjectivePaperCall(testTile);
                     }
               }
          }
  }


     }catch(e)
        {
          hideLoader(context);
AppLogger.log(e.toString());
        }
  }

      });
    } catch (e) {
      hideLoader(context);
      rethrow;
    }
  }
Future<void> subjectivePaperCall(TestTileModel? testTile)
async{
String subjectivePaperData=  await TestDBHelper.getSubjectivePaperData(testTile?.onlineStudentAssignmentPaperId);
  if(subjectivePaperData.isEmpty)
    {
      if(connectivityResult!=ConnectivityResult.none){
        await _testRepository.getDynamicSubjectiveTestHtml(testTile?.testCode).then((value)async{
          Map<String,dynamic> content=value.data;
try {
  if (content.containsKey("SubjectiveTestHtml")) {
    String data = content["SubjectiveTestHtml"];
    await TestDBHelper.insertSubjectivePaperData(
        data, testTile?.onlineStudentAssignmentPaperId);
    await createAndShowHtmlPaper(data, testTile?.testName);
  }
}catch(e) { }

        });
      }else
        {
          AppMessage.errorMessage("Internet connection unavailable.");

        }
    }else
      {
        await createAndShowHtmlPaper(subjectivePaperData,testTile?.testName);

      }

}


   Future<void>getDynamicTestOMRQuestionDetails(TestTileModel? testTile)
  async{
     await _testRepository.getDynamicTestOMRQuestionDetails(testTile?.testCode??"").then((value) async{
       String strURL=  await  setUserTestQuestionData(data: value.data[0] ,testCode:testTile?.testCode??"",onlineStudentAssignmentID: testTile?.onlineStudentAssignmentID,isQuestionRandom: testTile?.isRandom );

       File pdfFile =   await getPdfFile(SessionManager.instance.userModel.userCode??"",  testTile?.onlineStudentAssignmentID??-1);

       bool isPdfDownloaded = await TestDBHelper.getIsDownloadOmrPdf(testTile?.onlineStudentAssignmentID);

       if(!(pdfFile.exists()==true))
       {
         isPdfDownloaded=false;
       }
   if(!(isPdfDownloaded))
     {
       final directory = await getExternalStorageDirectory();
       final destFile = '${directory?.path}/${SessionManager.instance.userModel.userCode}/${testTile?.onlineStudentAssignmentID}.pdf';

       await getPdfFile(SessionManager.instance.userModel.userCode??"",  testTile?.onlineStudentAssignmentID??-1);

       String msg= await Utils.downloadFileWithAuth(strURL," ${testTile?.onlineStudentAssignmentID??-1}.pdf",destFile??"","");

       if(!(msg.equalsIgnoreCase("fail")))
         {
            await  TestDBHelper.updateIsDownloadOmrPdf(testTile?.onlineStudentAssignmentID);
         }

       goToOMRTestScreen(testTile);

     }

     });
  }

  Future<File> getPdfFile(String userCode, int assignmentID) async {
    final directory = await getExternalStorageDirectory();
    final path = '${directory?.path}/$userCode/$assignmentID/$assignmentID.pdf';
    final pdfFile = File(path);
    return pdfFile;
  }

  Future<String> loadData(String datas, bool screenTypeMobile, String delimiter) async{
   var  rData= datas.replaceAll("\$\$", "\$#");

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
    str.write(
        '<link rel="stylesheet" href="assets/style.css">');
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
    } else if(Platform.isIOS) {
      return "file:///flutter_assets/assets/";
    }else
    {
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

   Future<void> submitFinishedTest(TestTileModel? testTile,bool isLaunchTestWelcomeScreen) async{
     bool isForceFulSubmit = false;
      try {
        if (formatYYYMMDDTHH.parse(testTile?.testAssignSEndDate ?? "").isBefore(
            DateTime.now())) {
          if (testTile?.testStatus != null) {
            if (testTile?.testStatus?.isNotEmpty == true &&
                testTile?.testStatus?.equalsIgnoreCase("started") == true) {
              isForceFulSubmit = true;
            }
          }
        }
        else {
          if (((testTile?.noOfAttempts ?? 0) > 0 == true) &&
              (testTile?.noOfAttempts ==
                  (testTile?.lastAttemptNumber == true))) {
            if (testTile?.testStatus != null) {
              if (testTile?.testStatus?.isNotEmpty == true &&
                  testTile?.testStatus?.equalsIgnoreCase("started") == true) {
                isForceFulSubmit = true;
              }
            }
          }
        }
      }catch(e)
     {

     }

     bool finalIsForceFulSubmit = isForceFulSubmit;

     var userActivityTestDetailList=  await getTestDetailsAfterCalculation(testTile,finalIsForceFulSubmit);

     if(userActivityTestDetailList.length>0)
       {
 for( int i=0; i<userActivityTestDetailList.length;i++)
   {

    var   userActivityTestDetail=userActivityTestDetailList[i];
if(finalIsForceFulSubmit)
  {
    userActivityTestDetail.individualModel?.isTestSubmitted=true;
    userActivityTestDetail.individualModel?.completedDate = (formatYYYYMMDD.format(DateTime.now())).toString();
    userActivityTestDetail.individualModel?.isForcefulSubmit=finalIsForceFulSubmit;
  }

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
         await TestDBHelper.updateTestStatus("submitted",userActivityTestDetail.individualModel?.onlineStudentAssignmentID??-1);

       }

      }

    if(i== (userActivityTestDetailList.length)-1)
      {
        for(TestTileModel vo in arrTestList??[])
          {
            if(vo.onlineStudentAssignmentID == testTile?.onlineStudentAssignmentID)
              {
                vo.testStatus="submitted";
                 if(finalIsForceFulSubmit)
                   {
                     vo.lastAttemptNumber= (vo.lastAttemptNumber??0+1);
                   }
              }
          }


        if(isLaunchTestWelcomeScreen)
          {
            goToTestWelcomeScreen(testTile);
          }
        else
          {
            AppMessage.successMessage("Your data has been successfully saved");
          }


      }
   }


     }catch(e)
     {

     }
  } else
    {

    }

   }
       }
     else
       {
        if(isLaunchTestWelcomeScreen)
          {
            goToTestWelcomeScreen(testTile);
          }
         else
           {
             for( TestTileModel vo in arrTestList??[])
               {
                 if(vo.onlineStudentAssignmentID==testTile?.onlineStudentAssignmentID)
                   {
                     vo.testStatus="submitted" ;
                   }

               }

              refresh(arrTestList);
           }
       }



  }

   Future<List<DynamicTestActivityModel>> getTestDetailsAfterCalculation(TestTileModel? testTile,bool finalIsForceFulSubmit) async{

     List<DynamicTestActivityModel> activityList=[];

    if(finalIsForceFulSubmit)
  {
    //get device id
    String testStartedDeviceID=  await  TestDBHelper.checkAnyStartedTest(testTile?.onlineStudentAssignmentID);
    List<QuestionModel> questionList=  await TestDBHelper.getDynamicQuestionListForSubmitNow(testStartedDeviceID,testTile?.testCode,testTile?.onlineStudentAssignmentID);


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
             obtainedMarks=obtainedMarks+getQuestionwiseMarks(question);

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

    String lapsedTime = "";

    if(!isEmpty(testStartedDeviceID))
      {
        //get total attempted duration of test
        String questionProperties  = await TestDBHelper.getQuestionProperties(testStartedDeviceID);

   if(!isEmpty(questionProperties))
     {
       List<String> strArr=questionProperties.split("_");
       lapsedTime=strArr[0];
     }
      }

   await TestDBHelper.updateDynamicTestData(finalRightAnswerCount, finalSkipQuestionCount,
       finalObtainedMarks, finalwrongAnsCount, testTile?.testCode??"", testTile?.onlineStudentAssignmentID??-1, testStartedDeviceID, "0", attempts,
       lapsedTime, formatYYYYMMDD.format(DateTime.now()),false);

 await TestDBHelper.updateTestStatus("finished",testTile?.onlineStudentAssignmentID??-1);

  }

    activityList = await TestDBHelper.getDynamicTestActivityDataForSync(testTile?.onlineStudentAssignmentID);

     return    activityList ;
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

  bool isEmpty(String? str) {
    return str == null || str.isEmpty;
  }

  double getQuestionwiseMarks(QuestionModel vo) {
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

   Future<void> onTestClick(TestTileModel? testTile) async{
     String testCategoryCode=testTile?.testCategoryCode??"" ;
     if(testCategoryCode.equalsIgnoreCase("4"))
     {
      await  submitFinishedTest(testTile,true);
     }
     else
       {

     await checkSubjectiveStartAndEndTestTime(testTile,false);
       }

  }

  Future<void> goToWebView(String url,String? title)  async{
    Navigator.of(context).pushNamed(Routes.webViewScreen, arguments: {
      'url': url,
      'title':title,
      "isFile":true
    });

  }

  // todo:Linn  navigate to SolutionScreen
  Future<void> goToSolutionScreen(TestTileModel? model, String startedDeviceID) async{
    Map<String, dynamic>? arguments={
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

    Navigator.of(context).pushNamed(Routes.dynamicTestWelcomeScreen, arguments: arguments);

  }


  goToTestWelcomeScreen(TestTileModel? model) async{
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
    Map<String, dynamic>? arguments={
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

    Navigator.of(context).pushNamed(Routes.dynamicTestWelcomeScreen, arguments: arguments);

  }
// todo:Linn  navigate to testOMRTestScreen
  void goToOMRTestScreen(TestTileModel? testTile) {

    AppMessage.successMessage("goToOMRTestScreen");

  }

}
