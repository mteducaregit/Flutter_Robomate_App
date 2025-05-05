import 'package:mtcomman/models/question_model.dart';

class QuestionUtilis
{
  static String singleOptionToAnswer(String? option, QuestionModel question)
  {
    var answer="";
    switch(option)
    {
      case "1":
        answer=question.option1??"";
        break;
      case "2":
        answer=question.option2??"";
        break;
      case "3":
        answer=question.option3??"";
        break;
      case "4":
        answer=question.option4??"";
        break;
      case "5":
        answer=question.option5??"";
        break;
      case "6":
        answer=question.option6??"";
        break;
    }

     return  answer;
  }

  static String booleanOptionToAnswer(String? option)
  {
    var booleanAnswer="";

    switch(option)
    {
      case "1":
        booleanAnswer="True";
        break;
      case "2":
        booleanAnswer="False";
        break;
    }

     return booleanAnswer;
  }
}