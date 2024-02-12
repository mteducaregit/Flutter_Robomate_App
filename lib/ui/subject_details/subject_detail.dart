import '../../helpers/app_common.dart';

class SubjectDetailScreen extends BasePage {
  const SubjectDetailScreen({super.key});

  @override
  State<SubjectDetailScreen> createState() => _SubjectDetailScreenState();
}

class _SubjectDetailScreenState extends BaseState<SubjectDetailScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        shadowColor: darkPinkColor,
        elevation: 0,
        backgroundColor: darkPinkColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Container(
        child: Center(
            child: Text(
          "Developing.....!",
          style: PoppinsTextStyle.bold().size22(),
        )),
      ),
    );
  }
}
