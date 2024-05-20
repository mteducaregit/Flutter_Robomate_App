import 'package:flutter/cupertino.dart';

class QuestionsPagerItemView extends StatelessWidget {
  final String name;

  const QuestionsPagerItemView({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.maxFinite,
      height: double.maxFinite,
      child: Center(
        child: Text(name),
      ),
    );
  }
}
