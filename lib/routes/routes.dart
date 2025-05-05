import 'package:flutter/material.dart';
import 'package:flutter_intro/flutter_intro.dart';
import 'package:appstore/appstore/addcartscreen.dart';
import 'package:appstore/appstore/productoverviewscreen.dart';
import 'package:robomate/ui/app_setting_screen.dart';
import 'package:robomate/ui/book/book_overview_screen.dart';
import 'package:robomate/ui/class_schedule_screen.dart';
import 'package:robomate/ui/forgotPassword_screen.dart';
import 'package:robomate/ui/home_screen2.dart';
import 'package:robomate/ui/lmsCategory_screen.dart';
import 'package:robomate/ui/pdf_reader/pdf_reader_screen.dart';
import 'package:robomate/ui/roboassess_test/dynamic_welcome_screen.dart';
import 'package:robomate/ui/show_premium_feature_screen.dart';
import 'package:robomate/ui/profile/profile_screen.dart';
import 'package:robomate/ui/login_screen_renewed.dart';
import 'package:robomate/ui/subject_details/subject_detail.dart';
import 'package:robomate/ui/synchronize_screen.dart';
import 'package:robomate/ui/test/dynamic_test_list_screen.dart';
import 'package:robomate/ui/web_screens/appStore_screen.dart';
import 'package:robomate/ui/web_screens/prpo_webview_screen.dart';
import 'package:robomate/ui/web_screens/webView_screen.dart';
import 'package:robomate/ui/youtube_videos/youtubeFullVideoScreen.dart';
import 'package:robomate/ui/youtube_videos/youtube_video_screen.dart';

import 'package:appstore/appstore/appstoreconfirmscreen.dart';
import 'package:appstore/appstore/feature/payment_gateway_screen/payment_gateway_screen.dart';
import 'package:appstore/appstore/appstorescreen.dart';
import 'package:appstore/appstore/selectedproduct_screen.dart';
import '../klt/features/answer_preview/answer_preview.dart';
import '../klt/features/answers/answers_screen.dart';
import '../klt/features/chapters/chapters_list_screen.dart';
import '../klt/features/dynamic_answer/dynamic_answers_screen.dart';
import '../klt/features/dynamic_question/dynamic_questions_screen.dart';
import '../klt/features/dynamic_summary/dynamic_summary_screen.dart';
import '../klt/features/questions/questions_screen.dart';
import '../klt/features/structure/structure_screen.dart';
import '../klt/features/summary/summary_screen.dart';
import '../klt/features/upload/answer_rearrange.dart';
import '../klt/features/upload/upload_screen.dart';
import '../klt/features/welcome/welcome_screen.dart';
import '../ui/book/bookList_screen.dart';
import '../ui/my_schedule_screen.dart';
import '../ui/performance_screen.dart';
import '../ui/qr/qr_scanner_screen.dart';
import '../ui/qr/qr_video_screen.dart';
import '../ui/register_screen.dart';
import '../ui/subcribed_courses_screen.dart';
import '../ui/tablet_view/book_list_tablet_screen.dart';
import '../ui/tablet_view/dynamic_test_list_tablet_screen.dart';
import '../ui/tablet_view/subject_details_tablet_screen.dart';
import '../ui/test/test_chapter_list_screen.dart';
import '../ui/subject_details/video_play_screen.dart';
import '../ui/test/test_welcome_screen.dart';
import '../ui/welcome_screen.dart';

class Routes {
  Routes._();

  //static variables
  static const String welcomeScreen = "/welcomeScreen";
  static const String loginScreen = "/loginScreen";
  static const String homeScreen = '/homeScreen';
  static const String profileScreen = '/profileScreen';
  static const String homeScreen2 = '/homeScreen2';

  static const String webViewScreen = '/webViewScreen';
  static const String prpoWebViewScreen = '/prpoWebViewScreen';

