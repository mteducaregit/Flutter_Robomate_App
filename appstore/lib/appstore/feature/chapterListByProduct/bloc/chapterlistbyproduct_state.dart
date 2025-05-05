import 'package:equatable/equatable.dart';

import '../chapterlistbyproduct.dart';

abstract class ChapterListByProductState extends Equatable {
  @override
  List<Object> get props => [];
}

class ChapterInitial extends ChapterListByProductState {}

/*
class ChapterLoading extends ChapterListByProductState {}
class ChapterHideLoader extends ChapterListByProductState {}
*/

class ChapterLoaded extends ChapterListByProductState {
  final List<ChapterListByProduct> chapters;

  ChapterLoaded(this.chapters);

  @override
  List<Object> get props => [chapters];
}

/*class ChapterError extends ChapterListByProductState {
  final String message;

  ChapterError(this.message);

  @override
  List<Object> get props => [message];
}*/


