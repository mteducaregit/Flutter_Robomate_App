import 'package:equatable/equatable.dart';

import '../pincodeModel.dart';

abstract class StateDataState extends Equatable {
  @override
  List<Object?> get props => [];
}

class StateDataInitial extends StateDataState {}

/*class StateDataLoading extends StateDataState {}*/

class StateDataLoaded extends StateDataState {
  final StateModel stateModel;
  StateDataLoaded(this.stateModel);
}

/*class StateDataError extends StateDataState {
  final String message;
  StateDataError(this.message);
}*/
