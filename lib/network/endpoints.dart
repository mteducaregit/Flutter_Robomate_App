import 'package:flutter_dotenv/flutter_dotenv.dart';

class Endpoints {
  Endpoints._();

  static String? baseUrl = dotenv.env['BASE_URL'];

  // receiveTimeout
  static const int receiveTimeout = 120;

  // connectTimeout
  static const int connectionTimeout = 30;

  // login
  static const String deviceRegister = '/device/register';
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
      "DynamicTest/UserTestDetails?UserCode=%1\$sCode=%2\$s&Type=%3\$s&Date=%4\$s";

  static const String chapterActivation =
      "product/getChapterActivation?userCode=%1\$sproductCode=%2\$s";
  static const String chapterActivationWithDate =
      "product/getChapterActivation?userCode=%1\$sproductCode=%2\$sludt=%3\$s";

  static const String correctPaperDetails =
      "lmsService/getPaperCorrectionData?subjectivePaperCorrectionSummaryId=%1\$s";

  static const String contentAccessUrlWithProductCode =
      "coursecontent/getLMSCourseContentURL?contentPath=%1\$s&pcCode=%2\$s";
  static const String contentAccessUrl =
      "coursecontent/getLMSCourseContentURL?contentPath=%1\$s";

  // klt
  static const String questionsUrl = "product/getTestQuestionDetails?testCode=";
  static const String postUserSyncConfig =
      "/lmsService/getUserProductSyncConfigDetails?";
}
