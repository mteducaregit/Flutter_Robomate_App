import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';

import '../event/pincode_one_time_bloc.dart';

abstract class PincoderenewEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class FetchStateData extends PincoderenewEvent {
  final PincodeOneTimeBloc oneTimeBloc;
  BuildContext context;
  FetchStateData({required this.oneTimeBloc, required this.context});
}
