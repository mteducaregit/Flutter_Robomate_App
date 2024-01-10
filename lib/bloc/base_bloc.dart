
import 'package:flutter_bloc/flutter_bloc.dart';

import '../storage/app_shared_pref.dart';

class BaseCubit<T> extends Cubit<T> {
  BaseCubit({required T initialValue}) : super(initialValue);
  AppSharedPref pref = AppSharedPref.instance;

  void commit(T state) => emit(state);
}
