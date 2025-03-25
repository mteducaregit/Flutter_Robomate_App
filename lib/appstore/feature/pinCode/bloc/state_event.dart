import 'package:equatable/equatable.dart';

abstract class StateEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class FetchStateData extends StateEvent {}
