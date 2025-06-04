import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/appstore/feature/pincode/event/pincode_one_time_event.dart';
import 'package:robomate/appstore/feature/pincode/event/pincode_one_time_state.dart';

class PincodeOneTimeBloc
    extends Bloc<PincodeOneTimeEvent, PincodeOneTimeState> {
  PincodeOneTimeBloc() : super(PincodeOneTimeInitial()) {
    on<PincodeOneTimeEvent>((event, emit) {
      switch (event) {
        case PincodeOneTimeShowLoaderEvent():
          emit(PincodeOneTimeShowLoader());
          break;
        case PincodeOneTimeHideLoaderEvent():
          emit(PincodeOneTimeHideLoader());
          break;
        case PincodeOneTimeNavigateEvent():
          emit(PincodeOneTimeNavigate(
            route: event.route,
            arguments: event.arguments,
          ));
          break;
        case PincodeOneTimeErrorEvent():
          emit(PincodeOneTimeShowError(errorMessage: event.errorMessage));
          break;
        case PincodeOneTimeSuccessEvent():
          emit(PincodeOneTimeShowSuccess(message: event.message));
          break;
      }
    });
  }
}
