part of 'summary_bloc.dart';

class KTSummaryState {
  final SummaryModel data;
  final String username;

  KTSummaryState({required this.data, required this.username});

  KTSummaryState copyWith({SummaryModel? data, String? username}) =>
      KTSummaryState(
        data: data ?? this.data,
        username: username ?? this.username,
      );

  KTSummaryState setData({required SummaryModel data}) => copyWith(data: data);

  KTSummaryState setUsername({required String name}) =>
      copyWith(username: name);
}
