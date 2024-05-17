part of 'questions_bloc.dart';

sealed class KTQuestionsEvent {}

final class KTQuestionsSetDataEvent extends KTQuestionsEvent {
  final KTQuestionsModel data;

  KTQuestionsSetDataEvent({required this.data});
}
final class KTQuestionsTabIndexEvent extends KTQuestionsEvent{
  final int index;
  KTQuestionsTabIndexEvent({required this.index});
}
final class KTQuestionsGetSubjectEvent extends KTQuestionsEvent{}
final class KTQuestionsClickSkipEvent extends KTQuestionsEvent{}
final class KTQuestionsClickNextEvent extends KTQuestionsEvent{}
final class KTQuestionsClickEndEvent extends KTQuestionsEvent{}
