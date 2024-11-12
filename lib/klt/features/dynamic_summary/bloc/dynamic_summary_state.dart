part of 'dynamic_summary_bloc.dart';

class KTDynamicSummaryState {
  final SummaryModel data;
  final String username;
  final bool enabledViewSolution;

  KTDynamicSummaryState(
      {required this.enabledViewSolution,
      required this.data,
      required this.username});

  KTDynamicSummaryState copyWith({
    SummaryModel? data,
    String? username,
    bool? enabledViewSolution,
  }) =>
      KTDynamicSummaryState(
        data: data ?? this.data,
        username: username ?? this.username,
        enabledViewSolution: enabledViewSolution ?? this.enabledViewSolution,
      );

  KTDynamicSummaryState setData({required SummaryModel data}) => copyWith(data: data);

  KTDynamicSummaryState setUsername({required String name}) =>
      copyWith(username: name);

  KTDynamicSummaryState setEnabledSolution({required bool enabled}) =>
      copyWith(enabledViewSolution: enabled);
}
