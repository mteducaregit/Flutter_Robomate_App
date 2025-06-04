sealed class PincodeOneTimeState {}

class PincodeOneTimeInitial extends PincodeOneTimeState {}

class PincodeOneTimeShowLoader extends PincodeOneTimeState {}

class PincodeOneTimeHideLoader extends PincodeOneTimeState {}

class PincodeOneTimeNavigate extends PincodeOneTimeState {
  final String route;
  final Map<String, dynamic>? arguments;
  PincodeOneTimeNavigate({required this.route, this.arguments});
}

class PincodeOneTimeShowError extends PincodeOneTimeState {
  final String errorMessage;
  PincodeOneTimeShowError({required this.errorMessage});
}

class PincodeOneTimeShowSuccess extends PincodeOneTimeState {
  final String message;
  PincodeOneTimeShowSuccess({required this.message});
}
