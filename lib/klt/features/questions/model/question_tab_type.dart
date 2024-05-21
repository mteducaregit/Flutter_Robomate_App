enum QuestionTabType {
  answered,
  skipped,
  normal,
  normalSelected,
  answeredSelected,
  skippedSelected;
}

QuestionTabType check({
  required bool isSelected,
  required bool isSkipped,
  required bool isAnswered,
}) {
  if (isSelected) {
    if (isSkipped) return QuestionTabType.skippedSelected;
    if (isAnswered) return QuestionTabType.answeredSelected;
    return QuestionTabType.normalSelected;
  }
  if (isSkipped) return QuestionTabType.skipped;
  if (isAnswered) return QuestionTabType.answered;
  return QuestionTabType.normal;
}
