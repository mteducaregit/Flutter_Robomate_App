part of 'welcome_bloc.dart';

class KTWelcomeState {
  KTWelcomeModel data;
  String appName;
  final String color;
  final int attemptCount;
  final String uiBestAttempt, uiFirstAttempt, uiLastAttempt;

  final String questionCode, totalMark;
  final bool avSolution, textSolution;

  KTWelcomeState({
    required this.attemptCount,
    required this.uiBestAttempt,
    required this.uiFirstAttempt,
    required this.uiLastAttempt,
    required this.data,
    required this.appName,
    required this.color,
    required this.questionCode,
    required this.totalMark,
    required this.avSolution,
    required this.textSolution,
  });

  factory KTWelcomeState.initial() => KTWelcomeState(
        data: KTWelcomeModel.initial(),
        appName: '',
        color: '',
        uiBestAttempt: 'NA',
        uiFirstAttempt: 'NA',
        uiLastAttempt: 'NA',
        attemptCount: 0,
        questionCode: '',
        totalMark: '',
        avSolution: false,
        textSolution: false,
      );

  KTWelcomeState copyWith({
    KTWelcomeModel? data,
    String? appName,
    String? color,
    String? uiBestAttempt,
    String? uiFirstAttempt,
    String? uiLastAttempt,
    int? attemptCount,
    String? questionCode,
    String? totalMark,
    bool? avSolution,
    bool? textSolution,
  }) =>
      KTWelcomeState(
        data: data ?? this.data,
        appName: appName ?? this.appName,
        color: color ?? this.color,
        uiBestAttempt: uiBestAttempt ?? this.uiBestAttempt,
        uiFirstAttempt: uiFirstAttempt ?? this.uiFirstAttempt,
        uiLastAttempt: uiLastAttempt ?? this.uiLastAttempt,
        attemptCount: attemptCount ?? this.attemptCount,
        questionCode: questionCode ?? this.questionCode,
        totalMark: totalMark ?? this.totalMark,
        avSolution: avSolution ?? this.avSolution,
        textSolution: textSolution ?? this.textSolution,
      );

  KTWelcomeState setData(
          {required KTWelcomeModel data,
          required String appName,
          required String color}) =>
      copyWith(
          data: data,
          appName: appName,
          color: color,
          uiBestAttempt: 'NA',
          uiFirstAttempt: 'NA',
          uiLastAttempt: 'NA',
          attemptCount: 0);

  KTWelcomeState setCompletedData({
    required String best,
    required String first,
    required String last,
    required int attemptCount,
  }) =>
      copyWith(
          uiBestAttempt: best,
          uiFirstAttempt: first,
          uiLastAttempt: last,
          attemptCount: attemptCount);

  KTWelcomeState setTestModelData({
    required String questionCode,
    required String totalMark,
    required bool avSolution,
    required bool textSolution,
  }) =>
      copyWith(
          questionCode: questionCode,
          totalMark: totalMark,
          avSolution: avSolution,
          textSolution: textSolution);
}
