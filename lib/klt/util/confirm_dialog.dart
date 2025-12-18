import 'package:mtcomman/helpers/app_common.dart';

class KTConfirmDialog extends StatelessWidget {
  final String title;
  final String description;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;
  final String cancelText, confirmText;

  const KTConfirmDialog({
    super.key,
    required this.title,
    required this.description,
    required this.onCancel,
    required this.onConfirm,
    this.cancelText = 'Cancel',
    this.confirmText = 'Confirm',
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
        title: Text(title,
            style: const PoppinsTextStyle.bold().size16().copyWith(
                  color: Colors.black,
                )),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Visibility(
              visible: description.isNotEmpty,
              child: Text(description,
                  style: const PoppinsTextStyle.medium().size15().copyWith(
                        color: Colors.black,
                      )),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton(
                    onPressed: onCancel,
                    child: Text(cancelText,
                        style:
                            const PoppinsTextStyle.medium().size16().copyWith(
                                  color: Colors.black,
                                ))),
                ElevatedButton(
                    onPressed: onConfirm,
                    child: Text(confirmText,
                        style:
                            const PoppinsTextStyle.medium().size16().copyWith(
                                  color: Colors.white,
                                ))),
              ],
            ),
          ],
        ));
  }
}
