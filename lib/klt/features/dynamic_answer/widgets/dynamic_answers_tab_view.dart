import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:robomate/klt/features/answers/widgets/testType/answers_boolean_input_section.dart';
import 'package:robomate/klt/features/answers/widgets/testType/answers_fib_input_section.dart';
import 'package:robomate/klt/features/answers/widgets/testType/answers_order_input_section.dart';
import 'package:robomate/klt/features/answers/widgets/testType/answers_single_input_section.dart';
import 'package:robomate/klt/features/answers/widgets/tabview.dart';
import 'package:robomate/klt/features/questions/tabs/testType/questions_single_input_section.dart';
import 'package:sprintf/sprintf.dart';

import 'package:webview_flutter/webview_flutter.dart';

import 'package:mtcomman/models/question_model.dart';
import '../../../../ui/widgets/answer_test_right_drawer.dart';
import '../../../../ui/widgets/test_right_drawer.dart';
import 'package:mtcomman/utils/extensions.dart';
import 'package:mtcomman/klt/types/question_type.dart';
import '../../../util/question_web.dart';
import '../../dynamic_question/tabs/dynamic_marks_container.dart';
import '../../dynamic_question/tabs/dynamic_section_tab_view.dart';
import 'dynamic_tabview.dart';

class DynamicAnswersTabAndPagerView extends BasePage {
  final List<QuestionModel> firstAttemptQuestion;
  final List<QuestionModel> answerQuestion;
  final int currentIndex;
  final int sectionCurrentIndex;

  final List<QuestionModel> section;

  final Function(int) onTabItem;
  final Function(int) onTabSectionItem;

  final Function(bool) onDrawerItem;
  final  bool isDrawerOpen;

  const DynamicAnswersTabAndPagerView(
      {super.key,
      required this.firstAttemptQuestion,
      required this.answerQuestion,
      required this.currentIndex,
        required this.sectionCurrentIndex,
        required this.section,
        required this.onTabItem,
        required this.onTabSectionItem,
        required this.onDrawerItem,
        required this.isDrawerOpen
      });

  @override
  State<DynamicAnswersTabAndPagerView> createState() => _DynamicAnswersTabAndPagerViewState();
}

class _DynamicAnswersTabAndPagerViewState extends BaseState<DynamicAnswersTabAndPagerView> {
  late WebViewController _controller;
  int pageCurrentIndex=0;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()

      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel(
        'Flutter',
        onMessageReceived: (JavaScriptMessage message) {
          AppLogger.log(message.toString());
        },
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (String url) {
            //   _loadQuestionData();
          },
        ),
      );
    _loadQuestionSolutionData();
  }

  void _loadQuestionSolutionData() async{
    String htmlContent =QuestionWeb.instance.loadDynamicQuestionSolutionData(widget.answerQuestion,widget.answerQuestion[widget.currentIndex], context.deviceType() == ScreenType.tablet);
    _controller.loadHtmlString(htmlContent);
  }
  @override
  Widget build(BuildContext context) {
    if(pageCurrentIndex!=widget.currentIndex)
    {
      _loadQuestionSolutionData();
      pageCurrentIndex=widget.currentIndex;
      AppLogger.log("pageCurrentIndex : ---> ${pageCurrentIndex}");
    }
    Color background = HexColor.fromHex("#ddf3ff");
    return Column(
      children: [
        DynamicSectionTabView(
          sections: widget.section,
          sectionCurrentIndex: widget.sectionCurrentIndex,
          color: HexColor.fromHex("#20b688"),
          onTabItem: widget.onTabSectionItem,
        ),
        Padding(
          padding:  EdgeInsets.symmetric(horizontal: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                sprintf("Marks for Correct Answer: %1\$s",
                    [  widget.answerQuestion[0].rightAns]),
                style: PoppinsTextStyle.medium(color: HexColor.fromHex("#45b85b"))
                    .size12(),
              ),
              Text(
                sprintf("Negative Mark: %1\$s", [widget.answerQuestion[0].wrongAns]),
                style: PoppinsTextStyle.medium(color: Colors.grey).size12(),
              ),
              InkWell(onTap: (){
                widget.onDrawerItem(!widget.isDrawerOpen);
              },
                  child: DynamicMarksContainer(isDrawerOpen:widget.isDrawerOpen))
            ],
          ),
        ),
        Expanded(
          child: Stack(
            children: [
              Column(
                children: [
                  DynamicAnswerTabView(
                      questions: widget.answerQuestion,
                      currentIndex:pageCurrentIndex,
                      color: background,
                      onTabItem: widget.onTabItem),
                  Expanded(
                  child:Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: WebViewWidget(controller: _controller),
                  )
                  )
                ],
              ),
              AnimatedPositioned(child: Container(
                width: 55.w,
                color: Colors.white,
                child: AnswerTestRightDrawer(
                    onTabItem:widget. onTabItem,
                    questions: widget.answerQuestion),
              ), duration:   Duration(milliseconds: 300),

                right: widget. isDrawerOpen ? 0 : -250, // Adjust width of the drawer
                top: 0,
                bottom: 0,
              )
            ],
          ),
        ),


      ],
    );
  }

  Widget _buildAnswerSection(QuestionType type)
  {
    switch (type) {
      case QuestionType.singleChoice:
        return   AnswersSingleInputSection(
            model: widget.answerQuestion[widget.currentIndex]
        );

      case QuestionType.multipleChoice:
        return AnswersSingleInputSection(
            model: widget.answerQuestion[widget.currentIndex]
        );
      case QuestionType.matchColumn:
        return AnswersSingleInputSection(
            model: widget.answerQuestion[widget.currentIndex]
        );
      case QuestionType.booleanChoice:
        return AnswersBooleanInputSection(
            model: widget.answerQuestion[widget.currentIndex]
        );
      case QuestionType.fib:
        return AnswersFIBInputSection(
            model: widget.answerQuestion[widget.currentIndex]
        );
      case QuestionType.order:
        return AnswersOrderInputSection(
            model: widget.answerQuestion[widget.currentIndex]
        );
    }
  }
}
