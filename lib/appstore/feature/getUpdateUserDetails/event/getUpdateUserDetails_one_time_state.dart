sealed class GetUpdateUserDetailsOneTimeState {}

class GetUpdateUserDetailsOneTimeInitial
    extends GetUpdateUserDetailsOneTimeState {}

class GetUpdateUserDetailsOneTimeShowLoader
    extends GetUpdateUserDetailsOneTimeState {}

class GetUpdateUserDetailsOneTimeHideLoader
    extends GetUpdateUserDetailsOneTimeState {}

class GetUpdateUserDetailsOneTimeShowError
    extends GetUpdateUserDetailsOneTimeState {
  final String errorMessage;
  GetUpdateUserDetailsOneTimeShowError({required this.errorMessage});
}

class GetUpdateUserDetailsOneTimeShowSuccess
    extends GetUpdateUserDetailsOneTimeState {
  final String message;
  GetUpdateUserDetailsOneTimeShowSuccess({required this.message});
}
