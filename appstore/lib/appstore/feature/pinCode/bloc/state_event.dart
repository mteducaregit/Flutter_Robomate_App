import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';

abstract class StateEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class FetchStateData extends StateEvent {
BuildContext context;
  FetchStateData(this.context);
}
