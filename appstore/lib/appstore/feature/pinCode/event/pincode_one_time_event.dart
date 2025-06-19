sealed class PincodeOneTimeEvent {}

class PincodeOneTimeShowLoaderEvent extends PincodeOneTimeEvent {}

class PincodeOneTimeHideLoaderEvent extends PincodeOneTimeEvent {}

class PincodeOneTimeNavigateEvent extends PincodeOneTimeEvent {
  final String route;
  final Map<String, dynamic>? arguments;
  PincodeOneTimeNavigateEvent({required this.route, this.arguments});
}

class PincodeOneTimeErrorEvent extends PincodeOneTimeEvent {
  final String errorMessage;
  PincodeOneTimeErrorEvent({required this.errorMessage});
}

class PincodeOneTimeSuccessEvent extends PincodeOneTimeEvent {
  final String message;
  PincodeOneTimeSuccessEvent({required this.message});
}
