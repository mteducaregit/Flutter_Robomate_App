import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:robomate/klt/features/questions/tabs/tabview.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'dart:convert';
import 'package:mtcomman/models/question_model.dart';
import 'package:mtcomman/klt/types/question_type.dart';
import '../../../util/question_utilis.dart';
import '../../../util/question_web.dart';

class QuestionsTabAndPagerView extends BasePage {
  final List<QuestionModel> questions;
  final int currentIndex;
  final Function(int) onTabItem;
  final Function(String, int) onSelectedAnswer;
  final Function(String,int) onSelectedAnswerDialog;
  final bool? isRefresh;

  const QuestionsTabAndPagerView(
      {super.key,
        required this.isRefresh,
      required this.questions,
      required this.currentIndex,
      required this.onTabItem,
      required this.onSelectedAnswer,
        required this.onSelectedAnswerDialog
      });

  @override
  State<QuestionsTabAndPagerView> createState() => _QuestionsTabAndPagerViewState();
}

class _QuestionsTabAndPagerViewState extends BaseState<QuestionsTabAndPagerView> {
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
          QuestionType questionType = QuestionType.fromValue(widget.questions[widget.currentIndex].questionType ?? '');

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
             widget.onSelectedAnswer(option, widget.currentIndex);
            break;
          case QuestionType.booleanChoice:
           var booleanAnswer=QuestionUtilis.booleanOptionToAnswer(option);
            widget.onSelectedAnswer(booleanAnswer, widget.currentIndex);
            break;
          case QuestionType.multipleChoice:
            widget.onSelectedAnswer(option, widget.currentIndex);
            break;
          case QuestionType.matchColumn:
            widget.onSelectedAnswerDialog(initAnswer,widget.currentIndex);
            break;
          case QuestionType.order:
            widget.onSelectedAnswerDialog(initAnswer,widget.currentIndex);
            break;
          case QuestionType.fib:
            widget.onSelectedAnswerDialog(initAnswer,widget.currentIndex);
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
    String htmlContent =QuestionWeb.instance.loadQuestionData(widget.questions,   widget.questions[widget.currentIndex],  context.deviceType() == ScreenType.tablet);
    _controller.loadHtmlString(htmlContent);
  }



  @override
  Widget build(BuildContext context) {
    if(widget.isRefresh==true)
      {
        _loadQuestionData();
      }
    if(currentIndex!=widget.currentIndex)
      {
        _loadQuestionData();
        currentIndex=widget.currentIndex;
      }

    Color background = HexColor.fromHex("#ddf3ff");
    return Column(
      children: [
        QuestionTabView(
            questions: widget.questions,
            currentIndex: widget.currentIndex,
            color: background,
            onTabItem: widget.onTabItem),
        Expanded(child:Padding(
          padding: const EdgeInsets.all(10.0),
          child: WebViewWidget(controller: _controller),
        ))
      ],
    );
  }

 /*  Widget _buildQuestion(QuestionType type)
   {
             switch (type) {
      case QuestionType.singleChoice:
        return QuestionsSingleInputSection(
          model: widget.questions[widget.currentIndex],
          onSelectedAnswer: (String answer) {
            widget.onSelectedAnswer(answer, widget.currentIndex);
          },
        ) ;

      case QuestionType.multipleChoice:
        return QuestionsMultipleInputSection(
          model: widget.questions[widget.currentIndex],
          onSelectedAnswer: (String answer) {
            widget.onSelectedAnswer(answer, widget.currentIndex);
          },
        ) ;
      case QuestionType.matchColumn:
        return QuestionsMatchColumnInputSection(
            model: widget.questions[widget.currentIndex],
            onSelectedAnswer: (String answer) {
              widget.onSelectedAnswer(answer, widget.currentIndex);
            }, onSelectedAnswerDialog:(){widget.onSelectedAnswerDialog(widget.currentIndex);} ,
            indexValue:widget.currentIndex
        ) ;
      case QuestionType.booleanChoice:
        return QuestionsBooleanInputSection(
          model: widget.questions[widget.currentIndex],
          onSelectedAnswer: (String answer) {
            widget.onSelectedAnswer(answer, widget.currentIndex);
          },
        ) ;
      case QuestionType.fib:
        return QuestionsFIBInputSection(
          model: widget.questions[widget.currentIndex],
          onSelectedAnswer: (String answer) {
            widget.onSelectedAnswer(answer, widget.currentIndex);
          }, onSelectedAnswerDialog:(){widget.onSelectedAnswerDialog(widget.currentIndex);} ,
          indexValue:widget.currentIndex
        ) ;
      case QuestionType.order:
        return QuestionsOrderInputSection(
            model: widget.questions[widget.currentIndex],
          onSelectedAnswerDialog:(){widget.onSelectedAnswerDialog(widget.currentIndex);} ,
            indexValue:widget.currentIndex
        ) ;
      }
   }*/
}
