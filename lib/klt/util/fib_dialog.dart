import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/helpers/app_message.dart';

class KTFIBDialog extends StatelessWidget {
  final String title;
  final VoidCallback onCancel;
  final Function(String) onSubmit;
  final String cancelText, submitText;
  final TextEditingController _controller = TextEditingController();

   KTFIBDialog({
    super.key,
    required this.title, required this.onCancel,
    required this.onSubmit,
    this.cancelText = 'Cancel',
    this.submitText = 'Submit',
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text( title ,style: PoppinsTextStyle.regular().size14(),),
      content: TextField(
        controller: _controller,
        style: PoppinsTextStyle.regular().size12() ,
        decoration: InputDecoration(
          hintText: 'Enter your Answer',
        ),
      ),
      actions: <Widget>[
        TextButton(
          child: Text(cancelText,style: PoppinsTextStyle.regular().size12()),
          onPressed:onCancel,
        ),
        ElevatedButton(
            onPressed:() {
            if(_controller.text.isNotEmpty) {
              onSubmit(_controller.text);
            }else
              {
                AppMessage.errorMessage("Answer cannot be blank");
              }
            },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange
          ),
          child: Text( submitText ,style: PoppinsTextStyle.regular(color: Colors.white).size12()),
        ),

      ],
    );
  }
}
