import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/helpers/app_message.dart';
import 'package:robomate/klt/features/questions/tabs/questionItemType/question_item_text_row.dart';

import 'package:mtcomman/models/question_model.dart';

class KTOrderDialog extends BasePage {
  final String title;
  final VoidCallback onCancel;
  final Function(List<String?>) onSubmit;
  final String cancelText, submitText;
 final QuestionModel question;
  KTOrderDialog({
    super.key,
    required this.title, required this.onCancel,
    required this.onSubmit,
    required this.question,
    this.cancelText = 'Cancel',
    this.submitText = 'Submit',
  });

  @override
  State<KTOrderDialog> createState() => _KTOrderDialogState();
}

class _KTOrderDialogState extends BaseState<KTOrderDialog> {
  List<String?> orderString=[];
    List<String?> orginalOrderString=[] ;


  @override
  void initState() {
    super.initState();
    if (widget.question.option1 != null)
      {
        orginalOrderString.add(widget.question.option1);
        orderString.add("1");
      }
    if (widget.question.option2 != null)
    {
      orginalOrderString.add(widget.question.option2);
      orderString.add("2");
    }
    if (widget.question.option3 != null)
    {
      orginalOrderString.add(widget.question.option3);
      orderString.add("3");
    }
    if (widget.question.option4 != null)
    {
      orginalOrderString.add(widget.question.option4);
      orderString.add("4");
    }
    if (widget.question.option5 != null)
    {
      orginalOrderString.add(widget.question.option5);
      orderString.add("5");
    }
    if (widget.question.option6 != null)
    {
      orginalOrderString.add(widget.question.option6);
      orderString.add("6");
    }
  }
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text( widget.title ,style: PoppinsTextStyle.regular().size14(),),
      content: Container(
        width: double.minPositive,
        height:(orderString.length *55) ,
        child: ReorderableListView(
          scrollDirection: Axis.vertical,
          children: <Widget>[
            for (int index = 0; index < orderString.length; index += 1)
              Container(
                width: 100,
                height: 50,
                padding: const EdgeInsets.all(10),
                key: ValueKey(orginalOrderString[index]),
                child:    QuestionItemTextRow(
                    title:Text( "į",style: TextStyle(fontFamily:"Robo"),) ,
                    question:orginalOrderString[index] ?? ""),
              )
          ],
          onReorder: (int oldIndex, int newIndex) {
            setState(() {

              if (oldIndex < newIndex) {
                newIndex -= 1;
              }
              final String? item = orderString.removeAt(oldIndex);
              final String? orItem = orginalOrderString.removeAt(oldIndex);
              orderString.insert(newIndex, item);
              orginalOrderString.insert(newIndex, orItem);
            //  orginalOrderString?.insert(newIndex, item);
            });
          },
        ),
      )


      ,
      actions: <Widget>[
        TextButton(
          child: Text(widget.cancelText,style: PoppinsTextStyle.regular().size12()),
          onPressed:widget.onCancel,
        ),
        ElevatedButton(
            onPressed:() {
              widget.onSubmit(orderString);
            },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange
          ),
          child: Text( widget.submitText ,style: PoppinsTextStyle.regular(color: Colors.white).size12()),
        ),

      ],
    );
  }
}
