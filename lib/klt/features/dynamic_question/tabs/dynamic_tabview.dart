import 'package:robomate/klt/core/types/question_tab_type.dart';
import 'package:robomate/klt/features/dynamic_question/tabs/dynamic_questions_tab.dart';
import 'package:sprintf/sprintf.dart';

import '../../../../helpers/app_common.dart';
import '../../../../models/question_model.dart';
import 'dynamic_marks_container.dart';

class DynamicQuestionTabView extends StatefulWidget {
  final List<QuestionModel> questions;
  final int questionCurrentIndex;
  final Color color;
  final Function(int, int) onTabItem;

  const DynamicQuestionTabView(
      {super.key,
      required this.questions,
      required this.questionCurrentIndex,
      required this.color,
      required this.onTabItem});

  @override
  State<DynamicQuestionTabView> createState() => _DynamicQuestionTabViewState();
}

class _DynamicQuestionTabViewState extends State<DynamicQuestionTabView>
    with SingleTickerProviderStateMixin {
  TabController? _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
        length: widget.questions.length, vsync: this, initialIndex: 0);
    _tabController?.addListener(_handleTabSelection);
  }

  @override
  Widget build(BuildContext context) {
    if (_tabController != null) {
      try {
        _tabController?.animateTo(widget.questionCurrentIndex);
      } catch (e) {
        AppLogger.log(e.toString());
      }
    }
    return Column(
      children: [
        Padding(
          padding:  EdgeInsets.symmetric(horizontal: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                sprintf("Marks for Correct Answer: %1\$s",
                    [  widget.questions[0].rightAns]),
                style: PoppinsTextStyle.medium(color: HexColor.fromHex("#45b85b"))
                    .size12(),
              ),
              Text(
                sprintf("Negative Mark: %1\$s", [widget.questions[0].wrongAns]),
                style: PoppinsTextStyle.medium(color: Colors.grey).size12(),
              ),
              const DynamicMarksContainer()
            ],
          ),
        ),
        Container(
          height: 60,
          color: widget.color,
          child: TabBar(
            controller: _tabController,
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
        ),

      ],
    );
  }

  void _handleTabSelection() {
    widget.onTabItem(_tabController?.index ?? 0, widget.questionCurrentIndex);
    setState(() {});
  }
}
