part of 'welcome_bloc.dart';

class KTWelcomeState {
  KTWelcomeModel data;
  String appName;

  KTWelcomeState({required this.data, required this.appName});

  factory KTWelcomeState.initial() =>
      KTWelcomeState(data: KTWelcomeModel.initial(), appName: '');

  KTWelcomeState copyWith({
    KTWelcomeModel? data,
    String? appName,
  }) =>
      KTWelcomeState(data: data ?? this.data, appName: appName ?? this.appName);

  KTWelcomeState setData(
          {required KTWelcomeModel data, required String appName}) =>
      copyWith(data: data, appName: appName);
}
