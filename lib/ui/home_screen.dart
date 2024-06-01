import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/bloc/schedule_bloc.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/models/banner_model.dart';
import 'package:robomate/models/book_list_model.dart';
import 'package:robomate/routes/routes.dart';
import 'package:robomate/ui/drawer_screen.dart';
import 'package:robomate/ui/widgets/live_status_screen.dart';
import 'package:robomate/ui/widgets/banner_view.dart';
import 'package:robomate/ui/widgets/live_status_screen.dart';
import 'package:robomate/ui/widgets/subject_list_item_container.dart';
import 'package:robomate/ui/workmanager/work_manager_service.dart';
import 'package:robomate/ui/youtube_videos/free_course_screen.dart';
import 'package:robomate/utils/session_manager.dart';
import 'package:sprintf/sprintf.dart';
import 'package:url_launcher/url_launcher.dart';
import '../bloc/bloc_observer.dart';
import '../bloc/home_bloc.dart';
import '../helpers/app_message.dart';
import '../models/product_model.dart';
import '../models/subject_list_model.dart';
import '../utils/enums/sub_scription_type.dart';
import 'widgets/menu_container.dart';

class HomeScreen extends BasePage {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends BaseState<HomeScreen> {
  HomeBloc _bloc = HomeBloc();

  late ScheduleBloc scheduleBloc;

  List<BannerModel> _banners = [];
  bool isDataLoaded = false;

  @override
  void initState() {
    AppLogger.log("initState");
    initBlocObserver()
      ..context = context
      ..addHandlers();

    _bloc = context.read<HomeBloc>();

    scheduleBloc = context.read<ScheduleBloc>();

    fetchData();
    productDownload();
    checkDatabaseVersion();
    _bloc.getServiceData();
    _bloc.callSyncSettingService();
    _bloc.getContentRatingAndTestRanking(context);
/*    SystemChrome.setPreferredOrientations(
        [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);*/
    super.initState();
  }

