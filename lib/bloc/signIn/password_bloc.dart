import 'package:flutter_bloc/flutter_bloc.dart';

import '../../helpers/app_common.dart';
import '../../helpers/app_message.dart';
import '../../repository/auth_repo.dart';
import '../../repository/password_repo.dart';
import '../../storage/app_shared_pref.dart';
import '../base_bloc.dart';

enum PasswordStatus {
  invalid,
  valid,
}

// State
class PasswordState {
  PasswordStatus status;

  PasswordState({
    this.status = PasswordStatus.invalid,
  });

  PasswordState copyWith({
    PasswordStatus? status,
  }) {
    return PasswordState(
      status: status ?? this.status,
    );
  }

  @override
  String toString() {
    return '''PasswordState { status: $status }''';
  }
}

class PasswordBloc extends BaseCubit<PasswordState> {
  PasswordBloc() : super(initialValue: PasswordState());

  final PasswordRepository _passwordRepository = PasswordRepository();
  final AuthRepository _authRepository = AuthRepository();

  late TextEditingController emailController;

  String get _userEmail => emailController.text;

  bool get _userEmailValid => emailController.text.isNotEmpty;

  validator() {
    commit(state.copyWith(
        status:
            _userEmailValid ? PasswordStatus.valid : PasswordStatus.invalid));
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
          AppLogger.log("userAuthByDeviceId response : success ");
          return true;
        } else {
          return false;
        }
      });
    } catch (e) {
      AppMessage.errorMessage(e.toString());
      rethrow;
    }
  }

  Future<bool> forgotPassword() async {
    try {
      return await _passwordRepository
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
