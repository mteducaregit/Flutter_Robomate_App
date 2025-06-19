import '../event/payment_one_time_bloc.dart';

sealed class PaymentEvent {}

final class fetchPayment extends PaymentEvent {
  final PaymentOneTimeBloc oneTimeBloc;
  fetchPayment({
    required this.oneTimeBloc,
  });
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

final class getOrder extends PaymentEvent {
  final PaymentOneTimeBloc oneTimeBloc;
  final Map<String, dynamic> requestBody;
  final String token;
  getOrder(
      {required this.oneTimeBloc,
      required this.requestBody,
      required this.token});
}
