import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:robomate/klt/features/answers/model/answer_model.dart';
import 'package:robomate/klt/features/summary/event/summary_one_time_bloc.dart';
import 'package:robomate/klt/features/summary/model/summary_model.dart';
import 'package:mtcomman/utils/mt_constants.dart';
import 'package:robomate/routes/routes.dart';
import 'package:mtcomman/storage/app_shared_pref.dart';
import 'package:mtcomman/utils/session_manager.dart';

import 'package:mtcomman/utils/enums/sub_scription_type.dart';
import '../../../repository/test_module_repo.dart';

part 'summary_event.dart';
part 'summary_state.dart';

class KTSummaryBloc extends Bloc<KTSummaryEvent, KTSummaryState> {
  TestModuleRepository repository;

  KTSummaryBloc({required this.repository})
      : super(KTSummaryState(
            data: SummaryModel.initial(),
            username: '',
            enabledViewSolution: false)) {
    on<KTSummaryEvent>((event, emit) async {
      switch (event) {
        case KTSummarySetDataEvent():
          await _setData(emitter: emit, data: event.data);
          break;
        case KTSummarySyncDataEvent():
          await _syncData(emitter: emit, oneTimeBloc: event.oneTimeBloc);
          break;
        case KTSummaryClickViewEvent():
          await _onClickView(oneTimeBloc: event.oneTimeBloc);
          break;
      }
    });
  }

  Future<void> _setData(
      {required Emitter<KTSummaryState> emitter,
      required SummaryModel data}) async {
    final sharedPref = AppSharedPref.instance;
    String name = SessionManager.instance.userModel.firstName ?? '';
    emitter(state.setData(data: data));
    emitter(state.setUsername(name: name));
    bool isUnlocked = sharedPref.keyUnlockContentUserProduct ?? false;
    bool isEOM = state.data.testTypeCode == MtConstants.contentTypeCodeEOM;
    bool isR = state.data.solutionStatus == 'R' || state.data.solutionStatus == 'null';
    final productSubscriptionType = sharedPref.productSubscriptionType;
    bool premium = productSubscriptionType
        .toString()
        .equalsIgnoreCase(SubScriptionType.PRIMIUM.getStringName);
    bool premiumPlus = productSubscriptionType
        .toString()
        .equalsIgnoreCase(SubScriptionType.PRIMIUMPLUS.getStringName);
    bool isPremiumUser = premium || premiumPlus;

    if (!isUnlocked) {
      if (isEOM || isR) {
        emitter(state.setEnabledSolution(enabled: true));
      } else {
        emitter(state.setEnabledSolution(enabled: isPremiumUser));
      }
    }
  }

  Future<void> _syncData(
      {required Emitter<KTSummaryState> emitter,
      required SummaryOneTimeBloc oneTimeBloc}) async {
    final session = SessionManager.instance;
    final sharedPref = AppSharedPref.instance;

    final connection = await (Connectivity().checkConnectivity());
    bool hasConnection = connection != ConnectivityResult.none;

    if (hasConnection) {
      // todo : check with Android with log
      final testCode = state.data.testCode;
      final userCode = sharedPref.userModel?.userCode ?? '';
      final productCode = session.selectedProduct.productCode;
      // todo : start service
      /*
       public static void startActionStudentTestUpload(Context context, String testCode, String productCode, String userCode) {
        Intent intent = new Intent(context, MTDataSyncService.class);
        intent.setAction(ACTION_UPLOAD_USER_TEST);
        intent.putExtra(EXTRA_PARAM1, testCode);
        intent.putExtra(EXTRA_PARAM2, productCode);
        intent.putExtra(EXTRA_PARAM3, userCode);
        context.startService(intent);
    }
      * */
      oneTimeBloc
          .add(SummaryOneTimeSnackEvent(message: 'Need to sync with SERVICE'));
    } else {
      String message =
          "It seems you not connected to internet. \nPlease connect to internet and logout &amp; login again to auto-sync your test details.";
      oneTimeBloc
          .add(SummaryOneTimeOkDialogEvent(message: message, shouldShow: true));
    }
  }

  Future<void> _onClickView({required SummaryOneTimeBloc oneTimeBloc}) async {
    KTAnswerModel model = KTAnswerModel.wrap(data: state.data);
    oneTimeBloc.add(SummaryOneTimePassAnswersEvent(model: model));
    oneTimeBloc.add(SummaryOneTimeNavigateEvent(
        route: Routes.testAnswersScreen, arguments: null));
  }
}
