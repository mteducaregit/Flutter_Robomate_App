import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:robomate/klt/features/answers/event/answer_one_time_bloc.dart';
import 'package:robomate/klt/features/questions/bloc/questions_bloc.dart';
import 'package:robomate/klt/features/questions/event/questions_one_time_bloc.dart';
import 'package:robomate/klt/features/questions/timer/timer_cubit.dart';
import 'package:robomate/klt/features/structure/bloc/structure_bloc.dart';
import 'package:robomate/klt/features/structure/event/structure_one_time_bloc.dart';
import 'package:robomate/klt/features/summary/bloc/summary_bloc.dart';
import 'package:robomate/klt/features/summary/event/summary_one_time_bloc.dart';
import 'package:robomate/klt/features/upload/bloc/event/answer_upload_bloc.dart';
import 'package:robomate/klt/repository/test_module_repo.dart';
import 'package:robomate/klt/repository/test_module_repo_impl.dart';
import 'package:mtcomman/network/authenticator.dart';
import 'package:mtcomman/storage/app_shared_pref.dart';

import 'package:mtcomman/network/endpoints.dart';
import 'package:mtcomman/network/interceptor.dart';
import '../../features/answer_preview/bloc/answer_preview_bloc.dart';
import '../../features/answer_preview/bloc/event/preview_bloc.dart';
import '../../features/answers/bloc/answer_bloc.dart';
import '../../features/chapters/bloc/chapters_test_bloc.dart';
import '../../features/chapters/event/chapters_one_time_bloc.dart';
import '../../features/dynamic_answer/bloc/dynamic_answer_bloc.dart';
import '../../features/dynamic_question/bloc/dynamic_questions_bloc.dart';
import '../../features/dynamic_question/event/dynamic_questions_one_time_bloc.dart';
import '../../features/dynamic_summary/bloc/dynamic_summary_bloc.dart';
import '../../features/dynamic_summary/event/dynamic_summary_one_time_bloc.dart';
import '../../features/dynamic_welcome/bloc/dynamic_welcome_bloc.dart';
import '../../features/dynamic_welcome/event/dynamic_welcome_one_time_bloc.dart';
import '../../features/upload/bloc/upload_bloc.dart';
import '../../features/welcome/bloc/welcome_bloc.dart';
import '../../features/welcome/event/welcome_one_time_bloc.dart';
import '../../repository/roboassess_test_module_repository.dart';
import '../../repository/roboassess_test_module_repository_impl.dart';

final sl = GetIt.instance;

Future<bool> setUpServiceLocators() async {
  try {
    await _initCore();
    await _provideTestRepository();
    await _provideTestBloc();
    return true;
  } catch (e) {
    return false;
  }
}

Future<void> _initCore() async {
  final AppSharedPref pref = AppSharedPref.instance;

  final dio = Dio()
    ..options.baseUrl = Endpoints.baseUrl ?? ""
    ..options.headers = {'Content-Type': 'application/json; charset=utf-8'}
    ..options.connectTimeout =
        const Duration(seconds: Endpoints.connectionTimeout)
    ..options.receiveTimeout = const Duration(seconds: Endpoints.receiveTimeout)
    ..interceptors.addAll([
      Authenticator(),
      LogInterceptor(
          responseBody: kDebugMode,
          responseHeader: false,
          requestBody: kDebugMode,
          logPrint: (s) => log(s.toString(), name: "DIO")),
    ]);

  sl.registerSingleton<Dio>(dio);
  sl.registerSingleton<AppSharedPref>(pref);
}

Future<void> _provideTestRepository() async {
  // repo
  sl.registerSingleton<TestModuleRepository>(TestModuleRepositoryImpl(dio: sl(), pref: sl()));
  sl.registerSingleton<RoboAssessTestModuleRepository>(RoboAssessTestModuleRepositoryImpl(dio: sl(), pref: sl()));
}

Future<void> _provideTestBloc() async {
  // chapter
  sl.registerFactory<KTChaptersBloc>(
      () => KTChaptersBloc(repository: sl<TestModuleRepository>()));
  sl.registerFactory<ChaptersOneTimeBloc>(() => ChaptersOneTimeBloc());
  // welcome
  sl.registerFactory<KTWelcomeBloc>(
      () => KTWelcomeBloc(repository: sl<TestModuleRepository>()));
  sl.registerFactory<WelcomeOneTimeBloc>(() => WelcomeOneTimeBloc());
  // questions
  sl.registerFactory<KTQuestionsBloc>(() => KTQuestionsBloc(repository: sl()));
  sl.registerFactory<QuestionsOneTimeBloc>(() => QuestionsOneTimeBloc());
  // summary
  sl.registerFactory<KTSummaryBloc>(() => KTSummaryBloc(repository: sl()));
  sl.registerFactory<SummaryOneTimeBloc>(() => SummaryOneTimeBloc());
  // answers
  sl.registerFactory<KTAnswerBloc>(() => KTAnswerBloc(repository: sl()));
  sl.registerFactory<AnswerOneTimeBloc>(() => AnswerOneTimeBloc());
  // upload
  sl.registerFactory<KTAnswerUploadBloc>(() => KTAnswerUploadBloc(repository: sl()));
  sl.registerFactory<AnswerUploadBloc>(() => AnswerUploadBloc(repository: sl()));

  // structure
  sl.registerFactory<KTStructureBloc>(() => KTStructureBloc(repository: sl()));
  sl.registerFactory<StructureOneTimeBloc>(() => StructureOneTimeBloc());
  // timer
  sl.registerFactory<TimerCubit>(() => TimerCubit());

  // dynamic  welcome
  sl.registerFactory<KTDynamicWelcomeBloc>(() => KTDynamicWelcomeBloc(repository: sl<RoboAssessTestModuleRepository>()));
  sl.registerFactory<DynamicWelcomeOneTimeBloc>(() => DynamicWelcomeOneTimeBloc());

  //  dynamic questions
  sl.registerFactory<KTDynamicQuestionsBloc>(() => KTDynamicQuestionsBloc(repository: sl()));
  sl.registerFactory<DynamicQuestionsOneTimeBloc>(() => DynamicQuestionsOneTimeBloc());

  // Dynamic summery
  sl.registerFactory<KTDynamicSummaryBloc>(() => KTDynamicSummaryBloc(repository: sl()));
  sl.registerFactory<DynamicSummaryOneTimeBloc>(() => DynamicSummaryOneTimeBloc());

  // answers
  sl.registerFactory<KTDynamicAnswerBloc>(() => KTDynamicAnswerBloc(repository: sl()));

  //  image preview
  sl.registerFactory<KTAnswerPreviewBloc>(() => KTAnswerPreviewBloc(repository: sl()));
  sl.registerFactory<AnswerPreviewBloc>(() => AnswerPreviewBloc(repository: sl()));


}
