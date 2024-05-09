import 'package:robomate/klt/chapters/bloc/chapters_test_bloc.dart';
import 'package:get_it/get_it.dart';

final sl = GetIt.instance;

Future<void> setUpServiceLocators() async {
  await provideTest();

}

Future<void> provideTest() async {

  //todo : there should be repository and data like DB, Network Service, Pref with Singleton
  //bloc
  sl.registerFactory<ChaptersTestBloc>(() => ChaptersTestBloc());

}