part of 'dynamic_welcome_one_time_bloc.dart';

// 1. PassQuestions ( model )
// 2. Navigate ( route, arguments )
// 3. SnackBar ( message )
// 4. WillUpdate ( Y,N )
// 5. Loading
// 6. NotAvailable ( OK )

sealed class DynamicWelcomeOneTimeEvent {}

final class DynamicWelcomeOneTimePassQuestionsEvent extends DynamicWelcomeOneTimeEvent {
  final KTDynamicQuestionsModel model;
final int? onlineAssignmentId;
  DynamicWelcomeOneTimePassQuestionsEvent({required this.model , required this.onlineAssignmentId});
}

final class DynamicWelcomeOneTimeNavigateEvent extends DynamicWelcomeOneTimeEvent {
  final String route;
  final Map<String, String>? arguments;

  DynamicWelcomeOneTimeNavigateEvent({required this.route, required this.arguments});
}

final class DynamicWelcomeOneTimeSnackBarEvent extends DynamicWelcomeOneTimeEvent {
  final String message;

  DynamicWelcomeOneTimeSnackBarEvent({required this.message});
}
final class DynamicWelcomeOneTimeShowUpdaterAlertEvent extends DynamicWelcomeOneTimeEvent {
  final bool shouldShow;

  DynamicWelcomeOneTimeShowUpdaterAlertEvent({required this.shouldShow});
}

final class DynamicWelcomeOneTimeWillUpdateEvent extends DynamicWelcomeOneTimeEvent {
  final bool shouldShow;

  DynamicWelcomeOneTimeWillUpdateEvent({required this.shouldShow});
}

final class DynamicWelcomeOneTimeLoadingEvent extends DynamicWelcomeOneTimeEvent {
  final bool shouldShow;

  DynamicWelcomeOneTimeLoadingEvent({required this.shouldShow});
}

final class DynamicWelcomeOneTimeNotAvailableEvent extends DynamicWelcomeOneTimeEvent {
  final bool shouldShow;

  DynamicWelcomeOneTimeNotAvailableEvent({required this.shouldShow});
}
