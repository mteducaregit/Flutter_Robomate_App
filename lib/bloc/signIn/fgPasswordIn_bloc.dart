import 'package:flutter_bloc/flutter_bloc.dart';

import '../../helpers/app_common.dart';
import '../../helpers/app_message.dart';
import '../../repository/auth_repo.dart';
import '../../storage/app_shared_pref.dart';

enum FGPasswordInStatus {
  invalid,
  valid,
}

class BaseCubit<T> extends Cubit<T> {
  BaseCubit({required T initialValue}) : super(initialValue);
  AppSharedPref pref = AppSharedPref.instance;

  void commit(T state) => super.emit(state);
}

class FGPasswordInBloc extends BaseCubit<FGPasswordInStatus> {
  FGPasswordInBloc() : super(initialValue: FGPasswordInStatus.invalid);

  final AuthRepository _authRepository = AuthRepository();

  late TextEditingController emailController;

  String get _userEmail => emailController.text;

  bool get _userEmailValid => emailController.text.isNotEmpty;

  validator() {
    commit(_userEmailValid
        ? FGPasswordInStatus.valid
        : FGPasswordInStatus.invalid);
  }

  createController() {
    emailController = TextEditingController();

    emailController.addListener(() {
      validator();
    });
  }

  Future<bool> userAuthByDeviceId(String? deviceCode) async {
    try {
      return await _authRepository
          .userAuthByDeviceId(deviceCode: deviceCode ?? "")
          .then((response) async {
        if (response.data.toString().contains("Success")) {
          await forgotPassword();
        }
        return true;
      });
    } catch (e) {
      AppMessage.errorMessage(e.toString());
      rethrow;
    }
  }

  Future<bool> forgotPassword() async {
    try {
      return await _authRepository
          .forgotPassword(emailId: _userEmail, mobileNo: "")
          .then((response) {
        if (response.data.toString().contains("Success")) {
          AppMessage.successMessage(
              "An Email has been sent to your registered Email address");
        }
        return true;
      });
    } catch (e) {
      AppMessage.errorMessage(e.toString());
      rethrow;
    }
  }
}
