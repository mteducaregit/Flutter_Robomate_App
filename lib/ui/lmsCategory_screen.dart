import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/bloc/auth/category_bloc.dart';
import 'package:mtcomman/models/course_model.dart';
import 'package:robomate/ui/widgets/dot_line_view.dart';

import 'package:mtcomman/helpers/app_common.dart';
import '../routes/routes.dart';
import 'package:mtcomman/utils/session_manager.dart';
import 'package:mtcomman/utils/utils.dart';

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
                                  .size16()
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
    return InkWell(
      onTap: () {
        pref.selectedCourseCategory=courseCategory;
        goToSubcribedCourse(index,courseCategory.name);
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

  goToSubcribedCourse(int index,String? courseCategoryName) {
    Map<String,dynamic> afeventValue = {"af_customer_user_id" :pref.userModel?.userCode,"category_name":courseCategoryName};
    Utils.AFLogEvent("category_selected", afeventValue);

    Map<String,dynamic> eventValue = {"customer_user_id" :pref.userModel?.userCode,"category_name":courseCategoryName};
    Utils.FALogEvent("category_selected", eventValue);
    Utils.FLlogEvent("category_selected", eventValue);


    Navigator.pushNamed(context, Routes.subscribedCourseScreen,
        arguments: {'isFromLMSCategory': true, "position": index});
  }
}
