abstract class BoardNameEvent {}

class FetchBoardName extends BoardNameEvent {
  final String boardCode;
  FetchBoardName(this.boardCode);
}
