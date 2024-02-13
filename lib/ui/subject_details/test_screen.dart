import '../../helpers/app_common.dart';

class TestScreen extends StatefulWidget {
  const TestScreen({super.key});

  @override
  State<TestScreen> createState() => _TestScreenState();
}

class _TestScreenState extends State<TestScreen> {
  @override
  Widget build(BuildContext context) {
    return Container(
      child: Center(
          child: Text(
        " TestScreen Developing.....!",
        style: PoppinsTextStyle.bold().size22(),
      )),
    );
  }
}
