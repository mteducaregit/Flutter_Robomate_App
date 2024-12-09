// ignore_for_file: public_member_api_docs, sort_constructors_first
part of 'login_cubit.dart';

class LoginState {}

final class LoginInitial extends LoginState {}

class LoginInitState extends LoginState {}

class LoginResponeState extends LoginState {
  final bool isValid;
  LoginResponeState({
    required this.isValid,
  });
}

class LoginResponeFailedState extends LoginState {
  final String errorMessage;
  LoginResponeFailedState({
    required this.errorMessage,
  });
}

class DeviceRegisterInitState extends LoginState {}

class DeviceRegisteredSuccessState extends LoginState {}

class DeviceRegisteredFailedState extends LoginState {
  final String errorMessage;
  DeviceRegisteredFailedState({
    required this.errorMessage,
  });
}

class GetConfigurationInitState extends LoginState {}

class GetConfigurationSuccessState extends LoginState {}

class GetConfigurationFailedState extends LoginState {
  final String errorMessage;
  GetConfigurationFailedState({
    required this.errorMessage,
  });
}

class AppUpdateCheckInitState extends LoginState {}

class AppUpdateCheckDeniedState extends LoginState {}

class AppUpdateCheckSuccessState extends LoginState {}

class NoUpdateAvailableState extends LoginState {}

class AppUpdateCheckFailedState extends LoginState {
  final String errorMessage;
  AppUpdateCheckFailedState({
    required this.errorMessage,
  });
}

class PostLoginStarted extends LoginState {}

class PostLoginCompleted extends LoginState {}
