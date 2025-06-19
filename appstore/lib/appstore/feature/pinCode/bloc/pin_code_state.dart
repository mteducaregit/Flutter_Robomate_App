import 'package:appstore/appstore/feature/pinCode/pincodeModel.dart';
import 'package:equatable/equatable.dart';

abstract class PinCodeState extends Equatable {
  @override
  List<Object?> get props => [];
}

class StateDataInitial extends PinCodeState {}

/*class StateDataLoading extends StateDataState {}*/

class StateDataLoaded extends PinCodeState {
  final StateModel stateModel;
  StateDataLoaded(this.stateModel);
}

/*class StateDataError extends StateDataState {
  final String message;
  StateDataError(this.message);
}*/
