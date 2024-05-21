part of 'summary_bloc.dart';

sealed class KTSummaryEvent {}

final class KTSummarySetDataEvent extends KTSummaryEvent {
  final SummaryModel data;

  KTSummarySetDataEvent({required this.data});
}
