import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:overlay_support/overlay_support.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:robomate/bloc/signIn/signIn_bloc.dart';
import 'package:robomate/helpers/app_helper.dart';
import 'package:robomate/routes/routes.dart';
import 'package:robomate/ui/signIn_screen.dart';
import 'package:robomate/ui/welcome_screen.dart';
import 'package:robomate/utils/session_manager.dart';
import 'bloc/bloc_observer.dart';
import 'helpers/widgets/loader.dart';


void main() async {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    //
    try {
      await dotenv.load(fileName: ".env");
    } catch (e) {
      print(e);
    }
    //
    await SessionManager.instance.init();
    await AppHelper.instance.initSetup();
    //
     initBlocObserver();
    //
    SystemChrome.setPreferredOrientations(
        [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown])
        .then((_) {
      runApp(const MyApp());
    });
  }, (Object error, StackTrace stack) {
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
    ));

    return ResponsiveSizer(
        builder: (context, orientation, screenType) {
          return OverlaySupport.global(
            child: MultiBlocProvider(
              providers: [
                BlocProvider<SignInBloc>(
                  create: (BuildContext context) => SignInBloc(),
                ),
              ],
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                title: 'Robomate',
                routes: Routes.routes,
                builder: (context, child) {
                  return LoaderView(
                    child: child!,
                  );
                },
                home: const SignInScreen(),
              ),
            ),
          );
        }
    );
  }
}
