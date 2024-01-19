import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/utils/session_manager.dart';

import '../models/product_model.dart';

class MySubscribedCourseScreen extends BasePage {
  const MySubscribedCourseScreen({Key? key}) : super(key: key);

  @override
  State<MySubscribedCourseScreen> createState() =>
      _MySubscribedCourseScreenState();
}

class _MySubscribedCourseScreenState
    extends BaseState<MySubscribedCourseScreen> {
  List<ProductModel> listProductModel = [];

  @override
  void initState() {
    listProductModel = SessionManager.instance.listProductModel;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          "My Subscribed Course(s)",
          style: const PoppinsTextStyle().size18().colorWhite(),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Container(
        height: 250,
        padding: const EdgeInsets.only(top: 100, bottom: 30),
        decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/images/bg_curriculum.png'),
              fit: BoxFit.contain,
            ),
            color: redDarkColor),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: listProductModel.length,
            itemBuilder: (BuildContext context, int index) {
              return Container(
                width: 70.w,
                height: 10,
                margin: const EdgeInsets.symmetric(horizontal: 8.0),
                padding: const EdgeInsets.all(8.0),
                decoration: const BoxDecoration(
                  borderRadius: BorderRadius.all(
                    Radius.circular(3),
                  ),
                  color: lightYellow,
                ),
                child: Center(
                  child: Text(
                    listProductModel[index].productName?.replaceAll("_", "") ??
                        "N/A",
                    style: const PoppinsTextStyle.bold()
                        .size15()
                        .copyWith(color: Colors.brown),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
