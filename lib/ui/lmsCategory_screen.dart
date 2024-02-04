import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_intro/flutter_intro.dart';
import 'package:flutter_svg/svg.dart';
import 'package:robomate/bloc/auth/LMSCategory_bloc.dart';
import 'package:robomate/models/course_model.dart';
import 'package:robomate/ui/widgets/dot_line_view.dart';

import '../bloc/auth/password_bloc.dart';
import '../helpers/app_common.dart';
import '../helpers/app_message.dart';
import '../routes/routes.dart';
import '../utils/session_manager.dart';

class LMSCategoryScreen extends BasePage {
  const LMSCategoryScreen({super.key});

  @override
  State<LMSCategoryScreen> createState() => _LMSCategoryScreenState();
}

class _LMSCategoryScreenState extends BaseState<LMSCategoryScreen> {
  LMSCategoryBloc bloc = LMSCategoryBloc();
  bool rendered = false;
  bool canPop = false;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        bloc.logout().then((value) {
          Navigator.pushNamedAndRemoveUntil(
              context, Routes.loginScreen, (r) => false);
        });
      },
      child: Scaffold(
          resizeToAvoidBottomInset: false,
          body: BlocBuilder<LMSCategoryBloc, LMSCategoryState>(
              bloc: bloc,
              builder: (context, state) {
                return Container(
                  height: 100.h,
                  padding: const EdgeInsets.symmetric(vertical: 30),
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage('assets/images/category_bg.png'),
                      fit: BoxFit.fill,
                    ),
                    color: redDarkColor,
                  ),
                  child: Column(
                    children: [
                      Container(
                        height: 8.h,
                        padding: EdgeInsets.symmetric(vertical: 15),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            IconButton(
                                icon: const Icon(
                                  Icons.arrow_back_ios_new,
                                  color: Colors.white,
                                  size: 20,
                                ),
                                onPressed: () {
                                  bloc.logout().then((value) {
                                    Navigator.pushNamedAndRemoveUntil(context,
                                        Routes.loginScreen, (r) => false);
                                  });
                                }),
                            hSpace(4.w),
                            Text(
                              "My Subscribed Course(s)",
                              style: const PoppinsTextStyle()
                                  .size20()
                                  .colorWhite(),
                            )
                          ],
                        ),
                      ),
                      const DotLine(
                        color: Colors.grey,
                      ),
                      Container(
                        height: 80.h,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: ListView.builder(
                            itemCount: SessionManager
                                .instance.listCourseCategory.length,
                            itemBuilder: (context, index) {
                              AppLogger.log(
                                  "courseCategory length : ${SessionManager.instance.listCourseCategory.length}");

                              return buildCourseItem(
                                  SessionManager.instance.listCourseCategory
                                      .elementAt(index),
                                  index);
                            }),
                      ),
                    ],
                  ),
                );
              })),
    );
  }

  Widget buildCourseItem(CourseCategory courseCategory, int index) {
    AppLogger.log("courseCategory name : ${courseCategory.name}");
    return InkWell(
      onTap: () {
        goToSubcribedCourse(index);
      },
      child: Container(
        padding: EdgeInsets.all(15),
        child: Text(
          courseCategory?.name ?? "",
          style: const PoppinsTextStyle.medium(color: Colors.white).size18(),
        ),
      ),
    );
  }

  PreferredSizeWidget appbar() {
    return AppBar(
      backgroundColor: redDarkColor,
      leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () {
            bloc.logout();
            Navigator.pop(context);
          }),
      centerTitle: true,
      title: Text(
        "My Subscribed Course(s)",
        style: const PoppinsTextStyle().size18().colorWhite(),
      ),
    );
  }

  goToSubcribedCourse(int index) {
    Navigator.pushNamed(context, Routes.subscribedCourseScreen,
        arguments: {'isFromLMSCategory': true, "position": index});
  }
}
