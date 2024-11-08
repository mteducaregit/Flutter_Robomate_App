import 'dart:io';

import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:path_provider/path_provider.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/klt/features/questions/tabs/tabview.dart';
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

  final Function(int) onTabItem;
  final Function(int) onTabSectionItem;

  final Function(String, int) onSelectedAnswer;
  final Function( int?) onSelectedSection;

  final Function(String,int) onSelectedAnswerDialog;
  final bool? isRefresh;

  const DynamicQuestionsTabAndPagerView(
      {super.key,
        required this.isRefresh,
        required this.questions,
        required this.section,
        required this.questionCurrentIndex,
        required this.sectionCurrentIndex,

        required this.onTabItem,
        required this.onTabSectionItem,

        required this.onSelectedAnswer,
        required this.onSelectedSection,
        required this.onSelectedAnswerDialog
      });

  @override
  State<DynamicQuestionsTabAndPagerView> createState() => _DynamicQuestionsTabAndPagerViewState();
}

class _DynamicQuestionsTabAndPagerViewState extends BaseState<DynamicQuestionsTabAndPagerView>   {
  late WebViewController _controller;
  int currentIndex=0;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setBackgroundColor(Colors.white)
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel(
        'Flutter',
        onMessageReceived: (JavaScriptMessage message) {
          QuestionType questionType = QuestionType.fromValue(widget.questions[widget.questionCurrentIndex].questionType ?? '');

         try {
           var obj = jsonDecode(message.message);
           String option = "0";
           var type=obj["type"];
           var initAnswer;
switch(type)
{
   case "userOption" :
     option= obj["value"].toString();
       break;
  case "checkBoxOption":
    option= obj["id"];
    break;
  case "showFIBPopup":
    initAnswer=obj["id"].toString();
    break;
  case "showOrderOption":
    initAnswer=obj["id"].toString();
    break;
  case "showMatchColumn":
    initAnswer=obj["id"].toString();
    break;
}
        switch(questionType)
        {
          case QuestionType.singleChoice:
             widget.onSelectedAnswer(option, widget.questionCurrentIndex);
            break;
          case QuestionType.booleanChoice:
           var booleanAnswer=QuestionUtilis.booleanOptionToAnswer(option);
            widget.onSelectedAnswer(booleanAnswer, widget.questionCurrentIndex);
            break;
          case QuestionType.multipleChoice:
            widget.onSelectedAnswer(option, widget.questionCurrentIndex);
            break;
          case QuestionType.matchColumn:
            widget.onSelectedAnswerDialog(initAnswer,widget.questionCurrentIndex);
            break;
          case QuestionType.order:
            widget.onSelectedAnswerDialog(initAnswer,widget.questionCurrentIndex);
            break;
          case QuestionType.fib:
            widget.onSelectedAnswerDialog(initAnswer,widget.questionCurrentIndex);
            break;
        }

         }catch(e)
         {
           AppLogger.log(e.toString());

         }
        },
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (String url) {
         //   _loadQuestionData();
          },
        ),
      );
    _loadQuestionData();
  }

  void _loadQuestionData() async{
    String htmlContent =QuestionWeb.instance.loadQuestionData(widget.questions,   widget.questions[widget.questionCurrentIndex],  context.deviceType() == ScreenType.tablet);
    _controller.loadHtmlString(htmlContent);
  }



  @override
  Widget build(BuildContext context) {
    if(widget.isRefresh==true)
      {
        _loadQuestionData();
      }
    if(currentIndex!=widget.questionCurrentIndex)
      {
        _loadQuestionData();
        currentIndex=widget.questionCurrentIndex;
      }

    Color background = HexColor.fromHex("#ddf3ff");
    return Column(
      children: [
        DynamicSectionTabView(
            sections: widget.section,
            sectionCurrentIndex: widget.sectionCurrentIndex,
            color: HexColor.fromHex("#20b688"),
            onTabItem: widget.onTabSectionItem
        ),
        DynamicQuestionTabView(
            questions: widget.questions,
            questionCurrentIndex: widget.questionCurrentIndex,
            color: background,
            onTabItem: widget.onTabItem),
        Expanded(child:Padding(
          padding: const EdgeInsets.all(10.0),
          child: WebViewWidget(controller: _controller),
        ))
      ],
    );
  }

}
