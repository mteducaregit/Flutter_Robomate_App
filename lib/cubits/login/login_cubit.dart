import 'package:dio/dio.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:robomate/bloc/base_bloc.dart';
import 'package:mtcomman/models/app_config_model.dart';
import 'package:mtcomman/models/user_model.dart';
import 'package:robomate/repository/auth_repo.dart';
import 'package:robomate/utils/post_login.dart';
import 'package:mtcomman/utils/session_manager.dart';

part 'login_state.dart';

class LoginCubit extends BaseCubit<LoginState> {
  LoginCubit() : super(initialValue: LoginInitial());
  final AuthRepository _authRepository = AuthRepository();

  void login({required String email, required String password}) async {
    emit(LoginInitState());

    if (pref.isFirstOpen == true) {
      await registerDevice(); // Ensure this completes
      await getConfigs(); // Ensure this completes
    }

    try {
      Response response = await _authRepository.onSignInRequest(
        email: email,
        password: password,
      );
      Map<String, List<String>> headers = response.headers.map;
      pref.token = headers["token"]?.first;
      pref.userEmail = email;
      pref.userPassword = password;
      pref.isLoggedIn = true;
      emit(LoginResponeState(isValid: true));
    } catch (e) {
      emit(LoginResponeFailedState(errorMessage: e.toString()));
    }
  }

  Future<void> getUserDetails() async {
    try {
      await _authRepository.getUserDetail().then((response) {
        UserModel userModel = UserModel.fromJson(response.data);
        SessionManager.instance.userModel = userModel;
        if (userModel.productDetails != null) {
          SessionManager.instance.selectedProduct =
              userModel.productDetails!.first;
        }
        pref.userModel = userModel;
        return null;
      });
    } catch (e) {
      rethrow;
    }
  }

  Future<void> registerDevice() async {
    emit(DeviceRegisterInitState());
    try {
      final response = await _authRepository.requestDeviceRegistration();
      if (response != null) {
        final code = response.data["DeviceCode"] ?? response.data["Error"];
        pref.deviceCode = code;
      }
      emit(DeviceRegisteredSuccessState());
    } catch (e) {
      emit(DeviceRegisteredFailedState(
        errorMessage: "Failed to register device!",
      ));
    }
  }

  Future<void> getConfigs() async {
    emit(GetConfigurationInitState());
    try {
      final response = await _authRepository.getConfigurations();
      AppConfigurationResponse appConfigurationResponse =
          AppConfigurationResponse.fromJson(response.data);

      SessionManager.instance.appConfigurationModel =
          appConfigurationResponse.config;
      pref.appConfiguration = appConfigurationResponse;

      emit(GetConfigurationSuccessState());
    } catch (e) {
      emit(
        GetConfigurationFailedState(
            errorMessage: "Failed to fetch configurations!"),
      );
    }
  }

  Future<void> updateCheck() async {
    try {
      final info = await InAppUpdate.checkForUpdate();

      if (info.updateAvailability == UpdateAvailability.updateAvailable) {
        if (info.immediateUpdateAllowed) {
          final result = await InAppUpdate.performImmediateUpdate();
          switch (result) {
            case AppUpdateResult.userDeniedUpdate:
              emit(AppUpdateCheckDeniedState());
              break;
            case AppUpdateResult.inAppUpdateFailed:
              emit(
                AppUpdateCheckFailedState(
                  errorMessage: "In-app update failed.",
                ),
              );
              break;
            case AppUpdateResult.success:
              emit(AppUpdateCheckSuccessState());
              break;
            default:
              emit(
                AppUpdateCheckFailedState(
                  errorMessage: "Unexpected update result.",
                ),
              );
          }
        } else {
          emit(
            AppUpdateCheckFailedState(
              errorMessage: "Immediate update not allowed.",
            ),
          );
        }
      } else {
        emit(NoUpdateAvailableState());
      }
    } catch (e) {
      // FIXME
      // emit(AppUpdateCheckFailedState(
      //   errorMessage: "Failed to check for updates: ${e.toString()}",
      // ));
    }
  }

  void postLogin() async {
    emit(PostLoginStarted());
    PostLogin postLogin = PostLogin();
    await postLogin.mainMethod();
    emit(PostLoginCompleted());
  }
}
