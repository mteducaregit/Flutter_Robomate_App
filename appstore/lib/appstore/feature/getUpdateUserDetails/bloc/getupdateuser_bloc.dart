import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:appstore/appstore/repository/roboappstore_repository.dart';
import 'package:mtcomman/helpers/app_message.dart';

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
AppMessage.errorMessage(user.rplMsg);
      } else {
        emit(UserLoaded(userResponse: user));
      }
    } catch (e) {
      AppMessage.errorMessage("Failed to fetch user details");
    }
  }
}
