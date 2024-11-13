import 'package:flutter_intro/flutter_intro.dart';
import 'package:robomate/bloc/home_bloc.dart';
import 'package:robomate/ui/subject_details/community_screen.dart';
import 'package:robomate/ui/subject_details/revision_screen.dart';
import 'package:robomate/ui/subject_details/save_lecture_screen.dart';
import 'package:robomate/ui/widgets/tab_item.dart';
import 'package:collection/collection.dart';
import 'package:robomate/ui/subject_details/test_screen.dart';
import 'package:sprintf/sprintf.dart';

import '../../bloc/subject_details/course_bloc.dart';
import '../../bloc/subject_details/subject_detail_bloc.dart';
import '../../helpers/app_common.dart';
import '../../helpers/app_message.dart';
import '../../klt/features/questions/questions_screen.dart';
import '../../models/product_model.dart';
import '../../routes/routes.dart';
import '../../utils/session_manager.dart';
import '../../utils/utils.dart';
import 'course_screen.dart';

class SubjectDetailScreen extends BasePage {
  String? result;
  SubjectDetailScreen({super.key, this.result});

  @override
  State<SubjectDetailScreen> createState() => _SubjectDetailScreenState();
}

class IntroManager {
  static final IntroManager _instance = IntroManager._internal();

  factory IntroManager() => _instance;

  IntroManager._internal();

  bool _isIntroShown = false;

  void startIntro(BuildContext context) {
    Intro.of(context).start();
  }

  void startIntroGlobal(BuildContext context) {
    if (!_isIntroShown) {
      startIntro(context);
      _isIntroShown = true;
    }
  }
}

class _SubjectDetailScreenState extends BaseState<SubjectDetailScreen> {
  int _selectedIndex = 0;
  SubjectDetailsBloc bloc = SubjectDetailsBloc();
  CourseBloc _bloc = CourseBloc();

  HomeBloc homeBloc = HomeBloc();
  final _selectedItemColor = Colors.white;
  final _unselectedItemColor = Colors.grey.shade400;
  final _selectedBgColor = HexColor.fromHex("#F9A21A");
  final _unselectedBgColor = Colors.white;
  String? chapterCode;

  static final List<Widget> _widgetOptions = <Widget>[
  Intro(maskClosable: true, child: const CourseScreen()),
    const TestScreen(),
    const RevisionListScreen(),
    // const SavedLectureScreen(),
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
    // MyTabItem('Saved Lecture', 'Ơ'),
    MyTabItem('Community', 'ġ'),
  ];

  List<BottomNavigationBarItem> getBottomTabs(List<MyTabItem> tabs) {
    return tabs
        .mapIndexed(
          (index, item) => BottomNavigationBarItem(
          icon: _buildIcon(item.icon, item.title, index), label: ''),
    )
        .toList();
  }


String getHelpText(int index)
{
   switch(index){
     case 1:{
       return  Utils.courseHelpText;
     }
     case 2:{
       return  Utils.testHelpText;
     }
     case 3:{
       return  Utils.revisionHelpText;
     }
     case 4:{
       return  Utils.savedHelpText;
     }
     case 5:{
       return  Utils.communityHelpText;
     }
     default : return "";
   }
}

  Color _getBgColor(int index) =>
      _selectedIndex == index ? _selectedBgColor : _unselectedBgColor;

  Color _getItemColor(int index) =>
      _selectedIndex == index ? _selectedItemColor : _unselectedItemColor;

 Widget _buildIcon(String iconData, String text, int index) {
    var texts = [
      _bloc.course,
      _bloc.test,
      _bloc.revisionList,
      _bloc.savedLectures,
      _bloc.communityPage,
    ];
    var introText = index < texts.length ? texts[index] : 'Default Text';

    return IntroStepBuilder(
        order: index + 4,
        overlayBuilder: (params) {
          return buildHelperOverlay(params, introText);
        },
        builder: (context, key) {
          return Container(
            key: key,
            width: double.infinity,
            height: 50,
            color: _getBgColor(index),
            child: InkWell(
              key: key,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    iconData,
                    style: TextStyle(
                      fontFamily: 'Robo',
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: _getItemColor(index),
                    ),
                  ),
                  Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: "OpenSans",
                      fontWeight: FontWeight.bold,
                      color: _getItemColor(index),
                    ).size13(),
                  ),
                ],
              ),
              onTap: () => _onItemTapped(index),
            ),
          );
        });
  }

  @override
  void initState() {
    bloc.getChapterList();
    chapterCode = widget.result.toString();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> _widgetOptions = <Widget>[
      CourseScreen(
        chapterCode: chapterCode.toString(),
      ),
      const TestScreen(),
      const RevisionListScreen(),
      const SavedLectureScreen(),
      const CommunityScreen()
    ];

    return Scaffold(
      //  appBar: buildAppBar(context),
      body: _widgetOptions.elementAt(_selectedIndex),
      bottomNavigationBar: buildBottomNavigationBar(),
      //floatingActionButton: buildBuyNow(context)
    );
  }

  AppBar buildAppBar(BuildContext context) {
    return AppBar(
      shadowColor: darkPinkColor,
      elevation: 0,
      backgroundColor: darkPinkColor,
      title: Text(
        "Course",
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
          customBorder:CircleBorder(),
            onTap: () async{
              Intro.of(context).start(reset: true);
            },
            child: const Text("ũ",
                style: TextStyle(
                    fontFamily: 'Robo', fontSize: 25, color: Colors.white)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: IntroStepBuilder(
    order: 1,
    overlayBuilder: (params) {
    return buildHelperOverlay(params, Utils.syncHelpText);
    },
    builder: (context, key) =>  InkWell(
            onTap: () {
              handleSyncActionBar();
            },
            child: const Text("S", style: TextStyle(fontFamily: 'Robo', fontSize: 25, color: Colors.white)),
    )),
        )
      ],
    );
  }

  Widget buildBottomNavigationBar() {
    return BottomNavigationBar(
      selectedFontSize: 0,
      type: BottomNavigationBarType.fixed,
      items: getBottomTabs(_items),
      currentIndex: _selectedIndex,
      selectedItemColor: _selectedItemColor,
      unselectedItemColor: _unselectedItemColor,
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
    goToStorePage(context, url);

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
  }

  void goToStorePage(BuildContext context, String? url) {
    Navigator.of(context)
        .pushNamed(Routes.appStoreScreen, arguments: {'url': url});
  }

  void handleSyncActionBar() {
    if (isConnectionAvailable) {
      showLoader(context);
      homeBloc.handleSyncActionBar().then((value) {
        if (value) {
          hideLoader(context);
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
                  onPressed: () {
                    IntroManager().startIntro(context);
                  },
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
