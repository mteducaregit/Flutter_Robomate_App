part of 'welcome_bloc.dart';

sealed class KTWelcomeEvent {}

final class KTWelcomePassDataEvent extends KTWelcomeEvent {
  KTWelcomeModel data;

  KTWelcomePassDataEvent({required this.data});
}
