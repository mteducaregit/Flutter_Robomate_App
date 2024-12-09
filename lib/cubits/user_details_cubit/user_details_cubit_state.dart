// ignore_for_file: public_member_api_docs, sort_constructors_first
part of 'user_details_cubit_cubit.dart';

sealed class UserDetailsCubitState {}

final class UserDetailsCubitInitial extends UserDetailsCubitState {}

class UserData extends UserDetailsCubitState {
  final UserModel userModel;
  UserData({
    required this.userModel,
  });
}

class GetUserProductsInitState extends UserDetailsCubitState {}

class GetUserProductsCompletedState extends UserDetailsCubitState {}

class GetUserBatchsInitState extends UserDetailsCubitState {}

class GetUserBatchsCompletedState extends UserDetailsCubitState {}
