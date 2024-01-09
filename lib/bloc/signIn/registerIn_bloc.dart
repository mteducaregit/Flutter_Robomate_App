import 'package:flutter_bloc/flutter_bloc.dart';

import '../../helpers/app_common.dart';
import '../../repository/auth_repo.dart';
import '../../storage/app_shared_pref.dart';
import '../base_bloc.dart';

enum RegisterStatus {
  invalid,
  valid,
}

// State
class RegisterState {
  RegisterStatus status;

  RegisterState({
    this.status = RegisterStatus.invalid,
  });

  RegisterState copyWith({
    RegisterStatus? status,
  }) {
    return RegisterState(
      status: status ?? this.status,
    );
  }

  @override
  String toString() {
    return '''RegisterState { status: $status }''';
  }
}

class RegisterBloc extends BaseCubit<RegisterState> {
  RegisterBloc() : super(initialValue: RegisterState());

  final AuthRepository _authRepository = AuthRepository();

  late TextEditingController emailController;
  late TextEditingController userNameController;
  late TextEditingController passwordController;
  late TextEditingController mobileNumberController;
  late TextEditingController promoCodeController;

  String get _userEmail => emailController.text;
  String get _userName => userNameController.text;
  String get _password => passwordController.text;
  String get _mobileNumber => mobileNumberController.text;
  String get _promoCode => mobileNumberController.text;

  bool get _isRegisterFormValid =>
      _userEmailValid && _usernameValid && _passwordValid && _mobileNumberValid;

  bool get _userEmailValid => emailController.text.isNotEmpty;

  bool get _usernameValid => userNameController.text.isNotEmpty;

  bool get _passwordValid => passwordController.text.isNotEmpty;

  bool get _mobileNumberValid => mobileNumberController.text.isNotEmpty;

  bool get promoCodeEnable => _promoCodeEnable;
  bool _promoCodeEnable = false;

  validator() {
    commit(state.copyWith(
        status: _isRegisterFormValid
            ? RegisterStatus.valid
            : RegisterStatus.invalid));
  }

  createController() {
    userNameController = TextEditingController();
    emailController = TextEditingController();
    passwordController = TextEditingController();
    mobileNumberController = TextEditingController();
    promoCodeController = TextEditingController();

    userNameController.addListener(() {
      validator();
    });
    emailController.addListener(() {
      validator();
    });
    passwordController.addListener(() {
      validator();
    });
    mobileNumberController.addListener(() {
      validator();
    });
  }

  enablePromoCode() {
    _promoCodeEnable = true;
    commit(state.copyWith(
        status: promoCodeEnable
            ? RegisterStatus.valid
            : RegisterStatus.invalid));
  }
}
