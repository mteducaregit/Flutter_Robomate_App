import 'package:mtcomman/klt/types/question_tab_type.dart';
import 'package:robomate/klt/features/dynamic_question/tabs/dynamic_questions_tab.dart';
import 'package:sprintf/sprintf.dart';

import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/models/question_model.dart';
import 'dynamic_marks_container.dart';

class DynamicQuestionTabView extends StatefulWidget {
  final List<QuestionModel> questions;
  final int questionCurrentIndex;
  final Color color;
  final Function(int, int) onTabItem;
  final Function(bool) onDrawerItem;
  final bool isDrawerOpen;
  TabController? tabController;
   DynamicQuestionTabView(
      {super.key,
         required this.tabController,
      required this.questions,
      required this.questionCurrentIndex,
      required this.color,
      required this.onTabItem ,
        required this.onDrawerItem,
 required this.isDrawerOpen
      });

  @override
  State<DynamicQuestionTabView> createState() => _DynamicQuestionTabViewState();
}

class _DynamicQuestionTabViewState extends State<DynamicQuestionTabView>
    with SingleTickerProviderStateMixin {

  @override
  void initState() {
    super.initState();
    widget.  tabController?.addListener(_handleTabSelection);
  }

  @override
  Widget build(BuildContext context) {
    if (widget. tabController != null) {
      try {
        widget. tabController?.animateTo(widget.questionCurrentIndex);
      } catch (e) {
        AppLogger.log(e.toString());
      }
    }
    return  Container(
      height: 60,
      color: widget.color,
      child: TabBar(
        controller: widget. tabController,
        isScrollable: true,
        indicator: const BoxDecoration(),
        labelPadding: const EdgeInsets.symmetric(horizontal: 1),
        tabs: List.generate(widget.questions.length, (index) {
          QuestionModel currentModel = widget.questions[index];

          bool isSelected = widget.questionCurrentIndex == index;
          bool isAnswered =
              currentModel.userSelectedOption?.isNotEmpty ?? false;
          bool isSkipped = currentModel.isSkip ?? false;
          bool isMarkReview = currentModel.isMarkForReview==true?true:false;

          QuestionTabType currentType = check(
              isSelected: isSelected,
              isSkipped: isSkipped,
              isAnswered: isAnswered);

          return Tab(
            child: DynamicQuestionsTab(
              text: '${index + 1}',
              type: currentType,
              isReviewMark:isMarkReview,
              onItemTab: () {
                widget.onTabItem(index , widget.questionCurrentIndex);
              },
            ),
          );
        }),
      ),
    );
  }

  void _handleTabSelection() {
    widget.onTabItem(widget. tabController?.index ?? 0, widget.questionCurrentIndex);
    setState(() {});
  }
}
