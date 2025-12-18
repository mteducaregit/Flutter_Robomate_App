import 'dart:convert';
import 'dart:io';

import 'package:mtcomman/helpers/app_common.dart';

import 'package:mtcomman/models/question_model.dart';
import 'package:mtcomman/utils/utils.dart';
import 'package:mtcomman/klt/types/question_type.dart';

class QuestionWeb {
  bool isEmpty(String? str) {
    return str == null || str.isEmpty;
  }

  static final QuestionWeb instance = QuestionWeb();
  //load Question
  String loadQuestionData(
      List<QuestionModel> questions, QuestionModel vo, bool isTablet) {
    StringBuffer str = StringBuffer();
    str.write("<!DOCTYPE html>");
    str.write("<html>");
    str.write("<head>");
    str.write("<script src=\"https://cdn.jsdelivr.net/npm/mathjax@3/es5/tex-mml-chtml.js\"></script>");
    str.write(
        "<meta http-equiv=\"content-type\" content=\"text/html; charset=UTF-8\">");

    if (!isTablet) {
      str.write(
          '<link rel="stylesheet" href="${_getAssetPath()}mt_template.css" type="text/css" />');
    } else {
      str.write(
          '<link rel="stylesheet" href="${_getAssetPath()}mt_template_tablet.css" type="text/css" />');
    }

    str.write(
        '<link rel="stylesheet" href="${_getAssetPath()}style.css" type="text/css" />');
    str.write(
        '<link rel="stylesheet" href="${_getAssetPath()}bootstrap.min.css" />');

    if (_checkAkrutiFont(vo)) {
      str.write(_getAkrutiFontStyle());
    }

    String delimiter = _getDelimiter();
    var option = _checkMathJax(vo, delimiter);
    if (option) {
      str.write(_getMathJaxData(delimiter));
    }

    str.write(
        '<script src="${_getAssetPath()}appjs/jquery-2.2.0.min.js"></script>');
    str.write(_getJavaScript(vo, delimiter));

    str.write("</head>");

    bool isMaxAnswerExceed = _isMaxQuestionExceed(questions, vo);
    if (isMaxAnswerExceed) {
      str.write(_getMaxAnswerExceededBody());
    } else {
      str.write("<body>");
    }

    str.write("<form id='sampleform'><br>");
    // vo.instructions = vo.instructions?.replaceAll("\$\$", "\$#");
    if (!isEmpty(vo.instructions)) {
      str.write(
          "<div id=\"div11\" style=\"font-size: ${_getQuestionTextSize()};\">${vo.instructions}</div>");
    }
    // vo.paragraphText = vo.paragraphText?.replaceAll("\$\$", "\$#");
    if (!isEmpty(vo.paragraphText)) {
      str.write(
          "<div id=\"div10\" style=\"font-size: ${_getQuestionTextSize()};\">${vo.paragraphText}</div>");
    }

    str.write("<br>");

    if (isTablet) {
      str.write("<h3>");
    }
    // vo.questionText = vo.questionText?.replaceAll("\$\$", "\$#");
    str.write(
        "<div id=\"div1\" style=\"font-size: ${_getQuestionTextSize()};font-size:${_getQuestionOptionTextSize()};\">${vo.questionText}</div>");

    if (isTablet) {
      str.write("</h3>");
    }

    str.write("<br><br>");

    String questionList = "";
    String isDisabled = isMaxAnswerExceed ? "disabled =\"disabled\"" : "";
    QuestionType type = QuestionType.fromValue(vo.questionType ?? '');

    switch (type) {
      case QuestionType.singleChoice:
        questionList = _getSingleChoiceQuestionList(vo, isDisabled);
        break;
      case QuestionType.multipleChoice:
        questionList = _getMultiChoiceQuestionList(vo, isDisabled);
        break;
      case QuestionType.matchColumn:
        questionList = _getMatchColumnQuestionList(vo, isDisabled);
        break;
      case QuestionType.fib:
        questionList = _getFIBQuestionList(vo, isDisabled);
        break;
      case QuestionType.booleanChoice:
        questionList = _getBooleanChoiceQuestionList(vo, isDisabled);
        break;
      case QuestionType.order:
        questionList = _getOrderQuestionList(vo, isDisabled);
        break;
    }

    if (questionList.isNotEmpty) {
      str.write(questionList);
    }

    str.write("</form>");
    str.write("</body>");
    str.write("""<script type="text/javascript">
    MathJax.Hub.Queue(["Typeset", MathJax.Hub]);
    window.onload = function() {
        MathJax.Hub.Queue(["Typeset", MathJax.Hub]);
    }
    </script>""");
    str.write("</html>");

    return str.toString();
  }

  // load questionSolution
  String loadQuestionSolutionData(
      List<QuestionModel> questions, QuestionModel vo, bool isTablet) {
    StringBuffer str = StringBuffer();
    str.write("<!DOCTYPE html>");
    str.write("<html>");
    str.write("<head>");
    str.write(
        "<script src=\"https://cdn.jsdelivr.net/npm/mathjax@3/es5/tex-mml-chtml.js\"></script>");
    str.write(
        "<meta http-equiv=\"content-type\" content=\"text/html; charset=UTF-8\">");

    if (!isTablet) {
      str.write(
          '<link rel="stylesheet" href="${_getAssetPath()}mt_template.css" type="text/css" />');
    } else {
      str.write(
          '<link rel="stylesheet" href="${_getAssetPath()}mt_template_tablet.css" type="text/css" />');
    }

    str.write(
        '<link rel="stylesheet" href="${_getAssetPath()}style.css" type="text/css" />');
    str.write(
        '<link rel="stylesheet" href="${_getAssetPath()}bootstrap.min.css" />');

    if (_checkAkrutiFont(vo)) {
      str.write(_getAkrutiFontStyle());
    }

    String delimiter = _getDelimiter();
    var option = _checkMathJax(vo, delimiter);
    if (option) {
      str.write(_getMathJaxData(delimiter));
    }

    str.write(
        '<script src="${_getAssetPath()}appjs/jquery-2.2.0.min.js"></script>');
    str.write(_getJavaScript(vo, delimiter));

    str.write("</head>");

    bool isMaxAnswerExceed = _isMaxQuestionExceed(questions, vo);
    if (isMaxAnswerExceed) {
      str.write(_getMaxAnswerExceededBody());
    } else {
      str.write("<body>");
    }

    str.write("<form id='sampleform'><br>");
    vo.instructions = vo.instructions?.replaceAll("\$\$", "\$#");
    if (!isEmpty(vo.instructions)) {
      str.write(
          "<div id=\"div11\" style=\"font-size: ${_getQuestionTextSize()};\">${vo.instructions}</div>");
    }
    vo.paragraphText = vo.paragraphText?.replaceAll("\$\$", "\$#");
    if (!isEmpty(vo.paragraphText)) {
      str.write(
          "<div id=\"div10\" style=\"font-size: ${_getQuestionTextSize()};\">${vo.paragraphText}</div>");
    }

    str.write("<br>");

    if (isTablet) {
      str.write("<h3>");
    }
    vo.questionText = vo.questionText?.replaceAll("\$\$", "\$#");
    str.write(
        "<div id=\"div1\" style=\"font-size: ${_getQuestionTextSize()};font-size:${_getQuestionOptionTextSize()};\">${vo.questionText}</div>");

    if (isTablet) {
      str.write("</h3>");
    }

    str.write("<br><br>");

    String questionList = "";
    String isDisabled = isMaxAnswerExceed ? "disabled =\"disabled\"" : "";
    QuestionType type = QuestionType.fromValue(vo.questionType ?? '');
    switch (type) {
      case QuestionType.singleChoice:
        questionList = _getTestSolutionSingleChoice(vo);
        break;
      case QuestionType.multipleChoice:
        questionList = _getTestSolutionMultiChoice(vo);
        break;
      case QuestionType.matchColumn:
        questionList = _getTestSolutionMatchColumn(vo);
        break;
      case QuestionType.fib:
        questionList = _getTestSolutionFIB(vo);
        break;
      case QuestionType.booleanChoice:
        questionList = _getTestSolutionBooleanChoice(vo);
        break;
      case QuestionType.order:
        questionList = _getTestSolutionOrder(vo);
        break;
    }

    if (questionList.isNotEmpty) {
      str.write(questionList);
    }

    str.write("<br><br></form>");
    str.write("</body></html>");

    return str.toString();
  }

  // load questionSolution
  String loadDynamicQuestionSolutionData(
      List<QuestionModel> questions, QuestionModel vo, bool isTablet) {
    StringBuffer str = StringBuffer();
    str.write("<!DOCTYPE html>");
    str.write("<html>");
    str.write("<head>");
    str.write(
        "<script src=\"https://cdn.jsdelivr.net/npm/mathjax@3/es5/tex-mml-chtml.js\"></script>");
    str.write(
        "<meta http-equiv=\"content-type\" content=\"text/html; charset=UTF-8\">");

    if (!isTablet) {
      str.write(
          '<link rel="stylesheet" href="${_getAssetPath()}mt_template.css" type="text/css" />');
    } else {
      str.write(
          '<link rel="stylesheet" href="${_getAssetPath()}mt_template_tablet.css" type="text/css" />');
    }

    str.write(
        '<link rel="stylesheet" href="${_getAssetPath()}style.css" type="text/css" />');
    str.write(
        '<link rel="stylesheet" href="${_getAssetPath()}bootstrap.min.css" />');

    if (_checkAkrutiFont(vo)) {
      str.write(_getAkrutiFontStyle());
    }

    String delimiter = _getDelimiter();
    var option = _checkMathJax(vo, delimiter);
    if (option) {
      str.write(_getMathJaxData(delimiter));
    }

    str.write(
        '<script src="${_getAssetPath()}appjs/jquery-2.2.0.min.js"></script>');
    str.write(_getJavaScript(vo, delimiter));

    str.write("</head>");

/*    bool isMaxAnswerExceed = _isMaxQuestionExceed(questions, vo);
    if (isMaxAnswerExceed) {
      str.write(_getMaxAnswerExceededBody());
    } else {
      str.write("<body>");
    }*/
    str.write("<body>");

    str.write("<form id='sampleform'><br>");
    vo.instructions = vo.instructions?.replaceAll("\$\$", "\$#");
    if (!isEmpty(vo.instructions)) {
      str.write(
          "<div id=\"div11\" style=\"font-size: ${_getQuestionTextSize()};\">${vo.instructions}</div>");
    }
    vo.paragraphText = vo.paragraphText?.replaceAll("\$\$", "\$#");
    if (!isEmpty(vo.paragraphText)) {
      str.write(
          "<div id=\"div10\" style=\"font-size: ${_getQuestionTextSize()};\">${vo.paragraphText}</div>");
    }

    str.write("<br>");

    if (isTablet) {
      str.write("<h3>");
    }
    vo.questionText = vo.questionText?.replaceAll("\$\$", "\$#");
    str.write(
        "<div id=\"div1\" style=\"font-size: ${_getQuestionTextSize()};font-size:${_getQuestionOptionTextSize()};\">${vo.questionText}</div>");

    if (isTablet) {
      str.write("</h3>");
    }

    str.write("<br><br>");

    String questionList = "";
   // String isDisabled = isMaxAnswerExceed ? "disabled =\"disabled\"" : "";
    QuestionType type = QuestionType.fromValue(vo.questionType ?? '');
    switch (type) {
      case QuestionType.singleChoice:
        questionList = _getDynamicTestSolutionSingleChoice(vo);
        break;
      case QuestionType.multipleChoice:
        questionList = _getDynamicTestSolutionMultiChoice(vo);
        break;
      case QuestionType.matchColumn:
        questionList = _getDynamicTestSolutionMatchColumn(vo);
        break;
      case QuestionType.fib:
        questionList = _getDynamicTestSolutionFIB(vo);
        break;
      case QuestionType.booleanChoice:
        questionList = _getDynamicTestSolutionBooleanChoice(vo);
        break;
      case QuestionType.order:
        questionList = _getDynamicTestSolutionOrder(vo);
        break;
    }

    if (questionList.isNotEmpty) {
      str.write(questionList);
    }

    str.write("<br><br></form>");
    str.write("</body></html>");

    return str.toString();
  }
  String loadQuestionExplanation(String explanations , bool isTablet) {
    final StringBuilder = StringBuffer();
   String   explanation= explanations.replaceAll("\$\$", "\$#");

    StringBuilder.write('<!DOCTYPE html>');
    StringBuilder.write('<html>');
    StringBuilder.write('<head>');
    StringBuilder.write("<script src=\"https://cdn.jsdelivr.net/npm/mathjax@3/es5/tex-mml-chtml.js\"></script>");

    StringBuilder.write('<meta http-equiv="content-type" content="text/html; charset=UTF-8">');

    if (!isTablet) {
      StringBuilder.write(
          '<link rel="stylesheet" href="${_getAssetPath()}mt_template.css" type="text/css" />');
    } else {
      StringBuilder.write(
          '<link rel="stylesheet" href="${_getAssetPath()}mt_template_tablet.css" type="text/css" />');
    }

    StringBuilder.write(
        '<link rel="stylesheet" href="${_getAssetPath()}style.css" type="text/css" />');

     String delimiter = _getDelimiter();
    if (explanation.toLowerCase().contains("akrutidevnatraj") || explanation.toLowerCase().contains("akruti_marathi")) {
      StringBuilder.write(_getAkrutiFontStyle());
    }

    StringBuilder.write('<script src="assets/appjs/jquery-2.2.0.min.js"></script>');

    if (explanation.contains(delimiter)) {
      StringBuilder.write(_getMathJaxData(delimiter));

      StringBuilder.write('<script>'
          '\$(document).ready(function() {'
          '    \$("#div1").fadeIn(3000);'
          '});'
          '</script>');
    } else {
      StringBuilder.write('<script>'
          '\$(document).ready(function() {'
          '    \$("#div1").fadeIn(0);'
          '});'
          '</script>');
    }

    StringBuilder.write('</head>');
    StringBuilder.write('<body>');
    StringBuilder.write('<form id="sampleform">');
    StringBuilder.write('<h3>');
    StringBuilder.write('<div id="div1" style="font-size:${_getQuestionTextSize()};">$explanation</div>');
    StringBuilder.write('</h3>');
    StringBuilder.write('</form>');
    StringBuilder.write('</body></html>');

    return StringBuilder.toString();
  }

