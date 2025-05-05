import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/helpers/app_message.dart';
import 'package:robomate/klt/features/questions/tabs/questionItemType/question_item_text_row.dart';

import 'package:mtcomman/models/question_model.dart';

class KTMatchColumnDialog extends BasePage {
  final String title;
  final VoidCallback onCancel;
  final Function(String?) onSubmit;
  final String cancelText, submitText;
  final String? initAnswer;
  KTMatchColumnDialog({
    super.key,
    required this.initAnswer,
    required this.title, required this.onCancel,
    required this.onSubmit,
    this.cancelText = 'Cancel',
    this.submitText = 'Submit',
  });

  @override
  State<KTMatchColumnDialog> createState() => _KTMatchColumnDialogState();
}

class _KTMatchColumnDialogState extends BaseState<KTMatchColumnDialog> {
  late List<String>? strArrMatchA;
  late List<String>? strArrMatchB;
  List<List<bool>> checkboxStates = [];


  @override
  void initState() {
    super.initState();
    List<String?>? strArrValue = widget.initAnswer?.split("'");
   try {
     strArrMatchA = strArrValue?[0]?.split(",");
     strArrMatchB = strArrValue?[1]?.split(",");

     // Initialize checkbox states
     checkboxStates = List.generate(
       (strArrMatchA?.length ?? 0),
           (_) => List.filled((strArrMatchB?.length ?? 0), false),
     );

     // Handle pre-selected answers if any
     if ((strArrValue?.length ?? 0) > 2 &&
         strArrValue?[2]?.isNotEmpty == true) {
       List<String>? ansCol = strArrValue?[2]?.split(",");
       for (int k = 0; k < (ansCol?.length ?? 0); k++) {
         List<String>? ans = ansCol?[k].split(":");
         for (int i = 0; i < (ans?.length ?? 0); i++) {
           int colIndex = int.parse(ans?[i] ?? "0") - 1;
           if (colIndex >= 0 && colIndex < (strArrMatchB?.length ?? 0)) {
             checkboxStates[k][colIndex] = true;
           }
         }
       }
     }
   }catch(e)
    {

    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text( widget.title ,style: const PoppinsTextStyle.regular().size14(),),
      content:     Container(
        margin: const EdgeInsets.all(15.0),
        padding: const EdgeInsets.all(15.0),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(8.0),
        ),
        height: (strArrMatchA?.length??5)*80,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Select Matching Columns',
              style: TextStyle(
                fontSize: 18.0,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 15.0),
            for (int i = 0; i < (strArrMatchA?.length??0); i++)
              Row(
                  children: [
                    Expanded(
                      child: Text(strArrMatchA?[i]??""),
                    ),
                    ...List.generate(
                      (strArrMatchB?.length??0),
                          (j) => Checkbox(
                        value: checkboxStates[i][j],
                        onChanged: (bool? value) {
                          setState(() {
                            checkboxStates[i][j] = value ?? false;
                          });
                        },
                      ),
                    ),
                  ]),

            /*        _buildHeaderRow(),
            _buildDataRow('A.'),
            _buildDataRow('B.'),
            _buildDataRow('C.'),
            _buildDataRow('D.'),
            _buildDataRow('E.'),
            _buildDataRow('F.'),*/
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          child: Text(widget.cancelText,style: PoppinsTextStyle.regular().size12()),
          onPressed:widget.onCancel,
        ),
        ElevatedButton(
            onPressed:() {
              String totalAnswer = "";
              bool isUserSelectedOption = false;

              for (int i = 0; i < checkboxStates.length; i++) {
                String strAns = "";
                for (int j = 0; j < checkboxStates[i].length; j++) {
                  if (checkboxStates[i][j]) {
                    strAns += "${j + 1}:";
                    isUserSelectedOption = true;
                  }
                }
                if (strAns.isNotEmpty) {
                  strAns = strAns.substring(0, strAns.length - 1);
                }
                totalAnswer += strAns + ",";
              }

              if (totalAnswer.isNotEmpty) {
                totalAnswer = totalAnswer.substring(0, totalAnswer.length - 1);
              }

              if (!isUserSelectedOption) {
                totalAnswer = "";
              }
              widget.onSubmit(totalAnswer);
            },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange
          ),
          child: Text( widget.submitText ,style: PoppinsTextStyle.regular(color: Colors.white).size12()),
        ),

      ],
    );
  }



  Widget _buildHeaderRow() {
    return Container(
      height: kToolbarHeight,
      margin: EdgeInsets.only(bottom: 15.0),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
      ),
      child: Row(
        children: [
          _buildHeaderCell(''),
          _buildHeaderCell('P'),
          _buildHeaderCell('Q'),
          _buildHeaderCell('R'),
          _buildHeaderCell('S'),
          _buildHeaderCell('T'),
          _buildHeaderCell('U'),
        ],
      ),
    );
  }

  Widget _buildHeaderCell(String text) {
    return Expanded(
      flex: 1,
      child: Container(
        padding: EdgeInsets.only(left: 10.0),
        alignment: Alignment.centerLeft,
        child: Text(
          text,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      ),
    );
  }

  Widget _buildDataRow(String prefix) {
    return Container(
      height: kToolbarHeight,
      margin: EdgeInsets.only(bottom: 15.0),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
      ),
      child: Row(
        children: [
          _buildHeaderCell(prefix),
          _buildCheckBox(),
          _buildCheckBox(),
          _buildCheckBox(),
          _buildCheckBox(),
          _buildCheckBox(),
          _buildCheckBox(),
        ],
      ),
    );
  }

  Widget _buildCheckBox() {
    return Expanded(
      flex: 1,
      child: Checkbox(value: false, onChanged: (value) {

      }),
    );
  }
}
