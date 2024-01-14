import '../../helpers/app_common.dart';
import '../../helpers/app_message.dart';
import '../../models/register_user_model.dart';
import '../../models/user_model.dart';
import '../../repository/auth_repo.dart';
import '../../utils/session_manager.dart';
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
  late final RegisterUserModel registerUserModel;
  late TextEditingController emailController;
  late TextEditingController userNameController;
  late TextEditingController passwordController;
  late TextEditingController mobileNumberController;
  late TextEditingController promoCodeController;
  late TextEditingController otpController;

  String get _userEmail => emailController.text;
  String get _userName => userNameController.text;
  String get _password => passwordController.text;
  String get _mobileNumber => mobileNumberController.text;
  String get _promoCode => mobileNumberController.text;
  String get _otpNumber => otpController.text;

  bool get _isRegisterFormValid =>
      _userEmailValid && _usernameValid && _passwordValid && _mobileNumberValid;

  bool get _userEmailValid => emailController.text.isNotEmpty;

  bool get _usernameValid => userNameController.text.isNotEmpty;

  bool get _passwordValid => passwordController.text.isNotEmpty;

  bool get _mobileNumberValid => mobileNumberController.text.isNotEmpty;

  bool get _otpValid =>
      otpController.text.isNotEmpty && otpController.text.length >= 4;

  bool get promoCodeEnable => _promoCodeEnable;
  bool _promoCodeEnable = false;

  bool get resendOTPEnable => _resendOTPEnable;
  bool _resendOTPEnable = false;

  int timerCount = 0;
  validator() {
    commit(state.copyWith(
        status: _isRegisterFormValid
            ? RegisterStatus.valid
            : RegisterStatus.invalid));
  }

  otpValidator() {
    commit(state.copyWith(
        status: _otpValid ? RegisterStatus.valid : RegisterStatus.invalid));
  }

  createController() {
    userNameController = TextEditingController();
    emailController = TextEditingController();
    passwordController = TextEditingController();
    mobileNumberController = TextEditingController();
    promoCodeController = TextEditingController();
    otpController = TextEditingController();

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
    otpController.addListener(() {
      otpValidator();
    });
    timerCount = 45;
    registerUserModel = RegisterUserModel(
        userName: _userName,
        emailId: _userEmail,
        contactNo1: _mobileNumber,
        password: _password,
        promoCode: _promoCode);
  }

  enablePromoCode() {
    _promoCodeEnable = true;
    commit(state.copyWith(
        status:
            promoCodeEnable ? RegisterStatus.valid : RegisterStatus.invalid));
  }

  Future requestDeviceRegistration() async {
    try {
      await _authRepository.requestDeviceRegistration().then((response) {
        if (response != null) {
          //save device code to preference
          pref.deviceCode =
              response.data["DeviceCode"] ?? response.data["Error"];
        }
      });
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> onSignInRequest() async {
    try {
      return await _authRepository
          .onSignInRequest(email: _userEmail, password: _password)
          .then((response) {
        Map<String, List<String>> headers = response.headers.map;
        pref.token = headers["token"]?.first;
        return true;
      });
    } catch (e) {
      AppMessage.errorMessage(e.toString());
      rethrow;
    }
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

  Future<bool> generateOTP() async {
    try {
      return await _authRepository
          .generateOTP(_mobileNumber)
          .then((response) async {
        if (response.data.toString().contains("Success")) {
          AppLogger.log("generateOTP response : success ");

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

  Future registerUser() async {
    try {
      return await _authRepository
          .registerUser(
              Fname: _userName,
              userName: _userEmail,
              emailId: _userEmail,
              password: _password,
              contact1: _mobileNumber,
              promoCode: _promoCode,
              otpNumber: _otpNumber)
          .then((response) async {
        if (response.data.toString().contains("Success")) {
          AppLogger.log("registerUser response : success ");
          AppMessage.successMessage(response.data);
        }
      });
    } catch (e) {
      AppMessage.errorMessage(e.toString());
      rethrow;
    }
  }

  Future verifyOTP() async {
    try {
      AppLogger.log("verifyOTP");
      return await _authRepository.verifyOTP(_otpNumber).then((response) async {
        if (response.data.toString().contains("Success")) {
          AppLogger.log("verifyOTP response : success ");
        }
      });
    } catch (e) {
      AppMessage.errorMessage(e.toString());
      rethrow;
    }
  }

  Future getUserDetails() async {
    try {
      await _authRepository.getUserDetail().then((response) {
        final userModel = UserModel.fromJson(response.data);
        SessionManager.instance.userModel = userModel;
        pref.userModel = userModel;
      });
    } catch (e) {
      AppMessage.errorMessage(e.toString());
      rethrow;
    }
  }

  Future getAllLMSCourseList() async {
    try {
      await _authRepository.getAllLMSCourseList().then((response) {});
    } catch (e) {
      AppMessage.errorMessage(e.toString());
      rethrow;
    }
  }

  enableResendButton() {
    _resendOTPEnable = true;
    AppLogger.log("enableResendButton :$_resendOTPEnable");
    commit(state.copyWith(
        status:
            resendOTPEnable ? RegisterStatus.valid : RegisterStatus.invalid));
  }

  disableResendOTPButton() {
    _resendOTPEnable = false;
    AppLogger.log("disableResendOTPButton :$_resendOTPEnable");
    commit(state.copyWith(
        status:
            _resendOTPEnable ? RegisterStatus.valid : RegisterStatus.invalid));
  }

  resendOTP() async {
    await generateOTP();
    timerCount = 45;
    _resendOTPEnable = false;
    AppLogger.log("resendOTP :$_resendOTPEnable");
    commit(state.copyWith(
        status:
            !_resendOTPEnable ? RegisterStatus.valid : RegisterStatus.invalid));
  }
}