  String _getAssetPath() {
    if (Platform.isAndroid) {
      return "file:///android_asset/";
    } else if (Platform.isIOS) {
      return "file:///flutter_assets/assets/";
    } else {
      return "file:///flutter_assets/assets/";
    }
  }

  bool _checkAkrutiFont(QuestionModel vo) {
    return (vo.instructions?.toLowerCase().contains("akrutidevnatraj") ==
            true) ||
        (vo.instructions?.toLowerCase().contains("akruti_marathi") == true) ||
        (vo.paragraphText?.toLowerCase().contains("akrutidevnatraj") == true) ||
        (vo.paragraphText?.toLowerCase().contains("akruti_marathi") == true) ||
        (vo.questionText?.toLowerCase().contains("akrutidevnatraj") == true) ||
        (vo.questionText?.toLowerCase().contains("akruti_marathi") == true) ||
        (vo.option1?.toLowerCase().contains("akrutidevnatraj") == true) ||
        (vo.option1?.toLowerCase().contains("akruti_marathi") == true) ||
        (vo.option2?.toLowerCase().contains("akrutidevnatraj") == true) ||
        (vo.option2?.toLowerCase().contains("akruti_marathi") == true) ||
        (vo.option3?.toLowerCase().contains("akrutidevnatraj") == true) ||
        (vo.option3?.toLowerCase().contains("akruti_marathi") == true) ||
        (vo.option4?.toLowerCase().contains("akrutidevnatraj") == true) ||
        (vo.option4?.toLowerCase().contains("akruti_marathi") == true) ||
        (vo.option5?.toLowerCase().contains("akrutidevnatraj") == true) ||
        (vo.option5?.toLowerCase().contains("akruti_marathi") == true) ||
        (vo.option6?.toLowerCase().contains("akrutidevnatraj") == true) ||
        (vo.option6?.toLowerCase().contains("akruti_marathi") == true) ||
        (vo.matchA?.toLowerCase().contains("akrutidevnatraj") == true) ||
        (vo.matchA?.toLowerCase().contains("akruti_marathi") == true) ||
        (vo.matchB?.toLowerCase().contains("akrutidevnatraj") == true) ||
        (vo.matchB?.toLowerCase().contains("akruti_marathi") == true);
  }

  String _getAkrutiFontStyle() {
    return """
      <style type="text/css">
        @font-face {
          font-family: "Akruti";
          src: url("${_getAssetPath()}fonts/AakritiRegular.ttf");
        }
        @font-face {
          font-family: "Akruti_Marathi";
          src: url("${_getAssetPath()}fonts/AKRUTI_L.ttf");
        }
        @font-face {
          font-family: "akrutidevnatraj";
          src: url("${_getAssetPath()}fonts/akrutidevnatrajnormal.ttf");
        }
        ${_applySymbolFont()}
      </style>
    """;
  }

  String _applySymbolFont() {
    return """
      @font-face {
        font-family:"symbol";
        src: url("${_getAssetPath()}fonts/symbol.ttf");
      }
      @font-face {
        font-family:"Renfrew";
        src: url("${_getAssetPath()}fonts/RENFREWN.ttf");
      }
      @font-face {
        font-family:"Rupee Foradian";
        src: url("${_getAssetPath()}fonts/Rupee_Foradian_0.ttf");
      }
    """;
  }

  String _getDelimiter() {
    // Implement your logic to get the delimiter
    return "\$#";
  }

  bool _checkMathJax(QuestionModel vo, String delimiter) {
    return (vo.instructions?.contains(delimiter) == true) ||
        (vo.paragraphText?.contains(delimiter) == true) ||
        (vo.questionText?.contains(delimiter) == true) ||
        (vo.option1?.contains(delimiter) == true) ||
        (vo.option2?.contains(delimiter) == true) ||
        (vo.option3?.contains(delimiter) == true) ||
        (vo.option4?.contains(delimiter) == true) ||
        (vo.option5?.contains(delimiter) == true) ||
        (vo.option6?.contains(delimiter) == true) ||
        (vo.matchA?.contains(delimiter) == true) ||
        (vo.matchB?.contains(delimiter) == true);
  }

  String _getMathJaxData(String delimiter) {
    return """
      <script type="text/x-mathjax-config">
        MathJax.Hub.Config({
          tex2jax: {inlineMath: [["$delimiter","$delimiter"],["\\\\(","\\\\)"]]},
          webFont: "STIX-Web",
          imageFont: null,
          MathMenu: { showRenderer: false },
          showMathMenu: false
        });
      </script>
      <script type="text/javascript" src='${_getAssetPath()}MathJax/MathJax.js?config=TeX-AMS_HTML-full'></script>
    """;
  }

  String _getJavaScript(QuestionModel vo, String delimiter) {
    bool containsDelimiter = (vo.questionText?.contains(delimiter) == true) ||
        (vo.option1?.contains(delimiter) == true) ||
        (vo.option2?.contains(delimiter) == true) ||
        (vo.option3?.contains(delimiter) == true) ||
        (vo.option4?.contains(delimiter) == true) ||
        (vo.option5?.contains(delimiter) == true) ||
        (vo.option6?.contains(delimiter) == true) ||
        (vo.matchA?.contains(delimiter) == true) ||
        (vo.matchB?.contains(delimiter) == true);

    if (containsDelimiter) {
      return """
      <script>
        \$(document).ready(function(){
               \$("#div1").fadeIn(3000);
              \$("#div2").fadeIn(3500);
              \$("#div3").fadeIn(4000);
              \$("#div4").fadeIn(4500);
              \$("#div5").fadeIn(5000);
              \$("#div6").fadeIn(5500);
              \$("#div7").fadeIn(6000);
          \$('.rb').on('change', function() {
          
            Flutter.postMessage(JSON.stringify({
              type: 'userOption',
              value: \$('input[name=radioName]:checked', '#sampleform').val()
            }));
          });
        });

        function UpdateStudentSelection(id) {
          Flutter.postMessage(JSON.stringify({
            type: 'checkBoxOption',
            id: id,
            checked: \$(id).is(':checked')
          }));
        }

        function showFIBOption(id) {
          Flutter.postMessage(JSON.stringify({
            type: 'showFIBPopup',
            id: id
          }));
        }

        function showOrderoption(id) {
          Flutter.postMessage(JSON.stringify({
            type: 'showOrderOption',
            id: id
          }));
        }

        function showMatchColumn(id) {
          Flutter.postMessage(JSON.stringify({
            type: 'showMatchColumn',
            id: id
          }));
        }
      </script>
    """;
    } else {
      return """
      <script>
        \$(document).ready(function(){
              \$("#div1").fadeIn(100);
              \$("#div2").fadeIn(500);
              \$("#div3").fadeIn(1000);
              \$("#div4").fadeIn(1500);
              \$("#div5").fadeIn(2000);
              \$("#div6").fadeIn(2500);
              \$("#div7").fadeIn(3000);
          \$('.rb').on('change', function() {
            Flutter.postMessage(JSON.stringify({
              type: 'userOption',
              value: \$('input[name=radioName]:checked', '#sampleform').val()
            }));
          });
        });

        function UpdateStudentSelection(id) {
          Flutter.postMessage(JSON.stringify({
            type: 'checkBoxOption',
            id: id,
            checked: \$(id).is(':checked')
          }));
        }

        function showFIBOption(id) {
          Flutter.postMessage(JSON.stringify({
            type: 'showFIBPopup',
            id: id
          }));
        }

        function showOrderoption(id) {
          Flutter.postMessage(JSON.stringify({
            type: 'showOrderOption',
            id: id
          }));
        }

        function showMatchColumn(id) {
          Flutter.postMessage(JSON.stringify({
            type: 'showMatchColumn',
            id: id
          }));
        }
      </script>
    """;
    }
  }

  bool _isMaxQuestionExceed(List<QuestionModel> questions, QuestionModel vo) {
    // Implement the logic to check if max questions are exceeded
    var currentQuestion = vo;
    int answerCount = 0;

    if (!isEmpty(currentQuestion.selectedOptionNo)) {
      var questionList = questions;
      if (currentQuestion.hasOptionalQuestion == 0) {
        return false;
      } else {
        for (var vo in questionList) {
          if (vo.sectionId == currentQuestion.sectionId) {
            if (vo.isSubmit == true) {
              if (!isEmpty(vo.answerText) ||
                  !isEmpty(vo.selectedOptionNo) ||
                  !isEmpty(vo.userAnswerOrder)) {
                answerCount++;
              }
            }
          }
        }
      }

      if (answerCount >= (currentQuestion.maxAnswers ?? 0)) {
        return true;
      }
    }
    return false;
  }

  String _getMaxAnswerExceededBody() {
    return """
      <body style="background-color: rgba(100, 100, 100, 0.1);">
        <h6 style="color:red">Max Answers are given for this section</h6>
        <div style="background-color: rgb(0,0,0);background-color: rgba(0,0,0, 0.4);color: white;border: 3px solid #f1f1f1;position: absolute;top: 50%;left: 50%;transform: translate(-50%, -50%);z-index: 2;width: 100%;height: -webkit-fill-available;backdrop-filter: blur(3px);padding: 10%;margin-top: 10%; padding: ${_getQuestionTextSize()};text-align: center;">
          <h6><span style="padding:${_getQuestionTextSize()};background: black;">Question Alert</span></h6>
          <h3 style="font-size:${_getQuestionTextSize()};padding:${_getQuestionTextSize()};background: black;">You have attempted max limit of question in this Section</h3>
        </div>
    """;
  }

  String _getQuestionTextSize() {
    return "37.5px";
  }

  String _getQuestionOptionTextSize() {
    return "37.5px";
  }

