
import 'package:flutter_bloc/flutter_bloc.dart';

import '../storage/app_shared_pref.dart';

class BaseCubit<T> extends Cubit<T> {
  BaseCubit({required T initialValue}) : super(initialValue);
  AppSharedPref pref = AppSharedPref.instance;
  bool isEmpty(String? str) {
    return str == null || str.isEmpty;
  }
  void commit(T state) => emit(state);
}
