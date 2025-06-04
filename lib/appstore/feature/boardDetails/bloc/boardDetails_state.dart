enum BoardDetailsStatus {
  invalid,
  valid,
}

class BoardDetailsState {
  BoardDetailsStatus status;

  BoardDetailsState({
    this.status = BoardDetailsStatus.invalid,
  });

  BoardDetailsState copyWith({
    BoardDetailsStatus? status,
  }) {
    return BoardDetailsState(
      status: status ?? this.status,
    );
  }
}
