import 'package:equatable/equatable.dart';

import '../getUpdateUserModel.dart';

abstract class UserState extends Equatable {
  @override
  List<Object> get props => [];
}

class UserInitial extends UserState {}

/*class UserLoading extends UserState {}*/

class UserLoaded extends UserState {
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
