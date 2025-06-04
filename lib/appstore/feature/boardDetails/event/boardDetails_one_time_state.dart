sealed class BoardDetailsOneTimeState {}

class BoardDetailsOneTimeInitial extends BoardDetailsOneTimeState {}

class BoardDetailsOneTimeShowLoader extends BoardDetailsOneTimeState {}

class BoardDetailsOneTimeHideLoader extends BoardDetailsOneTimeState {}

class BoardDetailsOneTimeNavigate extends BoardDetailsOneTimeState {
  final String route;
  final Map<String, dynamic>? arguments;
  BoardDetailsOneTimeNavigate({required this.route, this.arguments});
}

class BoardDetailsOneTimeShowError extends BoardDetailsOneTimeState {
  final String errorMessage;
  BoardDetailsOneTimeShowError({required this.errorMessage});
}

class BoardDetailsOneTimeShowSuccess extends BoardDetailsOneTimeState {
  final String message;
  BoardDetailsOneTimeShowSuccess({required this.message});
}
