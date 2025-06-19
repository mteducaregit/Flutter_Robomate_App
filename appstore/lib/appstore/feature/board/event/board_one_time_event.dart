sealed class BoardOneTimeEvent {}

class BoardOneTimeShowLoaderEvent extends BoardOneTimeEvent {}

class BoardOneTimeHideLoaderEvent extends BoardOneTimeEvent {}

class BoardOneTimeNavigateEvent extends BoardOneTimeEvent {
  final String route;
  final Map<String, dynamic>? arguments;
  BoardOneTimeNavigateEvent({required this.route, this.arguments});
}

class BoardOneTimeErrorEvent extends BoardOneTimeEvent {
  final String errorMessage;
  BoardOneTimeErrorEvent({required this.errorMessage});
}

class BoardOneTimeSuccessEvent extends BoardOneTimeEvent {
  final String message;
  BoardOneTimeSuccessEvent({required this.message});
}
