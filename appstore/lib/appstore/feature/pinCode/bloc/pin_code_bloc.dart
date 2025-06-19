import 'dart:convert';
import 'package:appstore/appstore/feature/pinCode/bloc/pin_code_event.dart';
import 'package:appstore/appstore/feature/pinCode/bloc/pin_code_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../helper/app_message.dart';
import '../../../repository/roboappstore_repositoryimpl.dart';
import 'package:robomate/storage/app_shared_pref.dart';
import '../event/pincode_one_time_bloc.dart';
import '../event/pincode_one_time_event.dart';
import '../pincodeModel.dart';

class PinCodeBloc extends Bloc<PinCodeEvent, PinCodeState> {
  final RoboAppstoreRepositoryImpl repository;

  PinCodeBloc({required this.repository}) : super(StateDataInitial()) {
    on<PinCodeEvent>((event, emit) async {
      switch (event) {
        case FetchStateData():
          await _fetchStateData(emit: emit, oneTimeBloc: event.oneTimeBloc);
          break;
      }
    });
  }
  Future<void> _fetchStateData({
    required Emitter<PinCodeState> emit,
    required PincodeOneTimeBloc oneTimeBloc,
  }) async {
    // showLoader(event.context);
    //  emit(StateDataLoading());
    oneTimeBloc.add(PincodeOneTimeShowLoaderEvent());
    try {
      // todo : getAppStoreUserDetailsByTokenID
      // todo : getCheckTransactionBlocking
      AppSharedPref pref = AppSharedPref.instance;
      var strpinCodeData = pref.pinCodeListData;
      if (strpinCodeData != null) {
        final data = json.decode(strpinCodeData);
        final stateModel = StateModel.fromJson(data);
        emit(StateDataLoaded(stateModel));
      } else {
        final stateModel = await repository.fetchStates();
        emit(StateDataLoaded(stateModel));
      }
    } catch (e) {
      AppMessage.errorMessage("Failed to load data");
      //  emit(StateDataError("Failed to load data"));
    } finally {
      Future.delayed(const Duration(seconds: 1), () {
        oneTimeBloc.add(PincodeOneTimeHideLoaderEvent());
        //  hideLoader(event.context);
      });
    }
  }
}
