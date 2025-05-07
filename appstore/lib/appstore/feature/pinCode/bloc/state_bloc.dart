import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/utils/session_manager.dart';
import 'package:robomate/storage/app_shared_pref.dart';

import '../../../helper/app_message.dart';
import '../../../helper/widgets/loader.dart';
import '../../../repository/roboappstore_repository.dart';
import '../pincodeModel.dart';
import 'state_event.dart';
import 'state_state.dart';

class StateBloc extends Bloc<StateEvent, StateDataState> {
  final RoboAppstoreRepository repository;

  StateBloc(this.repository) : super(StateDataInitial()) {
    on<FetchStateData>(_fetchStateData);
  }

  Future<void>  _fetchStateData(
      FetchStateData event, Emitter<StateDataState> emit) async {
    showLoader(event.context);
    //  emit(StateDataLoading());
    try {
      // todo : getAppStoreUserDetailsByTokenID
      // todo : getCheckTransactionBlocking
      AppSharedPref pref = AppSharedPref.instance;
      var strpinCodeData = pref.pinCodeListData;
      if(strpinCodeData!=null) {
        final data = json.decode(strpinCodeData);
        final stateModel = StateModel.fromJson(data);
        emit(StateDataLoaded(stateModel));
      }else{
        final stateModel =await repository.fetchStates();
        emit(StateDataLoaded(stateModel));
      }
    } catch (e) {
     AppMessage.errorMessage("Failed to load data");
      //  emit(StateDataError("Failed to load data"));
    }finally{
      Future.delayed(const Duration(seconds: 1), () {
        hideLoader(event.context);
      });

    }
  }
}
