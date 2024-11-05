import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/bloc/home_bloc.dart';

import '../../bloc/subject_details/course_bloc.dart';
import '../../bloc/subject_details/subject_detail_bloc.dart';
import '../../bloc/subject_details/test_bloc.dart';
import '../../bloc/subject_details/test_list_bloc.dart';
import '../../helpers/app_common.dart';
import '../../helpers/app_message.dart';
import '../../models/chapter_module_model.dart';
import '../../models/subject_list_model.dart';
import '../../routes/routes.dart';
import '../../utils/session_manager.dart';
import '../widgets/test_list_item_container.dart';

class TestScreen extends BasePage {
  const TestScreen({super.key});

  @override
  State<TestScreen> createState() => _TestScreenState();
}

class _TestScreenState extends BaseState<TestScreen>
    with SingleTickerProviderStateMixin {
  SubjectDetailsBloc subBloc = SubjectDetailsBloc();
  late TestBloc bloc;
  TabController? _tabController;
  HomeBloc? homeBloc;

  List<Tab> _tabs = [];
  List<SubjectListModel> _listSubject = [];

  @override
  void initState() {
    bloc = context.read<TestBloc>();
    homeBloc = context.read<HomeBloc>();
    getChapterList();
    bloc.createController();
    _listSubject = SessionManager.instance.listSubject;
    _tabs = _listSubject.map((subject) {
      return Tab(
        child: Text(
          subject.subjectDisplayName?.trim() ?? "",
        ),
      );
    }).toList();
    _tabController =
        TabController(length: _tabs.length, vsync: this, initialIndex: 0);
    _tabController?.addListener(_handleTabSelection);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    if (_tabController != null) {
      int selectedIndex =
          _listSubject.indexOf(SessionManager.instance.selectedSubject!);

      if (selectedIndex >= 0 && selectedIndex < _tabs.length) {
        _tabController?.animateTo(selectedIndex);
      }
    }
    /* if (_tabController != null) {
      _tabController?.animateTo(
          _listSubject.indexOf(SessionManager.instance.selectedSubject!));
    }*/
    return Scaffold(
      appBar: context.deviceType() == ScreenType.mobile
          ? buildAppBar(context)
          : null,
      body: BlocBuilder<TestBloc, TestState>(
          bloc: bloc,
          builder: (context, state) {
            return BlocBuilder<SubjectDetailsBloc, SubjectDetailsState>(
                bloc: subBloc,
                builder: (context, subState) {
                  return TabBarView(
                      controller: _tabController,
                      children: _tabs.map((tab) {
                        return subState.chapterList != null
                            ? buildChapterContainer(subState, state)
                            : buildEmptyChapter();
                      }).toList());
                });
          }),
    );
  }

  Widget buildChapterContainer(SubjectDetailsState subState, TestState state) {
    return Column(
      children: [
        buildTextFormField(state),
        state.isSearchEnable == true
            ? Expanded(
                child: ListView.builder(
                padding: const EdgeInsets.only(top: 10),
                itemCount: state.chapterModuleList?.length ?? 0,
                itemBuilder: (context, index) {
                  return buildChapterModuleItem(
                      state.chapterModuleList!.elementAt(index));
                },
              ))
            : Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.only(top: 10),
                  itemCount: subState.chapterList?.length ?? 0,
                  itemBuilder: (context, index) {
                    return TestListItemContainer(
                        chapter: subState.chapterList!.elementAt(index));
                  },
                ),
              ),
      ],
    );
  }

  Widget buildTextFormField(TestState state) {
    return Container(
      height: 50,
      width: 100.w,
      padding: const EdgeInsets.only(left: 10, right: 10, top: 10),
      child: TextFormField(
        controller: bloc.searchController,
        keyboardType: TextInputType.text,
        decoration: InputDecoration(
          fillColor: Colors.transparent,
          filled: true,
          enabledBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.grey),
          ),
          focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.grey),
          ),
          hintText: "Search Concept",
          hintStyle: const PoppinsTextStyle.medium().size16(),
          suffixIcon: state.isSearchEnable!
              ? IconButton(
                  onPressed: () async {
                    await handleSearchDisable();
                  },
                  icon: const Text(
                    "x",
                    style: TextStyle(
                        fontFamily: "Robo",
                        fontSize: 15,
                        color: Colors.black54),
                  ))
              : const Text(
                  "s",
                  style: TextStyle(
                      fontFamily: "Robo", fontSize: 20, color: Colors.black54),
                ),
        ),
        style: const PoppinsTextStyle.semiBold(color: Colors.black54).size16(),
      ),
    );
  }

  Widget buildEmptyChapter() {
    return Center(
      child: Text(
        "Empty Chapters",
        style: const PoppinsTextStyle.medium(color: Colors.black54).size16(),
      ),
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
        /*    Padding(
          padding: const EdgeInsets.all(8.0),
          child: InkWell(
            onTap: () {},
            child: const Text("ũ",
                style: TextStyle(
                    fontFamily: 'Robo', fontSize: 25, color: Colors.white)),
          ),
        ),*/
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: InkWell(
            onTap: () {
              handleSyncActionBar();
            },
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

  Widget buildChapterModuleItem(ChapterModuleModel item) {
    return InkWell(
      onTap: () => chapterModuleItemHandler,
      child: Container(
        padding: const EdgeInsets.only(top: 10, right: 10, left: 20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Text(
              "j",
              style: TextStyle(
                  fontFamily: "Robo",
                  fontSize: 30,
                  color: HexColor.fromHex("#2f667c")),
            ),
            hSpace(2.w),
            Expanded(
              child: Text(
                item.moduleDisplayName ?? "",
                style:
                    PoppinsTextStyle.medium(color: HexColor.fromHex("#2f667c"))
                        .size14(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            )
          ],
        ),
      ),
    );
  }

  Future<void> handleSearchDisable() async {
    await bloc.disableSearchItems();
    await getChapterList();
  }

  chapterModuleItemHandler() {
    AppLogger.debug(tag: "linn.mobile.chapter.click", message: "here");
  }

  void _handleTabSelection() {
    SessionManager.instance.selectedSubject = SessionManager
        .instance.listSubject
        .elementAtOrNull(_tabController?.index ?? 0);
    getChapterList();
    setState(() {});
  }

  Future<void> getChapterList() async {
    showLoader(context);
    subBloc.getChapterList().then((value) {
      hideLoader(context);
    }, onError: (error) {
      hideLoader(context);
      AppMessage.errorMessage(error);
    });
  }

  void handleSyncActionBar() {
    if (isConnectionAvailable) {
      showLoader(context);
      homeBloc?.handleSyncActionBar().then((value) {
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
