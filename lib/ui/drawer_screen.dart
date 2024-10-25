import 'dart:convert';
import 'dart:typed_data';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:robomate/bloc/book_bloc.dart';
import 'package:robomate/bloc/home_bloc.dart';
import 'package:robomate/models/user_model.dart';
import 'package:robomate/ui/widgets/ProfilePic.dart';
import 'package:robomate/ui/widgets/about_us_dialog.dart';
import 'package:robomate/ui/widgets/robo_list_tile.dart';
import 'package:robomate/utils/session_manager.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sprintf/sprintf.dart';
import '../bloc/schedule_bloc.dart';
import '../bloc/subject_details/test_bloc.dart';
import '../helpers/app_common.dart';
import '../helpers/app_message.dart';
import '../models/product_model.dart';
import '../routes/routes.dart';
import 'package:dio/src/response.dart';
import 'package:flutter/services.dart';
import '../utils/encryption_manager.dart';
import '../utils/enums/switch_test.dart';
import '../utils/utils.dart';

class AppDrawer extends BasePage {
  BuildContext mContext;
  AppDrawer({Key? key, required this.mContext}) : super(key: key);

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends BaseState<AppDrawer> {
  late HomeBloc homeBloc;
  late BookBloc bookBloc;
  late ScheduleBloc scheduleBloc;

  late UserModel _userModel;
  TestBloc testBloc = TestBloc();
  final connectivityResult = Connectivity().checkConnectivity();

  @override
  void initState() {
    scheduleBloc = context.read<ScheduleBloc>();
    homeBloc = context.read<HomeBloc>();
    bookBloc = context.read<BookBloc>();
    _userModel = SessionManager.instance.userModel;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
        child: Column(
      children: [
        Container(
          width: 100.h,
          color: primaryColor,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              vSpace(5.h),
              _profilePic(url: _userModel.profilePic ?? ''),
              vSpace(1.h),
              Text(
                  "${_userModel.firstName ?? ""} ${_userModel.lastName ?? ""} ",
                  style: PoppinsTextStyle.semiBold().size16().colorWhite(),
                  ),
              Text(
                'CLASS',
                style: const PoppinsTextStyle.light().size12().colorWhite(),
              ),
              vSpace(2.h),
            ],
          ),
        ),
        ListTile(
          leading: const Text(
            "ÿ",
            style: TextStyle(
              fontFamily: 'Robo',
              fontSize: 25,
              color: Colors.black,
            ),
          ),
          title: const Text(
            'My Profile',
            style: const TextStyle(
              fontFamily: "OpenSans",
            ),
          ),
          onTap: () {
            Navigator.pop(context);
            Navigator.of(context).pushNamed(Routes.profileScreen);
          },
        ),
        ListTile(
          leading: const Text(
            "Ć",
            style: TextStyle(
              fontFamily: 'Robo',
              fontSize: 25,
              color: Colors.black,
            ),
          ),
          title: const Text(
            'Courses',
            style: const TextStyle(
              fontFamily: "OpenSans",
            ),
          ),
          onTap: () async {
            var result = await Navigator.pushNamed(
                context, Routes.subscribedCourseScreen);
            if (result != null && result == true) {
              setState(() {
                homeBloc.getContentRatingAndTestRanking(context);
                homeBloc.getSubjectList(
                    SessionManager.instance.selectedProduct.productCode ?? "");
              });
              Navigator.pop(context);
            } else {
              Navigator.pop(context);
            }
          },
        ),
        ListTile(
          leading: const Text(
            "ņ",
            style: TextStyle(
              fontFamily: 'Robo',
              fontSize: 25,
              color: Colors.black,
            ),
          ),
          title: const Text(
            'Test',
            style: const TextStyle(
              fontFamily: "OpenSans",
            ),
          ),
          onTap: () {
            handleTestContainer(homeBloc.state);
          },
        ),
        ListTile(
          leading: const Text(
            "Ů",
            style: TextStyle(
              fontFamily: 'Robo',
              fontSize: 25,
              color: Colors.black,
            ),
          ),
          title: const Text(
            'Books',
            style: const TextStyle(
              fontFamily: "OpenSans",
            ),
          ),
          onTap: () {
            getBooks(homeBloc.state);
          },
        ),
        ListTile(
          leading: const Text(
            "S",
            style: TextStyle(
              fontFamily: 'Robo',
              fontSize: 25,
              color: Colors.black,
            ),
          ),
          title: const Text(
            'Sync Course Data',
            style: const TextStyle(
              fontFamily: "OpenSans",
            ),
          ),
          onTap: () {
            handleSynchronize();
            goToSynchronizePage();
          },
        ),
        ListTile(
          leading: const Text(
            "@",
            style: TextStyle(
              fontFamily: 'Robo',
              fontSize: 25,
              color: Colors.black,
            ),
          ),
          title: const Text(
            'Share This App',
            style: const TextStyle(
              fontFamily: "OpenSans",
            ),
          ),
          onTap: () {
            Navigator.pop(context);
            Share.share(
                'Hey! My personal study coach, Robomate+ free study app, has helped me to improve my scores instantly. I think you should try too. Download the app using my referral code now. \n  http://m.onelink.me/db86e4b9',
                subject: "Share Robomate+");
          },
        ),
        ListTile(
          leading: const Text(
            "ÿ",
            style: TextStyle(
              fontFamily: 'Robo',
              fontSize: 25,
              color: Colors.black,
            ),
          ),
          title: const Text(
            'About Robomate+',
            style: const TextStyle(
              fontFamily: "OpenSans",
            ),
          ),
          onTap: () {
            showDialog(
              context: context,
              builder: (BuildContext context) {
                return AboutUsDialog();
              },
            );
          },
        ),
        const Spacer(),
        ListTile(
          title: Text(
            'Privacy Policy',
            style:
                const PoppinsTextStyle.semiBold().size14().colorBlue().fw500(),
            textAlign: TextAlign.center,
          ),
          onTap: () {
            Navigator.pop(context);
            goToTermsAndConditions();
          },
        ),
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 15),
          child: OutlinedButton(
            onPressed: () {
              showLogoutAlert();
            },
            style: OutlinedButton.styleFrom(
              side: BorderSide(
                  color: Colors.redAccent[700]!, width: 1.5), // Red border
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(0.0), // Sharp edges
              ),
              textStyle:
                  const PoppinsTextStyle.semiBold(color: Colors.red).size16(),
              foregroundColor: Colors.redAccent[700], // Red text color
            ),
            child: const Text("Logout"),
          ),
        ),
        if (context.deviceType() == ScreenType.tablet)
          const Spacer()
        else
          vSpace(10),
      ],
    )

        /*Column(
        children: [
          Container(
            width: 100.h,
            color: primaryColor,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                vSpace(
                  5.h,
                ),
                _profilePic(url: _userModel.profilePic ?? ''),
                vSpace(
                  1.h,
                ),
                Text(
                  "${_userModel.firstName ?? ""} ${_userModel.lastName ?? ""} ",
                  style:
                      const PoppinsTextStyle.semiBold().size16().colorWhite(),
                ),
                Text(
                  'CLASS',
                  style: const PoppinsTextStyle.light().size12().colorWhite(),
                ),
                vSpace(
                  2.h,
                ),
              ],
            ),
          ),
          RoboListTile(
            leadingIcon: const Icon(
              Icons.person_outline,
            ),
            title: Text('My Profile'),
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context).pushNamed(Routes.profileScreen);
            },
          ),
          RoboListTile(
              leadingIcon: Icon(
                Icons.list,
              ),
              title: Text('Courses'),
              onTap: () async {
                var result = await Navigator.pushNamed(
                    context, Routes.subscribedCourseScreen);
                if (result != null && result == true) {
                  setState(() {
                    homeBloc.getContentRatingAndTestRanking(context);
                    homeBloc.getSubjectList(
                        SessionManager.instance.selectedProduct.productCode ??
                            "");
                  });
                  Navigator.pop(context);
                } else {
                  Navigator.pop(context);
                }
              }),
          RoboListTile(
              leadingIcon: Icon(
                Icons.my_library_books_outlined,
              ),
              title: Text('Test'),
              onTap: () {
                handleTestContainer(homeBloc.state);
              }),
          RoboListTile(
            leadingIcon: Icon(
              Icons.menu_book_sharp,
            ),
            title: Text('Books'),
            onTap: () {
              getBooks(homeBloc.state);
            },
          ),
          RoboListTile(
              leadingIcon: Icon(
                Icons.cloud_sync,
              ),
              title: Text('Sync Course Data'),
              onTap: () {
                handleSynchronize();
                goToSynchronizePage();
              }),
          RoboListTile(
            leadingIcon: const Icon(
              Icons.share,
            ),
            title: Text('Share This App'),
            onTap: () {
              Navigator.pop(context);
              Share.share(
                  'Hey! My personal study coach, Robomate+ free study app, has helped me to improve my scores instantly. I think you should try too. Download the app using my referral code now. \n  http://m.onelink.me/db86e4b9',
                  subject: "Share Robomate+");
            },
          ),
/*          RoboListTile(
            leadingIcon: const Icon(
              Icons.settings_outlined,
            ),
            title: Text('Content Settings'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, Routes.appSettingScreen);
            },
          ),*/

          RoboListTile(
            leadingIcon: Icon(
              Icons.read_more,
            ),
            title: Text('About Robomate+'),
            onTap: () {
              showDialog(
                context: context,
                builder: (BuildContext context) {
                  return AboutUsDialog();
                },
              );
            },
          ),
          const Spacer(),
          RoboListTile(
            title: Text(
              'Privacy Policy',
              style: const PoppinsTextStyle.semiBold()
                  .size14()
                  .colorBlue()
                  .fw500(),
              textAlign: TextAlign.center,
            ),
            onTap: () {
              Navigator.pop(context);
              goToTermsAndConditions();
            },
          ),
          Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 15),
              child: OutlinedButton(
                onPressed: () {
                  showLogoutAlert();
                },
                style: OutlinedButton.styleFrom(
                  side: BorderSide(
                      color: Colors.redAccent[700]!, width: 1.5), // Red border
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(0.0), // Sharp edges
                  ),
                  textStyle: const PoppinsTextStyle.semiBold(color: Colors.red)
                      .size16(),
                  foregroundColor: Colors.redAccent[700], // Red text color
                ),
                child: const Text("Logout"),
              )

              /* ElevatedButton(
              onPressed: () {
                showLogoutAlert();
              },
              style: ElevatedButton.styleFrom(
                textStyle: const PoppinsTextStyle.semiBold(color: Colors.white)
                    .size16(),
                backgroundColor: createAccountButtonColor,
                // Background color
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
              child: const Text("Logout"),
            ),*/
              ),
          if (context.deviceType() == ScreenType.tablet)
            Spacer()
          else
            vSpace(10),
        ],
      ),*/
        );
  }

  Widget _profilePic({required String url}) {
    return ProfilePic(url: url);
  }

  showLogoutAlert() {
    AppMessage.showAlertDialog(
      context,
      title: "Logout",
      content: 'Are you sure you want to logout?',
      positiveButtonText: 'YES',
      negativeButtonText: "NO",
      onPositivePressed: handleLogout,
    );
  }

  handleLogout() async {
    showLoader(context);
    await homeBloc.logout().then((value) {
      hideLoader(context);
      if (value) {
        Map<String, dynamic> eventValue = {};
        Utils.AFLogEvent("logout", eventValue);
        Utils.FALogEvent("logout", eventValue);
        Utils.FLlogEvent("logout", eventValue);

        Navigator.pushNamedAndRemoveUntil(
            context, Routes.loginScreen, (r) => false);
      }
    }, onError: (error) {
      hideLoader(context);
      AppMessage.errorMessage(error);
    });
  }

  Future<void> getBooks(HomeState state) async {
    if (SessionManager.instance.userModel.userCode != null) {
      try {
        if (state.isSubscriptionExpired) {
          popupSubscriptionExpired();
        } else {
          showLoader(context);
          await homeBloc.onSignInRequest().then((value) {
            if (value) {
              homeBloc.getBookList().then((value) {
                // if (value) {
                hideLoader(context);
                goToBookListPage(pref.selectedCourseCode);
                // }
              });
              /*        homeBloc
                .getFreeCourseList(
                    SessionManager.instance.userModel.userCode.toString())
                .then((value) {
              if (value) {

              }
            });*/
            }
            hideLoader(context);
          });
        }
      } catch (error) {
        hideLoader(context);
        AppMessage.errorMessage(error.toString());
      }
    }
  }

  void goToBookListPage(String? courseCode) {
    bookBloc.init().then((value) {
      if (context.deviceType() == ScreenType.mobile) {
        Navigator.of(context).pushNamed(Routes.bookListScreen);
      } else {
        Navigator.of(context).pushNamed(Routes.bookListTabletScreen);
      }
    });
  }

  void goToSynchronizePage() {
    Navigator.of(context).pushNamed(Routes.synchronizeScreen);
  }

  void goToTermsAndConditions() {
    Navigator.of(context).pushNamed(Routes.webViewScreen, arguments: {
      'url': 'https://roboestore.com/PrivacyPolicy.html',
      'title': 'Privacy Policy'
    });
  }

  goToMySchedulePage() async {
    if (!(SessionManager.instance.selectedProduct.isOnline ?? true)) {
      showLoader(context);
      await scheduleBloc.initData().then((value) {
        hideLoader(context);
        if (value) {
          Navigator.pop(context);
          Navigator.of(context).pushNamed(Routes.myScheduleScreen);
        }
      });
    } else {
      List<String> str = [
        "images/groups_concept_small.png@Study Groups@Your subscription provides read only access to Study Groups." +
            "Upgrade to Premium version to get complete access.",
        "images/performance_concept_small.png@Performance Reports@It provides detailed Topic/Chapter/Subject wise performance along with rankings.  ",
        "images/schedule_concept_small.png@Time Table@It provides Day & Subject wise study schedule prepared by experienced teachers",
        "images/test_concept_small.png@Various Tests@These short tests evaluates your preparedness on each topic/subject and " +
            "provides detailed insights."
      ];

      Navigator.of(context).pushNamed(Routes.showPremiumFeatureScreen,
          arguments: {"pageViewValue": str, "position": 2});
    }
  }

  void handleSynchronize() async {
    if (SessionManager.instance.selectedProduct.productCode?.isNotEmpty ==
        true) {
      if (isConnectionAvailable == true) {
        showLoader(context);
        await homeBloc.handleSyncDrawer().then((value) {
          if (value) {
            hideLoader(context);
          }
        });
      } else if (SessionManager.instance.selectedProduct.isOnline == true) {
        goToSynchronizePage();
      } else {
        AppMessage.errorMessage("Internet connection unavailable.");
      }
    }
  }

  Future<void> handleTestContainer(HomeState state) async {
    var isPortrait = MediaQuery.of(context).orientation == Orientation.portrait;

    if (state.isSubscriptionExpired) {
      popupSubscriptionExpired();
    } else {
      if (connectivityResult == ConnectivityResult.none) {
        await goToDynamicTestListPage(state);
      } else {
        showLoader(context);
        await homeBloc.onSignInRequest().then((value) async {
          if (value) {
            pref.testType = SwitchTest.DYNAMICTEST.getString;

            if (pref.isTestNative == true) {
              await goToDynamicTestListPage(state);
            } else {
              if (isPortrait) {
                await goToDynamicTestListPage(state);
              } else {
                await hideLoader(context);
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
                Navigator.pop(context);
                await goToStorePage(storeUrl);
              }
            }
          }
        });
      }
    }
  }

  Future<void> goToDynamicTestListPage(HomeState state) async {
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

      await testBloc
          .getDynamicTestTile(
              userCode: userCode,
              productCode: productCode,
              type: type,
              date: date)
          .then((value) async {
        await hideLoader(context);
        if (context.deviceType() == ScreenType.mobile) {
          Navigator.pop(context);
          await Navigator.of(widget.mContext)
              .pushNamed(Routes.dynamicTestListScreen);
        } else {
          Navigator.pop(context);
          await Navigator.of(widget.mContext)
              .pushNamed(Routes.dynamicTestListTabletScreen);
        }
      });
    } else {
      await testBloc.getDynamicSubjectListFromDB();
      await hideLoader(context);
      if (context.deviceType() == ScreenType.mobile) {
        Navigator.pop(context);
        await Navigator.of(widget.mContext)
            .pushNamed(Routes.dynamicTestListScreen);
      } else {
        Navigator.pop(context);
        await Navigator.of(widget.mContext)
            .pushNamed(Routes.dynamicTestListTabletScreen);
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

  Future<void> goToStorePage(String? url) async {
    AppLogger.log("url :${url}");
    await Navigator.of(context)
        .pushNamed(Routes.appStoreScreen, arguments: {'url': url});
  }
}
