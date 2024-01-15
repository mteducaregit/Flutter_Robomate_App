import 'package:robomate/repository/auth_repo.dart';

import '../helpers/app_message.dart';
import 'base_bloc.dart';

class ProfileState {}

class ProfileBloc extends BaseCubit<ProfileState> {
  ProfileBloc({required super.initialValue});

  final AuthRepository _authRepository  = AuthRepository();

  Future logout() async {
    try {
      await _authRepository.logoutRequest().then((response) {
      });
    } catch (e) {
      AppMessage.errorMessage(e.toString());
      rethrow;
    }
  }
}
