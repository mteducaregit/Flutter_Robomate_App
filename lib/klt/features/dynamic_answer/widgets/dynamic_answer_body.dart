import 'package:flutter/cupertino.dart';
import 'package:robomate/klt/core/types/question_type.dart';

import 'package:mtcomman/models/question_model.dart';
import '../../answers/widgets/answer_bottom.dart';
import '../../answers/widgets/answers_tab_view.dart';
import 'dynamic_answer_bottom.dart';
import 'dynamic_answers_tab_view.dart';

class DynamicAnswerBody extends StatelessWidget {
  final Function(String) onClickPdf;
  final int currentIndex;
  final int sectionCurrentIndex;

  final Function(int) onTabItem;
  final Function(int) onSectionTabItem;

  final List<QuestionModel> firstAttempts;
  final List<QuestionModel> showAnswer;
  final List<QuestionModel> section;

  final Function(bool) onDrawerItem;
  final  bool isDrawerOpen;

  const DynamicAnswerBody({
    super.key,
    required this.onClickPdf,
    required this.firstAttempts,
    required this.showAnswer,
    required this.section,
    required this.currentIndex,
    required this.sectionCurrentIndex,
    required this.onTabItem,
    required this.onSectionTabItem,

    required this.onDrawerItem,
required this.isDrawerOpen
  });

  @override
  Widget build(BuildContext context) {
    QuestionModel firstAttemptModel = firstAttempts[currentIndex];
    QuestionModel showAnswerModel = showAnswer[currentIndex];

    String correctAnswerString = _getCorrectAnswer(current: showAnswerModel);
    String firstAttemptString = _getFirstAttempt(current: firstAttemptModel);

    bool enabledPdf = true;
        // showAnswerModel.isTextualSolnViewed ?? false;
    bool enabledVideo = showAnswerModel.isAVSolnViewed ?? false;

    return Column(
      children: [
        Expanded(
            child: DynamicAnswersTabAndPagerView(
          currentIndex: currentIndex,
          sectionCurrentIndex: sectionCurrentIndex,
          section: section,
          onTabSectionItem: onSectionTabItem,
          onTabItem: onTabItem,
          firstAttemptQuestion: firstAttempts,
          answerQuestion: showAnswer,
                onDrawerItem:onDrawerItem,
                isDrawerOpen:isDrawerOpen
        )),
        DynamicAnswerBottomSection(
          correctAnswer: correctAnswerString,
          firstAttempt: firstAttemptString,
          onClickPdf: () {
            onClickPdf(showAnswerModel.explanation ?? "");
          },
          enabledPdf: enabledPdf,
        )
      ],
    );
  }

  // these view logic can be done in BLOC ( Later REFACTOR )
  String _getFirstAttempt({required QuestionModel current}) {
    String answer = '';
    QuestionType type = QuestionType.fromValue(current.questionType ?? '');
    switch (type) {
      case QuestionType.singleChoice:
        answer =
            _replaceAnswerValue(oldValue: current.userSelectedOption ?? '');
        break;
      case QuestionType.multipleChoice:
        answer =
            _replaceAnswerValue(oldValue: current.userSelectedOption ?? '');
        break;
      case QuestionType.matchColumn:
        answer = getFormattedCorrectOption(current.userSelectedOption ?? "");
        break;
      case QuestionType.booleanChoice:
        answer = _replaceBooleanAnswerValue(oldValue: current.userSelectedOption ?? '');
        break;
      case QuestionType.fib:
        answer=current.userSelectedOption ??'';
        break;
      case QuestionType.order:
        answer =current.userSelectedOption ??'' ;
        break;
    }
    bool isSkipped = current.isSkip ?? false;
    bool isSummited = current.isSubmit ?? false;

    bool emptyAnswerAndNotSkippedNorSummited =
        answer.isEmpty && !isSkipped && !isSummited;

    bool isNotAnswered = !isSkipped && !isSummited;

    String finalAnswer = isSkipped
        ? 'Skipped'
        : isNotAnswered
            ? 'Not Answered'
            : answer;

    String hasAnswered = answer.isNotEmpty
        ? answer
        : isSkipped
            ? 'Skipped'
            : isNotAnswered
                ? 'Not Answered'
                : '';
    bool isThereAnswered = current.userSelectedOption?.isNotEmpty ?? false;

    String displayAnswer = isThereAnswered ? answer : "Skipped";
    return displayAnswer;
  }

  String _getCorrectAnswer({required QuestionModel current}) {
    String answer = '';
    QuestionType type = QuestionType.fromValue(current.questionType ?? '');
    switch (type) {
      case QuestionType.singleChoice:
        answer = _replaceAnswerValue(oldValue: current.answerText ?? '');
        break;
      case QuestionType.multipleChoice:
        answer = _replaceAnswerValue(oldValue: current.answerText ?? '');
        break;
      case QuestionType.matchColumn:
        answer = getFormattedCorrectOption(current.answerText ?? "");
        break;
      case QuestionType.booleanChoice:
        answer = _replaceBooleanAnswerValue(oldValue: current.answerText ?? '');
        break;
      case QuestionType.fib:
        answer= current.answerText ??'' ;
        break;
      case QuestionType.order:
        answer =current.answerText ??"";
        break;
    }
    return answer;
  }

  String _replaceAnswerValue({required String oldValue}) {
    String newValue = '';
    switch (oldValue) {
      case '1':
        newValue = 'A';
        break;
      case '2':
        newValue = 'B';
        break;
      case '3':
        newValue = 'C';
        break;
      case '4':
        newValue = 'D';
        break;
      case '5':
        newValue = 'E';
        break;
      case '6':
        newValue = 'F';
        break;
    }
    return newValue;
  }
  String _replaceBooleanAnswerValue({required String oldValue}) {
    String newValue = '';
    switch (oldValue.toLowerCase()) {
      case 'true':
        newValue = 'A';
        break;
      case 'false':
        newValue = 'B';
        break;
    }
    return newValue;
  }

  String getFormattedCorrectOption(String answer) {
    if (answer.isEmpty) {
      return "";
    }

    List<String> strOptions = answer.split(",");
    String strOption = "";
    for (int i = 0; i < strOptions.length; i++) {
      String option = strOptions[i].trim();

      if (option.isNotEmpty) {
        String selectedOption = getSelectedOptionInABC(i + 1);
        strOption += "$selectedOption->${option.replaceAll(':', ',')} ; ";
      }
    }
    strOption = strOption.substring(0, strOption.length - 3);

    // Replace option numbers with letters (P, Q, R, ...)
    const optionMap = {
      '1': 'P',
      '2': 'Q',
      '3': 'R',
      '4': 'S',
      '5': 'T',
      '6': 'U',
    };
    for (var key in optionMap.keys) {
      strOption = strOption.replaceAll(key, optionMap[key]!);
    }

    return strOption;
  }

  String getSelectedOptionInABC(int index) {
    String result = '';
    switch (index) {
      case 1:
        result = 'A';
        break;
      case 2:
        result = 'B';
        break;
      case 3:
        result = 'C';
        break;
      case 4:
        result = 'D';
        break;
      case 5:
        result = 'E';
        break;
      case 6:
        result = 'F';
        break;
      case 7:
        result = 'G';
        break;
      case 8:
        result = 'H';
        break;
      case 9:
        result = 'I';
        break;
      case 10:
        result = 'J';
        break;
    }
    return result;
  }
}
