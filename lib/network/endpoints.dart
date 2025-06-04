import 'package:flutter_dotenv/flutter_dotenv.dart';

class Endpoints {
  Endpoints._();

  static String? baseUrl = dotenv.env['BASE_URL'];
  static String mkioBaseUrl = dotenv.env['MKIO_BASE_URL'] ?? "";
  static String? MKIOVideoToken = dotenv.env['MKIO_VIDEO_TOKEN'];
  static String? MKIOToken = dotenv.env['MKIO_TOKEN'];
  static String? baseApp = dotenv.env['BASE_APP'];

  static String MKIOVideoUrl = dotenv.env['MKIO_VIDEO_BASE_URL'] ?? "";

  // receiveTimeout
  static const int receiveTimeout = 120;

  // connectTimeout
  static const int connectionTimeout = 30;

  // login
  static const String deviceRegister = 'device/register';
  static const String appConfiguration = '/app/Configuration?AppType=';
  static const String authenticate = '/authenticate';
  static const String getUserBatchDetails =
      '/user/getUserBatchDetails?userCode=';
  static const String getUserDetails = '/user/getLMSUserDetails';
  static const String getUserProductDetails =
      '/user/getUserProductDetails?userCode=';
  static const String userAuthenticationByDeviceId =
      "device/authenticate?DeviceID=";
  static const String forgotPassword = "user/forgotPassword?emailId=";
  static const String generateOTP = "user/generateOTP?MobileNumber=";
  static const String verifyOTP = "user/validateOTP?OTP=";
  static const String register = "user/registerUser";
  static const String allLMSCourseList = "masterdata/getAllLMSCourseList";
  static const String getProductBanners =
      "/lmsService/getUserProductBannerDetails?productCode=";
  static const String sendFreeCourseList = "product/assignFreeCourse";
  static const String courseDB = "coursecontent/getLMSCourseDB?courseCode=";
  static const String logOut = "logout";
  static const String changePassword = "user/changePassword?oldPassword=";

  //freeYoutubeVideo
  static const String demoYoutubeVideo =
      "https://www.roboestore.com/HomePage/GetDemoVideosDetails";

  //liveStats
  static const String liveStats = "lmsService/getLiveStat";

  //BookList
  static const String getFreeCourseList =
      "product/getUserFreeCourseList?usercode=";
  static const String bookList = "ebook/getBookListing?CourseCode=";

  static const String bookToc = "ebook/getBookTOC?BookId=";

  static const String dynamicTestTile =
      "DynamicTest/UserTestDetails?UserCode=%1\$s&Code=%2\$s&Type=%3\$s";
  static const String dynamicTestTileWithDate =
      "DynamicTest/UserTestDetails?UserCode=%1\$s&Code=%2\$s&Type=%3\$s&Date=%4\$s";

  static const String chapterActivation =
      "product/getChapterActivation?userCode=%1\$s&productCode=%2\$s";
  static const String chapterActivationWithDate =
      "product/getChapterActivation?userCode=%1\$s&productCode=%2\$s&ludt=%3\$s";

  static const String correctPaperDetails =
      "lmsService/getPaperCorrectionData?subjectivePaperCorrectionSummaryId=%1\$s";

  static const String contentAccessUrlWithProductCode =
      "coursecontent/getLMSCourseContentURL?contentPath=%1\$s&pcCode=%2\$s";
  static const String contentAccessUrl =
      "coursecontent/getLMSCourseContentURL?contentPath=%1\$s";

  static const String feedback = "user/userRequest?uRequest=%1\$s";

  static const String contentStructure =
      "coursecontent/getLMSCourseContentList?courseCode=%1\$s";

  static const String contentStructureWithDate =
      "coursecontent/getLMSCourseContentList?courseCode=%1\$s&ludt=%2\$s";

  static const String userSendContentActivityDetail =
      "lmsService/sendContentAccessDetails";

  static const String userSendLectureAttendanceDetails =
      "lmsService/sendLectureAttendanceDetails";

  static const String userSendTestDetails = "lmsService/sendTestDetails";
  static const String userSendVNoteDetails = "lmsservice/sendVNoteDetails";

  static const String userTestDetail =
      "Product/getCourseTests?courseCode=%1\$s";
  static const String userTestDetailWithDate =
      "Product/getCourseTests?courseCode=%1\$s&ludt=%2\$s";

  static const String userTestQuestionDetails =
      "product/getTestQuestionDetails?testCode=%1\$s";

  static const String userLectureSchedule =
      "lmsService/getLectureSchedule?userCode=%1\$s&courseCode=%2\$s";

  static const String userLectureScheduleWithDate =
      "lmsService/getLectureSchedule?userCode=%1\$s&courseCode=%2\$s&amp;ludt=%3\$s";

