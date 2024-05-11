import 'package:get_it/get_it.dart';
import 'package:robomate/klt/chapters/bloc/chapters_test_bloc.dart';
import 'package:robomate/klt/chapters/event/chapters_one_time_bloc.dart';
import 'package:robomate/klt/welcome/bloc/welcome_bloc.dart';

final sl = GetIt.instance;

Future<void> setUpServiceLocators() async {
  await provideTest();
}

Future<void> provideTest() async {
  //todo : there should be repository and data like DB, Network Service, Pref with Singleton
  //bloc
  sl.registerFactory<ChaptersTestBloc>(() => ChaptersTestBloc());
  sl.registerFactory<KWelcomeBloc>(() => KWelcomeBloc());
  sl.registerFactory<ChaptersOneTimeBloc>(() => ChaptersOneTimeBloc());
}