  static const String registerScreen = '/registerScreen';
  static const String forgotPasswordScreen = '/forgotPasswordScreen';
  static const String youtubeVideoScreen = '/youtubeVideoScreen';
  static const String appStoreScreen = '/appStoreScreen';
  static const String appStoreScreens = '/appStoreScreens';
  static const String selectedProductScreen = '/selectedProductScreen';
  static const String appstoreConfirmScreen = '/appstoreConfirmScreen';
  static const String addCartScreen = '/addCartScreen';
  static const String productOverViewScreen = '/productOverViewScreen';
  static const String subscribedCourseScreen = '/subscribedCourseScreen';
  static const String bookListScreen = '/BookListScreen';
  static const String bookOverViewScreen = '/BookOverViewScreen';
  static const String lmsCategoryScreen = '/LMSCategoryScreen';

  static const String pdfReaderScreen = "/PdfReaderScreen";
  static const String subjectDetailScreen = "/SubjectDetailScreen";
  static const String qrScannerScreen = '/qrScannerScreen';
  static const String videoPlayScreen = '/videoPlayScreen';
  static const String dynamicTestListScreen = '/dynamicTestListScreen';

  static const String qrVideoScreen = '/qrVideoPlayScreen';
  static const String youtubeFullVideoScreen = '/YoutubeFullVideoScreen';

  // klt test module
  static const String testChapterListScreen = '/testChapterListScreen';
  static const String testWelcomeScreen = '/TestWelcomeScreen';
  static const String testStructureScreen = '/testStructureScreen';
  static const String testAnswerUploadScreen = '/testAnswerUploadScreen';
  static const String testQuestionsScreen = '/testQuestionsScreen';
  static const String testAnswersScreen = '/testAnswersScreen';
  static const String testSummaryScreen = '/testSummaryScreen';

  static const String myScheduleScreen = '/MyScheduleScreen';

  static const String showPremiumFeatureScreen = "/ShowPremiumFeatureScreen";

  static const String classScheduleScreen = "/ClassScheduleScreen";
  static const String synchronizeScreen = "/SynchronizeScreen";
  static const String performanceScreen = "/PerformanceScreen";
  static const String testAnswerPreviewScreen = '/testAnswerPreviewScreen';

  static const String answerReArrangeScreen = '/answerReArrangeScreen';

  //tablet View

  static const String subjectDetailTabletScreen = "/SubjectDetailTabletScreen";
  static const String bookListTabletScreen = "/BookListTabletScreen";
  static const String dynamicTestListTabletScreen =
      '/dynamicTestListTabletScreen';
  static const String appSettingScreen = '/appSettingScreen';

  //dynamic Test
  static const String dynamicTestWelcomeScreen = '/dynamicTestWelcomeScreen';
  static const String dynamicTestQuestionsScreen =
      '/dynamicTestQuestionsScreen';
  static const String dynamicTestSummaryScreen = '/dynamicTestSummaryScreen';
  static const String dynamicTestAnswersScreen = '/dynamicTestAnswersScreen';


  // app store
  static const String paymentGatewayScreen = '/paymentGatewayScreen';

