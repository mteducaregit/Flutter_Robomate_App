import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:robomate/bloc/base_bloc.dart';
import 'package:robomate/helpers/app_message.dart';
import 'package:robomate/models/user_model.dart';
import 'package:robomate/repository/auth_repo.dart';
import 'package:robomate/utils/session_manager.dart';

part 'user_details_cubit_state.dart';

class UserDetailsCubit extends BaseCubit<UserDetailsCubitState> {
  UserDetailsCubit() : super(initialValue: UserDetailsCubitInitial());

  void getUserDetails() async {
    try {
      AuthRepository authRepository = AuthRepository();
      Response response = await authRepository.getUserDetail();
      UserModel userModel = UserModel.fromJson(response.data);
      SessionManager.instance.userModel = userModel;
      pref.userModel = userModel;
      print(SessionManager.instance.selectedProduct);
      emit(UserData(userModel: userModel));
    } catch (e) {
      AppMessage.errorMessage(e.toString());
      rethrow;
    }
  }
}
