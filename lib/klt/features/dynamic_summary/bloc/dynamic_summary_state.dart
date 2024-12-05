part of 'dynamic_summary_bloc.dart';

class KTDynamicSummaryState {
  final DynamicSummaryModel data;
  final String username;
  final bool enabledViewSolution;

  KTDynamicSummaryState(
      {required this.enabledViewSolution,
      required this.data,
      required this.username});

  KTDynamicSummaryState copyWith({
    DynamicSummaryModel? data,
    String? username,
    bool? enabledViewSolution,
  }) =>
      KTDynamicSummaryState(
        data: data ?? this.data,
        username: username ?? this.username,
        enabledViewSolution: enabledViewSolution ?? this.enabledViewSolution,
      );

  KTDynamicSummaryState setData({required DynamicSummaryModel data}) => copyWith(data: data);

  KTDynamicSummaryState setUsername({required String name}) =>
      copyWith(username: name);

  KTDynamicSummaryState setEnabledSolution({required bool enabled}) =>
      copyWith(enabledViewSolution: enabled);
}
