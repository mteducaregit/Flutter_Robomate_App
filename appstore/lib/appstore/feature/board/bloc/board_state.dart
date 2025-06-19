import 'package:appstore/appstore/feature/board/boardName_model.dart';

class BoardreState {
  final BoardUiState uiState;
  final List<BoardNameModel>? boardName;

  const BoardreState({
    required this.uiState,
    required this.boardName,
  });

  factory BoardreState.initial() => BoardreState(
        uiState: BoardLoading(),
        boardName: null,
      );

  BoardreState copyWith({
    BoardUiState? uiState,
    List<BoardNameModel>? boardName,
  }) {
    return BoardreState(
      uiState: uiState ?? this.uiState,
      boardName: boardName ?? this.boardName,
    );
  }
}

sealed class BoardUiState {}

class BoardLoading extends BoardUiState {}

class BoardHasData extends BoardUiState {}

class BoardEmpty extends BoardUiState {}

class BoardError extends BoardUiState {
  final String message;
  BoardError(this.message);
}
