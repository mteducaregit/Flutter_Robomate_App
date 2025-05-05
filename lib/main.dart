// ignore_for_file: constant_pattern_never_matches_value_type

import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get_it/get_it.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:overlay_support/overlay_support.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:robomate/bloc/auth/signIn_bloc.dart';
import 'package:robomate/bloc/book_bloc.dart';
import 'package:robomate/bloc/class_schedule_bloc.dart';
import 'package:robomate/bloc/filter_bloc.dart';
import 'package:robomate/bloc/home_bloc.dart';
import 'package:robomate/bloc/subject_details/test_list_bloc.dart';
import 'package:robomate/cubits/home_screen_cubit/home_screen_cubit.dart';
import 'package:robomate/cubits/login/login_cubit.dart';
import 'package:robomate/cubits/user_details_cubit/user_details_cubit_cubit.dart';
import 'package:robomate/helpers/af_helper.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/helpers/app_helper.dart';
import 'package:robomate/routes/routes.dart';
import 'package:robomate/storage/app_shared_pref.dart';
import 'package:robomate/ui/widgets/error_widget_class.dart';
import 'package:robomate/utils/enums/notification_type.dart';
import 'package:mtcomman/utils/session_manager.dart';
import 'package:appstore/appstore/bloc/appstore_blocs.dart';
import 'package:appstore/appstore/feature/board/bloc/board_bloc.dart';
import 'package:appstore/appstore/feature/boarddetails/bloc/boarddetails_bloc.dart';
import 'package:appstore/appstore/feature/courselist/bloc/courselist_bloc.dart';
import 'package:appstore/appstore/feature/getUpdateUserDetails/bloc/getupdateuser_bloc.dart';
import 'package:appstore/appstore/feature/pinCode/bloc/state_bloc.dart';
import 'package:appstore/appstore/repository/roboappstore_repository.dart';
import 'bloc/performance_bloc.dart';
import 'bloc/qrcode_bloc.dart';
import 'bloc/schedule_bloc.dart';
import 'bloc/solution_popup_bloc.dart';
import 'bloc/subject_details/revision_bloc.dart';
import 'bloc/subject_details/test_bloc.dart';
import 'bloc/subject_details/video_play_bloc.dart';
import 'cache/VideoPlayStateAdapter.dart';
import 'cache/ProductContentDetailModelAdapter.dart';
import 'cache/VNotesModelAdapter.dart';
import 'fcm/notification_service.dart';
import 'klt/core/bloc/test_blocs.dart';
import 'klt/core/di/di.dart';
import 'package:mtcomman/models/notification_model.dart';

void main() async {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    try {
      await dotenv.load(fileName: ".env");
    } catch (e) {
      // can't load .env
    }
    await SessionManager.instance.init();
    await AppHelper.instance.initSetup();
    await AppSharedPref.instance.initSetup();
    await AfHelper.instance.initSetup();
    await setupFirebase();
    await requestPhonePermission();

    // hive setup
    await Hive.initFlutter();
    Hive.registerAdapter(VideoPlayStateAdapter());
    Hive.registerAdapter(ProductContentDetailModelAdapter());
    Hive.registerAdapter(VNotesModelAdapter());

    /*   FlutterError.onError = (FlutterErrorDetails details) {
      FlutterError.dumpErrorToConsole (details);
      runApp (ErrorWidgetClass(details));
    };*/
    bool isSettingUp = await setUpServiceLocators();
    if (isSettingUp) {
      var tablet = await isTablet();
      List<DeviceOrientation> orientations = tablet
          ? [DeviceOrientation.landscapeRight, DeviceOrientation.landscapeLeft]
          : [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown];

      SystemChrome.setPreferredOrientations(orientations).then((_) {
        runApp(const MyApp());
      });
    }
  }, (Object error, StackTrace stack) {});
}

Future<bool> requestPhonePermission() async {
  var status = await Permission.phone.request();

  return switch (status) {
    PermissionStatus.denied ||
    PermissionStatus.restricted ||
    PermissionStatus.limited ||
    PermissionStatus.permanentlyDenied =>
      false,
    PermissionStatus.provisional || PermissionStatus.granted => true,
  };
}

Future<bool> isTablet() async {
  double screenWidth = WidgetsBinding.instance.window.physicalSize.width /
      WidgetsBinding.instance.window.devicePixelRatio;
  if (screenWidth > 600) {
    return true;
  } else {
    return false;
  }
}

void notificationTapBackground(NotificationResponse notificationResponse) {
  print('notification(${notificationResponse.id}) action tapped: '
      '${notificationResponse.actionId} with'
      ' payload: ${notificationResponse.payload}');
  if (notificationResponse.input?.isNotEmpty ?? false) {
    print(
        'notification action tapped with input: ${notificationResponse.input}');
  }
}

Future<void> setupFirebase() async {
  try {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyB_6OiKh1KGfcG0r-gdW15fjRF9FdSEJY8",
        appId: "1:682514296619:android:7f085b72e2d668d7",
        messagingSenderId: "682514296619",
        projectId: "robomate-1110",
      ),
    );

    // FirebaseMessaging messaging = FirebaseMessaging.instance;
    FirebaseMessaging.instance.getToken().then((value) {
      String? token = value;
      AppLogger.log("token: $token");
    });
    // Request permissions on iOS
    // NotificationSettings settings = await messaging.requestPermission(
    //   alert: true,
    //   badge: true,
    //   sound: true,
    // );

    // Initialize FlutterLocalNotificationsPlugin
