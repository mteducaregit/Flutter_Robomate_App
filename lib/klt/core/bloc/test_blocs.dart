import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/klt/features/answers/bloc/answer_bloc.dart';
import 'package:robomate/klt/features/answers/event/answer_one_time_bloc.dart';
import 'package:robomate/klt/features/questions/bloc/questions_bloc.dart';
import 'package:robomate/klt/features/questions/timer/timer_cubit.dart';
import 'package:robomate/klt/features/structure/bloc/structure_bloc.dart';
import 'package:robomate/klt/features/structure/event/structure_one_time_bloc.dart';
import 'package:robomate/klt/features/summary/bloc/summary_bloc.dart';

import '../../features/answer_preview/bloc/answer_preview_bloc.dart';
import '../../features/answer_preview/bloc/event/preview_bloc.dart';
import '../../features/chapters/bloc/chapters_test_bloc.dart';
import '../../features/chapters/event/chapters_one_time_bloc.dart';
import '../../features/dynamic_answer/bloc/dynamic_answer_bloc.dart';
import '../../features/dynamic_question/bloc/dynamic_questions_bloc.dart';
import '../../features/dynamic_question/event/dynamic_questions_one_time_bloc.dart';
import '../../features/dynamic_summary/bloc/dynamic_summary_bloc.dart';
import '../../features/dynamic_summary/event/dynamic_summary_one_time_bloc.dart';
import '../../features/dynamic_welcome/bloc/dynamic_welcome_bloc.dart';
import '../../features/dynamic_welcome/event/dynamic_welcome_one_time_bloc.dart';
import '../../features/questions/event/questions_one_time_bloc.dart';
import '../../features/summary/event/summary_one_time_bloc.dart';
import '../../features/upload/bloc/upload_bloc.dart';
import '../../features/upload/bloc/event/answer_upload_bloc.dart';
import '../../features/welcome/bloc/welcome_bloc.dart';
import '../../features/welcome/event/welcome_one_time_bloc.dart';
import '../di/di.dart';

List<BlocProvider> testBlocs = [
  // chapters
  BlocProvider<KTChaptersBloc>(create: (context) => sl()),
  BlocProvider<ChaptersOneTimeBloc>(create: (context) => sl()),
  // welcome
  BlocProvider<KTWelcomeBloc>(create: (context) => sl()),
  BlocProvider<WelcomeOneTimeBloc>(create: (context) => sl()),
  // questions
  BlocProvider<KTQuestionsBloc>(create: (context) => sl()),
  BlocProvider<QuestionsOneTimeBloc>(create: (context) => sl()),
  // summary
  BlocProvider<KTSummaryBloc>(create: (context) => sl()),
  BlocProvider<SummaryOneTimeBloc>(create: (context) => sl()),
  // answer
  BlocProvider<KTAnswerBloc>(create: (context) => sl()),
  BlocProvider<AnswerOneTimeBloc>(create: (context) => sl()),
  // upload
  BlocProvider<KTAnswerUploadBloc>(create: (context) => sl()),
  BlocProvider<AnswerUploadBloc>(create: (context) => sl()),

  // structure
  BlocProvider<KTStructureBloc>(create: (context) => sl()),
  BlocProvider<StructureOneTimeBloc>(create: (context) => sl()),
  // timer
  BlocProvider<TimerCubit>(create: (context) => sl()),

  // dynamic Welcome
  BlocProvider<KTDynamicWelcomeBloc>(create: (context) => sl()),
  BlocProvider<DynamicWelcomeOneTimeBloc>(create: (context) => sl()),

  //  dynamic questions
  BlocProvider<KTDynamicQuestionsBloc>(create: (context) => sl()),
  BlocProvider<DynamicQuestionsOneTimeBloc>(create: (context) => sl()),

  // Dynamic summery
  BlocProvider<KTDynamicSummaryBloc>(create: (context) => sl()),
  BlocProvider<DynamicSummaryOneTimeBloc>(create: (context) => sl()),

  // answer
  BlocProvider<KTDynamicAnswerBloc>(create: (context) => sl()),

  // image preview
  BlocProvider<KTAnswerPreviewBloc>(create: (context) => sl()),
  BlocProvider<AnswerPreviewBloc>(create: (context) => sl()),

];