  bool lock = false;
  @override
  Widget build(BuildContext context) {
    AppLogger.log("build change");
    return BlocBuilder<HomeBloc, HomeState>(
        bloc: _bloc,
        builder: (context, state) {
          return Scaffold(
            appBar: appBar(context, state),
            drawer: const AppDrawer(),
            body: isDataLoaded ? homeContainer(state) : Container(),
            floatingActionButton: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                FloatingActionButton(
                  onPressed: () async {
                    _makeCall();
                  },
                  backgroundColor: Colors.green,
                  elevation: 10.0,
                  // Set the elevation
                  mini: false,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30.0),
                  ),
                  // child: const Icon(
                  //   Icons.phone,
                  //   color: Colors.white,
                  // ),
                  child: Image.asset(
                    "assets/icons/ic_tollfree.png",
                    height: 30,
                    width: 30,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                state.qrScannerEnabled
                    ? FloatingActionButton(
                        onPressed: () async {
                          Navigator.of(context)
                              .pushNamed(Routes.qrScannerScreen);
                        },
                        backgroundColor: Colors.green,
                        elevation: 10.0,
                        // Set the elevation
                        mini: false,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30.0),
                        ),
                        child: const Icon(
                          Icons.qr_code_scanner,
                          color: Colors.white,
                        ),
                      )
                    : const SizedBox(
                        height: 0,
                      ),
              ],
            ),
          );
        });
  }

  PreferredSizeWidget appBar(BuildContext context, HomeState state) {
    return AppBar(
      backgroundColor: primaryColor,
      title: GestureDetector(
        onTap: () {
          showDialog(
              context: context,
              builder: (context) {
                return const LiveStatusScreen();
              });
        },
        child: Container(
          margin: const EdgeInsets.all(10),
          child: Stack(
            children: [
              Image.asset(
                'assets/icons/ic_logo.webp',
              ),
              Positioned(
                top: 0,
                right: 15,
                child: Image.asset(
                  "assets/images/gif/live_status.gif",
                  key: UniqueKey(),
                  height: 40,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        Stack(
          children: [
            IconButton(
                onPressed: () {
                  handleSyncActionBar();
                },
                icon: const Icon(
                  Icons.cloud_sync,
                  color: Colors.white,
                )),
            if (state.syncCountIsVisible)
              Positioned(
                top: 0,
                right: 15,
                child: Container(
                  // color: Colors.green,
                  width: 13,
                  height: 13,
                  decoration: BoxDecoration(
                      color: Colors.green,
                      border: Border.all(
                        color: Colors.green,
                      ),
                      borderRadius: BorderRadius.all(Radius.circular(20))),
                  child: Center(
                    child: Text(
                      state.syncCountValue ?? "",
                      style:
                          PoppinsTextStyle.medium(color: Colors.white).size12(),
                    ),
                  ),
                ),
              )
          ],
        ),
      ],
    );
  }

  Widget homeContainer(HomeState state) {
    return SingleChildScrollView(
      child: Column(
        children: [
          buildCourseContainer(state),
          if (SessionManager.instance.selectedProduct.getSubscriptionType() ==
              SubScriptionType.MTCLASSROOM.getStringName)
            buildSchedule(),
          if (_banners.isNotEmpty) BannerView(banners: _banners),
          vSpace(20),
          buildSubjectList(state),
          const MenuContainer(),
          vSpace(20),
          _bloc.state.tblistList.isNotEmpty
              ? const FreeCourseList()
              : const SizedBox(),
          //Space for floating button
          vSpace(60),
        ],
      ),
    );
  }

  Widget buildCourseContainer(HomeState state) {
    final currentCourse = SessionManager.instance.selectedProduct;
    return InkWell(
      onTap: () async {
        final result =
            await Navigator.pushNamed(context, Routes.subscribedCourseScreen);
        AppLogger.log("back navigation :$result");
        if (result != null && result == true) {
          setState(() {
            _bloc.getContentRatingAndTestRanking(context);
            productDownload();
            checkDatabaseVersion();
          });
        }
      },
      child: Container(
        color: lightYellow,
        child: Center(
          child: Row(
            children: [
              Expanded(
                flex: 7,
                child: ListTile(
                    dense: true,
                    leading: Text(
                      "Ɣ",
                      style: TextStyle(
                          fontFamily: 'Robo',
                          fontSize: 22.sp,
                          color: brownColor),
                    ),
                    title: Text(
                      currentCourse?.productName ?? "",
                      style: const PoppinsTextStyle.medium()
                          .size15()
                          .copyWith(color: brownColor),
                    ),
                    subtitle: Text(
                      state.subscriptionRemaining ?? "",
                      style: const PoppinsTextStyle.light()
                          .size14()
                          .copyWith(color: brownColor),
                    )),
              ),
              Expanded(
                  flex: 2,
                  child: state.subscribeButton
                      ? Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: OutlinedButton(
                              onPressed: buyButtonHandled,
                              child: Text(
                                state.subscribeButtonText ?? "N/A",
                                style: const PoppinsTextStyle.light()
                                    .size14()
                                    .copyWith(color: brownColor),
                              )),
                        )
                      : const Spacer())
            ],
          ),
        ),
      ),
    );
  }

  Widget buildSchedule() {
    return Container(
      height: 50,
      width: 100.w,
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: InkWell(
        onTap: () => goToMySchedulePage(),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Schedule",
              style: PoppinsTextStyle.medium(color: Colors.blueAccent).size16(),
            ),
            Text(
              ">",
              style: TextStyle(fontFamily: "Robo"),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildSubjectList(HomeState state) {
    return Container(
      height: 20.h,
      width: 100.w,
      child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: state.subjectList?.length,
          itemBuilder: (context, index) {
            return SubjectListItem(
                subject: state.subjectList?.elementAt(index));
          }),
    );
  }

  fetchData() async {
    showLoader(context);
    await _bloc.initialiseData().then((value) async {
      try {
        List responses = await Future.wait([
          _bloc.loadBannerFromLocal(),
          _bloc.getYoutubeTblstList(),
          _bloc.getProductBanner(
              SessionManager.instance.selectedProduct.productCode),
          _bloc.getAllLMSCourseList(),
          _bloc.getChapterActivation(),
        ]);
        _banners = responses[0].banner ?? [];
        if (responses[2].banner != null && responses[2]!.banner!.isNotEmpty) {
          _banners = responses[2].banner ?? [];
        } else {
          _bloc.loadBannerFromLocal();
        }
        setState(() {
          isDataLoaded = true;
        });
        if (mounted) hideLoader(context);
      } catch (e) {
        if (mounted) hideLoader(context);
        AppLogger.log(e.toString());
      }
    });

    // await _bloc.loadBannerFromLocal().then((value) {
    //   _banners = value.banner ?? [];
    // });
    // await _bloc.getYoutubeTblstList();
    // await _bloc
    //     .getProductBanner(SessionManager.instance.selectedProduct.productCode)
    //     .then((value) {
    //   if (value?.banner != null && value!.banner!.isNotEmpty) {
    //     _banners = value.banner ?? [];
    //   } else {
    //     _bloc.loadBannerFromLocal();
    //   }
    // });
    // await _bloc.getAllLMSCourseList();
  }

  productDownload() {
    /*_bloc.checkProductDBExist().then((value) {
      if (value) {
        _bloc.getCoursePath();
      } else {*/
    _bloc.getSubjectList(
        SessionManager.instance.selectedProduct.productCode ?? "");
    // }
    //  });
  }

  void _makeCall() async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: "1800 2100 009",
    );

    try {
      if (await canLaunchUrl(launchUri)) {
        await launchUrl(launchUri);
      }
    } catch (e) {
      AppLogger.log(e.toString());
    }
  }

  void buyButtonHandled() {
    if (_bloc.state.subscribeButtonText?.contains("BUY") ?? true) {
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
    AppLogger.log("checkAndOpenStorePage url  : $url");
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
    AppLogger.log("renew url  : $url");
  }

  void goToStorePage(String? url) {
    Navigator.of(context)
        .pushNamed(Routes.appStoreScreen, arguments: {'url': url});
  }

  void checkDatabaseVersion() {}

  goToMySchedulePage() async {
    if (!(SessionManager.instance.selectedProduct.isOnline ?? true)) {
      showLoader(context);
      await scheduleBloc.initData().then((value) {
        hideLoader(context);
        if (value) {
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

  void handleSyncActionBar() {
    if (isConnectionAvailable) {
      showLoader(context);
      _bloc.handleSyncActionBar().then((value) {
        hideLoader(context);
        if (value) {
          goToSynchronizePage();
        }
      });
    } else {
      AppMessage.errorMessage("Internet connection unavailable.");
    }
  }

  void goToSynchronizePage() {
    Navigator.of(context).pushNamed(Routes.synchronizeScreen);
  }
}
