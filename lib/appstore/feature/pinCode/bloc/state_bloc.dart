import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/appstore/repository/roboappstore_repository.dart';
import '../../../../storage/app_shared_pref.dart';
import '../pincodeModel.dart';
import 'state_event.dart';
import 'state_state.dart';

class StateBloc extends Bloc<StateEvent, StateDataState> {
  final RoboAppstoreRepository repository;

  StateBloc(this.repository) : super(StateDataInitial()) {
    on<FetchStateData>(_fetchStateData);
  }

  void _fetchStateData(
      FetchStateData event, Emitter<StateDataState> emit) async {
    emit(StateDataLoading());
    try {
      AppSharedPref pref = AppSharedPref.instance;
      var strpinCodeData = pref.pinCodeListData;
      if(strpinCodeData!=null) {
        final data = json.decode(strpinCodeData);
        final stateModel = StateModel.fromJson(data);
        //await repository.fetchStates();

        emit(StateDataLoaded(stateModel));
      }else{
        final stateModel =await repository.fetchStates();
        emit(StateDataLoaded(stateModel));
      }
    } catch (e) {
      emit(StateDataError("Failed to load data"));
    }
  }
}
