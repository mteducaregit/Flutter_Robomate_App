part of 'questions_one_time_bloc.dart';

sealed class QuestionsOneTimeState {}

final class QuestionsOneTimeInitial extends QuestionsOneTimeState {}

final class QuestionsOneTimeNavigate extends QuestionsOneTimeState {
  final String route;
  Map<String, String>? arguments;

  QuestionsOneTimeNavigate({required this.route, required this.arguments});
}
