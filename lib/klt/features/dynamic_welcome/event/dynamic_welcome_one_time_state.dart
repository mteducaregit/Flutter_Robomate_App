part of 'dynamic_welcome_one_time_bloc.dart';

// 1. PassQuestions ( model )
// 2. Navigate ( route, arguments )
// 3. SnackBar ( message )
// 4. WillUpdate ( Y,N )
// 5. Loading
// 6. NotAvailable ( OK )

sealed class DynamicWelcomeOneTimeState {}

final class DynamicWelcomeOneTimeInitial extends DynamicWelcomeOneTimeState {}

final class DynamicWelcomeOneTimePassQuestions extends DynamicWelcomeOneTimeState {
  final KTDynamicQuestionsModel data;
final int? onlineAssignmentId;
  DynamicWelcomeOneTimePassQuestions({required this.data ,required this.onlineAssignmentId  });
}

final class DynamicWelcomeOneTimeNavigate extends DynamicWelcomeOneTimeState {
  final String route;
  Map<String, String>? arguments;

  DynamicWelcomeOneTimeNavigate({required this.route, this.arguments});
}

final class DynamicWelcomeOneTimeSnackBar extends DynamicWelcomeOneTimeState {
  final String message;

  DynamicWelcomeOneTimeSnackBar({required this.message});
}

final class DynamicWelcomeOneTimeLoadingDialog extends DynamicWelcomeOneTimeState {
  final bool shouldShow;

  DynamicWelcomeOneTimeLoadingDialog({required this.shouldShow});
}
final class DynamicWelcomeOneTimeTestUpdateAlertDialog extends DynamicWelcomeOneTimeState {
  final bool shouldShow;

  DynamicWelcomeOneTimeTestUpdateAlertDialog({required this.shouldShow});
}
final class DynamicWelcomeOneTimeWillUpdateDialog extends DynamicWelcomeOneTimeState {
  final bool shouldShow;

  DynamicWelcomeOneTimeWillUpdateDialog({required this.shouldShow});
}

final class DynamicWelcomeOneTimeNotAvailableDialog extends DynamicWelcomeOneTimeState {
  final bool shouldShow;

  DynamicWelcomeOneTimeNotAvailableDialog({required this.shouldShow});
}

