part of 'welcome_one_time_bloc.dart';

// 1. PassQuestions ( model )
// 2. Navigate ( route, arguments )
// 3. SnackBar ( message )
// 4. WillUpdate ( Y,N )
// 5. Loading
// 6. NotAvailable ( OK )

sealed class WelcomeOneTimeEvent {}

final class WelcomeOneTimePassQuestionsEvent extends WelcomeOneTimeEvent {
  final KTQuestionsModel model;

  WelcomeOneTimePassQuestionsEvent({required this.model});
}

final class WelcomeOneTimeNavigateEvent extends WelcomeOneTimeEvent {
  final String route;
  final Map<String, String>? arguments;

  WelcomeOneTimeNavigateEvent({required this.route, required this.arguments});
}

final class WelcomeOneTimeSnackBarEvent extends WelcomeOneTimeEvent {
  final String message;

  WelcomeOneTimeSnackBarEvent({required this.message});
}

final class WelcomeOneTimeWillUpdateEvent extends WelcomeOneTimeEvent {
  final bool shouldShow;

  WelcomeOneTimeWillUpdateEvent({required this.shouldShow});
}

final class WelcomeOneTimeLoadingEvent extends WelcomeOneTimeEvent {
  final bool shouldShow;

  WelcomeOneTimeLoadingEvent({required this.shouldShow});
}

final class WelcomeOneTimeNotAvailableEvent extends WelcomeOneTimeEvent {
  final bool shouldShow;

  WelcomeOneTimeNotAvailableEvent({required this.shouldShow});
}