  //Question Type's
  String _getSingleChoiceQuestionList(QuestionModel vo, String isDisabled) {
    String strLabelTransparent =
        "<label class='icon-' style='vertical-align:center;font-size:${_getQuestionTextSize()};color:#ffffff'>Y</label>";
    StringBuffer str = StringBuffer();
    // vo.option1 = vo.option1?.replaceAll("\$\$", "\$#");
    // vo.option2 = vo.option2?.replaceAll("\$\$", "\$#");
    // vo.option3 = vo.option3?.replaceAll("\$\$", "\$#");
    // vo.option4 = vo.option4?.replaceAll("\$\$", "\$#");
    // vo.option5 = vo.option5?.replaceAll("\$\$", "\$#");
    // vo.option6 = vo.option6?.replaceAll("\$\$", "\$#");

    if (!isEmpty(vo.option1)) {
      String strOption1 = """
      <div class='radio-container' style='font-size:${_getQuestionOptionTextSize()}'>
        $strLabelTransparent
        <input type='radio' id='r1' class='css-checkbox rb' name='radioName' value='1' ${vo.userSelectedOption == "1" ? "checked='checked'" : ""} $isDisabled>
        <label for='r1' class='css-label cb0' style='font-size:${_getQuestionOptionTextSize()}; width: 75%'>
          A. ${vo.option1}
        </label>
      </div><br><br>
      """;
      str.write(strOption1);
    }
    if (!isEmpty(vo.option2)) {
      String strOption2 = """
        <div class='radio-container' style='font-size:${_getQuestionOptionTextSize()}'>
          $strLabelTransparent
          <input type='radio' id='r2' class='css-checkbox rb' name='radioName' value='2' ${vo.userSelectedOption == "2" ? "checked='checked'" : ""} $isDisabled>
          <label for='r2' class='css-label cb0' style='font-size:${_getQuestionOptionTextSize()}; width: 75%'>
            B. ${vo.option2}
          </label>
        </div><br><br>
      """;
      str.write(strOption2);
    }

    if (!isEmpty(vo.option3)) {
      String strOption3 = """
        <div class='radio-container' style='font-size:${_getQuestionOptionTextSize()}'>
          $strLabelTransparent
          <input type='radio' id='r3' class='css-checkbox rb' name='radioName' value='3' ${vo.userSelectedOption == "3" ? "checked='checked'" : ""} $isDisabled>
          <label for='r3' class='css-label cb0' style='font-size:${_getQuestionOptionTextSize()}; width: 75%'>
            C. ${vo.option3}
          </label>
        </div><br><br>
      """;
      str.write(strOption3);
    }

    if (!isEmpty(vo.option4)) {
      String strOption4 = """
        <div class='radio-container' style='font-size:${_getQuestionOptionTextSize()}'>
          $strLabelTransparent
          <input type='radio' id='r4' class='css-checkbox rb' name='radioName' value='4' ${vo.userSelectedOption == "4" ? "checked='checked'" : ""} $isDisabled>
          <label for='r4' class='css-label cb0' style='font-size:${_getQuestionOptionTextSize()}; width: 75%'>
            D. ${vo.option4}
          </label>
        </div><br><br>
      """;
      str.write(strOption4);
    }

    if (!isEmpty(vo.option5)) {
      String strOption5 = """
        <div class='radio-container' style='font-size:${_getQuestionOptionTextSize()}'>
          $strLabelTransparent
          <input type='radio' id='r5' class='css-checkbox rb' name='radioName' value='5' ${vo.userSelectedOption == "5" ? "checked='checked'" : ""} $isDisabled>
          <label for='r5' class='css-label cb0' style='font-size:${_getQuestionOptionTextSize()}; width: 75%'>
            E. ${vo.option5}
          </label>
        </div><br><br>
      """;
      str.write(strOption5);
    }

    if (!isEmpty(vo.option6)) {
      String strOption6 = """
        <div class='radio-container' style='font-size:${_getQuestionOptionTextSize()}'>
          $strLabelTransparent
          <input type='radio' id='r6' class='css-checkbox rb' name='radioName' value='6' ${vo.userSelectedOption == "6" ? "checked='checked'" : ""} $isDisabled>
          <label for='r6' class='css-label cb0' style='font-size:${_getQuestionOptionTextSize()}; width: 75%'>
            F. ${vo.option6}
          </label>
        </div><br><br>
      """;
      str.write(strOption6);
    }

    return str.toString();
  }

  String _getBooleanChoiceQuestionList(QuestionModel vo, String isDisabled) {
    String strLabelTransparent =
        "<label class='icon-' style='vertical-align:center;font-size:${_getQuestionTextSize()};color:#ffffff'>Y</label>";
    StringBuffer str = StringBuffer();

    String strOption1 = '<div id="div2">$strLabelTransparent'
        '<input type="radio" id="r1" class="css-checkbox rb" name="radioName" value="1" $isDisabled>';

    if (vo.userSelectedOption?.equalsIgnoreCase("True") == true) {
      strOption1 =
          '<div id="div2" style=font-size:${_getQuestionOptionTextSize()} >$strLabelTransparent'
          '<input type="radio" id="r1" class="css-checkbox rb" name="radioName" value="1" checked="checked" $isDisabled>';
    }
    str.write(strOption1);
    str.write(
        '<label for="r1" class="css-label cb0" style="vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%"><span>True</span></label></div>');
    str.write("<br><br>");

    String strOption2 =
        '<div id="div3" style=font-size:${_getQuestionOptionTextSize()}>$strLabelTransparent'
        '<input type="radio" id="r2" class="css-checkbox rb" name="radioName" value="2" $isDisabled>';
    if (vo.userSelectedOption?.equalsIgnoreCase("False") == true) {
      strOption2 =
          '<div id="div3" style=font-size:${_getQuestionOptionTextSize()} >$strLabelTransparent'
          '<input type="radio" id="r2" class="css-checkbox rb" name="radioName" value="2" checked="checked" $isDisabled>';
    }
    str.write(strOption2);
    str.write(
        '<label for="r2" class="css-label cb0" style="vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%"><span>False</span> </label></div>');
    str.write("<br><br>");
    return str.toString();
  }

  String _getMultiChoiceQuestionList(QuestionModel vo, String isDisable) {
    String strLabelTransparent =
        '<label class ="icon-" style ="vertical-align:center;font-size:${_getQuestionTextSize()};color:#ffffff">Y</label>';
    StringBuffer str = StringBuffer();
    // vo.option1 = vo.option1?.replaceAll("\$\$", "\$#");
    // vo.option2 = vo.option2?.replaceAll("\$\$", "\$#");
    // vo.option3 = vo.option3?.replaceAll("\$\$", "\$#");
    // vo.option4 = vo.option4?.replaceAll("\$\$", "\$#");
    // vo.option5 = vo.option5?.replaceAll("\$\$", "\$#");
    // vo.option6 = vo.option6?.replaceAll("\$\$", "\$#");

    if (!isEmpty(vo.option1)) {
      String strOption1 = """
      <div id="div2" style='font-size:${_getQuestionOptionTextSize()}; display: flex; align-items: center; margin-bottom: 15px;'>
        $strLabelTransparent
        <input type="checkbox" id='r1' class='css-checkbox cb' name='checkBoxName' value='1' ${vo.userSelectedOption == "1" ? "checked='checked'" : ""} onchange="UpdateStudentSelection(this.value);" $isDisable>
        <label for='r1' class='css-label cb1' style='font-size:${_getQuestionOptionTextSize()}; margin-left: 10px; width: auto;'>
          A. ${vo.option1}
        </label>
      </div>
      """;
      str.write(strOption1);
    }

    if (!isEmpty(vo.option2)) {
      String strOption2 = """
      <div id="div3" style='font-size:${_getQuestionOptionTextSize()}; display: flex; align-items: center; margin-bottom: 15px;'>
        $strLabelTransparent
        <input type="checkbox" id='r2' class='css-checkbox cb' name='checkBoxName' value='2' ${vo.userSelectedOption == "2" ? "checked='checked'" : ""} onchange="UpdateStudentSelection(this.value);" $isDisable>
        <label for='r2' class='css-label cb1' style='font-size:${_getQuestionOptionTextSize()}; margin-left: 10px; width: auto;'>
          B. ${vo.option2}
        </label>
      </div>
      """;
      str.write(strOption2);
    }

    if (!isEmpty(vo.option3)) {
      String strOption3 = """
      <div id="div4" style='font-size:${_getQuestionOptionTextSize()}; display: flex; align-items: center; margin-bottom: 15px;'>
        $strLabelTransparent
        <input type="checkbox" id='r3' class='css-checkbox cb' name='checkBoxName' value='3' ${vo.userSelectedOption == "3" ? "checked='checked'" : ""} onchange="UpdateStudentSelection(this.value);" $isDisable>
        <label for='r3' class='css-label cb1' style='font-size:${_getQuestionOptionTextSize()}; margin-left: 10px; width: auto;'>
          C. ${vo.option3}
        </label>
      </div>
      """;
      str.write(strOption3);
    }

    if (!isEmpty(vo.option4)) {
      String strOption4 = """
      <div id="div5" style='font-size:${_getQuestionOptionTextSize()}; display: flex; align-items: center; margin-bottom: 15px;'>
        $strLabelTransparent
        <input type="checkbox" id='r4' class='css-checkbox cb' name='checkBoxName' value='4' ${vo.userSelectedOption == "4" ? "checked='checked'" : ""} onchange="UpdateStudentSelection(this.value);" $isDisable>
        <label for='r4' class='css-label cb1' style='font-size:${_getQuestionOptionTextSize()}; margin-left: 10px; width: auto;'>
          D. ${vo.option4}
        </label>
      </div>
      """;
      str.write(strOption4);
    }

    if (!isEmpty(vo.option5)) {
      String strOption5 = """
      <div id="div6" style='font-size:${_getQuestionOptionTextSize()}; display: flex; align-items: center; margin-bottom: 15px;'>
        $strLabelTransparent
        <input type="checkbox" id='r5' class='css-checkbox cb' name='checkBoxName' value='5' ${vo.userSelectedOption == "5" ? "checked='checked'" : ""} onchange="UpdateStudentSelection(this.value);" $isDisable>
        <label for='r5' class='css-label cb1' style='font-size:${_getQuestionOptionTextSize()}; margin-left: 10px; width: auto;'>
          E. ${vo.option5}
        </label>
      </div>
      """;
      str.write(strOption5);
    }

    if (!isEmpty(vo.option6)) {
      String strOption6 = """
      <div id="div7" style='font-size:${_getQuestionOptionTextSize()}; display: flex; align-items: center; margin-bottom: 15px;'>
        $strLabelTransparent
        <input type="checkbox" id='r6' class='css-checkbox cb' name='checkBoxName' value='6' ${vo.userSelectedOption == "6" ? "checked='checked'" : ""} onchange="UpdateStudentSelection(this.value);" $isDisable>
        <label for='r6' class='css-label cb1' style='font-size:${_getQuestionOptionTextSize()}; margin-left: 10px; width: auto;'>
          F. ${vo.option6}
        </label>
      </div>
      """;
      str.write(strOption6);
    }

    return str.toString();
  }

  String _getFIBQuestionList(QuestionModel vo, String isDisabled) {
    StringBuffer str = StringBuffer();
    String strLabelTransparent =
        '<label class="icon-" style="vertical-align:center;font-size:${_getQuestionTextSize()} !important;color:#ffffff">Y</label>';

    String strOption1 =
        '<div id="div2" style=font-size:${_getQuestionOptionTextSize()} !important;>$strLabelTransparent'
        '<button class="css-submit" type="button" value="" onclick="showFIBOption(this);" $isDisabled>Your Answer</button></div>';

    if (!isEmpty(vo.userSelectedOption)) {
      strOption1 = '''
        <div id="div3" style="font-size:${_getQuestionOptionTextSize()} !important;">
          $strLabelTransparent
          <label style="font-weight:bold; font-size:${_getQuestionOptionTextSize()} !important;">Your Answer: </label>
          <label for="ans" style="font-size:${_getQuestionOptionTextSize()} !important; font-weight: normal;">${vo.userSelectedOption}</label>
          <br>
          <div id="div2" style="font-size:${_getQuestionOptionTextSize()} !important;">
            $strLabelTransparent
            <button $isDisabled class="css-submit" type="button" value="${vo.selectedOptionNo}" onclick="showFIBOption(this);">Change Answer</button>
          </div>
        </div>
      ''';
    }

    str.write(strOption1);
    return str.toString();
  }

