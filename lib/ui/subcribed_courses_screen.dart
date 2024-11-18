import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/helpers/app_helper.dart';
import 'package:robomate/utils/session_manager.dart';
import 'package:path/path.dart' as path;
import '../bloc/auth/signIn_bloc.dart';
import '../bloc/home_bloc.dart';
import '../helpers/app_message.dart';
import '../models/course_model.dart';
import '../models/product_model.dart';
import '../routes/routes.dart';
import '../utils/data_base_copy.dart';
import '../utils/mt_constants.dart';
import '../utils/utils.dart';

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
  final SignInBloc _signInBloc = SignInBloc();
  String? appName;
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
    Future.delayed(const Duration(milliseconds: 100)).then((value) async {
      appName = await Utils.initPackageInfo();
    });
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
                style: const TextStyle(fontFamily: "OpenSans")
                    .size18()
                    .colorWhite(),
              ),
              backgroundColor: Colors.transparent,
              elevation: 0,
            ),
            body: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Container(
                  height: widget.isFromLMSCategory
                      ? 20.h
                      : _listProductModel.isEmpty
                          ? 26.5.h
                          : (context.deviceType() == ScreenType.mobile
                              ? 43.h
                              : 55.h),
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
                                style: const TextStyle(fontFamily: "OpenSans")
                                    .size17()
                                    .colorWhite(),
                              ),
                            ),
                            if (_tabController != null)
                              Expanded(child: _tabBarView()),
                          ],
                        )
                      : Expanded(child: _tabBarView()),
                ),
                Expanded(child: buildBoardAndCourse()),
              ],
            ),
          );
        });
  }

  Widget buildProductListContainer() {
    if (context.deviceType() == ScreenType.mobile) {
      return Column(
        children: [
          buildCourseList(),
          vSpace(2.h),
          buildDivider(),
          vSpace(2.h),
        ],
      );
    } else {
      return Column(
        children: [
          buildCourseListTablet(),
          vSpace(2.h),
          buildDivider(),
          vSpace(2.h),
        ],
      );
    }
  }

  Widget buildCourseList() {
    return Container(
      height: 12.h,
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _listProductModel.length,
        itemBuilder: (BuildContext context, int index) {
          final course = _listProductModel[index];
          final backgroundColor = course.getSubscriptionType() == "Premium"
              ? lightYellow
              : course.getSubscriptionType() == "Trial Period"
                  ? dynReportProgressBackColor
                  : course.getSubscriptionType() == "Expried"
                      ? dynQuestionText
                      : lightYellow;

          return GestureDetector(
            onTap: () {
              SessionManager.instance.selectedProduct = course;
              storeAFEvents(course, selectedProduct?.productName);
              saveCourseAndRefresh(course);
            },
            child: Container(
              width: 60.w,
              margin: const EdgeInsets.symmetric(horizontal: 8.0),
              padding: const EdgeInsets.all(8.0),
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.all(Radius.circular(0)),
                color: backgroundColor,
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Product name with Expanded to handle overflow
                    Flexible(
                      flex: AppHelper.instance.isTablet(context) ? 1 : 2,
                      fit: AppHelper.instance.isTablet(context)
                          ? FlexFit.tight
                          : FlexFit.loose,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              course.productName?.replaceAll("_", "") ?? "N/A",
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const PoppinsTextStyle.semiBold()
                                  .size15()
                                  .copyWith(color: brownColor),
                            ),
                          ),
                        ],
                      ),
                    ),
                    vSpace(1.h),
                    // Subscription type
                    Flexible(
                      fit: FlexFit.tight,
                      child: Text(
                        course.getSubscriptionType() ?? "",
                        style: const TextStyle(
                                fontFamily: "OpenSans",
                                fontWeight: FontWeight.bold)
                            .size15()
                            .copyWith(color: brownColor),
                      ),
                    ),
                    // Validity date (if available)
                    if (course.validityEndDate != null)
                      Flexible(
                        fit: FlexFit.tight,
                        child: Text(
                          "Validity ${DateFormat("dd MMM yyyy").format(course.validityEndDate!)}",
                          style: const TextStyle(fontFamily: "OpenSans")
                              .size15()
                              .copyWith(
                                color: brownColor,
                                height: 1.2,
                                letterSpacing: 0.5,
                              ),
                        ),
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

  /*Widget buildCourseList() {
    return Container(
      height: 12.h,
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _listProductModel.length,
        itemBuilder: (BuildContext context, int index) {
          final course = _listProductModel[index];
          final backgroundColor = course.getSubscriptionType() == "Premium"
              ? lightYellow
              : course.getSubscriptionType() == "Trial Period"
                  ? dynReportProgressBackColor
                  : course.getSubscriptionType() == "Expried"
                      ? dynQuestionText
                      : lightYellow;
          return GestureDetector(
            onTap: () {
              SessionManager.instance.selectedProduct = course;
              storeAFEvents(course, selectedProduct?.productName);
              saveCourseAndRefresh(course);
            },
            child: Container(
              width: 60.w,
              margin: const EdgeInsets.symmetric(horizontal: 8.0),
              padding: const EdgeInsets.all(8.0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.all(
                  Radius.circular(0),
                ),
                color: backgroundColor,
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Flexible(
                      flex: AppHelper.instance.isTablet(context) ? 1 : 2,
                      fit: AppHelper.instance.isTablet(context)
                          ? FlexFit.tight
                          : FlexFit.loose,
                      child: Text(
                        course.productName?.replaceAll("_", "") ?? "N/A",
                        maxLines: 2,
                        style: const PoppinsTextStyle.semiBold()
                            .size15()
                            .copyWith(color: brownColor),
                      ),
                    ),
                    vSpace(1.h),
                    Flexible(
                      fit: FlexFit.tight,
                      child: Text(
                        course.getSubscriptionType() ?? "",
                        style: const TextStyle(fontFamily: "OpenSans")
                            .size15()
                            .copyWith(color: brownColor),
                      ),
                    ),
                    if (course.validityEndDate != null)
                      Flexible(
                        fit: FlexFit.tight,
                        child: Text(
                          "Validity ${DateFormat("dd MMM yyyy").format(course.validityEndDate!)}",
                          style: const TextStyle(fontFamily: "OpenSans")
                              .size15()
                              .copyWith(color: brownColor),
                        ),
                      )
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }*/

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
    return Align(
      alignment: Alignment.bottomLeft,
      child: TabBar(
        unselectedLabelStyle: const TextStyle(fontFamily: "OpenSans")
            .size17()
            .copyWith(color: Colors.white),
        labelStyle:
            const TextStyle(fontFamily: "OpenSans", fontWeight: FontWeight.w900)
                .size18()
                .copyWith(color: Colors.yellowAccent),
        padding: const EdgeInsets.all(0),
        labelPadding: const EdgeInsets.symmetric(horizontal: 15.0),
        isScrollable: true,
        indicatorColor: Colors.yellowAccent,
        tabAlignment: TabAlignment.start,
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
                Text(board.boardName ?? "",
                    style: const TextStyle(
                            fontFamily: "OpenSans",
                            //   fontWeight: FontWeight.w500,
                            color: Colors.black)
                        .size18() // const PoppinsTextStyle.regular().size17(),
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

                          storeAFEvents(
                              selectedProduct, selectedProduct?.productName);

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
    if (kDebugMode) {}
    setState(() {});
  }

  void saveCourseAndRefresh(ProductModel? selectedProduct) async {
    //save selected course
    pref.selectedProduct = selectedProduct;
    pref.selectedCourseCode = selectedProduct?.courseCode;
    pref.selectedCourseName = selectedProduct?.courseName;
    pref.productStartDate = selectedProduct?.validityStartDate.toString();
    pref.productEndDate = selectedProduct?.validityEndDate.toString();

    if (!(selectedProduct?.isMonthlySubscription == true)) {
      if (isConnectionAvailable == true) {
        showLoader(context);
        if (!(pref.selectedProduct?.isOnline == false)) {
          _bloc.checkProductDBExist(selectedProduct?.productCode).then((value) {
            if (!(value == true)) {
              _bloc.getCoursePath().then((value) async {
                if (value) {
                  hideLoader(context);
                  await _bloc.insertColumnInCourseDB();
                  gotoHomeScreen();
                }
              });
            } else {
              hideLoader(context);
              gotoHomeScreen();
            }
          });
        } else {
          hideLoader(context);
          await doTask();
        }
      } else {
        AppMessage.errorMessage("Internet connection unavailable.");
      }
    }
  }

  Future<void> doTask() async {
    var productDatabaseName =
        SessionManager.instance.selectedProduct.productCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    var userCode = SessionManager.instance.userModel.userCode;

    String? result = '';
    if (!isEmpty(productCode)) {
      File dbFile =
          File(await _bloc.getDatabasePath(productDatabaseName ?? ""));
      DataBaseCopy dbCopy = DataBaseCopy();
      String? strFolderLocation = pref.sdcardLocation;
      String encryptedPath = path.join(
        strFolderLocation ?? "",
        SessionManager.instance.selectedProduct.productCode,
        SessionManager.instance.selectedProduct.courseName,
      );

      bool isDbFileCopied = pref.productDBCopySuccessFull;

      if (!(isDbFileCopied)) {
        if (await dbFile.exists()) {
          await dbFile.delete();
        }
        if (encryptedPath.isNotEmpty) {
          String dbPath = path.dirname(dbFile.path);
          bool isSuccess = await dbCopy.decryptDB(path.basename(dbFile.path),
              encryptedPath, dbPath, MtConstants.databasePassword);
          if (isSuccess) {
            pref.productDBCopySuccessFull = true;
            result = path.join(encryptedPath, dbFile.path);
          } else {
            result = null;
          }
        }
      } else {
        if (!await dbFile.exists()) {
          if (encryptedPath.isNotEmpty) {
            String dbPath = path.dirname(dbFile.path);
            bool isSuccess = await dbCopy.decryptDB(path.basename(dbFile.path),
                encryptedPath, dbPath, MtConstants.databasePassword);
            if (isSuccess) {
              pref.productDBCopySuccessFull = true;
              result = path.join(encryptedPath, dbFile.path);
            } else {
              result = 'success';
            }
          } else {
            result = 'success';
          }
        } else {
          result = 'success';
        }
      }
    }

    if (!isEmpty(result)) {
      if (!(result?.equalsIgnoreCase("success") == true)) {
        File file = File(result!);
        if (await file.exists()) {
          DateTime lastModified = await file.lastModified();
          String formattedDate =
              DateFormat('yyyy-MM-dd HH:mm:ss').format(lastModified);

          if (formattedDate.isNotEmpty) {
            pref.contentStructureLastDownloadDate = formattedDate;
            pref.testLastDownloadDate = formattedDate;
          }
        }
      }

      gotoHomeScreen();
      /*  Navigator.of(context)
          .pushNamedAndRemoveUntil(Routes.homeScreen, (r) => false);*/
    } else {
      if (pref.sdCartLocation) {
        await _bloc.getCoursePath().then((value) async {
          if (value) {
            _bloc.insertColumnInCourseDB();
            await getAndSaveConfiguration();
            gotoHomeScreen();
            /*  Navigator.of(context).pushNamedAndRemoveUntil(
                   Routes.homeScreen, (r) => false);*/
          }
        });
      } else {
        await showSDCardAlert();
      }
    }
  }

  showSDCardAlert() async {
    AppMessage.showSDCardAlert(context, appName ?? "RobomatePlus", () async {
      handleOnlineVia();
      Navigator.pop(context);
    }, () async {
      await _openSDFilePicker();
      Navigator.pop(context);
    });
  }

  gotoHomeScreen() async {
    if (widget.isFromLMSCategory) {
      pref.isLoggedIn = true;

      try {
        if (pref.isProductSubScripted == true) {
          var emailId = pref.userEmail;

          Map<String, dynamic> eventValue = {
            "af_customer_user_id": pref.userModel?.userCode,
            "user_email": "xxxx${emailId?.substring(4)}",
            "category_name": pref.selectedCourseCategory?.name,
            "course_selected": pref.selectedProduct?.courseDisplayName
          };
          Utils.AFLogEvent("trial_period_enrolled", eventValue);
          Utils.FALogEvent("trial_period_enrolled", eventValue);
        }
      } catch (e) {}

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

  Future<void> handleOnlineVia() async {
    showLoader(context);
    if (isConnectionAvailable) {
      await _bloc.getCoursePath().then((value) async {
        if (value) {
          hideLoader(context);
          _bloc.insertColumnInCourseDB();
          await getAndSaveConfiguration();

          gotoHomeScreen();
          /*  Navigator.of(context).pushNamedAndRemoveUntil(
              Routes.homeScreen, (r) => false);*/
        }
      });
    } else {
      hideLoader(context);
      AppMessage.errorMessage("Internet connection unavailable.");
    }
  }

  Future<void> getAndSaveConfiguration() async {
    showLoader(context);
    try {
      await _signInBloc.getConfiguration().then((value) {
        hideLoader(context);
      }, onError: (error) {
        hideLoader(context);
      });
    } catch (e) {
      hideLoader(context);
    }
  }

  Future<void> _openSDFilePicker() async {
    String _filePath = '';
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['txt'],
    );

    if (result != null) {
      _filePath = result.files.single.path!;

      if (_filePath.contains(MtConstants.externalSDCardLocName)) {
        String sdcardPath =
            '${_filePath.substring(0, _filePath.lastIndexOf('/'))}/${MtConstants.rootFolderName}';

        pref.sdcardLocation = sdcardPath;
        pref.sdCartLocation = true;
        AppMessage.successMessage(
            "Your SD card path has been successfully updated.");
      } else {
        AppMessage.errorMessage("Unable to find sdcard location.");
      }
    } else {
      AppMessage.errorMessage("Unable to find sdcard location.");
    }
  }

  void storeAFEvents(ProductModel? productModel, String? categoryName) {
    Map<String, dynamic> eventValue = {
      "product_code": productModel?.productCode,
      "product_name": productModel?.productName
    };
    Utils.AFLogEvent("Product_view", eventValue);
    Utils.FALogEvent("Product_view", eventValue);
    Utils.FLlogEvent("Product_view", eventValue);

    Map<String, dynamic> courseAfEventValue = {
      "course_selected": productModel?.courseName,
      "category_name": categoryName
    };
    Utils.AFLogEvent("course_selected", courseAfEventValue);
    Utils.FALogEvent("course_selected", courseAfEventValue);
    Utils.FLlogEvent("course_selected", courseAfEventValue);
  }

  Widget buildCourseListTablet() {
    return Padding(
      padding: const EdgeInsets.only(left: 60),
      child: Container(
        height: 15.h,
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: _listProductModel.length,
          itemBuilder: (BuildContext context, int index) {
            final course = _listProductModel[index];
            final backgroundColor = course.getSubscriptionType() == "Premium"
                ? lightYellow
                : course.getSubscriptionType() == "Trial Period"
                    ? dynReportProgressBackColor
                    : course.getSubscriptionType() == "Expried"
                        ? dynQuestionText
                        : lightYellow;
            return GestureDetector(
              onTap: () {
                SessionManager.instance.selectedProduct = course;
                storeAFEvents(course, selectedProduct?.productName);
                saveCourseAndRefresh(course);
              },
              child: Container(
                width: 38.w,
                margin: const EdgeInsets.symmetric(horizontal: 8.0),
                padding: const EdgeInsets.all(8.0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.all(
                    Radius.circular(0),
                  ),
                  color: backgroundColor,
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Flexible(
                        flex: AppHelper.instance.isTablet(context) ? 1 : 2,
                        fit: AppHelper.instance.isTablet(context)
                            ? FlexFit.tight
                            : FlexFit.loose,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                course.productName?.replaceAll("_", "") ??
                                    "N/A",
                                maxLines: 2,
                                style: const PoppinsTextStyle.semiBold()
                                    .size15()
                                    .copyWith(color: brownColor),
                              ),
                            ),
                          ],
                        ),
                      ),
                      vSpace(1.h),
                      Flexible(
                        fit: FlexFit.tight,
                        child: Text(
                          course.getSubscriptionType() ?? "",
                          style: const TextStyle(fontFamily: "OpenSans")
                              .size15()
                              .copyWith(color: brownColor),
                        ),
                      ),
                      if (course.validityEndDate != null)
                        Flexible(
                          fit: FlexFit.tight,
                          child: Text(
                            "Validity ${DateFormat("dd MMM yyyy").format(course.validityEndDate!)}",
                            style: const TextStyle(fontFamily: "OpenSans")
                                .size15()
                                .copyWith(color: brownColor),
                          ),
                        )
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
