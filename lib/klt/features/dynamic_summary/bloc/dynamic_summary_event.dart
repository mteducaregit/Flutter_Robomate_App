part of 'dynamic_summary_bloc.dart';

sealed class KTDynamicSummaryEvent {}

final class KTDynamicSummarySetDataEvent extends KTDynamicSummaryEvent {
  final DynamicSummaryModel data;

  KTDynamicSummarySetDataEvent({required this.data});
}

final class KTDynamicSummarySyncDataEvent extends KTDynamicSummaryEvent {
  final DynamicSummaryOneTimeBloc oneTimeBloc;

  KTDynamicSummarySyncDataEvent({required this.oneTimeBloc});
}

final class KTDynamicSummaryClickViewEvent extends KTDynamicSummaryEvent {
  final DynamicSummaryOneTimeBloc oneTimeBloc;

  KTDynamicSummaryClickViewEvent({required this.oneTimeBloc});
}
