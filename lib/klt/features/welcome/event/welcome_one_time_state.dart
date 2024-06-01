part of 'welcome_one_time_bloc.dart';

// 1. PassQuestions ( model )
// 2. Navigate ( route, arguments )
// 3. SnackBar ( message )
// 4. WillUpdate ( Y,N )
// 5. Loading
// 6. NotAvailable ( OK )

sealed class WelcomeOneTimeState {}

final class WelcomeOneTimeInitial extends WelcomeOneTimeState {}

final class WelcomeOneTimePassQuestions extends WelcomeOneTimeState {
  final KTQuestionsModel data;

  WelcomeOneTimePassQuestions({required this.data});
}

final class WelcomeOneTimeNavigate extends WelcomeOneTimeState {
  final String route;
  Map<String, String>? arguments;

  WelcomeOneTimeNavigate({required this.route, this.arguments});
}

final class WelcomeOneTimeSnackBar extends WelcomeOneTimeState {
  final String message;

  WelcomeOneTimeSnackBar({required this.message});
}

final class WelcomeOneTimeLoadingDialog extends WelcomeOneTimeState {
  final bool shouldShow;

  WelcomeOneTimeLoadingDialog({required this.shouldShow});
}

final class WelcomeOneTimeWillUpdateDialog extends WelcomeOneTimeState {
  final bool shouldShow;

  WelcomeOneTimeWillUpdateDialog({required this.shouldShow});
}

final class WelcomeOneTimeNotAvailableDialog extends WelcomeOneTimeState {
  final bool shouldShow;

  WelcomeOneTimeNotAvailableDialog({required this.shouldShow});
}

