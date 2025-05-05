
import 'package:flutter/cupertino.dart';

abstract class BoardNameEvent {}

class FetchBoardName extends BoardNameEvent {
  final String boardCode;
  BuildContext context;

  FetchBoardName(this.boardCode , this.context);
}
