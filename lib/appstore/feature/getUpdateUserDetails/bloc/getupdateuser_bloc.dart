import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/appstore/repository/roboappstore_repository.dart';

import '../getUpdateUserModel.dart';
import 'getupdateuser_event.dart';
import 'getupdateuser_state.dart';

class UserBloc extends Bloc<UserEvent, UserState> {
  final RoboAppstoreRepository _userApiService;

  UserBloc(this._userApiService) : super(UserInitial()) {
    on<FetchUserDetails>(_onFetchUserDetails);
  }

  void _onFetchUserDetails(
      FetchUserDetails event, Emitter<UserState> emit) async {
    emit(UserLoading());
    try {
      final response = await _userApiService.getUserDetails(
        event.userCode,
        event.address,
        event.district,
        event.location,
        event.phone,
        event.pincode,
        event.stateName,
      );
      final user = GetUpdateUsermodel.fromJson(response);

      if (user.rplCode == "ERR001") {
        emit(UserError(message: user.rplMsg));
      } else {
        emit(UserLoaded(userResponse: user));
      }
    } catch (e) {
      emit(UserError(message: "Failed to fetch user details"));
    }
  }
}
