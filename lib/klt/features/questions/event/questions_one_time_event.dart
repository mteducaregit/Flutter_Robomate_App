part of 'questions_one_time_bloc.dart';

sealed class QuestionsOneTimeEvent {}

final class QuestionsOneTimeNavigateEvent extends QuestionsOneTimeEvent {
  final String route;
  Map<String, String>? arguments;

  QuestionsOneTimeNavigateEvent({required this.route, required this.arguments});
}
