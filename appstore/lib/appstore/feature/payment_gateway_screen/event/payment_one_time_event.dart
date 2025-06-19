sealed class PaymentOneTimeEvent {}

class PaymentOneTimeShowLoaderEvent extends PaymentOneTimeEvent {}

class PaymentOneTimeHideLoaderEvent extends PaymentOneTimeEvent {}

class PaymentOneTimeErrorEvent extends PaymentOneTimeEvent {
  final String errorMessage;
  PaymentOneTimeErrorEvent({required this.errorMessage});
}

class PaymentOneTimeSuccessEvent extends PaymentOneTimeEvent {
  final String message;
  PaymentOneTimeSuccessEvent({required this.message});
}
