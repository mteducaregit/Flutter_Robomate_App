import 'package:appstore/appstore/feature/payment_gateway_screen/event/payment_one_time_event.dart';
import 'package:appstore/appstore/feature/payment_gateway_screen/event/payment_one_time_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PaymentOneTimeBloc
    extends Bloc<PaymentOneTimeEvent, PaymentOneTimeState> {
  PaymentOneTimeBloc() : super(PaymentOneTimeInitial()) {
    on<PaymentOneTimeEvent>((event, emit) {
      switch (event) {
        case PaymentOneTimeShowLoaderEvent():
          emit(PaymentOneTimeShowLoader());
          break;
        case PaymentOneTimeHideLoaderEvent():
          emit(PaymentOneTimeHideLoader());
          break;
        case PaymentOneTimeErrorEvent():
          emit(PaymentOneTimeShowError(errorMessage: event.errorMessage));
          break;
        case PaymentOneTimeSuccessEvent():
          emit(PaymentOneTimeShowSuccess(message: event.message));
          break;
      }
    });
  }
}
