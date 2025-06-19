import 'package:appstore/appstore/feature/chapterListByProduct/chapterlistbyproduct.dart';

class ChapterListProductState {
  final ChapterlistproUiState uiState;
  final List<ChapterListByProduct>? chapterListByProduct;

  const ChapterListProductState({
    required this.uiState,
    required this.chapterListByProduct,
  });

  factory ChapterListProductState.initial() => ChapterListProductState(
        uiState: ChapterlistproLoading(),
        chapterListByProduct: null,
      );

  ChapterListProductState copyWith({
    ChapterlistproUiState? uiState,
    List<ChapterListByProduct>? chapterListByProduct,
  }) {
    return ChapterListProductState(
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
