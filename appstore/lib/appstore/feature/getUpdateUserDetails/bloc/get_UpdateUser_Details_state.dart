import 'package:appstore/appstore/feature/getUpdateUserDetails/getUpdateUserModel.dart';
import 'package:equatable/equatable.dart';

abstract class GetUpdateUserDetailsState extends Equatable {
  @override
  List<Object> get props => [];
}

class UserInitial extends GetUpdateUserDetailsState {}

/*class UserLoading extends UserState {}*/

class UserLoaded extends GetUpdateUserDetailsState {
  final GetUpdateUsermodel userResponse;
  UserLoaded({required this.userResponse});

  @override
  List<Object> get props => [userResponse];
}
/*

class UserError extends UserState {
  final String message;
  UserError({required this.message});

  @override
  List<Object> get props => [message];
}
*/
