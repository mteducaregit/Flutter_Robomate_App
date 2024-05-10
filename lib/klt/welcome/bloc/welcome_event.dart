part of 'welcome_bloc.dart';

sealed class KWelcomeEvent {}

final class KWelcomePassDataEvent extends KWelcomeEvent {
  WelcomeTest data;

  KWelcomePassDataEvent(this.data);
}
