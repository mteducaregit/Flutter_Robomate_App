part of 'welcome_bloc.dart';

class KWelcomeState {
  WelcomeTestModel data;
  String appName;

  KWelcomeState({required this.data, required this.appName});

  factory KWelcomeState.initial() =>
      KWelcomeState(data: WelcomeTestModel.initial(), appName: '');

  KWelcomeState copyWith({
    WelcomeTestModel? data,
    String? appName,
  }) =>
      KWelcomeState(data: data ?? this.data, appName: appName ?? this.appName);

  KWelcomeState setData(
          {required WelcomeTestModel data, required String appName}) =>
      copyWith(data: data, appName: appName);
}
