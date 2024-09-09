import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:robomate/bloc/book_bloc.dart';
import 'package:robomate/bloc/performance_bloc.dart';
import 'package:robomate/bloc/subject_details/test_bloc.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:sprintf/sprintf.dart';

import '../../bloc/home_bloc.dart';
import '../../helpers/app_message.dart';
import '../../models/product_model.dart';
import '../../routes/routes.dart';
import '../../utils/enums/switch_test.dart';
import '../../utils/session_manager.dart';

class MenuContainer extends BasePage {
  const MenuContainer({super.key});

  @override
  State<MenuContainer> createState() => _BottomContainerState();
}

class _BottomContainerState extends BaseState<MenuContainer> {
  late HomeBloc bloc;
  late BookBloc bookBloc;
  late PerformanceBloc performanceBloc;
  TestBloc testBloc = TestBloc();
  final connectivityResult = Connectivity().checkConnectivity();

  @override
  void initState() {
    bloc = context.read<HomeBloc>();
    bookBloc = context.read<BookBloc>();
    performanceBloc = context.read<PerformanceBloc>();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
        bloc: bloc,
        builder: (context, state) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10.0),
            child: GridView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 2,
                  childAspectRatio: MediaQuery.sizeOf(context).width /
                      (MediaQuery.sizeOf(context).height / 2.3)),
              scrollDirection: Axis.vertical,
              children: [
                buildGridItem(
                  icon: "A",
                  title: "TEST",
                  onTap: () {
                    handleTestContainer(state);
                  },
                  description:
                      "Check your knowledge competency with our Test Module",
                ),
                buildGridItem(
                  icon: "ŕ",
                  title: "COURSE PROGRESS",
                  onTap: () {
                    handleCourseProgressContainer(state);
                  },
                  description:
                      "Learn better & monitor your Course progress to ache your milestone.",
                ),
                buildGridItem(
                    icon: "b",
                    title: "Books",
                    description: "Learn from large variety of Books.",
                    onTap: () {
                      getBooks(state);
                    }),
                buildGridItem(
                  icon: "g",
                  title: "BUY NOW",
                  description:
                      "Buy/Subscribe/Renew your courses, Test Series, eBooks, etc. online.",
                  onTap: buyNowTapHandle,
                )
              ],
            ),
          );
        });
  }

  buyNowTapHandle() {
    if (bloc.state.subscribeButtonText
        .toString()
        .trim()
        .equalsIgnoreCase("BUY")) {
      checkAndOpenStorePage(SessionManager.instance.selectedProduct);
    } else {
      renew(SessionManager.instance.selectedProduct);
    }
  }

  checkAndOpenStorePage(ProductModel? selectedProduct) {
    final appConfi = pref.appConfiguration;
    String? token = pref.token;
    String? url = '';
    if (appConfi?.config?.storeUrl?.isNotEmpty == true) {
      url = sprintf(appConfi!.config!.storeUrl.toString(),
          [token, selectedProduct?.courseCode]);
    } else {
      url = sprintf(
          "http://roboestore.robomateplus.com/default.aspx?Token=%1\$s&CI=%2\$s",
          [token, selectedProduct?.courseCode]);
    }
    goToStorePage(url);
  }

  Widget buildGridItem(
      {required String icon,
      required String title,
      required String description,
      Function? onTap}) {
    return GestureDetector(
      onTap: () {
        if (onTap != null) {
          onTap();
        }
      },
      child: Container(
        margin: const EdgeInsets.all(5),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
            borderRadius: const BorderRadius.all(Radius.circular(20)),
            border: Border.all(color: Colors.grey.shade300, width: 2)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              icon,
              style: TextStyle(
                  fontFamily: "Robo", fontSize: 30, color: Colors.red.shade700),
            ),
            Text(
              title,
              style: PoppinsTextStyle.bold(color: Colors.red.shade700).size16(),
            ),
            Text(
              description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const PoppinsTextStyle.medium().size12(),
            )
          ],
        ),
      ),
    );
  }

  renew(ProductModel? selectedProduct) {
    final appConfig = pref.appConfiguration;
    String? token = pref.token;
    String? url = '';
    if (appConfig?.config?.storeUrlRenew?.isNotEmpty == true) {
      url = sprintf(appConfig!.config!.storeUrlRenew.toString(),
          [token, selectedProduct?.courseCode, selectedProduct?.productCode]);
    } else {
      url = sprintf(
          "http://roboestore.robomateplus.com/default.aspx?Token=%1\$s&CI=%2\$sPC=%3\$s",
          [token, selectedProduct?.courseCode, selectedProduct?.productCode]);
    }
    goToStorePage(url);
  }

  Future<void> getBooks(HomeState state) async {
    final connectivityResult = await (Connectivity().checkConnectivity());

    if (state.isSubscriptionExpired) {
      popupSubscriptionExpired();
    } else {
      if (SessionManager.instance.selectedProduct?.productCode?.isEmpty ??
          false) {
        goToSubscribedCourseScreen();
      } else {
        if (SessionManager.instance.selectedProduct!.productCode
                .toString()
                .equalsIgnoreCase(
                    SessionManager.instance.selectedProduct?.courseCode) &&
            (connectivityResult == ConnectivityResult.none)) {
          AppMessage.errorMessage("Internet connection unavailable.");
        } else {
          if (SessionManager.instance.userModel.userCode != null) {
            try {
              showLoader(context);
              await bloc.onSignInRequest().then((value) {
                if (value) {
                  bloc.getBookList().then((value) {
                    if (value) {
                      hideLoader(context);
                      goToBookListPage(pref.selectedCourseCode);
                    }
                  });
                }
                hideLoader(context);
              });
            } catch (error) {
              hideLoader(context);
              AppMessage.errorMessage(error.toString());
            }
          }
        }
      }
    }
  }

  void goToStorePage(String? url) {
    AppLogger.log("url :${url}");
    Navigator.of(context)
        .pushNamed(Routes.appStoreScreen, arguments: {'url': url});
  }

  void goToBookListPage(String? courseCode) {
    bookBloc.init().then((value) {
      if (value) {
        if (context.deviceType() == ScreenType.mobile) {
          Navigator.of(context).pushNamed(Routes.bookListScreen);
        }else
          {
            Navigator.of(context).pushNamed(Routes.bookListTabletScreen);
          }
      }
    });
  }

  handleCourseProgressContainer(HomeState state) async {
    if (SessionManager.instance.selectedProduct.productCode?.isEmpty == true) {
      goToSubscribedCourseScreen();
    } else {
      await bloc
          .handleCourseProgressContainer(
              SessionManager.instance.selectedProduct.productCode)
          .then((value) async {
        if (value) {
          await performanceBloc.goToPerformanceCourseScreen().then((value) {
            if (value != null) {
              goToPerformanceCourseScreen(value);
            }
          });
        } else {
          AppMessage.errorMessage(
              "The requested course content is not available. Please contact Robomate support.");
        }
      });
    }
  }

  handleTestContainer(HomeState state) async {
    var isPortrait = MediaQuery.of(context).orientation == Orientation.portrait;

    if (state.isSubscriptionExpired) {
      popupSubscriptionExpired();
    } else {
      if (connectivityResult == ConnectivityResult.none) {
        goToDynamicTestListPage(state);
      } else {
        showLoader(context);
        await bloc.onSignInRequest().then((value) {
          if (value) {
            pref.testType = SwitchTest.DYNAMICTEST.getString;
            if (pref.isTestNative == true) {
              goToDynamicTestListPage(state);
            } else {
              if (isPortrait) {
                goToDynamicTestListPage(state);
              } else {
                var token = pref.token;
                var courseCode =
                    SessionManager.instance.selectedProduct.courseCode ?? "0";
                var productCode =
                    SessionManager.instance.selectedProduct.productCode ?? "0";
                var appId = "1";
                var storeUrl = sprintf(
                    SessionManager
                            .instance.appConfigurationModel?.dynamicTestUrl ??
                        "http://roboassess.robomateplus.com/DynamicTest.aspx?Token=%1\$sCO=%2\$sPD=%3\$sAppId=%4\$s",
                    [token, courseCode, productCode, appId]);
                goToStorePage(storeUrl);
              }
            }
          }
          hideLoader(context);
        });
      }
    }
  }


  void popupSubscriptionExpired() {
    final DateFormat formatter = DateFormat('yyyy-MM-dd');
    final DateFormat formateDDMMMMYYYY = DateFormat("dd-MMMM-yyyy");
    String? title = "MySubscription";
    String? content1;
    String? content2 = "Please renew your subscription to access the course.";
    String? iconText = "x";
    String? content3;
    String? buttonText = "Renew";
    if (pref.courseValidityFilter != null &&
        pref.courseValidityFilter.toString().equalsIgnoreCase("D")) {
      if (pref.productStartDate != null && pref.productEndDate != null) {
        try {
          var startDate = formatter.parse(pref.productStartDate.toString());
          var endDate = formatter.parse(pref.productEndDate.toString());

          content1 =
              "Your current subscription has expired on ${formateDDMMMMYYYY.format(endDate)}";
          content3 = "Subscribed on: ${formateDDMMMMYYYY.format(startDate)}";
        } catch (e) {}
      } else {
        content1 = "Your current subscription has expired.";
      }
    } else {
      content1 = "Your trial videos and tests have expired.";
    }
    AppMessage.showMySubscriptionAlertDialog(
      context,
      title: title,
      content1: content1,
      content2: content2,
      content3: content3,
      buttonText: buttonText,
      iconText: iconText,
      onPositivePressed: handleRenewButton,
    );
  }

  void handleRenewButton() {
    checkAndOpenStorePage(SessionManager.instance.selectedProduct);
  }

  goToDynamicTestListPage(HomeState state) async {
    showLoader(context);
    if (connectivityResult != ConnectivityResult.none) {
      String? userCode = SessionManager.instance.userModel.userCode;
      String? productCode = SessionManager.instance.selectedProduct.productCode;
      String? date = pref.dynamicTestTileLastDownload ?? "";
      var type = "";
      if (userCode?.isNotEmpty ?? false) {
        if (productCode?.isNotEmpty ?? false) {
          if (userCode.toString().equalsIgnoreCase(productCode)) {
            type = "course";
          } else {
            type = "product";
          }
        }
      }

      await  testBloc
          .getDynamicTestTile(
          userCode: userCode,
          productCode: productCode,
          type: type,
          date: date)
          .then((value)  async{
        hideLoader (context);
        if(context.deviceType()==ScreenType.mobile) {
          await     Navigator.of(context).pushNamed(Routes.dynamicTestListScreen);
        }else
        {
          await     Navigator.of(context).pushNamed(Routes.dynamicTestListTabletScreen);
        }
      });
    } else {
      await testBloc.getDynamicSubjectListFromDB();
      hideLoader(context);
      if(context.deviceType()==ScreenType.mobile) {
        Navigator.of(context).pushNamed(Routes.dynamicTestListScreen);
      }else
      {
        Navigator.of(context).pushNamed(Routes.dynamicTestListTabletScreen);
      }
    }
  }


  void goToSubscribedCourseScreen() {
    Navigator.pushNamed(context, Routes.subscribedCourseScreen);
  }

  void goToPerformanceCourseScreen(double value) {
    Navigator.pushNamed(context, Routes.performanceScreen,
        arguments: {"maxChartY": value});
  }
}
