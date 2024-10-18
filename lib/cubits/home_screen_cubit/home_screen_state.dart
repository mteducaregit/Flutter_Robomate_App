// ignore_for_file: public_member_api_docs, sort_constructors_first
part of 'home_screen_cubit.dart';

sealed class HomeScreenState {}

final class HomeScreenInitial extends HomeScreenState {}

class TopBannerState extends HomeScreenState {}

class BannerPicsInitState extends HomeScreenState {}

class BannerPicsState extends HomeScreenState {
  final BannerModelResponse response;
  BannerPicsState({
    required this.response,
  });
}

class SyncDataState extends HomeScreenState {
  final bool syncIsVisible;
  final String syncCount;
  SyncDataState({
    required this.syncIsVisible,
    required this.syncCount,
  });
}
