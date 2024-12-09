part of 'welcome_bloc.dart';

sealed class KTWelcomeEvent {}

final class KTWelcomePassDataEvent extends KTWelcomeEvent {
  KTWelcomeModel data;
  String color;

  KTWelcomePassDataEvent({required this.data, required this.color});
}

final class KTWelcomeLoadAttemptEvent extends KTWelcomeEvent {}
final class KTWelcomeLoadTestModelEvent extends KTWelcomeEvent {}


final class KTWelcomeFetchQuestionsEvent extends KTWelcomeEvent {
  final WelcomeOneTimeBloc oneTimeBloc;
  KTWelcomeFetchQuestionsEvent({required this.oneTimeBloc});
}

final class KTWelcomeClickStartEvent extends KTWelcomeEvent {
  final WelcomeOneTimeBloc oneTimeBloc;

  KTWelcomeClickStartEvent({required this.oneTimeBloc});
}
