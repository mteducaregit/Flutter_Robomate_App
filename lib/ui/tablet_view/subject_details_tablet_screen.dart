import 'package:flutter_intro/flutter_intro.dart';
import 'package:robomate/ui/subject_details/community_screen.dart';
import 'package:robomate/ui/subject_details/revision_screen.dart';
import 'package:robomate/ui/subject_details/save_lecture_screen.dart';
import 'package:robomate/ui/tablet_view/test_tablet_screen.dart';
import 'package:robomate/ui/widgets/tab_item.dart';
import 'package:collection/collection.dart';
import 'package:robomate/ui/subject_details/test_screen.dart';
import 'package:sprintf/sprintf.dart';

import '../../bloc/subject_details/course_bloc.dart';
import '../../bloc/subject_details/subject_detail_bloc.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/models/product_model.dart';
import '../../routes/routes.dart';
import 'package:mtcomman/utils/session_manager.dart';
import '../subject_details/course_screen.dart';
import '../widgets/gamification_view.dart';
import 'course_tablet_screen.dart';

class SubjectDetailTabletScreen extends BasePage {
  const SubjectDetailTabletScreen({super.key});

  @override
  State<SubjectDetailTabletScreen> createState() =>
      _SubjectDetailTabletScreenState();
}

class _SubjectDetailTabletScreenState
    extends BaseState<SubjectDetailTabletScreen> {
  int _selectedIndex = 0;
  SubjectDetailsBloc bloc = SubjectDetailsBloc();
  CourseBloc _bloc = CourseBloc();

  final _selectedItemColor = Colors.white;
  final _unselectedItemColor = Colors.grey.shade400;
  final _selectedBgColor = HexColor.fromHex("#F9A21A");
  final _unselectedBgColor = Colors.white;

  static final List<Widget> _widgetOptions = <Widget>[
    const CourseTabletScreen(),
    const TestTabletScreen(),
    const RevisionListScreen(),
    //  const SavedLectureScreen(),
    const CommunityScreen()
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  final List<MyTabItem> _items = [
    MyTabItem('Course', 'Ć'),
    MyTabItem('Test', 'A'),
    MyTabItem('Revision List', 'ż'),
    //  MyTabItem('Saved Lecture', 'Ơ'),
    MyTabItem('Community', 'ġ'),
  ];

  getAppBarTabs(List<MyTabItem> tabs) {
    return tabs
        .mapIndexed(
          (index, item) => _buildIcon(item.icon, item.title, index),
        )
        .toList();
  }

  Color _getBgColor(int index) =>
      _selectedIndex == index ? _selectedBgColor : _unselectedBgColor;

  Color _getItemColor(int index) =>
      _selectedIndex == index ? _selectedItemColor : _unselectedItemColor;

  Widget _buildIcon(String iconData, String text, int index) => Container(
        width: double.infinity,
        height: 50,
        color: _getBgColor(index),
        child: InkWell(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(iconData,
                  style: TextStyle(
                      fontFamily: 'Robo',
                      fontSize: 18,
                      color: _getItemColor(index))),
              Text(text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: PoppinsTextStyle.medium(color: _getItemColor(index))
                      .size12()),
            ],
          ),
          onTap: () => _onItemTapped(index),
        ),
      );
  @override
  void initState() {
    bloc.getChapterList();

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar(context),
      body: _widgetOptions.elementAt(_selectedIndex),
      // floatingActionButton: buildBuyNow(context)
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
      title: Row(
        children: [
          /* Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: _items.map((item) {
              return Padding(
                padding: const EdgeInsets.all(8.0),
                child: InkWell(
                  onTap: () {
                    _onItemTapped(_items.indexOf(item));
                  },
                  child: Text(item.title,
                      style: PoppinsTextStyle.medium(
                        color: _items.indexOf(item) == _selectedIndex
                            ? Colors.yellowAccent
                            : Colors.white,
                      ).size12()),
                ),
              );
            }).toList(),
          ),*/
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: _items.asMap().entries.map((entry) {
              var screenWidth = MediaQuery.of(context).size.width;
              var orientation = MediaQuery.of(context).orientation;
              bool isTablet = screenWidth >= 700;
              double textSize =
                  isTablet && orientation == Orientation.portrait ? 15.5 : 24;

              int index = entry.key;
              var item = entry.value;
              var texts = [
                _bloc.course,
                _bloc.test,
                _bloc.revisionList,
                _bloc.savedLectures,
                _bloc.communityPage,
              ];

              var introText =
                  index < texts.length ? texts[index] : 'Default Text';

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: IntroStepBuilder(
                  order: index + 2,
                  overlayBuilder: (params) {
                    return buildHelperOverlay(params, introText);
                  },
                  builder: (context, key) => InkWell(
                    key: key,
                    onTap: () {
                      _onItemTapped(index);
                    },
                    child: Text(
                      item.title,
                      style: TextStyle(
                        fontFamily: "OpenSans",
                        color: index == _selectedIndex
                            ? Colors.yellowAccent
                            : Colors.white,
                      ).copyWith(fontSize: textSize),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          /* Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: _items.map((item) {
              var screenWidth = MediaQuery.of(context).size.width;
              var orientation = MediaQuery.of(context).orientation;
              bool isTablet = screenWidth >= 700;
              double textSize =
                  isTablet && orientation == Orientation.portrait ? 15.5 : 24;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: InkWell(
                  onTap: () {
                    _onItemTapped(_items.indexOf(item));
                  },
                  child: Text(
                    item.title,
                    style: TextStyle(
                      fontFamily: "OpenSans",
                      color: _items.indexOf(item) == _selectedIndex
                          ? Colors.yellowAccent
                          : Colors.white,
                    ).copyWith(fontSize: textSize),
                    /* PoppinsTextStyle.medium(
                      color: _items.indexOf(item) == _selectedIndex
                          ? Colors.yellowAccent
                          : Colors.white,
                    ).copyWith(fontSize: textSize),*/
                  ),
                ),
              );
            }).toList(),
          ),*/
          Spacer(),
          MaterialButton(
            onPressed: () {
              handleTestomania();
            },
            color: Colors.green,
            child: Text(
              "Testmonia",
              style:
                  const PoppinsTextStyle.medium(color: Colors.white).size14(),
            ),
          )
        ],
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
            onTap: () {
              handleGamification();
            },
            child: Image.asset(
              "assets/images/coinbag.png",
              height: 35,
              width: 35,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: InkWell(
            onTap: () {
              Intro.of(context).start(reset: true);
            },
            child: const Text("ũ",
                style: TextStyle(
                    fontFamily: 'Robo', fontSize: 25, color: Colors.white)),
          ),
        ),
        IntroStepBuilder(
            order: 1,
            overlayBuilder: (params) {
              return buildHelperOverlay(params, _bloc.sync);
            },
            builder: (context, key) => Padding(
                  key: key,
                  padding: const EdgeInsets.all(8.0),
                  child: InkWell(
                    onTap: () {},
                    child: const Text("S",
                        style: TextStyle(
                            fontFamily: 'Robo',
                            fontSize: 25,
                            color: Colors.white)),
                  ),
                )),
      ],
    );
  }

  /* Widget buildBuyNow(BuildContext context) {
    return Container(
      height: 90.0,
      width: 90.0,
      color: Colors.transparent,
      child: FloatingActionButton(
        onPressed: () => buyNowTapHandle(context),
        backgroundColor: redDarkColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
        child: Center(
          child: Text(
            "Buy Now",
            textAlign: TextAlign.center,
            style: const PoppinsTextStyle.medium(color: Colors.white).size14(),
          ),
        ),
      ),
    );
  }*/

  handleTestomania() {
    bloc.onSignInRequest().then((value) {
      if (value) {
        String dynamicTestUrl = sprintf(
            SessionManager.instance.appConfigurationModel?.dynamicTestUrl ??
                "http://roboassess.robomateplus.com/DynamicTest.aspx?Token=%1\$s&amp;CO=%2\$s&amp;PD=%3\$s&amp;AppId=%4\$s",
            [
              pref.token,
              SessionManager.instance.userModel.userCode,
              SessionManager.instance.selectedProduct.productCode
            ]);

        AppLogger.log("url : ${dynamicTestUrl}");
        Navigator.of(context).pushNamed(Routes.appStoreScreen, arguments: {
          'url': dynamicTestUrl,
        });
      }
    });
  }

  handleGamification() {
    showDialog(
        context: context,
        builder: (context) {
          return const PopScope(
              canPop: true, child: AlertDialog(content: GamificationScreen()));
        }).then((value) {});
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

  Widget buildHelperOverlay(StepWidgetParams params, String sync) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.transparent,
      child: Column(
        children: [
          Text(
            sync,
            style: const PoppinsTextStyle.medium(color: Colors.white).size15(),
          ),
          Padding(
            padding: const EdgeInsets.only(
              top: 16,
            ),
            child: Row(
              children: [
                IntroButton(
                  onPressed: params.onNext,
                  text: 'Next',
                ),
                const SizedBox(width: 4),
                IntroButton(
                  onPressed: params.onFinish,
                  text: 'Finish',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
