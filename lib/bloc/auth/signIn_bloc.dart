import 'package:path/path.dart';
import 'package:robomate/helpers/app_message.dart';
import 'package:robomate/helpers/db_helper/db_helper.dart';
import 'package:robomate/models/product_model.dart';
import 'package:robomate/models/user_batch_model.dart';
import 'package:robomate/models/user_model.dart';
import 'package:robomate/repository/auth_repo.dart';

import '../../helpers/app_common.dart';
import '../../models/app_config_model.dart';
import '../../models/course_model.dart';
import '../../models/demo_video_model.dart';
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

  Future<void> requestDeviceRegistration() async {
    try {
      await _authRepository.requestDeviceRegistration().then((response) {
        if (response != null) {
          //save device code to preference
          final code = response.data["DeviceCode"] ?? response.data["Error"];
          AppLogger.d(tag: "kbz.$context", data: code);
          pref.deviceCode = code;
        }
      });
    } catch (e) {
      rethrow;
    }
  }

  Future getConfiguration() async {
    try {
      await _authRepository.getConfigurations().then((response) {
        AppLogger.d(tag: "kbz.req.configuration" , data: response.data);
        AppConfigurationResponse appConfigurationResponse = AppConfigurationResponse.fromJson(response.data);
        final config = appConfigurationResponse.config;
        AppLogger.d(tag: "kbz.req.configuration.model" , data: config?.toJson());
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

        AppLogger.d(tag: "kbz.req.course" , data: response.data);
        final categoryResponse = CourseCategoryResponse.fromJson(response.data);
        AppLogger.d(tag: "kbz.req.course.obj" , data: categoryResponse.toJson());
        final add = categoryResponse.add ?? [];
        SessionManager.instance.listCourseCategory = add;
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
        AppLogger.d(tag: "kbz.req.login" , data: response.data);
        Map<String, List<String>> headers = response.headers.map;
        final token = headers["token"]?.first;
        AppLogger.d(tag: "kbz.req.login.token" , data: token);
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
        AppLogger.d(tag: "kbz.req.user.detail" , data: response.data);
        UserModel userModel = UserModel.fromJson(response.data);
        AppLogger.d(tag: "kbz.req.user.detail.obj" , data: userModel.toJson());
        SessionManager.instance.userModel = userModel;
        pref.userModel = userModel;
        AppLogger.d(tag: "kbz.req.user.detail.code" , data: userModel.userCode);
      });
    } catch (e) {
      AppMessage.errorMessage(e.toString());
      rethrow;
    }
  }

  Future<bool> getUserBatchDetails() async {
    try {
      return await _authRepository.getUserBatchDetails().then((response) async {

        AppLogger.d(tag: "kbz.req.user.batch" , data: response.data);
        UserBatchModelResponse userBatchResponse = UserBatchModelResponse.fromJson(response.data);
        List<UserBatchModel> add = userBatchResponse.addList ?? [];
        List<UserBatchModel> update  = userBatchResponse.updateList ?? [];

        List<UserBatchModel> listBatchModels = [];
        listBatchModels.addAll(add);
        listBatchModels.addAll(update);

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
        AppLogger.d(tag: "kbz.req.user.product" , data: response.data);
        ProductModelResponse productResponse = ProductModelResponse.fromJson(response.data);
        AppLogger.d(tag: "kbz.req.user.product.obj" , data: productResponse.toJson());
        final isUatUser = productResponse.isUatUser;
        final add = productResponse.addList ?? [];
        final update = productResponse.updateList ?? [];

        pref.isUATProduct = isUatUser;
        List<ProductModel> listProductModels = [];

        listProductModels.addAll(add);
        listProductModels.addAll(update);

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

        //save user product details to local db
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
        AppLogger.d(tag: "kbz.req.youtube" , data: response.data);

        final demoVideo = DemoYoutubeVideoModel.fromJson(response.data[0]);
        AppLogger.d(tag: "kbz.req.youtube.obj" , data: demoVideo);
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

    final userCode = SessionManager.instance.userModel.userCode;
    await DBHelper.deleteAllUserBatch(userCode);
    await DBHelper.saveUserBatchDetails(listBatchModel);
  }

  saveProductDetails(List<ProductModel> listProductModels) async {
    final userCode = SessionManager.instance.userModel.userCode;
    await DBHelper.deleteAllUserProduct(userCode);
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
