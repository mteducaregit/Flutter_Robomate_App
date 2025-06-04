enum PaymentStatus {
  invalid,
  valid,
}

class PaymentState {
  PaymentStatus status;

  PaymentState({
    this.status = PaymentStatus.invalid,
  });

  PaymentState copyWith({
    PaymentStatus? status,
  }) {
    return PaymentState(
      status: status ?? this.status,
    );
  }
}
