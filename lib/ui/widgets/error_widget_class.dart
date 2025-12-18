import 'package:mtcomman/helpers/app_common.dart';
import 'custom_error.dart';

class ErrorWidgetClass extends StatelessWidget {
  final FlutterErrorDetails errorDetails;
  ErrorWidgetClass(this.errorDetails);
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        home: CustomError(errorMessage:errorDetails.exceptionAsString()));
  }
}