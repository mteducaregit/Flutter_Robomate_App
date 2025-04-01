import 'package:equatable/equatable.dart';

import '../../../../helpers/app_common.dart';

abstract class UserEvent extends Equatable {
  @override
  List<Object> get props => [];
}

class FetchUserDetails extends UserEvent {
  final String userCode;
  final String address;
  final String district;
  final String location;
  final String phone;
  final String pincode;
  final String stateName;

  FetchUserDetails({
    required this.userCode,
    required this.address,
    required this.district,
    required this.location,
    required this.phone,
    required this.pincode,
    required this.stateName,
  });

  @override
  List<Object> get props =>
      [userCode, address, district, location, phone, pincode, stateName];
}