  static final routes = <String, WidgetBuilder>{
    welcomeScreen: (BuildContext context) => const WelcomeScreen(),
    loginScreen: (BuildContext context) => const LoginScreen(),
    homeScreen2: (BuildContext context) => const HomeScreen2(),
    profileScreen: (BuildContext context) => const ProfileScreen(),
    webViewScreen: (BuildContext context) => const WebViewScreen(),
    registerScreen: (BuildContext context) => const RegisterScreen(),
    forgotPasswordScreen: (BuildContext context) =>
        const ForgotPasswordScreen(),
    youtubeVideoScreen: (BuildContext context) => const YoutubeVideoScreen(),
    appStoreScreen: (BuildContext context) => const AppStoreScreen(),
    appStoreScreens: (BuildContext context) =>  const AppStoreScreens(),
    //const PaymentGatewayScreen(),
    selectedProductScreen: (BuildContext context) =>
        const SelectedProductScreen(),
    addCartScreen: (BuildContext context) => const Addcartscreen(),
    productOverViewScreen: (BuildContext context) => ProductOverviewscreen(),
    appstoreConfirmScreen: (BuildContext context) => AppstoreConfirmScreen(),
    subscribedCourseScreen: (BuildContext context) =>
        MySubscribedCourseScreen(),
    bookListScreen: (BuildContext context) =>
        Intro(maskClosable: true, child: const BookListScreen()),
    bookOverViewScreen: (BuildContext context) => BookOverViewScreen(),
    lmsCategoryScreen: (BuildContext context) => const LMSCategoryScreen(),
    pdfReaderScreen: (BuildContext context) => const PdfReaderScreen(),
    subjectDetailScreen: (BuildContext context) =>
        Intro(maskClosable: true, child: SubjectDetailScreen()),
    qrScannerScreen: (BuildContext context) => QrScannerScreen(),
    videoPlayScreen: (BuildContext context) => const VideoPlayScreen(),
    dynamicTestListScreen: (BuildContext context) =>
        //const DynamicTestListScreen(),
        Intro(maskClosable: true, child: const DynamicTestListScreen()),

    qrVideoScreen: (BuildContext context) => const QRVideoScreen(),
    youtubeFullVideoScreen: (BuildContext context) =>
        const YoutubeFullVideoScreen(),
    prpoWebViewScreen: (BuildContext context) => const PrPoWebViewScreen(),
    answerReArrangeScreen: (BuildContext context) => const AnswerRearrange(),
    // klt test module
    testChapterListScreen: (BuildContext context) =>
        const KTChaptersListScreen(),
    testWelcomeScreen: (BuildContext context) => const KTWelcomeScreen(),
    testStructureScreen: (BuildContext context) => const KTStructureScreen(),
    testAnswerUploadScreen: (BuildContext context) =>
        const KTAnswerUploadScreen(),
    testQuestionsScreen: (BuildContext context) =>
        Intro(maskClosable: true, child: KTQuestionsInputScreen()),
    testAnswersScreen: (BuildContext context) => const KTAnswersOutputScreen(),
    testSummaryScreen: (BuildContext context) => const KTSummaryScreen(),
    // testWelcomeScreen: (BuildContext context) => const TestWelcomeScreen(),
    myScheduleScreen: (BuildContext context) => const MyScheduleScreen(),
    showPremiumFeatureScreen: (BuildContext context) =>
        const ShowPremiumFeatureScreen(),
    classScheduleScreen: (BuildContext context) => const ClassScheduleScreen(),
    synchronizeScreen: (BuildContext context) => const SynchronizeScreen(),
    performanceScreen: (BuildContext context) => const PerformanceScreen(),
    testAnswerPreviewScreen: (BuildContext context) =>
        const KTAnswerPreviewScreen(),
    //tablet view
    subjectDetailTabletScreen: (BuildContext context) =>
        Intro(maskClosable: true, child: SubjectDetailTabletScreen()),
    //  const SubjectDetailTabletScreen(),
    bookListTabletScreen: (BuildContext context) =>
        Intro(maskClosable: true, child: const BookListTabletScreen()),
    dynamicTestListTabletScreen: (BuildContext context) =>
        Intro(maskClosable: true, child: const DynamicTestListTabletScreen()),
    appSettingScreen: (BuildContext context) => AppSettingsScreen(),

    //dynamic Test
    dynamicTestSummaryScreen: (BuildContext context) =>
        const KTDynamicSummaryScreen(),

    dynamicTestWelcomeScreen: (BuildContext context) =>
        const DynamicTestWelcomeScreen(),
    dynamicTestQuestionsScreen: (BuildContext context) =>
        const KTDynamicQuestionsInputScreen(),
    dynamicTestAnswersScreen: (BuildContext context) =>
        const KTDynamicAnswersOutputScreen(),


    // app_store
    paymentGatewayScreen : (BuildContext context) =>
     PaymentGatewayScreen(),
  };
}
