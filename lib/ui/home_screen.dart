import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/models/banner_model.dart';
import 'package:robomate/routes/routes.dart';
import 'package:robomate/ui/drawer_screen.dart';
import 'package:robomate/ui/widgets/live_status_screen.dart';
import 'package:robomate/ui/widgets/banner_view.dart';
import 'package:robomate/ui/youtube_videos/free_course_screen.dart';
import 'package:robomate/utils/session_manager.dart';
import 'package:url_launcher/url_launcher.dart';
import '../bloc/bloc_observer.dart';
import '../bloc/home_bloc.dart';
import 'widgets/menu_container.dart';

class HomeScreen extends BasePage {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends BaseState<HomeScreen> {
  HomeBloc _bloc = HomeBloc();
  List<BannerModel> _banners = [];
  bool isDataLoaded = false;

  @override
  void initState() {
    initBlocObserver()
      ..context = context
      ..addHandlers();

    _bloc = context.read<HomeBloc>();
    fetchData();
    SystemChrome.setPreferredOrientations(
        [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
        bloc: _bloc,
        builder: (context, state) {
          return Scaffold(
            appBar: appBar(context, state),
            drawer: const AppDrawer(),
            body: isDataLoaded ? homeContainer() : Container(),
            floatingActionButton: FloatingActionButton(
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
              child: Image.asset(
                "assets/icons/ic_tollfree.png",
                height: 30,
                width: 30,
                fit: BoxFit.contain,
              ),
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
        IconButton(
          icon: const Icon(
            Icons.cloud_sync,
            color: Colors.white,
          ),
          onPressed: () {},
        ),
      ],
    );
  }

  Widget homeContainer() {
    return SingleChildScrollView(
      child: Column(
        children: [
          buildCourseContainer(),
          if (_banners.isNotEmpty) BannerView(banners: _banners),
          vSpace(20),
          const MenuContainer(),
          vSpace(20),
          _bloc.state.tblistList.isNotEmpty
              ? FreeCourseList()
              : const SizedBox(),
          //Space for floating button
          vSpace(60),
        ],
      ),
    );
  }

  Widget buildCourseContainer() {
    final currentCourse = SessionManager.instance.selectedProduct;
    return InkWell(
      onTap: () async {
        final result =
            await Navigator.pushNamed(context, Routes.subscribedCourseScreen);
        if (result != null && result == true) {
          setState(() {});
        }
      },
      child: Container(
        color: lightYellow,
        child: Center(
          child: ListTile(
            dense: true,
            leading: Text(
              "Ɣ",
              style: TextStyle(
                  fontFamily: 'Robo', fontSize: 22.sp, color: brownColor),
            ),
            title: Text(
              currentCourse.productName ?? "",
              style: const PoppinsTextStyle.medium()
                  .size15()
                  .copyWith(color: brownColor),
            ),
            subtitle: Text(
              currentCourse.getSubscriptionType(),
              style: const PoppinsTextStyle.light()
                  .size14()
                  .copyWith(color: brownColor),
            ),
          ),
        ),
      ),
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
          //   _bloc.getProductDetils(),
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
}
