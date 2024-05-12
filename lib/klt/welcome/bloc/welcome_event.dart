part of 'welcome_bloc.dart';

sealed class KWelcomeEvent {}

final class KWelcomePassDataEvent extends KWelcomeEvent {
  WelcomeTestModel data;

  KWelcomePassDataEvent({required this.data});
}
