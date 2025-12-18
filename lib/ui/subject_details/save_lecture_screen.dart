import 'package:mtcomman/helpers/app_common.dart';

class SavedLectureScreen extends StatefulWidget {
  const SavedLectureScreen({super.key});

  @override
  State<SavedLectureScreen> createState() => _SavedLectureScreenState();
}

class _SavedLectureScreenState extends State<SavedLectureScreen> {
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