  static const String userTestActivationDetails =
      "product/getTestActivationDetails?userCode=%1\$s&courseCode=%2\$s";

  static const String userTestActivationDetailsWithDate =
      "product/getTestActivationDetails?userCode=%1\$s&courseCode=%2\$s&amp;ludt=%3\$s";

  static const String versionUpdate =
      "product/getVersionUpdate?CurrentVersion=%1\$s&ProductCode=%2\$s";

  static const String sendUserGamification = "lmsService/setGameData";

  static const String dynamicTestGetAttemptedTestData =
      "DynamicTest/GetAttemptedTestData?UserCode=%1\$s&OnlineAssignTestID=%2\$s&IsFirst=%3\$s&IsLast=%4\$s";

  static const String dynamicTestQuestionDetails =
      "product/getDynamicTestQuestionDetails?testCode=%1\$s";
  static const String dynamicTestInfo =
      "DynamicTest/getTestInfo?UserCode=%1\$s&OnlineStudentAssignmentID=%2\$s";
  static const String dynamicTestReport =
      "DynamicTest/GetReportData?UserCode=%1\$s&TestID=%2\$s&OnlineAssignTestId=%3\$s&OnlineStudentAssignmentId=%4\$s&ReportType=%5\$s&Platform=Android";
  static const String dynamicTestSubjectSolutionDetails =
      "product/getSubjectiveTestSolution?TestCode=%1\$s";
  static const String submitDynamicTestDetails =
      "DynamicTest/SubmitTestDetails";
  static const String submitDynamicOMRTestDetails =
      "DynamicTest/SubmitOMRTestDetails";

  static const String dynamicTestSubjectPaperDetails =
      "product/getLMSTestDetails?TestCode=%1\$s";
  static const String dynamicTestOMRQuestionDetails =
      "DynamicTest/GetOMRTestQuestionDetails?TestCode=%1\$s";

  static const String sendContentRatingDetail =
      "coursecontent/setContentRating?userCode=%1\$s&productContentCode=%2\$s&rating=%3\$s";
  static const String sendContentRatingDetailWithProductContentCode =
      "product/getContentRating?productContentCode=%1\$s";
  static const String mp4fromStreamLocator =
      "%1\$s/streamingLocators/%2\$s/listPaths";
  static const String courseContentVideoFlag =
      "coursecontent/GetVideoPalyerAPIFlag";

  static const String getMKIOAssetNameWithProductContentCode =
      "coursecontent/GetMKIOAssetName?contentPath=%1\$s&pcCode=%2\$s";
  static const String getStreamLocator =
      "%1\$s/assets/%2\$s/listStreamingLocators";
  static const String createStreamLocator = "%1\$s/streamingLocators/%2\$s";
  static const String getRetriveFromISM = "%1\$s/assets/%2\$s/storage";
  static const String uploadProfilePic = "user/uploadProfilePic";

  // klt
  static const String questionsUrl = "product/getTestQuestionDetails?testCode=";
  static const String postUserSyncConfig =
      "/lmsService/getUserProductSyncConfigDetails?";
  static const String dynamicTestResult =
      "DynamicTest/GetTestResultDetails?OnlineStudentAssignmentID=%1\$s&OnlineStudentAssignmentPaperID=%2\$s";
  static const String dynamicTestEventStatus = "Device/SubmitUserAccess";
  static const String subjectivePaperDetails = "lmsService/startPaperUpload";
  static const String subjectivePaperImageDetails =
      "lmsService/uploadPaperImage";
  static const String subjectivePaperUploadStatusDetails =
      "lmsService/setUploadStatus?subjectivePaperCorrectionSummaryId=%1\$s&correctionStatus=%2\$s";

  //appstore
  static const String boardDetails =
      "api/AppStoreAPI/GetBoardDetails?CourseCode=";
  static const String boardNameDetails =
      "api/AppStoreAPI/GetBoardNameDetails?BoardCode=";
  static const String pinCode = "AppStore/getAllIndiaPincodes?Flag=2";
  static const String getProductPlanDetails =
      "/AppStore/getProductDetailsPlanDetailsDeviceDetailsByProductCode?ProductCode=";
  static const String getChapterListByBoard =
      "api/AppStoreAPI/GetCourseListByBoardCode?BoardCode1=\$&Platform=\$";
  static const String getGatewayDetails = "AppStore/GetPaymentGateWayDetails?Flag=1";
  static const String addToCart = "api/AppStoreAPI/PostCartDetails?ProductCode=%1\$s&PlanId=%2\$s&Qty=%3\$s&Price=%4\$s&IsSubscription=%5\$s&CountMonth=%6\$s&DeviceCode=%7\$s&IsMDM=%8\$s&MDMID=%9\$s";
  static const String userDetailsByTokenID = "AppStore/getuserDetailsByTokenID?Token=%1\$s&amp;Flag=5";

}
