part of 'welcome_bloc.dart';

sealed class KTWelcomeEvent {}

final class KTWelcomePassDataEvent extends KTWelcomeEvent {
  KTWelcomeModel data;
  String color;

  KTWelcomePassDataEvent({required this.data, required this.color});
}

final class KTWelcomeLoadDataEvent extends KTWelcomeEvent {}

final class KTWelcomeClickStartEvent extends KTWelcomeEvent {
  final WelcomeOneTimeEvent oneTimeBloc;

  KTWelcomeClickStartEvent({required this.oneTimeBloc});
}
