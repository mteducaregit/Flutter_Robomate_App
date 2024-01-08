import 'package:robomate/helpers/app_message.dart';
import 'package:robomate/helpers/db_helper.dart';
import 'package:robomate/models/user_batch_model.dart';
import 'package:robomate/models/user_model.dart';
import '../../helpers/app_common.dart';
import '../../models/app_config_model.dart';
import 'package:robomate/repository/auth_repo.dart';
import '../../utils/session_manager.dart';
import '../base_bloc.dart';

enum SignInStatus {
  invalid,
  valid,
}

// State
class SignInState {
  SignInStatus status;

  SignInState({
    this.status = SignInStatus.invalid,
  });

  SignInState copyWith({
    SignInStatus? status,
  }) {
    return SignInState(
      status: status ?? this.status,
    );
  }

  @override
  String toString() {
    return '''SignInState { status: $status }''';
  }
}

//Bloc
class SignInBloc extends BaseCubit<SignInState> {
  SignInBloc() : super(initialValue: SignInState());

  final AuthRepository _authRepository = AuthRepository();
  late TextEditingController emailController;
  late TextEditingController passwordController;

  String get _username => emailController.text;

  String get _password => passwordController.text;

  bool get _isSigInInFormValid => _usernameValid && _passwordValid;

  bool get _usernameValid => emailController.text.isNotEmpty;

  bool get _passwordValid => passwordController.text.isNotEmpty;
  bool get isTermAndCondition => _isTermAndCondition;
  bool _isTermAndCondition = false;

  validator() {
    commit(state.copyWith(
        status:
            _isSigInInFormValid ? SignInStatus.valid : SignInStatus.invalid));
  }

  createController() {
    emailController = TextEditingController();
    passwordController = TextEditingController();
    emailController.addListener(() {
      validator();
    });
    passwordController.addListener(() {
      validator();
    });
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

  Future getConfiguration() async {
    try {
      await _authRepository.getConfigurations().then((response) {
        AppConfigurationResponse appConfigurationResponse =
            AppConfigurationResponse.fromJson(response.data);
        SessionManager.instance.appConfigurationModel =
            appConfigurationResponse.config;
        //save configuration to preference
        pref.appConfiguration = appConfigurationResponse;
      });
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> onSignInRequest() async {
    try {
      return await _authRepository
          .onSignInRequest(email: _username, password: _password)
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

  Future<bool> getUserBatchDetails() async {
    try {
      return await _authRepository.getUserBatchDetails().then((response) async {
        //save user batch details to local db
        await saveUserDetails(response.data);
        //
        final listUserBatchModel = await DBHelper.getUserBatchDetails(
            SessionManager.instance.userModel.userCode);
        SessionManager.instance.listBatchModel = listUserBatchModel;
        return true;
      });
    } catch (e) {
      AppMessage.errorMessage(e.toString());
      rethrow;
    }
  }

  Future<bool> getUserProductDetails() async {
    try {
      return await _authRepository
          .getUserProductDetails()
          .then((response) async {
        //save user batch details to local db
        await saveProductDetails(response.data);
        return true;
      });
    } catch (e) {
      AppMessage.errorMessage(e.toString());
      rethrow;
    }
  }

  saveUserDetails(Map<String, dynamic> data) async {
    await DBHelper.deleteAllUserBatch(
        SessionManager.instance.userModel.userCode);
    if (data["add"] != null) {
      await DBHelper.saveUserBatchDetails(data["add"]);
    }
    if (data["upd"] != null) {
      await DBHelper.saveUserBatchDetails(data["upd"]);
    }
  }

  saveProductDetails(Map<String, dynamic> data) async {
    // await DBHelper.deleteAllUserProduct(
    //     SessionManager.instance.userModel.userCode);
    // if (data["add"] != null) {
    //   await DBHelper.saveUserBatchDetails(data["add"]);
    // }
    // if (data["upd"] != null) {
    //   await DBHelper.saveUserBatchDetails(data["upd"]);
    // }
  }

  changeTermsAndCondition(bool value) async {
    _isTermAndCondition = value;
    commit(state.copyWith(
        status:
            _isTermAndCondition ? SignInStatus.valid : SignInStatus.invalid));
    AppLogger.log("isTermsAndCondition:  ${_isTermAndCondition}");
  }
}
