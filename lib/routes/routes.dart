
import 'package:flutter/material.dart';
import 'package:robomate/ui/profile/profile_screen.dart';
import 'package:robomate/ui/signIn_screen.dart';
import '../ui/home_screen.dart';
import '../ui/welcome_screen.dart';

class Routes {
  Routes._();

  //static variables
  static const String welcomeScreen = "/welcomeScreen";
  static const String loginScreen = "/loginScreen";
  static const String homeScreen = '/homeScreen';
  static const String profileScreen = '/profileScreen';

  static final routes = <String, WidgetBuilder>{
    welcomeScreen: (BuildContext context) =>  const WelcomeScreen(),
    loginScreen: (BuildContext context) =>  const SignInScreen(),
    homeScreen: (BuildContext context) =>  const HomeScreen(),
    profileScreen: (BuildContext context) =>  const ProfileScreen(),
  };
}



