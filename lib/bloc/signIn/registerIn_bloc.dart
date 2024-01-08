import 'package:flutter_bloc/flutter_bloc.dart';

import '../../helpers/app_common.dart';
import '../../repository/auth_repo.dart';
import '../../storage/app_shared_pref.dart';

enum RegisterInStatus {
  invalid,
  valid,
}

class BaseCubit<T> extends Cubit<T> {
  BaseCubit({required T initialValue}) : super(initialValue);
  AppSharedPref pref = AppSharedPref.instance;

  void commit(T state) => super.emit(state);
}

class RegisterInBloc extends BaseCubit<RegisterInStatus> {
  RegisterInBloc() : super(initialValue: RegisterInStatus.invalid);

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
    commit(_isRegisterFormValid
        ? RegisterInStatus.valid
        : RegisterInStatus.invalid);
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

  enablePromoCode() async {
    _promoCodeEnable = await true;
    emit(promoCodeEnable ? RegisterInStatus.valid : RegisterInStatus.invalid);
  }
}
