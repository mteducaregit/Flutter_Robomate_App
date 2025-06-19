sealed class PaymentOneTimeState {}

class PaymentOneTimeInitial extends PaymentOneTimeState {}

class PaymentOneTimeShowLoader extends PaymentOneTimeState {}

class PaymentOneTimeHideLoader extends PaymentOneTimeState {}

class PaymentOneTimeShowError extends PaymentOneTimeState {
  final String errorMessage;
  PaymentOneTimeShowError({required this.errorMessage});
}

class PaymentOneTimeShowSuccess extends PaymentOneTimeState {
  final String message;
  PaymentOneTimeShowSuccess({required this.message});
}
