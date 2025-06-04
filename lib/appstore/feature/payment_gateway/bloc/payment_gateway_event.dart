import '../event/payment_one_time_bloc.dart';

sealed class PaymentEvent {}

final class fetchPayment extends PaymentEvent {
  final PaymentOneTimeBloc oneTimeBloc;
  final String boardCode;
  fetchPayment({required this.oneTimeBloc, required this.boardCode});
}

final class getGenToken extends PaymentEvent {
  final PaymentOneTimeBloc oneTimeBloc;
  final String accessKey;
  final String accessSecurt;
  getGenToken(
      {required this.oneTimeBloc,
      required this.accessKey,
      required this.accessSecurt});
}
