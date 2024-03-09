import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/models/chapter_activation_model.dart';
import 'package:sprintf/sprintf.dart';

import '../../bloc/subject_details/test_list_bloc.dart';
import '../../helpers/app_common.dart';
import '../../models/product_model.dart';
import '../../routes/routes.dart';
import '../../utils/enums/sub_scription_type.dart';
import '../../utils/session_manager.dart';
import '../widgets/test_item_container.dart';

class TestChapterListScreen extends BasePage {
  const TestChapterListScreen({super.key});

  @override
  State<TestChapterListScreen> createState() => _TestChapterListScreenState();
}

class _TestChapterListScreenState extends BaseState<TestChapterListScreen>
    with SingleTickerProviderStateMixin {
  late TestListBloc bloc;
  final List<Tab> _tabs = [];
  TabController? _tabController;
  List<bool>? _listModule = [];
  @override
  void initState() {
    super.initState();
    bloc = context.read<TestListBloc>();

    _listModule = bloc.state.testTabList;
    AppLogger.log(" initState  ${_listModule}");
    if ((SessionManager.instance.selectedProduct.getSubscriptionType() ==
            SubScriptionType.PRIMIUM.getStringName) ||
        (SessionManager.instance.selectedProduct.getSubscriptionType() ==
            SubScriptionType.PRIMIUMPLUS.getStringName)) {
      if (_listModule?.elementAt(0) == true) {
        _tabs.add(Tab(
            child: Text("Module Test",
                style: const PoppinsTextStyle.medium().size14())));
      }
      if (_listModule?.elementAt(2) == true) {
        _tabs.add(Tab(
            child: Text("Chapter Test",
                style: PoppinsTextStyle.medium().size14())));
      }
    } else {
      if (_listModule?.elementAt(0) == true) {
        _tabs.add(Tab(
            child: Text("Module Test",
                style: PoppinsTextStyle.medium().size14())));
      }
      if (_listModule?.elementAt(0) == true) {
        _tabs.add(Tab(
            child: Text(
          "Lecture Test",
          style: PoppinsTextStyle.medium().size14(),
        )));
      }
      if (_listModule?.elementAt(2) == true) {
        _tabs.add(Tab(
            child: Text("Chapter Test",
                style: PoppinsTextStyle.medium().size14())));
      }
    }

    _tabController =
        TabController(length: _tabs.length, vsync: this, initialIndex: 0);
    _tabController?.addListener(handleTabSelection);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar(context),
      body: BlocBuilder<TestListBloc, TestListState>(
          bloc: bloc,
          builder: (context, state) {
            return TabBarView(
                controller: _tabController,
                children: _tabs.map((tab) {
                  return ListView.builder(
                      itemCount: state.testList?.length,
                      itemBuilder: (context, index) {
                        return TestItemContainer(
                            lectureTest: state.testList?.elementAt(index));
                      });
                }).toList());
          }),
      floatingActionButton: buildBuyNow(context),
    );
  }

  AppBar buildAppBar(BuildContext context) {
    return AppBar(
      shadowColor: HexColor.fromHex(
          SessionManager.instance.selectedSubject?.subjectColor ?? ""),
      elevation: 0,
      flexibleSpace: Image.asset(
        "assets/images/subject_bg.png",
        fit: BoxFit.cover,
      ),
      backgroundColor: HexColor.fromHex(
          SessionManager.instance.selectedSubject?.subjectColor ?? ""),
      bottom: _tabBarView(),
      title: Text(
        "Test",
        style: const PoppinsTextStyle.medium(color: Colors.white).size16(),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
        onPressed: () {
          Navigator.pop(context);
        },
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: InkWell(
            onTap: () {},
            child: const Text("S",
                style: TextStyle(
                    fontFamily: 'Robo', fontSize: 25, color: Colors.white)),
          ),
        )
      ],
    );
  }

  PreferredSizeWidget _tabBarView() {
    return TabBar(
      unselectedLabelStyle: const PoppinsTextStyle.regular()
          .size17()
          .copyWith(color: Colors.white),
      labelStyle: const PoppinsTextStyle.regular()
          .size17()
          .copyWith(color: Colors.yellowAccent),
      padding: const EdgeInsets.all(0),
      labelPadding: const EdgeInsets.symmetric(horizontal: 10.0),
      isScrollable: true,
      indicatorColor: Colors.yellowAccent,
      tabs: _tabs,
      controller: _tabController,
      dividerColor: Colors.transparent,
      indicatorSize: TabBarIndicatorSize.tab,
      indicatorWeight: 5,
    );
  }

  Widget buildBuyNow(BuildContext context) {
    return Container(
        height: 60.0,
        width: 60.0,
        color: Colors.transparent,
        child: FloatingActionButton(
            onPressed: () => buyNowTapHandle(context),
            backgroundColor: redDarkColor,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
            child: Text(
              "BuyNow",
              style:
                  const PoppinsTextStyle.medium(color: Colors.white).size14(),
            )));
  }

  buyNowTapHandle(BuildContext context) {
    if (pref.subscribeButtonText?.trim().equalsIgnoreCase("BUY") ?? true) {
      checkAndOpenStorePage(context, SessionManager.instance.selectedProduct);
    } else {
      renew(context, SessionManager.instance.selectedProduct);
    }
  }

  checkAndOpenStorePage(BuildContext context, ProductModel? selectedProduct) {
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
    AppLogger.log("checkAndOpenStorePage url  : $url");
  }

  renew(BuildContext context, ProductModel? selectedProduct) {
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
    goToStorePage(context, url);
    AppLogger.log("renew url  : $url");
  }

  void goToStorePage(BuildContext context, String? url) {
    Navigator.of(context)
        .pushNamed(Routes.appStoreScreen, arguments: {'url': url});
  }

  void handleTabSelection() {}
}
