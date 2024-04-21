import 'dart:io';

import 'package:dio/dio.dart';
import 'package:robomate/helpers/app_message.dart';
import 'package:robomate/helpers/db_helper/db_helper.dart';
import 'package:robomate/models/product_model.dart';
import 'package:robomate/models/user_batch_model.dart';
import 'package:robomate/models/user_model.dart';
import '../../helpers/app_common.dart';
import '../../models/app_config_model.dart';
import 'package:robomate/repository/auth_repo.dart';
import '../../models/course_model.dart';
import '../../models/demo_video_model.dart';
import '../../network/app_exceptions.dart';
import '../../repository/home_repo.dart';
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
  final HomeRepository _homeRepository = HomeRepository();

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
    // get email from preference
    emailController.text = pref.userEmail ?? "";

    // get password from preference
    passwordController.text = pref.userPassword ?? "";

    //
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

  Future getAllLMSCourseList() async {
    try {
      return await _authRepository.getAllLMSCourseList().then((response) {
        final categoryResponse = CourseCategoryResponse.fromJson(response.data);
        SessionManager.instance.listCourseCategory = categoryResponse.add ?? [];
      });
    } catch (e) {
      AppMessage.errorMessage(e.toString());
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
        final userBatchResponse =
            UserBatchModelResponse.fromJson(response.data);
        List<UserBatchModel> listBatchModels = [];
        listBatchModels.addAll(userBatchResponse.addList ?? []);
        listBatchModels.addAll(userBatchResponse.updateList ?? []);
        //save user batch details to local db
        await saveUserDetails(listBatchModels);
        //
        SessionManager.instance.listBatchModel = listBatchModels;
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
        final productResponse = ProductModelResponse.fromJson(response.data);
        pref.isUATProduct = productResponse.isUatUser;
        List<ProductModel> listProductModels = [];

        listProductModels.addAll(productResponse.addList ?? []);
        listProductModels.addAll(productResponse.updateList ?? []);
        //

        SessionManager.instance.listProductModel = listProductModels;
        if (listProductModels.isNotEmpty) {
          pref.selectedProduct = listProductModels.first;
          SessionManager.instance.selectedProduct = listProductModels.first;
          pref.productStartDate =
              pref.selectedProduct?.validityStartDate.toString();
          pref.productEndDate =
              pref.selectedProduct?.validityEndDate.toString();
        }

        if (productResponse.addList != null) {
          for (var addList in productResponse.addList ?? []) {
            pref.isStoreEnabled = addList.isStoreEnabled ?? false;
            pref.isGroupEnabled = addList.isGroupEnabled ?? false;
            pref.lectureScheduleType =
                addList.lectureScheduleType == 0 ? false : true;
            pref.marketingAnalyticsAppsflyerEnabled =
                addList.marketingAnalyticsAppsflyerEnabled;
            pref.isShareShow = addList.isShareShow;
            pref.isVideoSlowLoadingShow = addList.isVideoSlowLoadingShow;
            pref.isTestNative = addList.isTestNative;
            pref.isDynamicTestEnabled = addList.isDynamicTestEnabled;
            pref.isBooksEnabled = addList.isBooksEnabled;
            pref.isPerformanceEnabled = addList.isPerformanceEnabled;
            pref.isSubjectivePaperUploadEnabled =
                addList.isSubjectivePaperUploadEnabled;
            pref.isMessageEnabled = addList.isMessageEnabled;
            pref.isDownloadContentStructure =
                addList.isDownloadContentstructure;
            pref.isDownloadTest = addList.isDownloadTest;
            pref.isDownloadLecture = addList.isDownloadLecture;
            pref.isDownloadTestActivation = addList.isDownloadTestActivation;
            pref.isTestomaniaEnabled = false;
            pref.isReferalShow = addList.isReferalShow;
            pref.isQrScannerShow = addList.isQrScannerShow;
          }
        }

        //save user batch details to local db
        await saveProductDetails(listProductModels);
        return true;
      });
    } catch (e) {
      AppMessage.errorMessage(e.toString());
      rethrow;
    }
  }

  Future<bool> demoYoutubeVideo() async {
    try {
      return await _homeRepository.demoYoutubeVideo().then((response) {
        final demoVideo = DemoYoutubeVideoModel.fromJson(response.data[0]);
        saveYoutubeFreeVideos(demoVideo);
        AppLogger.log("demo Video : ${demoVideo.data.tblst.toString()}");
        return true;
      });
    } catch (e) {
      AppMessage.errorMessage(e.toString());
      return true;
    }
  }

  saveYoutubeFreeVideos(DemoYoutubeVideoModel demoYoutubeVideoModel) async {
    await DBHelper.saveYoutubeFreeVideos(demoYoutubeVideoModel);
  }

  saveUserDetails(List<UserBatchModel> listBatchModel) async {
    await DBHelper.deleteAllUserBatch(
        SessionManager.instance.userModel.userCode);
    await DBHelper.saveUserBatchDetails(listBatchModel);
  }

  saveProductDetails(List<ProductModel> listProductModels) async {
    await DBHelper.deleteAllUserProduct(
        SessionManager.instance.userModel.userCode);
    await DBHelper.saveUserProductDetails(listProductModels);
  }

  changeTermsAndCondition(bool value) {
    _isTermAndCondition = value;
    commit(state.copyWith(
        status:
            _isTermAndCondition ? SignInStatus.valid : SignInStatus.invalid));
    AppLogger.log("isTermsAndCondition:  $_isTermAndCondition");
  }
}
