import 'dart:convert';

import 'package:appstore/appstore/feature/pinCode/pincodeModel.dart';
import 'package:appstore/appstore/repository/roboappstore_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/appstore/feature/pincode/bloc/pincoderenew_event.dart';
import 'package:robomate/appstore/feature/pincode/bloc/pincoderenew_state.dart';

import '../../../../helpers/app_message.dart';
import '../../../../storage/app_shared_pref.dart';
import '../../../repository/roboappstore_repositoryimpl.dart';
import '../event/pincode_one_time_bloc.dart';
import '../event/pincode_one_time_event.dart';

class PincoderenewBloc extends Bloc<PincoderenewEvent, PincoderenewState> {
  final RoboAppstoreRepositoryImpl repository;

  PincoderenewBloc({required this.repository}) : super(StateDataInitial()) {
    on<PincoderenewEvent>((event, emit) async {
      switch (event) {
        case FetchStateData():
          await _fetchStateData(emit: emit, oneTimeBloc: event.oneTimeBloc);
          break;
      }
    });
  }
  Future<void> _fetchStateData({
    required Emitter<PincoderenewState> emit,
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
