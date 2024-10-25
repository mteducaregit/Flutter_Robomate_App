import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:intl/intl.dart';
import '../../helpers/app_message.dart';
import '../../helpers/db_helper/test_db_helper.dart';
import '../../models/app_config_model.dart';
import '../../models/dynamic_test_tile_model.dart';
import '../../models/product_content_details_model.dart';
import '../../repository/auth_repo.dart';
import '../../repository/test_repo.dart';
import '../base_bloc.dart';

enum DynamicTestWelcomeStatus {
  invalid,
  valid,
}

// State
class DynamicTestWelcomeState {
  DynamicTestWelcomeStatus status;
  List<bool>? testTabList;
  List<ProductContentDetailModel>? testList;
  List<String>? testDataList;
  String? testType;

  String? testTimeMessage ;
bool? isVisibleTestTimeMessage;
bool? enableBtnStart;
  DynamicTestWelcomeState({
    this.status = DynamicTestWelcomeStatus.invalid,
    this.testTabList,
    this.testList,
    this.testDataList,
    this.testType,
    this.testTimeMessage,
    this.isVisibleTestTimeMessage,
    this.enableBtnStart
  });

  DynamicTestWelcomeState copyWith({
    DynamicTestWelcomeStatus? status,
    List<bool>? testTabList,
    List<ProductContentDetailModel>? testList,
    List<String>? testDataList,
    String? testType,
    String? testTimeMessage,
    bool? isVisibleTestTimeMessage,
    bool? enableBtnStart
  }) {
    return DynamicTestWelcomeState(
      status: status ?? this.status,
      testTabList: testTabList ?? this.testTabList,
      testList: testList ?? this.testList,
      testDataList: testDataList ?? this.testDataList,
      testType: testType ?? this.testType,
        testTimeMessage:testTimeMessage ?? this.testTimeMessage,
        isVisibleTestTimeMessage : isVisibleTestTimeMessage ?? this.isVisibleTestTimeMessage,
        enableBtnStart: enableBtnStart ?? this.enableBtnStart
    );
  }

  @override
  String toString() {
    return 'DynamicTestWelcomeState { status: $status }';
  }
}

class DynamicTestWelcomeBloc extends BaseCubit<DynamicTestWelcomeState> {
  DynamicTestWelcomeBloc() : super(initialValue: DynamicTestWelcomeState());
  final TestRepository _testRepository = TestRepository();
bool? isDownloadQuestions;
  final DateFormat formatter = DateFormat('yyyy-MM-dd');
  final connectivityResult = Connectivity().checkConnectivity();
  final AuthRepository _authRepository = AuthRepository();


  Future<bool> onSignInRequest() async {
    try {
      return await _authRepository
          .onSignInRequest(
          email: pref.userEmail.toString(),
          password: pref.userPassword.toString())
          .then((response) {
        Map<String, List<String>> headers = response.headers.map;
        pref.token = headers["token"]?.first;
        return true;
      });
    } catch (e) {
      AppMessage.errorMessage(e.toString());
      return false;
    }
  }
isDownloadQuestion(int? onlineStudentAssignmentID)
async{
  isDownloadQuestions= await  TestDBHelper.getIsDownloadQuestions(onlineStudentAssignmentID);
}
  Future<void> setStartAndEndTestTime() async{
if(connectivityResult != ConnectivityResult.none) {
  commit(
      state.copyWith(isVisibleTestTimeMessage: false, enableBtnStart: false));

  onSignInRequest().then((value) async {
    if (value) {

    }
  });
}else
  {
    commit(
        state.copyWith(testTimeMessage: "Internet connection unavailable."));
    await _authRepository.getConfigurations().then((response) {
      AppConfigurationResponse appConfigurationResponse = AppConfigurationResponse.fromJson(response.data);

    });
  }
  }
}
