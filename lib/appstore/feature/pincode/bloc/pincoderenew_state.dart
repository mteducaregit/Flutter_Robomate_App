import 'package:appstore/appstore/feature/pinCode/pincodeModel.dart';
import 'package:equatable/equatable.dart';

abstract class PincoderenewState extends Equatable {
  @override
  List<Object?> get props => [];
}

class StateDataInitial extends PincoderenewState {}

/*class StateDataLoading extends StateDataState {}*/

class StateDataLoaded extends PincoderenewState {
  final StateModel stateModel;
  StateDataLoaded(this.stateModel);
}

/*class StateDataError extends StateDataState {
  final String message;
  StateDataError(this.message);
}*/
