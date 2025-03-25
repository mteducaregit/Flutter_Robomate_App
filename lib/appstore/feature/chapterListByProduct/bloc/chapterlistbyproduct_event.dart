import 'package:equatable/equatable.dart';

abstract class ChapterListByProductEvent extends Equatable {
  @override
  List<Object> get props => [];
}

class FetchChapters extends ChapterListByProductEvent {
  final String productCode;

  FetchChapters(this.productCode);

  @override
  List<Object> get props => [productCode];
}
