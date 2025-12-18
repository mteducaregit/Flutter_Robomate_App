import 'package:mtcomman/klt/types/question_tab_type.dart';

import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/models/question_model.dart';
import '../../dynamic_question/tabs/dynamic_answer_questions_tab.dart';
import '../../dynamic_question/tabs/dynamic_questions_tab.dart';

class DynamicAnswerTabView extends StatefulWidget {
  final List<QuestionModel> questions;
  final int currentIndex;
  final Color color;
  final Function(int) onTabItem;

  const DynamicAnswerTabView(
      {super.key,
      required this.questions,
      required this.currentIndex,
      required this.color,
      required this.onTabItem});

  @override
  State<DynamicAnswerTabView> createState() => _DynamicAnswerTabViewState();
}

class _DynamicAnswerTabViewState extends State<DynamicAnswerTabView>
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
        _tabController?.animateTo(widget.currentIndex);

        AppLogger.log(" tab controller pageCurrentIndex : ---> ${widget.currentIndex}");
        AppLogger.log(" tab controller length : ---> ${_tabController?.length}");

      } catch (e) {
        AppLogger.log(e.toString());
      }
    }
    return Container(
      height: 60,
      color: widget.color,
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        indicator: const BoxDecoration(),
        labelPadding: const EdgeInsets.symmetric(horizontal: 1),
        tabs: List.generate(widget.questions.length, (index) {
          QuestionModel currentModel = widget.questions[index];

          bool isSelected = widget.currentIndex == index;
          bool isAnswered =
              currentModel.selectedOptionNo?.isNotEmpty ?? false;
          bool isSkipped = currentModel.isSkip ?? false;
          bool isMarkReview = currentModel.isMarkForReview==true?true:false;

          QuestionTabType currentType = check(
              isSelected: isSelected,
              isSkipped: isSkipped,
              isAnswered: isAnswered);
          return Tab(
              child:DynamicAnswerQuestionsTab(
                text: '${index + 1}',
                type: currentType,
                isReviewMark:isMarkReview,
                onItemTab: () {
                  widget.onTabItem(index );
                },
              )
          );
        }),
      ),
    );

  }
  void _handleTabSelection() {
    widget.onTabItem(_tabController?.index ?? 0);
    setState(() {});
  }
}
