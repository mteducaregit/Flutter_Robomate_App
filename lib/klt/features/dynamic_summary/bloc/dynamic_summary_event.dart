part of 'dynamic_summary_bloc.dart';

sealed class KTDynamicSummaryEvent {}

final class KTDynamicSummarySetDataEvent extends KTDynamicSummaryEvent {
  final SummaryModel data;

  KTDynamicSummarySetDataEvent({required this.data});
}

final class KTDynamicSummarySyncDataEvent extends KTDynamicSummaryEvent {
  final SummaryOneTimeBloc oneTimeBloc;

  KTDynamicSummarySyncDataEvent({required this.oneTimeBloc});
}

final class KTDynamicSummaryClickViewEvent extends KTDynamicSummaryEvent {
  final SummaryOneTimeBloc oneTimeBloc;

  KTDynamicSummaryClickViewEvent({required this.oneTimeBloc});
}
