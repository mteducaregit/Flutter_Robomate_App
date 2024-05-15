part of 'welcome_bloc.dart';

class KTWelcomeState {
  KTWelcomeModel data;
  String appName;
  final String color;

  final String uiBestAttempt, uiFirstAttempt, uiLastAttempt, attemptCount;

  KTWelcomeState({
    required this.attemptCount,
    required this.uiBestAttempt,
    required this.uiFirstAttempt,
    required this.uiLastAttempt,
    required this.data,
    required this.appName,
    required this.color,
  });

  factory KTWelcomeState.initial() => KTWelcomeState(
      data: KTWelcomeModel.initial(),
      appName: '',
      color: '',
      uiBestAttempt: 'NA',
      uiFirstAttempt: 'NA',
      uiLastAttempt: 'NA',
      attemptCount: '0');

  KTWelcomeState copyWith({
    KTWelcomeModel? data,
    String? appName,
    String? color,
    String? uiBestAttempt,
    String? uiFirstAttempt,
    String? uiLastAttempt,
    String? attemptCount,
  }) =>
      KTWelcomeState(
        data: data ?? this.data,
        appName: appName ?? this.appName,
        color: color ?? this.color,
        uiBestAttempt: uiBestAttempt ?? this.uiBestAttempt,
        uiFirstAttempt: uiFirstAttempt ?? this.uiFirstAttempt,
        uiLastAttempt: uiLastAttempt ?? this.uiLastAttempt,
        attemptCount: attemptCount ?? this.attemptCount,
      );

  KTWelcomeState setData(
          {required KTWelcomeModel data,
          required String appName,
          required String color}) =>
      copyWith(data: data, appName: appName, color: color);

  KTWelcomeState setCompletedData({
    required String best,
    required String first,
    required String last,
    required String attemptCount,
  }) =>
      copyWith(
          uiBestAttempt: best,
          uiFirstAttempt: first,
          uiLastAttempt: last,
          attemptCount: attemptCount);
}