  String _getOrderQuestionList(QuestionModel vo, String isDisabled) {
    String strLabelTransparent =
        '<label class="icon-" style="vertical-align:center;font-size:${_getQuestionTextSize()};color:#ffffff">Y</label>';
    StringBuffer str = StringBuffer();
    String strUserAnswerOrder = "";
    vo.option1 = vo.option1?.replaceAll("\$\$", "\$#");
    vo.option2 = vo.option2?.replaceAll("\$\$", "\$#");
    vo.option3 = vo.option3?.replaceAll("\$\$", "\$#");
    vo.option4 = vo.option4?.replaceAll("\$\$", "\$#");
    vo.option5 = vo.option5?.replaceAll("\$\$", "\$#");
    vo.option6 = vo.option6?.replaceAll("\$\$", "\$#");

    if (!isEmpty(vo.option1)) {
      str.write(
          '<div id="div2" style="font-size:${_getQuestionOptionTextSize()}">$strLabelTransparent'
          '<label for="r1" style="vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%">1.  ---  ${vo.option1}</label></div>');
      str.write('<br>');
      strUserAnswerOrder += "1";
    }

    if (!isEmpty(vo.option2)) {
      str.write(
          '<div id="div3" style="font-size:${_getQuestionOptionTextSize()}">$strLabelTransparent'
          '<label for="r2" style="vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%">2.  ---  ${vo.option2}</label></div>');
      str.write('<br>');
      strUserAnswerOrder += "2";
    }

    if (!isEmpty(vo.option3)) {
      str.write(
          '<div id="div4" style="font-size:${_getQuestionOptionTextSize()}">$strLabelTransparent'
          '<label for="r3" style="vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%">3.  ---  ${vo.option3}</label></div>');
      str.write('<br>');
      strUserAnswerOrder += "3";
    }

    if (!isEmpty(vo.option4)) {
      str.write(
          '<div id="div5" style="font-size:${_getQuestionOptionTextSize()}">$strLabelTransparent'
          '<label for="r4" style="vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%">4.  ---  ${vo.option4}</label></div>');
      str.write('<br>');
      strUserAnswerOrder += "4";
    }

    if (!isEmpty(vo.option5)) {
      str.write(
          '<div id="div6" style="font-size:${_getQuestionOptionTextSize()}">$strLabelTransparent'
          '<label for="r5" style="vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%">5.  ---  ${vo.option5}</label></div>');
      str.write('<br>');
      strUserAnswerOrder += "5";
    }

    if (!isEmpty(vo.option6)) {
      str.write(
          '<div id="div7" style="font-size:${_getQuestionOptionTextSize()}">$strLabelTransparent'
          '<label for="r6" style="vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%">6.  ---  ${vo.option6}</label></div>');
      strUserAnswerOrder += "6";
    }

    if (strUserAnswerOrder.isNotEmpty) {
      // Remove the trailing comma
      strUserAnswerOrder =
          strUserAnswerOrder.substring(0, strUserAnswerOrder.length - 1);
    }

    String strOption1 = '<br><div id="div8">$strLabelTransparent'
        '<button $isDisabled class="css-submit" type="button" value="$strUserAnswerOrder" onclick="showOrderoption(this);">Arrange Options</button>';

    if (!isEmpty(vo.selectedOptionNo)) {
      strOption1 = '<br><div id="div9">$strLabelTransparent'
          '<label style="font-weight:bold"> Your Order: </label><label for="ans">${vo.selectedOptionNo}</label>'
          '<br><div id="div8">$strLabelTransparent'
          '<button $isDisabled class="css-submit" type="button" value="${vo.selectedOptionNo}" onclick="showOrderoption(this);">Change Options</button>';
    }

    str.write(strOption1);
    return str.toString();
  }

