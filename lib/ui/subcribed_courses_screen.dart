import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/utils/session_manager.dart';

import '../bloc/home_bloc.dart';
import '../helpers/app_message.dart';
import '../models/course_model.dart';
import '../models/product_model.dart';
import '../routes/routes.dart';

class MySubscribedCourseScreen extends BasePage {
  MySubscribedCourseScreen({Key? key}) : super(key: key);
  bool isFromLMSCategory = false;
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
  late HomeBloc _bloc = HomeBloc();
  @override
  void initState() {
    _bloc = context.read<HomeBloc>();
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

  bool lock = false;
  @override
  Widget build(BuildContext context) {
    final arg = context.arguments as Map?;
    if (arg?.isNotEmpty ?? false) {
      widget.isFromLMSCategory = arg?['isFromLMSCategory'];
      if (!lock) {
        lock = true;
        _tabController?.animateTo(arg?['position'] ?? 1);
      }
    }
    return BlocBuilder<HomeBloc, HomeState>(
        bloc: _bloc,
        builder: (context, state) {
          return Scaffold(
            extendBodyBehindAppBar: true,
            appBar: AppBar(
              leading: IconButton(
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    color: Colors.white,
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                  }),
              title: Text(
                widget.isFromLMSCategory
                    ? "Please select a course below"
                    : "My Subscribed Course(s)",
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
                  height: widget.isFromLMSCategory
                      ? 20.h
                      : _listProductModel.isEmpty
                          ? 26.5.h
                          : 48.h,
                  padding: const EdgeInsets.only(top: 100, bottom: 0),
                  decoration: const BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage('assets/images/bg_curriculum.png'),
                        fit: BoxFit.contain,
                      ),
                      color: redDarkColor),
                  child: widget.isFromLMSCategory == false
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            _listProductModel.isNotEmpty
                                ? buildProductListContainer()
                                : const SizedBox(),
                            Padding(
                              padding: const EdgeInsets.only(left: 20.0),
                              child: Text(
                                "Browse Other Course(s)",
                                style: const PoppinsTextStyle()
                                    .size17()
                                    .colorWhite(),
                              ),
                            ),
                            if (_tabController != null) _tabBarView(),
                          ],
                        )
                      : _tabBarView(),
                ),
                Expanded(child: buildBoardAndCourse()),
              ],
            ),
          );
        });
  }

  Widget buildProductListContainer() {
    return Column(
      children: [
        buildCourseList(),
        vSpace(2.h),
        buildDivider(),
        vSpace(2.h),
      ],
    );
  }

  Widget buildCourseList() {
    return Container(
      height: 11.h,
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _listProductModel.length,
        itemBuilder: (BuildContext context, int index) {
          final course = _listProductModel[index];
          return GestureDetector(
            onTap: () {
              SessionManager.instance.selectedProduct = course;
              saveCourseAndRefresh(course);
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
                      course.getSubscriptionType() ?? "",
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
    return SizedBox(
      height: 9.h,
      child: TabBar(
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
      ),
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
                          saveCourseAndRefresh(selectedProduct);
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
    if (kDebugMode) {
      AppLogger.log("Selected Tab Index: ${_tabController?.index}");
    }
    setState(() {});
  }

  void saveCourseAndRefresh(ProductModel? selectedProduct) {
    //save selected course
    pref.selectedProduct = selectedProduct;
    pref.selectedCourseCode = selectedProduct?.courseCode;
    pref.selectedCourseName = selectedProduct?.courseName;
    pref.productStartDate = selectedProduct?.validityStartDate.toString();
    pref.productEndDate = selectedProduct?.validityEndDate.toString();

    showLoader(context);
    _bloc.sendFreeCourseList().then((value) {
      if (value) {
        hideLoader(context);
        if (pref.selectedProduct == SessionManager.instance.selectedProduct) {
          _bloc.getCoursePath().then((value) {
            if (value) {
              //  pref.selectedProduct = SessionManager.instance.selectedProduct;
              gotoHomeScreen();
            }
          }, onError: (error) {
            hideLoader(context);
            AppMessage.errorMessage(error);
          });
        } else {
          gotoHomeScreen();
        }
      }
    }, onError: (error) {
      hideLoader(context);
      AppMessage.errorMessage(error);
    });
  }

  gotoHomeScreen() async {
    if (widget.isFromLMSCategory) {
      pref.isLoggedIn = true;
      Navigator.pushNamedAndRemoveUntil(
          context, Routes.homeScreen, (route) => false);
    } else {
      Navigator.pop(context, true);
    }

/*    await _bloc
        .getFreeCourseList(
            SessionManager.instance.userModel.userCode.toString())
        .then((value) {
      hideLoader(context);
      if (value) {
        if (widget.isFromLMSCategory) {
          pref.isLoggedIn = true;
          Navigator.pushNamedAndRemoveUntil(
              context, Routes.homeScreen, (route) => false);
        } else {
          Navigator.pop(context, true);
        }
      }
    }, onError: (error) {
      hideLoader(context);
      AppMessage.errorMessage(error);
    });*/
  }
}
