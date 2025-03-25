import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/appstore/repository/roboappstore_repository.dart';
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
      final stateModel = await repository.fetchStates();
      emit(StateDataLoaded(stateModel));
    } catch (e) {
      emit(StateDataError("Failed to load data"));
    }
  }
}
