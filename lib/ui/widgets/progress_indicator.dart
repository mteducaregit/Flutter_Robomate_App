import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:mtcomman/helpers/app_common.dart';

class ProgressDialog {
  BuildContext context;

  ProgressDialog(this.context);

  void showAlertDialog({Color? color, String? message}) {
    showDialog(
      barrierDismissible: false,
      context: context,
      useRootNavigator: true,
      // barrierColor: Colors.transparent,
      useSafeArea: true,
      builder: (BuildContext context) {
        return Center(
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFFFFFFFF),
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.5),
                  spreadRadius: 0.4, // Controls the thickness of the shadow
                  blurRadius: 5.0, // Controls the blurriness of the shadow
                  offset: const Offset(
                    1,
                    1,
                  ),
                ),
              ],
            ),
            width: MediaQuery.of(context).size.width / 3,
            height: MediaQuery.of(context).size.height / 7,
            child: Center(
              child: SpinKitDoubleBounce(
                color: color ?? Colors.amber.shade700,
                size: 70,
              ),
            ),
          ),
        );
      },
    );
  }

  dimissDialog() {
    Navigator.of(context, rootNavigator: true).pop();
  }
}
