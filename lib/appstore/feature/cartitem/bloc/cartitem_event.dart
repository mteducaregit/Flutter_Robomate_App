import 'package:equatable/equatable.dart';

abstract class CartEvent extends Equatable {
  @override
  List<Object> get props => [];
}

class FetchCartDetails extends CartEvent {
  final String userCode;
  //final String cartIds;

  FetchCartDetails(
    this.userCode,
    //this.cartIds,
  );

  @override
  List<Object> get props => [
        userCode,
        // cartIds,
      ];
}
