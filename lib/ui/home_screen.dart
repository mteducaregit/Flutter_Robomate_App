import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/ui/drawer_screen.dart';
import 'package:robomate/ui/widgets/banner_view.dart';
import 'package:robomate/ui/youtube_videos/free_course_screen.dart';
import 'package:robomate/utils/session_manager.dart';

import '../bloc/home_bloc.dart';

class HomeScreen extends BasePage {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends BaseState<HomeScreen> {
  HomeBloc bloc = HomeBloc();
  final List<String> banners = [
    "assets/images/ic_banner_1.jpeg",
    "assets/images/ic_banner_2.jpeg",
    "assets/images/ic_banner_3.jpeg",
  ];

  @override
  void initState() {
    bloc = context.read<HomeBloc>();
    fetchData();
    SystemChrome.setPreferredOrientations(
        [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
    super.initState();
  }

  fetchData() async {
    await bloc.getYoutubeTblstList();
    await bloc.getProductBanner(SessionManager.instance.selectedProduct.productCode);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar(),
      drawer: const AppDrawer(),
      body: BlocBuilder<HomeBloc, HomeState>(
        bloc: bloc,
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
          onPressed: () {},
        ),
      ],
    );
  }

  Widget homeContainer() {
    return Column(
      children: [
        BannerView(banners: banners),
        vSpace(20),
        bloc.state.tblistList.isNotEmpty
            ? FreeCourseList()
            : const SizedBox(),
      ],
    );
  }
}
