import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../helper/app_message.dart';
import '../../../repository/roboappstore_repositoryimpl.dart';
import '../event/getUpdateUserDetails_one_time_bloc.dart';
import 'get_UpdateUser_Details_event.dart';
import 'get_UpdateUser_Details_state.dart';

class GetUpdateUserDetailsBloc
    extends Bloc<GetUpdateUserDetailsEvent, GetUpdateUserDetailsState> {
  final RoboAppstoreRepositoryImpl repository;

  GetUpdateUserDetailsBloc({required this.repository}) : super(UserInitial()) {
    on<GetUpdateUserDetailsEvent>((event, emit) async {
      switch (event) {
        case fetchUserDetails():
          await _onFetchUserDetails(
            oneTimeBloc: event.oneTimeBloc,
            userCode: event.userCode,
            address: event.address,
            district: event.district,
            location: event.location,
            phone: event.phone,
            pincode: event.pincode,
            stateName: event.stateName,
          );
          break;
      }
    });
  }

  Future _onFetchUserDetails(
      {required GetUpdateUserDetailsOneTimeBloc oneTimeBloc,
      required userCode,
      required address,
      required district,
      required location,
      required phone,
      required pincode,
      required stateName}) async {
    try {
      await repository.getUserDetails(
          userCode: userCode,
          address: address,
          district: district,
          location: location,
          phone: phone,
          pincode: pincode,
          stateName: stateName);
      // final user = GetUpdateUsermodel.fromJson(response);

      /*if (user.rplCode == "ERR001") {
        AppMessage.errorMessage(user.rplMsg);
      } else {
        emit(UserLoaded(userResponse: user));
      }*/
    } catch (e) {
      AppMessage.errorMessage("Failed to fetch user details");
    }
  }
}
