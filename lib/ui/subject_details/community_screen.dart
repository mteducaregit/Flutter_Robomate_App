import 'package:mtcomman/helpers/app_common.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  @override
  Widget build(BuildContext context) {
    return Container(
      child: Center(
          child: Text(
        "CommunityScreen Developing.....!",
        style: PoppinsTextStyle.bold().size22(),
      )),
    );
  }
}
