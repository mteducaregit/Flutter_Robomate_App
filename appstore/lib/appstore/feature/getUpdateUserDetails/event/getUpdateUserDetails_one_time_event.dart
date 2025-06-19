sealed class GetUpdateUserDetailsOneTimeEvent {}

class GetUpdateUserDetailsOneTimeShowLoaderEvent
    extends GetUpdateUserDetailsOneTimeEvent {}

class GetUpdateUserDetailsOneTimeHideLoaderEvent
    extends GetUpdateUserDetailsOneTimeEvent {}

class GetUpdateUserDetailsOneTimeErrorEvent
    extends GetUpdateUserDetailsOneTimeEvent {
  final String errorMessage;
  GetUpdateUserDetailsOneTimeErrorEvent({required this.errorMessage});
}

class GetUpdateUserDetailsOneTimeSuccessEvent
    extends GetUpdateUserDetailsOneTimeEvent {
  final String message;
  GetUpdateUserDetailsOneTimeSuccessEvent({required this.message});
}
