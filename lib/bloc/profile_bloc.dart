import 'package:robomate/repository/auth_repo.dart';

import 'package:mtcomman/helpers/app_message.dart';
import 'package:mtcomman/bloc/base_bloc.dart';

class ProfileState {}

class ProfileBloc extends BaseCubit<ProfileState> {
  ProfileBloc() : super(initialValue: ProfileState());

  final AuthRepository _authRepository = AuthRepository();

  Future logout() async {
    try {
      await _authRepository.logoutRequest().then((response) {});
    } catch (e) {
      AppMessage.errorMessage(e.toString());
      rethrow;
    }
  }

  Future<void> changePassword(String oldPwd, String newPwd) async {
    try {
      await _authRepository
          .changePasswordRequest(oldPwd, newPwd)
          .then((response) {
        //  print(response.statusCode);
      });
    } catch (e) {
      AppMessage.errorMessage(e.toString());
      rethrow;
    }
  }

  Future<void> uploadProfilePic(String base64data) async {
    await _authRepository.uploadProfilePic(base64data);
  }
}
