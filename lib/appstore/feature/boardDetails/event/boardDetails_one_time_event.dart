sealed class BoardDetailsOneTimeEvent {}

class BoardDetailsOneTimeShowLoaderEvent extends BoardDetailsOneTimeEvent {}

class BoardDetailsOneTimeHideLoaderEvent extends BoardDetailsOneTimeEvent {}

class BoardDetailsOneTimeNavigateEvent extends BoardDetailsOneTimeEvent {
  final String route;
  final Map<String, dynamic>? arguments;
  BoardDetailsOneTimeNavigateEvent({required this.route, this.arguments});
}

class BoardDetailsOneTimeErrorEvent extends BoardDetailsOneTimeEvent {
  final String errorMessage;
  BoardDetailsOneTimeErrorEvent({required this.errorMessage});
}

class BoardDetailsOneTimeSuccessEvent extends BoardDetailsOneTimeEvent {
  final String message;
  BoardDetailsOneTimeSuccessEvent({required this.message});
}
