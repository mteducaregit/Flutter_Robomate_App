import 'cartitem_one_time_event.dart';
import 'cartitem_one_time_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CartitemOneTimeBloc
    extends Bloc<CartitemOneTimeEvent, CartitemOneTimeState> {
  CartitemOneTimeBloc() : super(CartitemOneTimeInitial()) {
    on<CartitemOneTimeEvent>((event, emit) {
      switch (event) {
        case CartitemOneTimeShowLoaderEvent():
          emit(CartitemOneTimeShowLoader());
          break;
        case CartitemOneTimeHideLoaderEvent():
          emit(CartitemOneTimeHideLoader());
          break;
        case CartitemOneTimeNavigateEvent():
          emit(CartitemOneTimeNavigate(
            route: event.route,
            arguments: event.arguments,
          ));
          break;
        case CartitemOneTimeErrorEvent():
          emit(CartitemOneTimeShowError(errorMessage: event.errorMessage));
          break;
        case CartitemOneTimeSuccessEvent():
          emit(CartitemOneTimeShowSuccess(message: event.message));
          break;
      }
    });
  }
}
