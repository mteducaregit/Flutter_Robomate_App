sealed class BoardOneTimeState {}

class BoardOneTimeInitial extends BoardOneTimeState {}

class BoardOneTimeShowLoader extends BoardOneTimeState {}

class BoardOneTimeHideLoader extends BoardOneTimeState {}

class BoardOneTimeNavigate extends BoardOneTimeState {
  final String route;
  final Map<String, dynamic>? arguments;
  BoardOneTimeNavigate({required this.route, this.arguments});
}

class BoardOneTimeShowError extends BoardOneTimeState {
  final String errorMessage;
  BoardOneTimeShowError({required this.errorMessage});
}

class BoardOneTimeShowSuccess extends BoardOneTimeState {
  final String message;
  BoardOneTimeShowSuccess({required this.message});
}
