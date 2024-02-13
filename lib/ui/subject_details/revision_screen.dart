import '../../helpers/app_common.dart';

class RevisionListScreen extends StatefulWidget {
  const RevisionListScreen({super.key});

  @override
  State<RevisionListScreen> createState() => _RevisionListScreenState();
}

class _RevisionListScreenState extends State<RevisionListScreen> {
  @override
  Widget build(BuildContext context) {
    return Container(
      child: Center(
          child: Text(
        " RevisionListScreen Developing.....!",
        style: PoppinsTextStyle.bold().size22(),
      )),
    );
  }
}
