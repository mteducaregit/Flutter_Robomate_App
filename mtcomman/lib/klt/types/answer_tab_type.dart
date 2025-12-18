enum AnswerTabType {
  userSelected,
  correctedAnswer,
  normal;
}

AnswerTabType checkAnswer({
  required bool isUserSelected,
  required bool isCorrectedAnswer,
}) {
  if (isCorrectedAnswer) {
    return AnswerTabType.correctedAnswer;
  }

  if (isUserSelected) {
    return AnswerTabType.userSelected;
  }
  return AnswerTabType.normal;
}
