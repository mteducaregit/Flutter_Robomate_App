import 'package:robomate/helpers/app_common.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'dart:convert';

import '../../../../models/question_model.dart';
import '../../../core/types/question_type.dart';
import '../../../util/question_utilis.dart';
import '../../../util/question_web.dart';
import 'dynamic_section_tab_view.dart';
import 'dynamic_tabview.dart';

class DynamicQuestionsTabAndPagerView extends BasePage {
  final List<QuestionModel> questions;
  final List<QuestionModel> section;

  final int questionCurrentIndex;
  final int sectionCurrentIndex;

  final Function(int, int) onTabItem;
  final Function(int) onTabSectionItem;

  final Function(String, int) onSelectedAnswer;
  final Function(int?) onSelectedSection;

  final Function(String, int) onSelectedAnswerDialog;
  final bool? isRefresh;

  const DynamicQuestionsTabAndPagerView({
    super.key,
    required this.isRefresh,
    required this.questions,
    required this.section,
    required this.questionCurrentIndex,
    required this.sectionCurrentIndex,
    required this.onTabItem,
    required this.onTabSectionItem,
    required this.onSelectedAnswer,
    required this.onSelectedSection,
    required this.onSelectedAnswerDialog,
  });

  @override
  State<DynamicQuestionsTabAndPagerView> createState() =>
      _DynamicQuestionsTabAndPagerViewState();
}

class _DynamicQuestionsTabAndPagerViewState
    extends BaseState<DynamicQuestionsTabAndPagerView> {
  late WebViewController _controller;
  int currentIndex = 0;
  late List<String> preloadedHtmlContent;

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setBackgroundColor(Colors.white)
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel(
        'Flutter',
        onMessageReceived: (JavaScriptMessage message) {
          _handleJavaScriptMessage(message);
        },
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (String url) {},
        ),
      );

    _loadQuestionData();
  }

  void _handleJavaScriptMessage(JavaScriptMessage message) {
    QuestionType questionType = QuestionType.fromValue(
      widget.questions[widget.questionCurrentIndex].questionType ?? '',
    );

    try {
      var obj = jsonDecode(message.message);
      String option = "0";
      String? initAnswer;
      var type = obj["type"];
      switch (type) {
        case "userOption":
          option = obj["value"].toString();
          break;
        case "checkBoxOption":
          option = obj["id"];
          break;
        case "showFIBPopup":
        case "showOrderOption":
        case "showMatchColumn":
          initAnswer = obj["id"].toString();
          break;
      }

      _processAnswer(questionType, option, initAnswer);
    } catch (e) {
      AppLogger.log(e.toString());
    }
  }

  void _processAnswer(
      QuestionType questionType, String option, String? initAnswer) {
    switch (questionType) {
      case QuestionType.singleChoice:
      case QuestionType.multipleChoice:
        widget.onSelectedAnswer(option, widget.questionCurrentIndex);
        break;
      case QuestionType.booleanChoice:
        var booleanAnswer = QuestionUtilis.booleanOptionToAnswer(option);
        widget.onSelectedAnswer(booleanAnswer, widget.questionCurrentIndex);
        break;
      case QuestionType.matchColumn:
      case QuestionType.order:
      case QuestionType.fib:
        if (initAnswer != null) {
          widget.onSelectedAnswerDialog(
              initAnswer, widget.questionCurrentIndex);
        }
        break;
    }
  }

  // Load question data
  void _loadQuestionData() async {
    String htmlContent = QuestionWeb.instance.loadQuestionData(
      widget.questions,
      widget.questions[widget.questionCurrentIndex],
      context.deviceType() == ScreenType.tablet,
    );
    _controller.loadHtmlString(htmlContent);
  }

  @override
  Widget build(BuildContext context) {
    // Reload question data
    if (widget.isRefresh == true ||
        currentIndex != widget.questionCurrentIndex) {
      _loadQuestionData();
      currentIndex = widget.questionCurrentIndex;
    }

    return Column(
      children: [
        DynamicSectionTabView(
          sections: widget.section,
          sectionCurrentIndex: widget.sectionCurrentIndex,
          color: HexColor.fromHex("#20b688"),
          onTabItem: widget.onTabSectionItem,
        ),
        DynamicQuestionTabView(
          questions: widget.questions,
          questionCurrentIndex: widget.questionCurrentIndex,
          color: HexColor.fromHex("#ddf3ff"),
          onTabItem: widget.onTabItem,
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(10.0),
            child: WebViewWidget(
              controller: _controller,
            ),
          ),
        ),
      ],
    );
  }
}
