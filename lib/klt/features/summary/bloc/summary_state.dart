part of 'summary_bloc.dart';

class KTSummaryState {
  final SummaryModel data;
  final String username;
  final bool enabledViewSolution;

  KTSummaryState(
      {required this.enabledViewSolution,
      required this.data,
      required this.username});

  KTSummaryState copyWith({
    SummaryModel? data,
    String? username,
    bool? enabledViewSolution,
  }) =>
      KTSummaryState(
        data: data ?? this.data,
        username: username ?? this.username,
        enabledViewSolution: enabledViewSolution ?? this.enabledViewSolution,
      );

  KTSummaryState setData({required SummaryModel data}) => copyWith(data: data);

  KTSummaryState setUsername({required String name}) =>
      copyWith(username: name);

  KTSummaryState setEnabledSolution({required bool enabled}) =>
      copyWith(enabledViewSolution: enabled);
}
