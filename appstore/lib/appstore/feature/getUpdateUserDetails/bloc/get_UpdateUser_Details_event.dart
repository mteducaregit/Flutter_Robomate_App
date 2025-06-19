import '../event/getUpdateUserDetails_one_time_bloc.dart';

sealed class GetUpdateUserDetailsEvent {}

final class fetchUserDetails extends GetUpdateUserDetailsEvent {
  final GetUpdateUserDetailsOneTimeBloc oneTimeBloc;
  final String userCode;
  final String address;
  final String district;
  final String location;
  final String phone;
  final String pincode;
  final String stateName;
  fetchUserDetails(
      {required this.oneTimeBloc,
      required this.userCode,
      required this.address,
      required this.district,
      required this.location,
      required this.phone,
      required this.pincode,
      required this.stateName});
}
