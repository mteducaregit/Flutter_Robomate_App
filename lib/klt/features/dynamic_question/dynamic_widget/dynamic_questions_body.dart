import 'package:flutter/cupertino.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/klt/features/questions/dynamic_widget/questions_bottom.dart';
import 'package:robomate/klt/features/questions/tabs/questions_tab_view.dart';

import 'package:mtcomman/models/question_model.dart';
import '../tabs/dynamic_questions_tab_view.dart';

class DynamicQuestionsHasDataScreen extends StatelessWidget {
  final List<QuestionModel> questions;
  final List<QuestionModel> section;
  final VoidCallback onEnd;
  final int questionCurrentIndex;
  final int sectionCurrentIndex;

  final Function(int, int ) onTabItem;
  final Function(int) onTabSectionItem;


  final Function(int) onSkip;
  final Function(int) onNext;
  final Function(int) onMark;

  final Function(String, int) onSelectedAnswer;
  final Function(String,int) onSelectedAnswerDialog;
  final Function( int?) onSelectedSection;

  final Function(bool) onDrawerItem;
  final bool? isRefresh;


  final bool isDrawerOpen;
  const DynamicQuestionsHasDataScreen({
    super.key,
    required this.isRefresh,
    required this.onSkip,
    required this.onNext,
    required this.onEnd,
    required this.onMark,
    required this.questions,
    required this.section,
    required this.questionCurrentIndex,
    required this.sectionCurrentIndex,

    required this.onTabItem,
    required this.onTabSectionItem,

    required this.onSelectedAnswer,
    required this.onSelectedSection,

    required this.onSelectedAnswerDialog,

    required this.onDrawerItem,
     required this.isDrawerOpen
  });

  @override
  Widget build(BuildContext context) {
    // last item - NEXT, SKIP = disable
    // first item - NEXT : if(hasSelected) true else false

    bool hasAnswered = questions[questionCurrentIndex].userSelectedOption?.isNotEmpty ?? false;
    bool hasSkipped = questions[questionCurrentIndex].isSkip ?? false;
    bool hasDone = hasSkipped || hasAnswered;
    bool canNext = questionCurrentIndex == questions.length - 1 ? false : hasDone;
    bool canSkip = questionCurrentIndex != questions.length - 1;

    bool isMarkReview = questions[questionCurrentIndex].isMarkForReview==true?true:false;

    return Column(
      children: [
        Expanded(
            child: DynamicQuestionsTabAndPagerView(
              isRefresh:isRefresh ,
          questions: questions,
                section:section,
                questionCurrentIndex: questionCurrentIndex,
          sectionCurrentIndex: sectionCurrentIndex,
          onTabSectionItem:onTabSectionItem ,
          onTabItem: onTabItem,
          onSelectedSection: onSelectedSection,
          onSelectedAnswer: onSelectedAnswer,
          onSelectedAnswerDialog:onSelectedAnswerDialog,
          onDrawerItem:onDrawerItem,
          isDrawerOpen: isDrawerOpen,
        )),
        DynamicQuestionsBottomSection(
          onSkip: () {
            onSkip(questionCurrentIndex);
          },
          onNext: () {
            onNext(questionCurrentIndex);
          },
          onEnd: onEnd,
          enabledSkip: canSkip,
          enabledNext: canNext, onMark:(){
          onMark(questionCurrentIndex);
        }, isMarkReview: isMarkReview,
        )
      ],
    );
  }
}
