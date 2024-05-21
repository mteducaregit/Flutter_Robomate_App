part of 'summary_bloc.dart';

sealed class KTSummaryEvent {}

final class KTSummarySetDataEvent extends KTSummaryEvent {
  final SummaryModel data;

  KTSummarySetDataEvent({required this.data});
}

final class KTSummarySyncDataEvent extends KTSummaryEvent {
  final SummaryOneTimeBloc oneTimeBloc;

  KTSummarySyncDataEvent({required this.oneTimeBloc});
}

final class KTSummaryClickViewEvent extends KTSummaryEvent {
  final SummaryOneTimeBloc oneTimeBloc;

  KTSummaryClickViewEvent({required this.oneTimeBloc});
}
