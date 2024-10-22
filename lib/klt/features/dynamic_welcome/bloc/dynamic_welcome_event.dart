part of 'dynamic_welcome_bloc.dart';

sealed class KTDynamicWelcomeEvent {}

final class KTDynamicWelcomePassDataEvent extends KTDynamicWelcomeEvent {
  KTDynamicWelcomeModel data;
  String color;

  KTDynamicWelcomePassDataEvent({required this.data, required this.color});
}

final class KTDynamicWelcomeLoadAttemptEvent extends KTDynamicWelcomeEvent {}
final class KTDynamicWelcomeLoadTestModelEvent extends KTDynamicWelcomeEvent {}


final class KTDynamicWelcomeFetchQuestionsEvent extends KTDynamicWelcomeEvent {
  final DynamicWelcomeOneTimeBloc oneTimeBloc;
  KTDynamicWelcomeFetchQuestionsEvent({required this.oneTimeBloc});
}

final class KTDynamicWelcomeClickStartEvent extends KTDynamicWelcomeEvent {
  final DynamicWelcomeOneTimeBloc oneTimeBloc;

  KTDynamicWelcomeClickStartEvent({required this.oneTimeBloc});
}
