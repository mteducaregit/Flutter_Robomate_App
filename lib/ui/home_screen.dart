import 'package:robomate/helpers/app_common.dart';

class HomeScreen extends BasePage {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends BaseState<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Robomate+"),
        centerTitle: true,
        elevation: 5.0,
      ),
      body: Container(),
    );
  }
}