  String _getMatchColumnQuestionList(QuestionModel vo, String isDisabled) {
    String strLabelTransparent =
        "<label class =\"icon-\" style ='vertical-align:center;font-size:${_getQuestionTextSize()};color:#ffffff'>Y</label>";
    StringBuffer str = StringBuffer();
    String strMatchBValue = "";
    String strMatchAValue = "";
    vo.matchA = vo.matchA?.replaceAll("\$\$", "\$#");
    vo.matchB = vo.matchB?.replaceAll("\$\$", "\$#");
    if (!isEmpty(vo.matchA)) {
      try {
        var obj = jsonDecode(vo.matchA.toString()) as Map<String, dynamic>;
        var arr = obj['Options']['OptionItems'] as List<dynamic>;

        try {
          if (!isEmpty(vo.matchB)) {
            var objMatchB =
                jsonDecode(vo.matchB.toString()) as Map<String, dynamic>;
            if (objMatchB.containsKey('Options')) {
              var arrMatchB =
                  objMatchB['Options']['OptionItems'] as List<dynamic>;

              for (int i = 0; i < arrMatchB.length; i++) {
                strMatchBValue += "${Utils.getSelectedOptionInPQR(i + 1)},";
                String optionB = arrMatchB[i]['Value'];

                if (i < arr.length) {
                  strMatchAValue += "${Utils.getSelectedOptionInABC(i + 1)},";
                  String strOption = arr[i]['Value'];
                  str.write("""
                <div class="col-md-12 col-sm-12 col-lg-12 col-xs-12">
                  <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4">
                    <label for="r1" style="vertical-align:center;font-size:20px">
                      ${Utils.getSelectedOptionInABC(i + 1)}. $strOption
                    </label>
                  </div>
                  <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4">
                    <label for="r2" style="vertical-align:center;font-size:20px"> ----- </label>
                  </div>
                  <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4">
                    <label for="r3" style="vertical-align:center;font-size:20px">
                      ${Utils.getSelectedOptionInPQR(i + 1)}. $optionB
                    </label>
                  </div>
                </div>
              """);
                } else {
                  str.write("""
                <div class="col-md-12 col-sm-12 col-lg-12 col-xs-12">
                  <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4"></div>
                  <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4"></div>
                  <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4">
                    <label for="r3" style="vertical-align:center;font-size:20px">
                      ${Utils.getSelectedOptionInPQR(i + 1)}. $optionB
                    </label>
                  </div>
                </div>
              """);
                }
              }
            } else {
              List<String>? strMatchB = vo.matchB?.split(",");
              for (int i = 0; i < (strMatchB?.length ?? 0); i++) {
                strMatchBValue += "${Utils.getSelectedOptionInPQR(i + 1)},";
                if (i < arr.length) {
                  strMatchAValue += "${Utils.getSelectedOptionInABC(i + 1)},";
                  String strOption = arr[i]['Value'];
                  str.write("""
                <div class="col-md-12 col-sm-12 col-lg-12 col-xs-12">
                  <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4">
                    <label for="r1" style="vertical-align:center;font-size:20px">
                      ${Utils.getSelectedOptionInABC(i + 1)}. $strOption
                    </label>
                  </div>
                  <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4">
                    <label for="r2" style="vertical-align:center;font-size:20px"> ----- </label>
                  </div>
                  <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4">
                    <label for="r3" style="vertical-align:center;font-size:20px">
                      ${Utils.getSelectedOptionInPQR(i + 1)}. ${strMatchB?[i]}
                    </label>
                  </div>
                </div>
              """);
                }
              }
            }
          }
        } catch (e) {
          print(e);
        }
      } catch (e) {
        print(e);
      }

      // Generating the HTML for the button
      strMatchBValue = strMatchBValue.substring(0, strMatchBValue.length - 1);
      strMatchAValue = strMatchAValue.substring(0, strMatchAValue.length - 1);
      String userAnswer = vo.userSelectedOption ?? '';
      String queryParameter = "$strMatchAValue'$strMatchBValue'$userAnswer";

      String strOption1 = """
      <br>
      <div id="div8">$strLabelTransparent
        <button $isDisabled class="css-submit" type="button" value="$queryParameter" onclick="showMatchColumn(this.value);">
          Arrange Columns
        </button>
      </div>
    """;

      if (!isEmpty(vo.userSelectedOption)) {
        List<String>? strOptions = vo.userSelectedOption?.split(",");
        StringBuffer strOption = StringBuffer();

        // Build the option string
        for (int l = 0; l < (strOptions?.length ?? 0); l++) {
          if (!isEmpty(strOptions?[l])) {
            strOption.write(
                "${Utils.getSelectedOptionInABC(l + 1)} -> ${strOptions?[l].replaceAll(":", ",")} ; ");
          }
        }

        // Remove the last 3 characters (" ; ") and replace numbers with letters
        String finalStrOption = strOption.toString();
        if (!isEmpty(finalStrOption)) {
          finalStrOption =
              finalStrOption.substring(0, finalStrOption.length - 3);

          // Map numbers 1-6 to letters P-U
          finalStrOption =
              finalStrOption.replaceAllMapped(RegExp(r'[1-6]'), (match) {
            const Map<String, String> numberToLetterMap = {
              "1": "P",
              "2": "Q",
              "3": "R",
              "4": "S",
              "5": "T",
              "6": "U"
            };
            return numberToLetterMap[match.group(0)]!;
          });
        }

        strOption1 = """
        <br>
        <div id="div9" $isDisabled>
          $strLabelTransparent
          <label style="font-weight:bold;font-size:${_getQuestionOptionTextSize()};">Your Answer:</label>
          <label for="ans">$strOption</label>
          <br><br>
          <div id="div8">$strLabelTransparent
            <button $isDisabled class="css-submit" type="button" value="$queryParameter" onclick="showMatchColumn(this.value);">
              Change Columns
            </button>
          </div>
        </div>
      """;
      }

      str.write(strOption1);
    }

    return str.toString();
  }

//Question solution Type's
  String _getTestSolutionSingleChoice(QuestionModel vo) {
    String strIconLabel =
        "<label class=\"icon-\" style='vertical-align:center;font-size:${_getQuestionTextSize()};color:#eaa53c'>Y</label>";
    const String strIconLabelTransparent =
        "<label class =\"icon-\" style =\"vertical-align:center;font-size:16px;color:#ffffff\">Y</label>";
    StringBuffer str = StringBuffer();
    vo.option1 = vo.option1?.replaceAll("\$\$", "\$#");
    vo.option2 = vo.option2?.replaceAll("\$\$", "\$#");
    vo.option3 = vo.option3?.replaceAll("\$\$", "\$#");
    vo.option4 = vo.option4?.replaceAll("\$\$", "\$#");
    vo.option5 = vo.option5?.replaceAll("\$\$", "\$#");
    vo.option6 = vo.option6?.replaceAll("\$\$", "\$#");
    if (!isEmpty(vo.option1)) {
      String strOption1 =
          "<div id=\"div2\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strIconLabelTransparent"
          "<input type=\"radio\" id =\"r1\" class=\"css-checkbox rb\" name=\"radioName\" value=\"1\" disabled=\"disabled\">";
      String strRadioLabel = "A."
          "<label for =\"r1\" class=\"css-label cb0\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">${vo.option1}</label></div>";

      if (vo.userSelectedOption == "1") {
        strOption1 =
            "<div id=\"div2\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strIconLabel<input type=\"radio\" id =\"r1\" class=\"css-checkbox rb\" name=\"radioName\" value=\"1\" disabled=\"disabled\" checked=\"checked\">";
      }
      if (double.parse(vo.answerText ?? "0") == 1) {
        strRadioLabel = "A."
            "<label for =\"r1\" class=\"css-label cb0 selectrdo\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">${vo.option1}</label></div>";
      }
      str.write(strOption1);
      str.write(strRadioLabel);
      str.write("<br><br>");
    }

    if (!isEmpty(vo.option2)) {
      String strOption2 =
          "<div id=\"div3\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strIconLabelTransparent"
          "<input type=\"radio\" id =\"r2\" class=\"css-checkbox rb\" name=\"radioName\" value=\"2\" disabled=\"disabled\">";
      String strRadioLabel2 = "B."
          "<label for =\"r2\" class=\"css-label cb0\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">${vo.option2}</label></div>";

      if (vo.userSelectedOption == "2") {
        strOption2 =
            "<div id=\"div3\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strIconLabel<input type=\"radio\" id =\"r2\" class=\"css-checkbox rb\" name=\"radioName\" value=\"2\" disabled=\"disabled\" checked=\"checked\">";
      }
      if (double.parse(vo.answerText ?? "0") == 2) {
        strRadioLabel2 = "B."
            "<label for =\"r2\" class=\"css-label cb0 selectrdo\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">${vo.option2}</label></div>";
      }
      str.write(strOption2);
      str.write(strRadioLabel2);
      str.write("<br><br>");
    }

    if (!isEmpty(vo.option3)) {
      String strOption3 =
          "<div id=\"div4\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strIconLabelTransparent"
          "<input type=\"radio\" id =\"r3\" class=\"css-checkbox rb\" name=\"radioName\" value=\"3\" disabled=\"disabled\">";
      String strRadioLabel3 = "C."
          "<label for =\"r3\" class=\"css-label cb0\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">${vo.option3}</label></div>";

      if (vo.userSelectedOption == "3") {
        strOption3 =
            "<div id=\"div4\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strIconLabel<input type=\"radio\" id =\"r3\" class=\"css-checkbox rb\" name=\"radioName\" value=\"3\" disabled=\"disabled\" checked=\"checked\">";
      }
      if (double.parse(vo.answerText ?? "0") == 3) {
        strRadioLabel3 = "C."
            "<label for =\"r3\" class=\"css-label cb0 selectrdo\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">${vo.option3}</label></div>";
      }
      str.write(strOption3);
      str.write(strRadioLabel3);
      str.write("<br><br>");
    }

    if (!isEmpty(vo.option4)) {
      String strOption4 =
          "<div id=\"div5\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strIconLabelTransparent"
          "<input type=\"radio\" id =\"r4\" class=\"css-checkbox rb\" name=\"radioName\" value=\"4\" disabled=\"disabled\">";
      String strRadioLabel4 = "D."
          "<label for =\"r4\" class=\"css-label cb0\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">${vo.option4}</label></div>";

      if (vo.userSelectedOption == "4") {
        strOption4 =
            "<div id=\"div5\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strIconLabel<input type=\"radio\" id =\"r4\" class=\"css-checkbox rb\" name=\"radioName\" value=\"4\" disabled=\"disabled\" checked=\"checked\">";
      }
      if (double.parse(vo.answerText ?? "0") == 4) {
        strRadioLabel4 = "D."
            "<label for =\"r4\" class=\"css-label cb0 selectrdo\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">${vo.option4}</label></div>";
      }
      str.write(strOption4);
      str.write(strRadioLabel4);
      str.write("<br><br>");
    }

    if (!isEmpty(vo.option5)) {
      String strOption5 =
          "<div id=\"div6\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strIconLabelTransparent"
          "<input type=\"radio\" id =\"r5\" class=\"css-checkbox rb\" name=\"radioName\" value=\"5\" disabled=\"disabled\">";
      String strRadioLabel5 = "E."
          "<label for =\"r5\" class=\"css-label cb0\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">${vo.option5}</label></div>";

      if (vo.userSelectedOption == "5") {
        strOption5 =
            "<div id=\"div6\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strIconLabel<input type=\"radio\" id =\"r5\" class=\"css-checkbox rb\" name=\"radioName\" value=\"5\" disabled=\"disabled\" checked=\"checked\">";
      }
      if (double.parse(vo.answerText ?? "0") == 5) {
        strRadioLabel5 = "E."
            "<label for =\"r5\" class=\"css-label cb0 selectrdo\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">${vo.option5}</label></div>";
      }
      str.write(strOption5);
      str.write(strRadioLabel5);
      str.write("<br><br>");
    }

    if (!isEmpty(vo.option6)) {
      String strOption6 =
          "<div id=\"div7\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strIconLabelTransparent"
          "<input type=\"radio\" id =\"r6\" class=\"css-checkbox rb\" name=\"radioName\" value=\"6\" disabled=\"disabled\">";
      String strRadioLabel6 = "F."
          "<label for =\"r6\" class=\"css-label cb0\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">${vo.option6}</label></div>";

      if (vo.userSelectedOption == "6") {
        strOption6 =
            "<div id=\"div7\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strIconLabel<input type=\"radio\" id =\"r6\" class=\"css-checkbox rb\" name=\"radioName\" value=\"6\" disabled=\"disabled\" checked=\"checked\">";
      }
      if (double.parse(vo.answerText ?? "0") == 6) {
        strRadioLabel6 = "F."
            "<label for =\"r6\" class=\"css-label cb0 selectrdo\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">${vo.option6}</label></div>";
      }
      str.write(strOption6);
      str.write(strRadioLabel6);
    }

    return str.toString();
  }
  String _getTestSolutionBooleanChoice(QuestionModel vo) {
    String strIconLabel =
        "<label class=\"icon-\" style='vertical-align:center;font-size:${_getQuestionTextSize()};color:#eaa53c'>Y</label>";
    String strIconLabelTransparent =
        "<label class=\"icon-\" style=\"vertical-align:center;font-size:25px;color:#ffffff\">Y</label>";

    StringBuffer str = StringBuffer();

    String strOption1 =
        "<div id=\"div2\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strIconLabelTransparent"
        "<input type=\"radio\" id=\"r1\" class=\"css-checkbox rb\" name=\"radioName\" value=\"1\" disabled=\"disabled\">";

    String strRadioLabel =
        "<label for=\"r1\" class=\"css-label cb0\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">True</label></div>";

    if (vo.userSelectedOption?.toLowerCase() == "true") {
      strOption1 =
      "<div id=\"div2\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strIconLabel"
          "<input type=\"radio\" id=\"r1\" class=\"css-checkbox rb\" name=\"radioName\" value=\"1\" disabled=\"disabled\" checked=\"checked\">";
    }

    if (vo.answerText?.toLowerCase() == "true") {
      strRadioLabel =
      "<label for=\"r1\" class=\"css-label cb0 selectrdo\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">True</label></div>";
    }

    str.write(strOption1);
    str.write(strRadioLabel);
    str.write("<br>");

    String strOption2 =
        "<div id=\"div3\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strIconLabelTransparent"
        "<input type=\"radio\" id=\"r2\" class=\"css-checkbox rb\" name=\"radioName\" value=\"0\" disabled=\"disabled\">";

    String strRadioLabel2 =
        "<label for=\"r2\" class=\"css-label cb0\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">False</label></div>";

    if (vo.userSelectedOption?.toLowerCase() == "false") {
      strOption2 =
      "<div id=\"div3\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strIconLabel"
          "<input type=\"radio\" id=\"r2\" class=\"css-checkbox rb\" name=\"radioName\" value=\"0\" disabled=\"disabled\" checked=\"checked\">";
    }

    if (vo.answerText?.toLowerCase() == "false") {
      strRadioLabel2 =
      "<label for=\"r2\" class=\"css-label cb0 selectrdo\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">False</label></div>";
    }

    str.write(strOption2);
    str.write(strRadioLabel2);

    return str.toString();
  }
  String _getTestSolutionFIB(QuestionModel vo) {
    String strIconLabel =
        "<label class=\"icon-\" style='vertical-align:center;font-size:${_getQuestionTextSize()};color:#eaa53c'>Y</label>";

    String strOption1 =
        "<div id=\"div3\">$strIconLabel<label for=\"ans\"> Skipped</label></div>";

    if (!isEmpty(vo.userSelectedOption)) {
      strOption1 =
      "<div id=\"div3\">$strIconLabel<label for=\"ans\"> ${vo.userSelectedOption}</label></div>";
    }

    return strOption1;
  }
  String _getTestSolutionOrder(QuestionModel vo) {
    String strLabelTransparent =
        "<label class=\"icon-\" style='vertical-align:center;font-size:${_getQuestionTextSize()};color:#ffffff'>Y</label>";
    StringBuffer str = StringBuffer();
    if (!isEmpty(vo.option1)) {
      str.write(
          " <div id=\"div2\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strLabelTransparent<label for=\"r1\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">1.  ---  ${vo.option1}</label></div>");
      str.write("<br>");
    }
    if (!isEmpty(vo.option2)) {
      str.write(
          "<div id=\"div3\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strLabelTransparent<label for=\"r2\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">2.  ---  ${vo.option2}</label></div>");
      str.write("<br>");
    }
    if (!isEmpty(vo.option3)) {
      str.write(
          "<div id=\"div4\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strLabelTransparent<label for=\"r3\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">3. ---  ${vo.option3}</label></div>");
      str.write("<br>");
    }
    if (!isEmpty(vo.option4)) {
      str.write(
          "<div id=\"div5\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strLabelTransparent<label for=\"r4\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">4. ---  ${vo.option4}</label></div>");
      str.write("<br>");
    }
    if (!isEmpty(vo.option5)) {
      str.write(
          "<div id=\"div6\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strLabelTransparent<label for=\"r5\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">5. ---  ${vo.option5}</label></div>");
      str.write("<br>");
    }
    if (!isEmpty(vo.option6)) {
      str.write(
          "<div id=\"div7\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strLabelTransparent<label for=\"r6\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">6.  ---  ${vo.option6}</label></div>");
      str.write("<br>");
    }

    String strIconLabel =
        "<label class=\"icon-\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};color:#eaa53c\">Y</label>";
    String strOption1 =
        "<div id=\"div8\">$strIconLabel<label for=\"ans\"> Skipped</label></div>";
    if (!isEmpty(vo.userSelectedOption)) {
      strOption1 =
      "<div id=\"div8\">$strIconLabel<label for=\"ans\"> ${vo.userSelectedOption}</label></div>";
    }

    str.write(strOption1);

    return str.toString();
  }
  String _getTestSolutionMultiChoice(QuestionModel vo) {
    String strIconLabel =
        '<label class ="icon-" style ="vertical-align:center;font-size:${_getQuestionTextSize()};color:#eaa53c">Y</label>';
    String strIconLabelTransparent =
        '<label class ="icon-" style ="vertical-align:center;font-size:${_getQuestionTextSize()};color:#ffffff">Y</label>';
    StringBuffer str = StringBuffer();

    if (!isEmpty(vo.option1)) {
      String strOption1 =
          '<div id="div2" style="font-size:${_getQuestionOptionTextSize()}">$strIconLabelTransparent<input type="checkbox" id ="r1"  class="css-checkbox cb" name="checkboxName" value="1" disabled="disabled">';
      String strRadioLabel =
          'A.<label for="r1" class="css-label cb1" style ="vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%">${vo.option1}</label></div>';

      if (vo.answerText?.contains("1") == true) {
        if (vo.userSelectedOption?.contains("1") ?? false) {
          strOption1 =
          '<div id="div2" style="font-size:${_getQuestionOptionTextSize()}">$strIconLabel<input type="checkbox" id ="r1" class="css-checkbox cb" name="checkboxName" value="1"  disabled="disabled">';
        }
        strRadioLabel =
        'A.<label for="r1" class="css-label cb1 selectchk" style ="vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%">${vo.option1}</label></div>';
      } else {
        if (vo.userSelectedOption?.contains("1") ?? false) {
          strOption1 =
          '<div id="div2" style="font-size:${_getQuestionOptionTextSize()}">$strIconLabel<input type="checkbox" id ="r1" class="css-checkbox cb" name="checkboxName" value="1"  disabled="disabled" checked="checked">';
        }
      }

      str.write(strOption1);
      str.write(strRadioLabel);
      str.write("<br><br>");
    }

    if (!isEmpty(vo.option2)) {
      String strOption2 =
          '<div id="div3" style="font-size:${_getQuestionOptionTextSize()}">$strIconLabelTransparent<input type="checkbox" id ="r2" class="css-checkbox cb" name="checkboxName" value="2" disabled="disabled">';
      String strRadioLabel2 =
          'B.<label for="r2" class="css-label cb1" style ="vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%">${vo.option2}</label></div>';

      if (vo.answerText?.contains("2") == true) {
        if (vo.userSelectedOption?.contains("2") ?? false) {
          strOption2 =
          '<div id="div3" style="font-size:${_getQuestionOptionTextSize()}">$strIconLabel<input type="checkbox" id ="r2" class="css-checkbox cb" name="checkboxName" value="2"  disabled="disabled">';
        }
        strRadioLabel2 =
        'B.<label for="r2" class="css-label cb1 selectchk" style ="vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%">${vo.option2}</label></div>';
      } else {
        if (vo.userSelectedOption?.contains("2") ?? false) {
          strOption2 =
          '<div id="div3" style="font-size:${_getQuestionOptionTextSize()}">$strIconLabel<input type="checkbox" id ="r2" class="css-checkbox cb" name="checkboxName" value="2"  disabled="disabled" checked="checked">';
        }
      }

      str.write(strOption2);
      str.write(strRadioLabel2);
      str.write("<br><br>");
    }

    if (!isEmpty(vo.option3)) {
      String strOption3 =
          '<div id="div4" style="font-size:${_getQuestionOptionTextSize()}">$strIconLabelTransparent<input type="checkbox" id ="r3" class="css-checkbox cb" name="checkboxName" value="3" disabled="disabled">';
      String strRadioLabel3 =
          'C.<label for="r3" class="css-label cb1" style ="vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%">${vo.option3}</label></div>';

      if (vo.answerText?.contains("3") == true) {
        if (vo.userSelectedOption?.contains("3") ?? false) {
          strOption3 =
          '<div id="div4" style="font-size:${_getQuestionOptionTextSize()}">$strIconLabel<input type="radio" id ="r3" class="css-checkbox cb" name="checkBoxName" value="3"  disabled="disabled">';
        }
        strRadioLabel3 =
        'C.<label for="r3" class="css-label cb1 selectchk" style ="vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%">${vo.option3}</label></div>';
      } else {
        if (vo.userSelectedOption?.contains("3") ?? false) {
          strOption3 =
          '<div id="div4" style="font-size:${_getQuestionOptionTextSize()}">$strIconLabel<input type="checkbox" id ="r3" class="css-checkbox cb" name="checkboxName" value="3"  disabled="disabled" checked="checked">';
        }
      }

      str.write(strOption3);
      str.write(strRadioLabel3);
      str.write("<br><br>");
    }

    if (!isEmpty(vo.option4)) {
      String strOption4 =
          '<div id="div5" style="font-size:${_getQuestionOptionTextSize()}">$strIconLabelTransparent<input type="checkbox" id ="r4" class="css-checkbox cb" name="checkboxName" value="4" disabled="disabled">';
      String strRadioLabel4 =
          'D.<label for="r4" class="css-label cb1" style ="vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%">${vo.option4}</label></div>';

      if (vo.answerText?.contains("4") == true) {
        if (vo.userSelectedOption?.contains("4") ?? false) {
          strOption4 =
          '<div id="div5" style="font-size:${_getQuestionOptionTextSize()}">$strIconLabel<input type="checkbox" id ="r4" class="css-checkbox cb" name="checkboxName" value="4"  disabled="disabled">';
        }
        strRadioLabel4 =
        'D.<label for="r4" class="css-label cb1 selectchk" style ="vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%">${vo.option4}</label></div>';
      } else {
        if (vo.userSelectedOption?.contains("4") ?? false) {
          strOption4 =
          '<div id="div5" style="font-size:${_getQuestionOptionTextSize()}">$strIconLabel<input type="checkbox" id ="r4" class="css-checkbox cb" name="checkboxName" value="4"  disabled="disabled" checked="checked">';
        }
      }

      str.write(strOption4);
      str.write(strRadioLabel4);
      str.write("<br><br>");
    }

    if (!isEmpty(vo.option5)) {
      String strOption5 =
          '<div id="div6" style="font-size:${_getQuestionOptionTextSize()}">$strIconLabelTransparent<input type="checkbox" id ="r5" class="css-checkbox cb" name="checkboxName" value="5" disabled="disabled">';
      String strRadioLabel5 =
          'E.<label for="r5" class="css-label cb1" style ="vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%">${vo.option5}</label></div>';

      if (vo.answerText?.contains("5") == true) {
        if (vo.userSelectedOption?.contains("5") ?? false) {
          strOption5 =
          '<div id="div6" style="font-size:${_getQuestionOptionTextSize()}">$strIconLabel<input type="checkbox" id ="r5" class="css-checkbox cb" name="checkboxName" value="5"  disabled="disabled">';
        }
        strRadioLabel5 =
        'E.<label for="r5" class="css-label cb1 selectchk" style ="vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%">${vo.option5}</label></div>';
      } else {
        if (vo.userSelectedOption?.contains("5") ?? false) {
          strOption5 =
          '<div id="div6" style="font-size:${_getQuestionOptionTextSize()}">$strIconLabel<input type="checkbox" id ="r5" class="css-checkbox cb" name="checkboxName" value="5"  disabled="disabled" checked="checked">';
        }
      }

      str.write(strOption5);
      str.write(strRadioLabel5);
    }
    if (!isEmpty(vo.option6)) {
      String strOption6 =
          '<div id="div7" style="font-size:${_getQuestionOptionTextSize()}">$strIconLabelTransparent<input type="checkbox" id ="r6" class="css-checkbox cb" name="checkboxName" value="6" disabled="disabled">';
      String strRadioLabel6 =
          'F.<label for="r6" class="css-label cb1" style ="vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%">${vo.option6}</label></div>';

      if (vo.answerText?.contains("6") == true) {
        if (vo.userSelectedOption?.contains("6") ?? false) {
          strOption6 =
          '<div id="div7" style="font-size:${_getQuestionOptionTextSize()}">$strIconLabel<input type="checkbox" id ="r6" class="css-checkbox cb" name="checkboxName" value="6"  disabled="disabled">';
        }
        strRadioLabel6 =
        'F.<label for="r6" class="css-label cb1 selectchk" style ="vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%">${vo.option6}</label></div>';
      } else {
        if (vo.userSelectedOption?.contains("6") ?? false) {
          strOption6 =
          '<div id="div7" style="font-size:${_getQuestionOptionTextSize()}">$strIconLabel<input type="checkbox" id ="r6" class="css-checkbox cb" name="checkboxName" value="6"  disabled="disabled" checked="checked">';
        }
      }

      str.write(strOption6);
      str.write(strRadioLabel6);
    }

    return str.toString();
  }
  String _getTestSolutionMatchColumn(QuestionModel vo) {
    StringBuffer str = StringBuffer();
    String strMatchBValue = "";
    String strMatchAValue = "";

    if (!isEmpty(vo.matchA)) {
      try {
        final obj = json.decode(vo.matchA!);
        final arr = obj['Options']['OptionItems'];

        try {
          final objMatchB = json.decode(vo.matchB.toString());
          if (objMatchB.containsKey('Options')) {
            final arrMatchB = objMatchB['Options']['OptionItems'];

            for (int i = 0; i < arrMatchB.length; i++) {
              strMatchBValue += '${Utils.getSelectedOptionInPQR(i + 1)},';
              String optionB = arrMatchB[i]['Value'];

              if (i < arr.length) {
                strMatchAValue += '${Utils.getSelectedOptionInABC(i + 1)},';
                String strOption = arr[i]['Value'];
                str.write("""
                <div class="col-md-12 col-sm-12 col-lg-12 col-xs-12">
                  <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4">
                    <label for="r1" style="vertical-align:center;font-size:20px">${Utils.getSelectedOptionInABC(i + 1)}. $strOption</label>
                  </div>
                  <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4">
                    <label for="r2" style="vertical-align:center;font-size:20px"> ----- </label>
                  </div>
                  <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4">
                    <label for="r3" style="vertical-align:center;font-size:20px">${Utils.getSelectedOptionInPQR(i + 1)}. $optionB</label>
                  </div>
                </div>
              """);
              } else {
                str.write("""
                <div class="col-md-12 col-sm-12 col-lg-12 col-xs-12">
                  <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4"></div>
                  <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4"></div>
                  <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4">
                    <label for="r3" style="vertical-align:center;font-size:20px">${Utils.getSelectedOptionInPQR(i + 1)}. $optionB</label>
                  </div>
                </div>
              """);
              }
            }
          } else {
            List<String>? strMatchB = vo.matchB?.split(',');
            for (int i = 0; i < (strMatchB?.length ?? 0); i++) {
              strMatchBValue += '${Utils.getSelectedOptionInPQR(i + 1)},';

              if (i < arr.length) {
                strMatchAValue += '${Utils.getSelectedOptionInABC(i + 1)},';
                String strOption = arr[i]['Value'];
                str.write("""
                <div class="col-md-12 col-sm-12 col-lg-12 col-xs-12">
                  <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4">
                    <label for="r1" style="vertical-align:center;font-size:20px">${Utils.getSelectedOptionInABC(i + 1)}. $strOption</label>
                  </div>
                  <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4">
                    <label for="r2" style="vertical-align:center;font-size:20px"> ----- </label>
                  </div>
                  <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4">
                    <label for="r3" style="vertical-align:center;font-size:20px">${Utils.getSelectedOptionInPQR(i + 1)}. ${strMatchB?[i]}</label>
                  </div>
                </div>
              """);
              } else {
                str.write("""
                <div class="col-md-12 col-sm-12 col-lg-12 col-xs-12">
                  <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4"></div>
                  <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4"></div>
                  <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4">
                    <label for="r3" style="vertical-align:center;font-size:20px">${Utils.getSelectedOptionInPQR(i + 1)}. ${strMatchB?[i]}</label>
                  </div>
                </div>
              """);
              }
            }
          }
        } catch (e) {
          print(e);
          List<String>? strMatchB = vo.matchB?.split(',');
          for (int i = 0; i < (strMatchB?.length ?? 0); i++) {
            strMatchBValue += '${Utils.getSelectedOptionInPQR(i + 1)},';
            if (i < arr.length) {
              strMatchAValue += '${Utils.getSelectedOptionInABC(i + 1)},';
              String strOption = arr[i]['Value'];
              str.write("""
              <div class="col-md-12 col-sm-12 col-lg-12 col-xs-12">
                <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4">
                  <label for="r1" style="vertical-align:center;font-size:20px">${Utils.getSelectedOptionInABC(i + 1)}. $strOption</label>
                </div>
                <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4">
                  <label for="r2" style="vertical-align:center;font-size:20px"> ----- </label>
                </div>
                <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4">
                  <label for="r3" style="vertical-align:center;font-size:20px">${Utils.getSelectedOptionInPQR(i + 1)}. ${strMatchB?[i]}</label>
                </div>
              </div>
            """);
            } else {
              str.write("""
              <div class="col-md-12 col-sm-12 col-lg-12 col-xs-12">
                <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4"></div>
                <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4"></div>
                <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4">
                  <label for="r3" style="vertical-align:center;font-size:20px">${Utils.getSelectedOptionInPQR(i + 1)}. ${strMatchB?[i]}</label>
                </div>
              </div>
            """);
            }
          }
        }
      } catch (e) {
        print(e);
      }

      String strIconLabel =
          '<label class="icon-" style="vertical-align:center;font-size:${_getQuestionTextSize()};color:#eaa53c">Y</label>';
      String strOption1 =
          '<div id="div3">$strIconLabel<label for="ans"> Skipped</label></div>';

      if (!isEmpty(vo.userSelectedOption)) {
        List<String>? strOptions = vo.userSelectedOption?.split(',');
        String strOption = "";
        for (int l = 0; l < (strOptions?.length ?? 0); l++) {
          if (strOptions![l].isNotEmpty) {
            strOption +=
            '${Utils.getSelectedOptionInABC(l + 1)}->${strOptions[l].replaceAll(":", ",")} ; ';
          }
        }
        if (strOption.trim().isNotEmpty) {
          strOption = strOption.substring(0, strOption.length - 3);
          strOption = strOption
              .replaceAll("1", "P")
              .replaceAll("2", "Q")
              .replaceAll("3", "R")
              .replaceAll("4", "S")
              .replaceAll("5", "T")
              .replaceAll("6", "U");
          strOption1 =
          '<div id="div3">$strIconLabel<label for="ans"> $strOption</label></div>';
        }
      }

      str.write("<br>");
      str.write(strOption1);
      str.write("<br>");
      str.write("<br>");
    }

    return str.toString();
  }


  String _getDynamicTestSolutionSingleChoice(QuestionModel vo) {
    String strIconLabel =
        "<label class=\"icon-\" style='vertical-align:center;font-size:${_getQuestionTextSize()};color:#eaa53c'>Y</label>";
    const String strIconLabelTransparent =
        "<label class =\"icon-\" style =\"vertical-align:center;font-size:16px;color:#ffffff\">Y</label>";
    StringBuffer str = StringBuffer();
    vo.option1 = vo.option1?.replaceAll("\$\$", "\$#");
    vo.option2 = vo.option2?.replaceAll("\$\$", "\$#");
    vo.option3 = vo.option3?.replaceAll("\$\$", "\$#");
    vo.option4 = vo.option4?.replaceAll("\$\$", "\$#");
    vo.option5 = vo.option5?.replaceAll("\$\$", "\$#");
    vo.option6 = vo.option6?.replaceAll("\$\$", "\$#");
    if (!isEmpty(vo.option1)) {
      String strOption1 =
          "<div id=\"div2\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strIconLabelTransparent"
          "<input type=\"radio\" id =\"r1\" class=\"css-checkbox rb\" name=\"radioName\" value=\"1\" disabled=\"disabled\">";
      String strRadioLabel = "A."
          "<label for =\"r1\" class=\"css-label cb0\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">${vo.option1}</label></div>";

      if (vo.selectedOptionNo == "1") {
        strOption1 =
        "<div id=\"div2\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strIconLabel<input type=\"radio\" id =\"r1\" class=\"css-checkbox rb\" name=\"radioName\" value=\"1\" disabled=\"disabled\" checked=\"checked\">";
      }
      if (double.parse(vo.answerText ?? "0") == 1) {
        strRadioLabel = "A."
            "<label for =\"r1\" class=\"css-label cb0 selectrdo\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">${vo.option1}</label></div>";
      }
      str.write(strOption1);
      str.write(strRadioLabel);
      str.write("<br><br>");
    }

    if (!isEmpty(vo.option2)) {
      String strOption2 =
          "<div id=\"div3\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strIconLabelTransparent"
          "<input type=\"radio\" id =\"r2\" class=\"css-checkbox rb\" name=\"radioName\" value=\"2\" disabled=\"disabled\">";
      String strRadioLabel2 = "B."
          "<label for =\"r2\" class=\"css-label cb0\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">${vo.option2}</label></div>";

      if (vo.selectedOptionNo == "2") {
        strOption2 =
        "<div id=\"div3\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strIconLabel<input type=\"radio\" id =\"r2\" class=\"css-checkbox rb\" name=\"radioName\" value=\"2\" disabled=\"disabled\" checked=\"checked\">";
      }
      if (double.parse(vo.answerText ?? "0") == 2) {
        strRadioLabel2 = "B."
            "<label for =\"r2\" class=\"css-label cb0 selectrdo\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">${vo.option2}</label></div>";
      }
      str.write(strOption2);
      str.write(strRadioLabel2);
      str.write("<br><br>");
    }

    if (!isEmpty(vo.option3)) {
      String strOption3 =
          "<div id=\"div4\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strIconLabelTransparent"
          "<input type=\"radio\" id =\"r3\" class=\"css-checkbox rb\" name=\"radioName\" value=\"3\" disabled=\"disabled\">";
      String strRadioLabel3 = "C."
          "<label for =\"r3\" class=\"css-label cb0\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">${vo.option3}</label></div>";

      if (vo.selectedOptionNo == "3") {
        strOption3 =
        "<div id=\"div4\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strIconLabel<input type=\"radio\" id =\"r3\" class=\"css-checkbox rb\" name=\"radioName\" value=\"3\" disabled=\"disabled\" checked=\"checked\">";
      }
      if (double.parse(vo.answerText ?? "0") == 3) {
        strRadioLabel3 = "C."
            "<label for =\"r3\" class=\"css-label cb0 selectrdo\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">${vo.option3}</label></div>";
      }
      str.write(strOption3);
      str.write(strRadioLabel3);
      str.write("<br><br>");
    }

    if (!isEmpty(vo.option4)) {
      String strOption4 =
          "<div id=\"div5\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strIconLabelTransparent"
          "<input type=\"radio\" id =\"r4\" class=\"css-checkbox rb\" name=\"radioName\" value=\"4\" disabled=\"disabled\">";
      String strRadioLabel4 = "D."
          "<label for =\"r4\" class=\"css-label cb0\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">${vo.option4}</label></div>";

      if (vo.selectedOptionNo == "4") {
        strOption4 =
        "<div id=\"div5\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strIconLabel<input type=\"radio\" id =\"r4\" class=\"css-checkbox rb\" name=\"radioName\" value=\"4\" disabled=\"disabled\" checked=\"checked\">";
      }
      if (double.parse(vo.answerText ?? "0") == 4) {
        strRadioLabel4 = "D."
            "<label for =\"r4\" class=\"css-label cb0 selectrdo\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">${vo.option4}</label></div>";
      }
      str.write(strOption4);
      str.write(strRadioLabel4);
      str.write("<br><br>");
    }

    if (!isEmpty(vo.option5)) {
      String strOption5 =
          "<div id=\"div6\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strIconLabelTransparent"
          "<input type=\"radio\" id =\"r5\" class=\"css-checkbox rb\" name=\"radioName\" value=\"5\" disabled=\"disabled\">";
      String strRadioLabel5 = "E."
          "<label for =\"r5\" class=\"css-label cb0\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">${vo.option5}</label></div>";

      if (vo.selectedOptionNo == "5") {
        strOption5 =
        "<div id=\"div6\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strIconLabel<input type=\"radio\" id =\"r5\" class=\"css-checkbox rb\" name=\"radioName\" value=\"5\" disabled=\"disabled\" checked=\"checked\">";
      }
      if (double.parse(vo.answerText ?? "0") == 5) {
        strRadioLabel5 = "E."
            "<label for =\"r5\" class=\"css-label cb0 selectrdo\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">${vo.option5}</label></div>";
      }
      str.write(strOption5);
      str.write(strRadioLabel5);
      str.write("<br><br>");
    }

    if (!isEmpty(vo.option6)) {
      String strOption6 =
          "<div id=\"div7\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strIconLabelTransparent"
          "<input type=\"radio\" id =\"r6\" class=\"css-checkbox rb\" name=\"radioName\" value=\"6\" disabled=\"disabled\">";
      String strRadioLabel6 = "F."
          "<label for =\"r6\" class=\"css-label cb0\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">${vo.option6}</label></div>";

      if (vo.selectedOptionNo == "6") {
        strOption6 =
        "<div id=\"div7\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strIconLabel<input type=\"radio\" id =\"r6\" class=\"css-checkbox rb\" name=\"radioName\" value=\"6\" disabled=\"disabled\" checked=\"checked\">";
      }
      if (double.parse(vo.answerText ?? "0") == 6) {
        strRadioLabel6 = "F."
            "<label for =\"r6\" class=\"css-label cb0 selectrdo\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">${vo.option6}</label></div>";
      }
      str.write(strOption6);
      str.write(strRadioLabel6);
    }

    return str.toString();
  }
  String _getDynamicTestSolutionBooleanChoice(QuestionModel vo) {
    String strIconLabel =
        "<label class=\"icon-\" style='vertical-align:center;font-size:${_getQuestionTextSize()};color:#eaa53c'>Y</label>";
    String strIconLabelTransparent =
        "<label class=\"icon-\" style=\"vertical-align:center;font-size:25px;color:#ffffff\">Y</label>";

    StringBuffer str = StringBuffer();

    String strOption1 =
        "<div id=\"div2\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strIconLabelTransparent"
        "<input type=\"radio\" id=\"r1\" class=\"css-checkbox rb\" name=\"radioName\" value=\"1\" disabled=\"disabled\">";

    String strRadioLabel =
        "<label for=\"r1\" class=\"css-label cb0\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">True</label></div>";

    if (vo.selectedOptionNo?.toLowerCase() == "true") {
      strOption1 =
      "<div id=\"div2\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strIconLabel"
          "<input type=\"radio\" id=\"r1\" class=\"css-checkbox rb\" name=\"radioName\" value=\"1\" disabled=\"disabled\" checked=\"checked\">";
    }

    if (vo.answerText?.toLowerCase() == "true") {
      strRadioLabel =
      "<label for=\"r1\" class=\"css-label cb0 selectrdo\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">True</label></div>";
    }

    str.write(strOption1);
    str.write(strRadioLabel);
    str.write("<br>");

    String strOption2 =
        "<div id=\"div3\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strIconLabelTransparent"
        "<input type=\"radio\" id=\"r2\" class=\"css-checkbox rb\" name=\"radioName\" value=\"0\" disabled=\"disabled\">";

    String strRadioLabel2 =
        "<label for=\"r2\" class=\"css-label cb0\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">False</label></div>";

    if (vo.selectedOptionNo?.toLowerCase() == "false") {
      strOption2 =
      "<div id=\"div3\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strIconLabel"
          "<input type=\"radio\" id=\"r2\" class=\"css-checkbox rb\" name=\"radioName\" value=\"0\" disabled=\"disabled\" checked=\"checked\">";
    }

    if (vo.answerText?.toLowerCase() == "false") {
      strRadioLabel2 =
      "<label for=\"r2\" class=\"css-label cb0 selectrdo\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">False</label></div>";
    }

    str.write(strOption2);
    str.write(strRadioLabel2);

    return str.toString();
  }
  String _getDynamicTestSolutionFIB(QuestionModel vo) {
    String strIconLabel =
        "<label class=\"icon-\" style='vertical-align:center;font-size:${_getQuestionTextSize()};color:#eaa53c'>Y</label>";

    String strOption1 =
        "<div id=\"div3\">$strIconLabel<label for=\"ans\"> Skipped</label></div>";

    if (!isEmpty(vo.selectedOptionNo)) {
      strOption1 =
      "<div id=\"div3\">$strIconLabel<label for=\"ans\"> ${vo.selectedOptionNo}</label></div>";
    }

    return strOption1;
  }
  String _getDynamicTestSolutionOrder(QuestionModel vo) {
    String strLabelTransparent =
        "<label class=\"icon-\" style='vertical-align:center;font-size:${_getQuestionTextSize()};color:#ffffff'>Y</label>";
    StringBuffer str = StringBuffer();
    if (!isEmpty(vo.option1)) {
      str.write(
          " <div id=\"div2\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strLabelTransparent<label for=\"r1\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">1.  ---  ${vo.option1}</label></div>");
      str.write("<br>");
    }
    if (!isEmpty(vo.option2)) {
      str.write(
          "<div id=\"div3\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strLabelTransparent<label for=\"r2\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">2.  ---  ${vo.option2}</label></div>");
      str.write("<br>");
    }
    if (!isEmpty(vo.option3)) {
      str.write(
          "<div id=\"div4\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strLabelTransparent<label for=\"r3\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">3. ---  ${vo.option3}</label></div>");
      str.write("<br>");
    }
    if (!isEmpty(vo.option4)) {
      str.write(
          "<div id=\"div5\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strLabelTransparent<label for=\"r4\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">4. ---  ${vo.option4}</label></div>");
      str.write("<br>");
    }
    if (!isEmpty(vo.option5)) {
      str.write(
          "<div id=\"div6\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strLabelTransparent<label for=\"r5\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">5. ---  ${vo.option5}</label></div>");
      str.write("<br>");
    }
    if (!isEmpty(vo.option6)) {
      str.write(
          "<div id=\"div7\" style=\"font-size:${_getQuestionOptionTextSize()}\">$strLabelTransparent<label for=\"r6\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%\">6.  ---  ${vo.option6}</label></div>");
      str.write("<br>");
    }

    String strIconLabel =
        "<label class=\"icon-\" style=\"vertical-align:center;font-size:${_getQuestionOptionTextSize()};color:#eaa53c\">Y</label>";
    String strOption1 =
        "<div id=\"div8\">$strIconLabel<label for=\"ans\"> Skipped</label></div>";
    if (!isEmpty(vo.selectedOptionNo)) {
      strOption1 =
      "<div id=\"div8\">$strIconLabel<label for=\"ans\"> ${vo.selectedOptionNo}</label></div>";
    }

    str.write(strOption1);

    return str.toString();
  }
  String _getDynamicTestSolutionMultiChoice(QuestionModel vo) {
    String strIconLabel =
        '<label class ="icon-" style ="vertical-align:center;font-size:${_getQuestionTextSize()};color:#eaa53c">Y</label>';
    String strIconLabelTransparent =
        '<label class ="icon-" style ="vertical-align:center;font-size:${_getQuestionTextSize()};color:#ffffff">Y</label>';
    StringBuffer str = StringBuffer();

    if (!isEmpty(vo.option1)) {
      String strOption1 =
          '<div id="div2" style="font-size:${_getQuestionOptionTextSize()}">$strIconLabelTransparent<input type="checkbox" id ="r1"  class="css-checkbox cb" name="checkboxName" value="1" disabled="disabled">';
      String strRadioLabel =
          'A.<label for="r1" class="css-label cb1" style ="vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%">${vo.option1}</label></div>';

      if (vo.answerText?.contains("1") == true) {
        if (vo.selectedOptionNo?.contains("1") ?? false) {
          strOption1 =
          '<div id="div2" style="font-size:${_getQuestionOptionTextSize()}">$strIconLabel<input type="checkbox" id ="r1" class="css-checkbox cb" name="checkboxName" value="1"  disabled="disabled">';
        }
        strRadioLabel =
        'A.<label for="r1" class="css-label cb1 selectchk" style ="vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%">${vo.option1}</label></div>';
      } else {
        if (vo.selectedOptionNo?.contains("1") ?? false) {
          strOption1 =
          '<div id="div2" style="font-size:${_getQuestionOptionTextSize()}">$strIconLabel<input type="checkbox" id ="r1" class="css-checkbox cb" name="checkboxName" value="1"  disabled="disabled" checked="checked">';
        }
      }

      str.write(strOption1);
      str.write(strRadioLabel);
      str.write("<br><br>");
    }

    if (!isEmpty(vo.option2)) {
      String strOption2 =
          '<div id="div3" style="font-size:${_getQuestionOptionTextSize()}">$strIconLabelTransparent<input type="checkbox" id ="r2" class="css-checkbox cb" name="checkboxName" value="2" disabled="disabled">';
      String strRadioLabel2 =
          'B.<label for="r2" class="css-label cb1" style ="vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%">${vo.option2}</label></div>';

      if (vo.answerText?.contains("2") == true) {
        if (vo.selectedOptionNo?.contains("2") ?? false) {
          strOption2 =
          '<div id="div3" style="font-size:${_getQuestionOptionTextSize()}">$strIconLabel<input type="checkbox" id ="r2" class="css-checkbox cb" name="checkboxName" value="2"  disabled="disabled">';
        }
        strRadioLabel2 =
        'B.<label for="r2" class="css-label cb1 selectchk" style ="vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%">${vo.option2}</label></div>';
      } else {
        if (vo.selectedOptionNo?.contains("2") ?? false) {
          strOption2 =
          '<div id="div3" style="font-size:${_getQuestionOptionTextSize()}">$strIconLabel<input type="checkbox" id ="r2" class="css-checkbox cb" name="checkboxName" value="2"  disabled="disabled" checked="checked">';
        }
      }

      str.write(strOption2);
      str.write(strRadioLabel2);
      str.write("<br><br>");
    }

    if (!isEmpty(vo.option3)) {
      String strOption3 =
          '<div id="div4" style="font-size:${_getQuestionOptionTextSize()}">$strIconLabelTransparent<input type="checkbox" id ="r3" class="css-checkbox cb" name="checkboxName" value="3" disabled="disabled">';
      String strRadioLabel3 =
          'C.<label for="r3" class="css-label cb1" style ="vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%">${vo.option3}</label></div>';

      if (vo.answerText?.contains("3") == true) {
        if (vo.selectedOptionNo?.contains("3") ?? false) {
          strOption3 =
          '<div id="div4" style="font-size:${_getQuestionOptionTextSize()}">$strIconLabel<input type="radio" id ="r3" class="css-checkbox cb" name="checkBoxName" value="3"  disabled="disabled">';
        }
        strRadioLabel3 =
        'C.<label for="r3" class="css-label cb1 selectchk" style ="vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%">${vo.option3}</label></div>';
      } else {
        if (vo.selectedOptionNo?.contains("3") ?? false) {
          strOption3 =
          '<div id="div4" style="font-size:${_getQuestionOptionTextSize()}">$strIconLabel<input type="checkbox" id ="r3" class="css-checkbox cb" name="checkboxName" value="3"  disabled="disabled" checked="checked">';
        }
      }

      str.write(strOption3);
      str.write(strRadioLabel3);
      str.write("<br><br>");
    }

    if (!isEmpty(vo.option4)) {
      String strOption4 =
          '<div id="div5" style="font-size:${_getQuestionOptionTextSize()}">$strIconLabelTransparent<input type="checkbox" id ="r4" class="css-checkbox cb" name="checkboxName" value="4" disabled="disabled">';
      String strRadioLabel4 =
          'D.<label for="r4" class="css-label cb1" style ="vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%">${vo.option4}</label></div>';

      if (vo.answerText?.contains("4") == true) {
        if (vo.selectedOptionNo?.contains("4") ?? false) {
          strOption4 =
          '<div id="div5" style="font-size:${_getQuestionOptionTextSize()}">$strIconLabel<input type="checkbox" id ="r4" class="css-checkbox cb" name="checkboxName" value="4"  disabled="disabled">';
        }
        strRadioLabel4 =
        'D.<label for="r4" class="css-label cb1 selectchk" style ="vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%">${vo.option4}</label></div>';
      } else {
        if (vo.selectedOptionNo?.contains("4") ?? false) {
          strOption4 =
          '<div id="div5" style="font-size:${_getQuestionOptionTextSize()}">$strIconLabel<input type="checkbox" id ="r4" class="css-checkbox cb" name="checkboxName" value="4"  disabled="disabled" checked="checked">';
        }
      }

      str.write(strOption4);
      str.write(strRadioLabel4);
      str.write("<br><br>");
    }

    if (!isEmpty(vo.option5)) {
      String strOption5 =
          '<div id="div6" style="font-size:${_getQuestionOptionTextSize()}">$strIconLabelTransparent<input type="checkbox" id ="r5" class="css-checkbox cb" name="checkboxName" value="5" disabled="disabled">';
      String strRadioLabel5 =
          'E.<label for="r5" class="css-label cb1" style ="vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%">${vo.option5}</label></div>';

      if (vo.answerText?.contains("5") == true) {
        if (vo.selectedOptionNo?.contains("5") ?? false) {
          strOption5 =
          '<div id="div6" style="font-size:${_getQuestionOptionTextSize()}">$strIconLabel<input type="checkbox" id ="r5" class="css-checkbox cb" name="checkboxName" value="5"  disabled="disabled">';
        }
        strRadioLabel5 =
        'E.<label for="r5" class="css-label cb1 selectchk" style ="vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%">${vo.option5}</label></div>';
      } else {
        if (vo.selectedOptionNo?.contains("5") ?? false) {
          strOption5 =
          '<div id="div6" style="font-size:${_getQuestionOptionTextSize()}">$strIconLabel<input type="checkbox" id ="r5" class="css-checkbox cb" name="checkboxName" value="5"  disabled="disabled" checked="checked">';
        }
      }

      str.write(strOption5);
      str.write(strRadioLabel5);
    }
    if (!isEmpty(vo.option6)) {
      String strOption6 =
          '<div id="div7" style="font-size:${_getQuestionOptionTextSize()}">$strIconLabelTransparent<input type="checkbox" id ="r6" class="css-checkbox cb" name="checkboxName" value="6" disabled="disabled">';
      String strRadioLabel6 =
          'F.<label for="r6" class="css-label cb1" style ="vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%">${vo.option6}</label></div>';

      if (vo.answerText?.contains("6") == true) {
        if (vo.selectedOptionNo?.contains("6") ?? false) {
          strOption6 =
          '<div id="div7" style="font-size:${_getQuestionOptionTextSize()}">$strIconLabel<input type="checkbox" id ="r6" class="css-checkbox cb" name="checkboxName" value="6"  disabled="disabled">';
        }
        strRadioLabel6 =
        'F.<label for="r6" class="css-label cb1 selectchk" style ="vertical-align:center;font-size:${_getQuestionOptionTextSize()};width:75%">${vo.option6}</label></div>';
      } else {
        if (vo.selectedOptionNo?.contains("6") ?? false) {
          strOption6 =
          '<div id="div7" style="font-size:${_getQuestionOptionTextSize()}">$strIconLabel<input type="checkbox" id ="r6" class="css-checkbox cb" name="checkboxName" value="6"  disabled="disabled" checked="checked">';
        }
      }

      str.write(strOption6);
      str.write(strRadioLabel6);
    }

    return str.toString();
  }
  String _getDynamicTestSolutionMatchColumn(QuestionModel vo) {
    StringBuffer str = StringBuffer();
    String strMatchBValue = "";
    String strMatchAValue = "";

    if (!isEmpty(vo.matchA)) {
      try {
        final obj = json.decode(vo.matchA!);
        final arr = obj['Options']['OptionItems'];

        try {
          final objMatchB = json.decode(vo.matchB.toString());
          if (objMatchB.containsKey('Options')) {
            final arrMatchB = objMatchB['Options']['OptionItems'];

            for (int i = 0; i < arrMatchB.length; i++) {
              strMatchBValue += '${Utils.getSelectedOptionInPQR(i + 1)},';
              String optionB = arrMatchB[i]['Value'];

              if (i < arr.length) {
                strMatchAValue += '${Utils.getSelectedOptionInABC(i + 1)},';
                String strOption = arr[i]['Value'];
                str.write("""
                <div class="col-md-12 col-sm-12 col-lg-12 col-xs-12">
                  <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4">
                    <label for="r1" style="vertical-align:center;font-size:20px">${Utils.getSelectedOptionInABC(i + 1)}. $strOption</label>
                  </div>
                  <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4">
                    <label for="r2" style="vertical-align:center;font-size:20px"> ----- </label>
                  </div>
                  <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4">
                    <label for="r3" style="vertical-align:center;font-size:20px">${Utils.getSelectedOptionInPQR(i + 1)}. $optionB</label>
                  </div>
                </div>
              """);
              } else {
                str.write("""
                <div class="col-md-12 col-sm-12 col-lg-12 col-xs-12">
                  <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4"></div>
                  <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4"></div>
                  <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4">
                    <label for="r3" style="vertical-align:center;font-size:20px">${Utils.getSelectedOptionInPQR(i + 1)}. $optionB</label>
                  </div>
                </div>
              """);
              }
            }
          } else {
            List<String>? strMatchB = vo.matchB?.split(',');
            for (int i = 0; i < (strMatchB?.length ?? 0); i++) {
              strMatchBValue += '${Utils.getSelectedOptionInPQR(i + 1)},';

              if (i < arr.length) {
                strMatchAValue += '${Utils.getSelectedOptionInABC(i + 1)},';
                String strOption = arr[i]['Value'];
                str.write("""
                <div class="col-md-12 col-sm-12 col-lg-12 col-xs-12">
                  <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4">
                    <label for="r1" style="vertical-align:center;font-size:20px">${Utils.getSelectedOptionInABC(i + 1)}. $strOption</label>
                  </div>
                  <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4">
                    <label for="r2" style="vertical-align:center;font-size:20px"> ----- </label>
                  </div>
                  <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4">
                    <label for="r3" style="vertical-align:center;font-size:20px">${Utils.getSelectedOptionInPQR(i + 1)}. ${strMatchB?[i]}</label>
                  </div>
                </div>
              """);
              } else {
                str.write("""
                <div class="col-md-12 col-sm-12 col-lg-12 col-xs-12">
                  <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4"></div>
                  <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4"></div>
                  <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4">
                    <label for="r3" style="vertical-align:center;font-size:20px">${Utils.getSelectedOptionInPQR(i + 1)}. ${strMatchB?[i]}</label>
                  </div>
                </div>
              """);
              }
            }
          }
        } catch (e) {
          print(e);
          List<String>? strMatchB = vo.matchB?.split(',');
          for (int i = 0; i < (strMatchB?.length ?? 0); i++) {
            strMatchBValue += '${Utils.getSelectedOptionInPQR(i + 1)},';
            if (i < arr.length) {
              strMatchAValue += '${Utils.getSelectedOptionInABC(i + 1)},';
              String strOption = arr[i]['Value'];
              str.write("""
              <div class="col-md-12 col-sm-12 col-lg-12 col-xs-12">
                <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4">
                  <label for="r1" style="vertical-align:center;font-size:20px">${Utils.getSelectedOptionInABC(i + 1)}. $strOption</label>
                </div>
                <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4">
                  <label for="r2" style="vertical-align:center;font-size:20px"> ----- </label>
                </div>
                <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4">
                  <label for="r3" style="vertical-align:center;font-size:20px">${Utils.getSelectedOptionInPQR(i + 1)}. ${strMatchB?[i]}</label>
                </div>
              </div>
            """);
            } else {
              str.write("""
              <div class="col-md-12 col-sm-12 col-lg-12 col-xs-12">
                <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4"></div>
                <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4"></div>
                <div class="col-md-4 col-sm-4 col-lg-4 col-xs-4">
                  <label for="r3" style="vertical-align:center;font-size:20px">${Utils.getSelectedOptionInPQR(i + 1)}. ${strMatchB?[i]}</label>
                </div>
              </div>
            """);
            }
          }
        }
      } catch (e) {
        print(e);
      }

      String strIconLabel =
          '<label class="icon-" style="vertical-align:center;font-size:${_getQuestionTextSize()};color:#eaa53c">Y</label>';
      String strOption1 =
          '<div id="div3">$strIconLabel<label for="ans"> Skipped</label></div>';

      if (!isEmpty(vo.selectedOptionNo)) {
        List<String>? strOptions = vo.selectedOptionNo?.split(',');
        String strOption = "";
        for (int l = 0; l < (strOptions?.length ?? 0); l++) {
          if (strOptions![l].isNotEmpty) {
            strOption +=
                '${Utils.getSelectedOptionInABC(l + 1)}->${strOptions[l].replaceAll(":", ",")} ; ';
          }
        }
        if (strOption.trim().isNotEmpty) {
          strOption = strOption.substring(0, strOption.length - 3);
          strOption = strOption
              .replaceAll("1", "P")
              .replaceAll("2", "Q")
              .replaceAll("3", "R")
              .replaceAll("4", "S")
              .replaceAll("5", "T")
              .replaceAll("6", "U");
          strOption1 =
              '<div id="div3">$strIconLabel<label for="ans"> $strOption</label></div>';
        }
      }

      str.write("<br>");
      str.write(strOption1);
      str.write("<br>");
      str.write("<br>");
    }

    return str.toString();
  }
}
