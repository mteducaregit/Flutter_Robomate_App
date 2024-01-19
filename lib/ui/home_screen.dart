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

class HomeScreen extends BasePage {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends BaseState<HomeScreen> {
  HomeBloc _bloc = HomeBloc();
  List<BannerModel> _banners = [];

  @override
  void initState() {
    _bloc = context.read<HomeBloc>()..initialiseData();
    fetchData();
    SystemChrome.setPreferredOrientations(
        [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
    super.initState();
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
    fetchData();
    return Scaffold(
      appBar: appBar(),
      drawer: const AppDrawer(),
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
      body: BlocBuilder<HomeBloc, HomeState>(
        bloc: _bloc,
        builder: (context, state) {
          AppLogger.log("home BlocBuilder");
          return homeContainer();
        },
      ),
    );
  }

  PreferredSizeWidget appBar() {
    return AppBar(
      backgroundColor: primaryColor,
      title: Container(
        margin: const EdgeInsets.all(10),
        child: Image.asset(
          'assets/icons/ic_logo.webp',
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
    return Column(
      children: [
        if (_banners.isNotEmpty) BannerView(banners: _banners),
        vSpace(10),
        _bloc.state.tblistList.isNotEmpty ? FreeCourseList() : const SizedBox(),
      ],
    );
  }
}
