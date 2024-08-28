import 'dart:async';

import 'package:appsflyer_sdk/appsflyer_sdk.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:overlay_support/overlay_support.dart';
import 'package:robomate/bloc/auth/signIn_bloc.dart';
import 'package:robomate/bloc/book_bloc.dart';
import 'package:robomate/bloc/class_schedule_bloc.dart';
import 'package:robomate/bloc/filter_bloc.dart';
import 'package:robomate/bloc/home_bloc.dart';
import 'package:robomate/bloc/subject_details/test_list_bloc.dart';
import 'package:robomate/helpers/af_helper.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/helpers/app_helper.dart';
import 'package:robomate/routes/routes.dart';
import 'package:robomate/storage/app_shared_pref.dart';
import 'package:robomate/ui/home_screen.dart';
import 'package:robomate/ui/signIn_screen.dart';
import 'package:robomate/utils/session_manager.dart';

import 'bloc/performance_bloc.dart';
import 'bloc/schedule_bloc.dart';
import 'bloc/solution_popup_bloc.dart';
import 'bloc/subject_details/revision_bloc.dart';
import 'bloc/subject_details/test_bloc.dart';
import 'bloc/subject_details/video_play_bloc.dart';
import 'klt/core/bloc/test_blocs.dart';
import 'klt/core/di/di.dart';

void main() async {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    // await Firebase.initializeApp();
    //
    try {
      await dotenv.load(fileName: ".env");
    } catch (e) {}
    //
    await SessionManager.instance.init();
    await AppHelper.instance.initSetup();
    await AppSharedPref.instance.initSetup();
    await AfHelper.instance.initSetup();

    bool isSettingUp = await setUpServiceLocators();
    if (isSettingUp) {
      runApp(const MyApp());
    }
/*    SystemChrome.setPreferredOrientations(
            [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown])
        .then((_) {
      runApp(const MyApp());
    });*/
  }, (Object error, StackTrace stack) {});
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});


  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
    ));

    AppSharedPref _pref = AppSharedPref.instance;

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
            ...testBlocs,
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Robomate+',
            routes: Routes.routes,
            theme: createTheme(context),
            builder: (context, child) {
              return LoaderView(
                child: child!,
              );
            },
            home: _pref.isLoggedIn ? const HomeScreen() : const SignInScreen(),
          ),
        ),
      );
    });
  }
}