/*  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
  FlutterLocalNotificationsPlugin();
  const AndroidInitializationSettings initializationSettingsAndroid =
  AndroidInitializationSettings("assets/icons/ic_notification_launcher.png");
  const InitializationSettings initializationSettings =
  InitializationSettings(android: initializationSettingsAndroid);
  await flutterLocalNotificationsPlugin.initialize(initializationSettings);*/

    RemoteMessage? initialMessage =
        await FirebaseMessaging.instance.getInitialMessage();

    if (initialMessage != null) {
      handleFirebaseMessage(initialMessage);
    }

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      handleFirebaseMessage(message);
    });
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      handleFirebaseMessage(message);
    });
  } catch (e) {
    AppLogger.log(e.toString());
  }
}

/*
// example of JSON with FCM
{
  "to": "<FCM_TOKEN>",
  "data": {
    "deeplink": "yourapp://yourpath?param1=value1"
  },
  "notification": {
    "title": "Test Notification",
    "body": "This is a test notification with a deep link"
  }
}
*/
/*void _handleDeepLink(String? deepLink) {
  if (deepLink != null) {
    // Navigate to the specific screen based on the deep link
    // Extract parameters from the deep link if necessary
 try{
    Uri? url = Uri.tryParse(deepLink);
    takeActionAccordingToNotificationData(url);
 }catch(e)
  {

  }

  }
}*/

Future<void> handleFirebaseMessage(RemoteMessage message) async {
  AppLogger.log(message.notification?.title ?? "");
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  final notificationService =
      NotificationService(flutterLocalNotificationsPlugin);

  if (message.data.isNotEmpty) {
    if (message.data.containsKey("af-uinstall-tracking")) {
      return;
    }

    String strCustomNotificationData = "";
    message.data.forEach((key, value) {
      if (key == "data") {
        strCustomNotificationData = value;
      }
    });

    if (strCustomNotificationData.isNotEmpty) {
      final data = json.decode(strCustomNotificationData);
      final vo = NotificationModel.fromJson(data['data']);

      switch (vo.type) {
        case NotificationType.MARKETING:
        case NotificationType.DEEPLINK:
        case NotificationType.BANNER:
          final title = data['Title'] ?? 'Robomate+';
          final imageUrl = data['Image'] ?? '';
          final msg = data['Message'] ?? '';
          if (msg.isNotEmpty) {
            final deeplinkData = "app://package_name?data=${json.encode(data)}";
            if (imageUrl.isNotEmpty) {
              notificationService.generatePictureStyleNotification(
                title,
                imageUrl,
                msg,
                deeplinkData,
              );
            } else {
              notificationService.generateNotification(
                title,
                msg,
                deeplinkData,
              );
            }
          }
          break;
      }
    }
  }
}

class MyApp extends StatelessWidget {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
    ));

    AppSharedPref pref = AppSharedPref.instance;

    return ResponsiveSizer(builder: (context, orientation, screenType) {
      return OverlaySupport.global(
        child: MultiBlocProvider(
          providers: [
            BlocProvider<SignInBloc>(
              create: (BuildContext context) => SignInBloc(),
            ),
            BlocProvider<HomeBloc>(
              create: (BuildContext context) => HomeBloc(),
            ),
            BlocProvider<BookBloc>(
              create: (BuildContext context) => BookBloc(),
            ),
            BlocProvider<TestBloc>(
              create: (BuildContext context) => TestBloc(),
            ),
            BlocProvider<TestListBloc>(
              create: (BuildContext context) => TestListBloc(),
            ),
            BlocProvider<VideoPlayBloc>(
              create: (BuildContext context) => VideoPlayBloc(),
            ),
            BlocProvider<RevisionListBloc>(
              create: (BuildContext context) => RevisionListBloc(),
            ),
            BlocProvider<ScheduleBloc>(
              create: (BuildContext context) => ScheduleBloc(),
            ),
            BlocProvider<ClassScheduleBloc>(
              create: (BuildContext context) => ClassScheduleBloc(),
            ),
            BlocProvider<PerformanceBloc>(
              create: (BuildContext context) => PerformanceBloc(),
            ),
            BlocProvider<FilterBloc>(
              create: (BuildContext context) => FilterBloc(),
            ),
            BlocProvider<SolutionPopUpBloc>(
              create: (BuildContext context) => SolutionPopUpBloc(),
            ),
            BlocProvider<UserDetailsCubit>(
                create: (BuildContext context) =>
                    UserDetailsCubit()..getUserDetails()
                //..getUserProductDetails(),
                ),
            BlocProvider<HomeScreenCubit>(
              create: (BuildContext context) => HomeScreenCubit(),
            ),
            BlocProvider<LoginCubit>(
              create: (BuildContext context) => LoginCubit(),
            ),
            ...testBlocs,
            BlocProvider(create: (BuildContext context) => ChapterCodeCubit()),
            ...appStoreBloc,
          ],
          child: MaterialApp(
            navigatorKey: navigatorKey,
            debugShowCheckedModeBanner: false,
            title: 'Robomate+',
            routes: Routes.routes,
            theme: createTheme(context),
            builder: (context, child) {
              return LoaderView(
                child: child!,
              );
            },
            initialRoute:
                pref.isLoggedIn ? Routes.homeScreen2 : Routes.loginScreen,
          ),
        ),
      );
    });
  }
}
