import 'package:appstore/appstore/feature/chapterListByProduct/chapterlistbyproduct.dart';

class ChapterlistproState {
  final ChapterlistproUiState uiState;
  final List<ChapterListByProduct>? chapterListByProduct;

  const ChapterlistproState({
    required this.uiState,
    required this.chapterListByProduct,
  });

  factory ChapterlistproState.initial() => ChapterlistproState(
        uiState: ChapterlistproLoading(),
        chapterListByProduct: null,
      );

  ChapterlistproState copyWith({
    ChapterlistproUiState? uiState,
    List<ChapterListByProduct>? chapterListByProduct,
  }) {
    return ChapterlistproState(
      uiState: uiState ?? this.uiState,
      chapterListByProduct: chapterListByProduct ?? this.chapterListByProduct,
    );
  }
}

sealed class ChapterlistproUiState {}

class ChapterlistproLoading extends ChapterlistproUiState {}

class ChapterlistproHasData extends ChapterlistproUiState {}

class ChapterlistproEmpty extends ChapterlistproUiState {}

class ChapterlistproError extends ChapterlistproUiState {
  final String message;
  ChapterlistproError(this.message);
}
