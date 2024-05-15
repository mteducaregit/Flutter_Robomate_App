import 'package:get_it/get_it.dart';

import '../../features/answer/bloc/answer_upload_bloc.dart';
import '../../features/chapters/bloc/chapters_test_bloc.dart';
import '../../features/chapters/event/chapters_one_time_bloc.dart';
import '../../features/welcome/bloc/welcome_bloc.dart';
import '../../features/welcome/event/welcome_one_time_bloc.dart';

final sl = GetIt.instance;

Future<void> setUpServiceLocators() async {
  await provideTest();
}

Future<void> provideTest() async {
  //todo : there should be repository and data like DB, Network Service, Pref with Singleton
  // chapter
  sl.registerFactory<KTChaptersBloc>(() => KTChaptersBloc());
  sl.registerFactory<ChaptersOneTimeBloc>(() => ChaptersOneTimeBloc());
  // welcome
  sl.registerFactory<KTWelcomeBloc>(() => KTWelcomeBloc());
  sl.registerFactory<WelcomeOneTimeBloc>(() => WelcomeOneTimeBloc());

  sl.registerFactory<KTAnswerUploadBloc>(() => KTAnswerUploadBloc());
}
