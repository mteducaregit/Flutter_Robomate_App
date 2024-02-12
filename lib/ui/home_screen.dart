import 'dart:async';
import 'package:animate_do/animate_do.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/models/banner_model.dart';
import 'package:robomate/routes/routes.dart';
import 'package:robomate/ui/drawer_screen.dart';
import 'package:robomate/ui/widgets/banner_view.dart';
import 'package:robomate/ui/youtube_videos/free_course_screen.dart';
import 'package:robomate/utils/session_manager.dart';
import 'package:url_launcher/url_launcher.dart';
import '../bloc/home_bloc.dart';
import '../models/live_stats_model.dart';
import 'widgets/menu_Container.dart';

class HomeScreen extends BasePage {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends BaseState<HomeScreen> {
  HomeBloc _bloc = HomeBloc();
  List<BannerModel> _banners = [];
  late Timer _timer;

  @override
  void initState() {
    _bloc = context.read<HomeBloc>()..initialiseData();
    fetchData();
    SystemChrome.setPreferredOrientations(
        [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _bloc.liveStatsBlinkChange();
    });
    super.initState();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  fetchData() async {
    await _bloc.loadBannerFromLocal().then((value) {
      _banners = value.banner ?? [];
    });
    await _bloc.getYoutubeTblstList();
    await _bloc
        .getProductBanner(SessionManager.instance.selectedProduct.productCode)
        .then((value) {
      if (value?.banner != null && value!.banner!.isNotEmpty) {
        _banners = value.banner ?? [];
      } else {
        _bloc.loadBannerFromLocal();
      }
    });
    await _bloc.getAllLMSCourseList();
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

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
        bloc: _bloc,
        builder: (context, state) {
          return Scaffold(
            appBar: appBar(context, state),
            drawer: const AppDrawer(),
            body: homeContainer(),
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
                FloatingActionButton(
                  onPressed: () async {
                    Navigator.of(context).pushNamed(Routes.qrScannerScreen);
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
          showLiveStatsDialog(context: context);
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
                  _bloc.liveStateBlink[state.liveStatusBlinkCurrentIndex],
                  height: 40,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(
            Icons.cloud_sync,
            color: Colors.white,
          ),
          onPressed: () {
            Navigator.pushNamed(context, Routes.subscribedCourseScreen);
          },
        ),
      ],
    );
  }

  Widget homeContainer() {
    return ListView(
      shrinkWrap: true,
      children: [
        if (_banners.isNotEmpty) BannerView(banners: _banners),
        vSpace(20),
        const MenuContainer(),
        vSpace(20),
        _bloc.state.tblistList.isNotEmpty ? FreeCourseList() : const SizedBox(),
      ],
    );
  }

  void showLiveStatsDialog({required BuildContext context}) {
    late Timer? liveStatsTimer;

    List<Widget> positionlogo = [];
    bool isRadorCompleted = false;
    cancelTimer() {
      liveStatsTimer?.cancel();
      liveStatsTimer = null;
    }

    Future.delayed(const Duration(seconds: 6), () async {
      await _bloc.getLiveStats();
      isRadorCompleted = true;
    });

    liveStatsTimer = Timer.periodic(const Duration(milliseconds: 200), (timer) {
      _bloc.radorImageChange();
      if (isRadorCompleted) {
        AppLogger.log("cancelTimer: true");
        cancelTimer();
      }
    });

    Future.delayed(const Duration(seconds: 2), () {
      positionlogo.add(const Positioned(
        child: Center(
          child: Text(
            "Ů",
            style: TextStyle(fontFamily: 'Robo', fontSize: 40),
          ),
        ),
      ));
    });
    Future.delayed(const Duration(seconds: 3), () {
      positionlogo.add(const Positioned(
        top: 0,
        bottom: 0,
        child: Center(
          child: Text(
            "j",
            style: TextStyle(fontFamily: 'Robo', fontSize: 40),
          ),
        ),
      ));
    });
    Future.delayed(const Duration(seconds: 5), () {
      positionlogo.add(const Positioned(
        top: 50,
        bottom: 0,
        right: 30,
        child: Center(
          child: Text(
            "A",
            style: TextStyle(fontFamily: 'Robo', fontSize: 40),
          ),
        ),
      ));
    });

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return BlocBuilder<HomeBloc, HomeState>(
            bloc: _bloc,
            builder: (context, state) {
              return AlertDialog(
                  backgroundColor: Colors.transparent,
                  surfaceTintColor: Colors.transparent,
                  insetPadding: EdgeInsets.only(bottom: 20.h),
                  content: Container(
                    decoration: const BoxDecoration(
                      borderRadius: BorderRadius.all(Radius.circular(25)),
                      image: DecorationImage(
                        image: AssetImage("assets/images/live_status_bg.png"),
                        fit: BoxFit.cover,
                      ),
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        vSpace(2.h),
                        Text(
                          "Live Status",
                          style:
                              const PoppinsTextStyle.bold(color: Colors.green)
                                  .size20(),
                        ),
                        vSpace(2.h),
                        isRadorCompleted
                            ? liveStatsData()
                            : buildRadorWidget(state, positionlogo)
                      ],
                    ),
                  ));
            });
      },
    );
  }

