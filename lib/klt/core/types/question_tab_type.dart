import 'package:robomate/models/question_model.dart';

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

enum AnswerTabType {
  answered,
  skipped;
}

AnswerTabType asAnswerTabType(QuestionModel model) {
  // if ((model.userSelectedOption?.isNotEmpty ?? false) ||
  //     (model.answerText?.isNotEmpty ?? false)) {
  //   return AnswerTabType.answered;
  // }

  if (model.userSelectedOption?.isNotEmpty ?? false) {
    return AnswerTabType.answered;
  }
  return AnswerTabType.skipped;
}
