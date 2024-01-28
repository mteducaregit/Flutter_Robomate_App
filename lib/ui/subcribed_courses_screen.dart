import 'package:intl/intl.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/utils/session_manager.dart';

import '../models/course_model.dart';
import '../models/product_model.dart';

class MySubscribedCourseScreen extends BasePage {
  const MySubscribedCourseScreen({Key? key}) : super(key: key);

  @override
  State<MySubscribedCourseScreen> createState() =>
      _MySubscribedCourseScreenState();
}

class _MySubscribedCourseScreenState extends BaseState<MySubscribedCourseScreen>
    with SingleTickerProviderStateMixin {
  List<ProductModel> _listProductModel = [];
  TabController? _tabController;
  List<Tab> _tabs = [];
  List<CourseCategory> _listCourseCategory = [];
  ProductModel? selectedProduct;
  @override
  void initState() {
    _listProductModel = SessionManager.instance.listProductModel;
    _listCourseCategory = SessionManager.instance.listCourseCategory;
    _tabs = _listCourseCategory.map((category) {
      return Tab(
        child: Text(
          category.name?.trim() ?? "",
        ),
        // You can customize other properties of the Tab widget here
      );
    }).toList();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _tabController?.addListener(_handleTabSelection);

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
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Container(
            height: 330,
            padding: const EdgeInsets.only(top: 100, bottom: 0),
            decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/images/bg_curriculum.png'),
                  fit: BoxFit.contain,
                ),
                color: redDarkColor),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                buildCourseList(),
                vSpace(10),
                buildDivider(),
                vSpace(10),
                Padding(
                  padding: const EdgeInsets.only(left: 10.0),
                  child: Text(
                    "Browse Other Course(s)",
                    style: const PoppinsTextStyle().size17().colorWhite(),
                  ),
                ),
                if (_tabController != null) _tabBarView(),
              ],
            ),
          ),
          Expanded(child: buildBoardAndCourse()),
        ],
      ),
    );
  }

  Widget buildCourseList() {
    return Container(
      height: 90,
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _listProductModel.length,
        itemBuilder: (BuildContext context, int index) {
          final course = _listProductModel[index];
          return GestureDetector(
            onTap: () {
              SessionManager.instance.selectedProduct = course;
              saveCourseAndRefresh(
                  courseCode: course.courseCode, courseName: course.courseName);
            },
            child: Container(
              width: 70.w,
              margin: const EdgeInsets.symmetric(horizontal: 8.0),
              padding: const EdgeInsets.all(8.0),
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.all(
                  Radius.circular(3),
                ),
                color: lightYellow,
              ),
              child: Center(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        course.productName?.replaceAll("_", "") ?? "N/A",
                        maxLines: 2,
                        style: const PoppinsTextStyle.semiBold()
                            .size15()
                            .copyWith(color: brownColor),
                      ),
                    ),
                    Text(
                      course.getSubscriptionType(),
                      style: const PoppinsTextStyle()
                          .size14()
                          .copyWith(color: brownColor),
                    ),
                    if (course.validityEndDate != null)
                      Text(
                        "Validity ${DateFormat("dd MMM yyyy").format(course.validityEndDate!)}",
                        style: const PoppinsTextStyle()
                            .size14()
                            .copyWith(color: brownColor),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget buildDivider() {
    return Row(
      children: [
        const Expanded(
          child: Divider(
            color: Colors.white,
          ),
        ),
        Container(
          width: 45.0,
          height: 45.0,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white,
              width: 1.0, // Adjust the border width as needed
            ),
          ),
          child: Center(
            child: Text(
              "OR",
              style: const PoppinsTextStyle()
                  .size17()
                  .copyWith(color: Colors.white),
            ),
          ),
        ),
        const Expanded(
          child: Divider(
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _tabBarView() {
    return TabBar(
      unselectedLabelStyle: const PoppinsTextStyle.regular()
          .size17()
          .copyWith(color: Colors.white),
      labelStyle: const PoppinsTextStyle.regular()
          .size17()
          .copyWith(color: lightYellow),
      padding: const EdgeInsets.all(0),
      labelPadding: const EdgeInsets.symmetric(horizontal: 10.0),
      isScrollable: true,
      indicatorColor: lightYellow,
      tabs: _tabs,
      controller: _tabController,
      dividerColor: Colors.transparent,
      indicatorSize: TabBarIndicatorSize.tab,
      indicatorWeight: 5,
    );
  }

  Widget buildBoardAndCourse() {
    return ListView.builder(
        padding: const EdgeInsets.only(top: 5),
        itemCount:
            _listCourseCategory[_tabController!.index].board?.length ?? 0,
        itemBuilder: (context, index) {
          final board =
              _listCourseCategory[_tabController!.index].board![index];
          return Padding(
            padding: const EdgeInsets.all(15.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  board.boardName ?? "",
                  style: const PoppinsTextStyle.regular().size17(),
                ),
                ListView.builder(
                  shrinkWrap: true,
                  padding: const EdgeInsets.only(top: 5),
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: board.course?.length ?? 0,
                  itemBuilder: (BuildContext context, int courseIndex) {
                    final course = board.course![courseIndex];
                    return Container(
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(
                              width: 1.0, color: Colors.grey.shade300),
                          left: BorderSide(
                              width: 1.0, color: Colors.grey.shade300),
                          right: BorderSide(
                              width: 1.0, color: Colors.grey.shade300),
                          bottom: BorderSide(
                              width: courseIndex == board.course!.length - 1
                                  ? 1.0
                                  : 0.0,
                              color: Colors.grey.shade300),
                        ),
                      ),
                      child: ListTile(
                        title: Text(
                          course.courseName ?? "",
                          style: const PoppinsTextStyle.regular().size16(),
                        ),
                        onTap: () {
                          selectedProduct = ProductModel(
                              courseCode: course.courseCode,
                              courseName: course.courseName,
                              productCode: course.courseCode,
                              productName: course.courseName,
                              courseDisplayName: course.courseName,
                              subscriptionType: 2);
                          SessionManager.instance.selectedProduct =
                              selectedProduct!;
                          AppLogger.log(
                              selectedProduct?.courseDisplayName.toString() ??
                                  "");
                          saveCourseAndRefresh(
                              courseCode: course.courseCode,
                              courseName: course.courseName);
                        },
                      ),
                    );
                  },
                )
              ],
            ),
          );
        });
  }

  void _handleTabSelection() {
    print("Selected Tab Index: ${_tabController?.index}");
    setState(() {});
  }

  void saveCourseAndRefresh(
      {required String? courseCode, required String? courseName}) {
    //save selected course
    pref.selectedCourseCode = courseCode;
    pref.selectedCourseName = courseName;
    Navigator.pop(context, true);
  }
}
