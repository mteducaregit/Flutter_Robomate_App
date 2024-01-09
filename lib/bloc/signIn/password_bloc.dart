import 'package:flutter_bloc/flutter_bloc.dart';

import '../../helpers/app_common.dart';
import '../../helpers/app_message.dart';
import '../../repository/auth_repo.dart';
import '../../storage/app_shared_pref.dart';
import '../base_bloc.dart';

enum PasswordInStatus {
  invalid,
  valid,
}

// State
class PasswordInState {
  PasswordInStatus status;

  PasswordInState({
    this.status = PasswordInStatus.invalid,
  });

  PasswordInState copyWith({
    PasswordInStatus? status,
  }) {
    return PasswordInState(
      status: status ?? this.status,
    );
  }

  @override
  String toString() {
    return '''PasswordInState { status: $status }''';
  }
}

class PasswordBloc extends BaseCubit<PasswordInState> {
  PasswordBloc() : super(initialValue: PasswordInState());

  final AuthRepository _authRepository = AuthRepository();

  late TextEditingController emailController;

  String get _userEmail => emailController.text;

  bool get _userEmailValid => emailController.text.isNotEmpty;

  validator() {
    commit(state.copyWith(
        status: _userEmailValid
            ? PasswordInStatus.valid
            : PasswordInStatus.invalid));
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
