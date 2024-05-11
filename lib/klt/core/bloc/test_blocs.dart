import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/klt/chapters/bloc/chapters_test_bloc.dart';
import 'package:robomate/klt/welcome/bloc/welcome_bloc.dart';

import '../../chapters/event/chapters_one_time_bloc.dart';
import '../di/di.dart';

List<BlocProvider> testBlocs = [
  BlocProvider<ChaptersTestBloc>(create: (context) => sl()),
  BlocProvider<KWelcomeBloc>(create: (context) => sl()),
  BlocProvider<ChaptersOneTimeBloc>(create: (context) => sl()),
];