  Stack buildRadorWidget(HomeState state, List<Widget> positionlogo) {
    return Stack(
      children: [
        Image.asset(_bloc.rador[state.radorCurrentIndex]),
        ...positionlogo
      ],
    );
  }

  Widget liveStatsData() {
    final statDataList = _bloc.liveStatsData?.statData;
    if (statDataList == null || statDataList.isEmpty) {
      return Center(
        child: Text(
          "Error in Connection, Please try later .",
          style: PoppinsTextStyle.light().size14(),
        ),
      );
    } else {
      return Expanded(
        child: SizedBox(
          height: 80.h,
          width: 100.w,
          child: ListView.separated(
            itemCount: statDataList.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              return liveStatsDataItem(statDataList.elementAt(index), index);
            },
            separatorBuilder: (BuildContext context, int index) {
              return const Divider(
                thickness: 1.5,
                color: Colors.black54,
              );
            },
          ),
        ),
      );
    }
  }

  Widget liveStatsDataItem(StatData? statData, int index) {
    return Container(
      padding: const EdgeInsets.all(10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (index == 0)
            const Expanded(
              flex: 1,
              child: Text(
                "Ů",
                style: TextStyle(
                  fontFamily: 'Robo',
                  fontSize: 30,
                ),
              ),
            )
          else if (index == 1)
            const Expanded(
              flex: 1,
              child: Text(
                "j",
                style: TextStyle(
                  fontFamily: 'Robo',
                  fontSize: 30,
                ),
              ),
            )
          else
            const Expanded(
              flex: 1,
              child: Text(
                "A",
                style: TextStyle(
                  fontFamily: 'Robo',
                  fontSize: 30,
                ),
              ),
            ),
          Expanded(
            flex: 4,
            child: Column(
              children: [
                FadeInUp(
                  duration: const Duration(milliseconds: 1000),
                  child: Text(
                    statData?.header.toString() ?? "",
                    style: const PoppinsTextStyle.medium().size18(),
                  ),
                ),
                vSpace(2.h),
                IntrinsicHeight(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      buildLast1HourValues(statData),
                      const VerticalDivider(
                        color: Colors.black54,
                        thickness: 1,
                      ),
                      buildLast24HourValues(statData)
                    ],
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Column buildLast1HourValues(StatData? statData) {
    return Column(
      children: [
        FadeInUp(
          duration: const Duration(milliseconds: 1000),
          child: Text(
            statData!.items!.first.parameter.toString(),
            style: const PoppinsTextStyle.medium().size14(),
          ),
        ),
        vSpace(1.h),
        FadeInUp(
          duration: const Duration(milliseconds: 1000),
          child: TweenAnimationBuilder(
            duration: const Duration(milliseconds: 2000),
            tween: Tween(
                begin: 0.0,
                end: statData.items!.firstOrNull?.count?.toDouble()),
            builder: (context, double value, child) {
              return Text(
                value.toInt().toString(),
                style: const PoppinsTextStyle.medium().size16(),
              );
            },
          ),
        ),
      ],
    );
  }

  Column buildLast24HourValues(StatData? statData) {
    return Column(
      children: [
        FadeInUp(
          duration: const Duration(milliseconds: 1000),
          child: Text(
            statData!.items!.last.parameter.toString(),
            style: const PoppinsTextStyle.medium().size14(),
          ),
        ),
        vSpace(1.h),
        FadeInUp(
          duration: const Duration(milliseconds: 1000),
          child: TweenAnimationBuilder(
            duration: const Duration(milliseconds: 2000),
            tween: Tween(
                begin: 0.0, end: statData.items!.lastOrNull?.count?.toDouble()),
            builder: (context, double value, child) {
              return Text(
                value.toInt().toString(),
                style: const PoppinsTextStyle.medium().size16(),
              );
            },
          ),
        ),
      ],
    );
  }
}
