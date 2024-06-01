enum QuestionType {
  singleChoice(value: _singleChoice),
  multipleChoice(value: _multipleChoice),
  matchColumn(value: _matchColumn),
  booleanChoice(value: _booleanChoice),
  fib(value: _fib),
  order(value: _order);

  final String value;

  const QuestionType({required this.value});

  factory QuestionType.fromValue(String value) {
    switch (value) {
      case _singleChoice:
        return QuestionType.singleChoice;
      case _multipleChoice:
        return QuestionType.multipleChoice;
      case _matchColumn:
        return QuestionType.matchColumn;
      case _booleanChoice:
        return QuestionType.booleanChoice;
      case _fib:
        return QuestionType.fib;
      case _order:
        return QuestionType.order;
      default:
        throw ArgumentError('Invalid value for QuestionType');
    }
  }
}

const _singleChoice = "QTY001";
const _multipleChoice = "QTY002";
const _matchColumn = "QTY003";
const _booleanChoice = "QTY004";
const _fib = "QTY005";
const _order = "QTY006";
