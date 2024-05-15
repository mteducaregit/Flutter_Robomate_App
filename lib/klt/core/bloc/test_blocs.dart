import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/klt/answer/bloc/answer_upload_bloc.dart';
import 'package:robomate/klt/chapters/bloc/chapters_test_bloc.dart';
import 'package:robomate/klt/welcome/bloc/welcome_bloc.dart';
import 'package:robomate/klt/welcome/event/welcome_one_time_bloc.dart';

import '../../chapters/event/chapters_one_time_bloc.dart';
import '../di/di.dart';

List<BlocProvider> testBlocs = [
  // chapters
  BlocProvider<KTChaptersBloc>(create: (context) => sl()),
  BlocProvider<ChaptersOneTimeBloc>(create: (context) => sl()),
  // welcome
  BlocProvider<KTWelcomeBloc>(create: (context) => sl()),
  BlocProvider<WelcomeOneTimeBloc>(create: (context) => sl()),
  // question
  BlocProvider<KTAnswerUploadBloc>(create: (context) => sl()),

];
