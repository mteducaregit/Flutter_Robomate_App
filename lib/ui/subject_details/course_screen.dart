import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_intro/flutter_intro.dart';
import 'package:robomate/bloc/home_bloc.dart';
import 'package:robomate/bloc/subject_details/course_bloc.dart';
import 'package:robomate/helpers/app_message.dart';
import 'package:robomate/models/subject_list_model.dart';
import 'package:robomate/routes/routes.dart';
import 'package:robomate/ui/subject_details/subject_detail.dart';
import 'package:robomate/ui/subject_details/video_play_screen.dart';

import '../../bloc/subject_details/subject_detail_bloc.dart';
import '../../bloc/subject_details/video_play_bloc.dart';
import '../../helpers/app_common.dart';
import '../../models/chapter_module_model.dart';
import '../../utils/session_manager.dart';
import '../../utils/utils.dart';
import '../widgets/chapter_list_item_container.dart';
import '../widgets/gamification_view.dart';

class CourseScreen extends BasePage {
  final String? chapterCode;
  const CourseScreen({Key? key, required this.chapterCode}) : super(key: key);

  @override
  State<CourseScreen> createState() => _CourseScreenState();
}

class _CourseScreenState extends BaseState<CourseScreen>
    with SingleTickerProviderStateMixin {
  SubjectDetailsBloc subBloc = SubjectDetailsBloc();
  CourseBloc bloc = CourseBloc();
  late HomeBloc homeBloc;
  TabController? _tabController;

  List<Tab> _tabs = [];
  List<SubjectListModel> _listSubject = [];
  late VideoPlayBloc videoBloc;


  @override
  void initState() {
    getChapterList();
    homeBloc = context.read<HomeBloc>();
    videoBloc = context.read<VideoPlayBloc>();
 try {
   bloc.createController();
   _listSubject = SessionManager.instance.listSubject;
   int initialIndex =SessionManager.instance.selectedSubjectIndex;
  // _listSubject.indexOf(SessionManager.instance.selectedSubject!);
   _tabs = _listSubject.map((subject) {
     return Tab(
       child: Text(
         subject.subjectDisplayName?.trim() ?? "",
         style: TextStyle(fontFamily: "OpenSans"),
       ),
     );
   }).toList();
   _tabController = TabController(
     length: _tabs.length,
     vsync: this,
     initialIndex: initialIndex >= 0 ? initialIndex : 0,
   );
   _tabController?.addListener(_handleTabSelection);
 }catch(e){
AppLogger.log(e.toString());
 }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
     try
     {
    if (_tabController != null) {
      _tabController!.animateTo(SessionManager.instance.selectedSubjectIndex);
/*      _tabController?.animateTo(
          _listSubject.indexOf(SessionManager.instance.selectedSubject!));*/
    }}catch(e) {
       AppLogger.log(e.toString());

     }

    return BlocBuilder<CourseBloc, CourseState>(
        bloc: bloc,
        builder: (context, state) {
          return Scaffold(
            appBar: buildAppBar(context, state),
            body: Column(
              mainAxisSize: MainAxisSize.max,
              children: [
                Expanded(
                    child: BlocBuilder<SubjectDetailsBloc, SubjectDetailsState>(
                        bloc: subBloc,
                        builder: (context, subState) {
                          return TabBarView(
                              controller: _tabController,
                              children: _tabs.map((tab) {
                                return subState.chapterList != null
                                    ? Column(
                                        children: [
                                          IntroStepBuilder(
                                            order: 3,
                                            overlayBuilder: (params) {
                                              return buildHelperOverlay(
                                                  params, bloc.searchConcept);
                                            },
                                            builder: (context, key) =>
                                                Container(
                                              key: key,
                                              height: 50,
                                              width: 100.w,
                                              padding: const EdgeInsets.only(
                                                  left: 10, right: 10, top: 10),
                                              child: TextFormField(
                                                controller:
                                                    bloc.searchController,
                                                keyboardType:
                                                    TextInputType.text,
                                                decoration: InputDecoration(
                                                  fillColor: Colors.transparent,
                                                  filled: true,
                                                  enabledBorder:
                                                      const UnderlineInputBorder(
                                                    borderSide: BorderSide(
                                                        color: Colors.grey),
                                                  ),
                                                  focusedBorder:
                                                      const UnderlineInputBorder(
                                                    borderSide: BorderSide(
                                                        color: Colors.grey),
                                                  ),
                                                  hintText: "Search Concept",
                                                  hintStyle: const TextStyle(
                                                    fontFamily: "OpenSans",
                                                  ).size16(),
                                                  suffixIcon: state
                                                          .isSearchEnable!
                                                      ? IconButton(
                                                          onPressed: () async {
                                                            await handleSearchDisable();
                                                          },
                                                          icon: const Text(
                                                            "x",
                                                            style: TextStyle(
                                                                fontFamily:
                                                                    "Robo",
                                                                fontSize: 15,
                                                                color: Colors
                                                                    .black54),
                                                          ))
                                                      : const Text(
                                                          "s",
                                                          style: TextStyle(
                                                              fontFamily:
                                                                  "Robo",
                                                              fontSize: 20,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              color: Colors
                                                                  .black54),
                                                        ),
                                                ),
                                                style: const PoppinsTextStyle
                                                        .semiBold(
                                                        color: Colors.black54)
                                                    .size16(),
                                              ),
                                            ),
                                          ),
                                          state.isSearchEnable == true
                                              ? Expanded(
                                                  child: ListView.builder(
                                                  itemCount: state
                                                      .chapterModuleList.length,
                                                  itemBuilder:
                                                      (context, index) {
                                                    return buildChapterModuleItem(
                                                        state.chapterModuleList
                                                            .elementAt(index));
                                                  },
                                                ))
                                              : Expanded(
                                                  child: ListView.builder(
                                                    itemCount: subState
                                                            .chapterList
                                                            ?.length ??
                                                        0,
                                                    itemBuilder:
                                                        (context, index) {
                                                      return ChapterListItemContainer(
                                                          chapter: subState
                                                              .chapterList!
                                                              .elementAt(
                                                                  index));
                                                    },
                                                  ),
                                                ),
                                        ],
                                      )
                                    : Center(
                                        child: Text(
                                          "Empty Chapters",
                                          style: const PoppinsTextStyle.medium(
                                                  color: Colors.black54)
                                              .size16(),
                                        ),
                                      );
                              }).toList());
                        })),
              ],
            ),
          );
        });
  }

  AppBar buildAppBar(BuildContext context, CourseState state) {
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
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(50),
        child: IntroStepBuilder(
          order: 2,
          overlayBuilder: (params) {
            return buildHelperOverlay(params, bloc.subject);
          },
          builder: (context, key) => _tabBarView(key),
        ),
      ),
      // _tabBarView(),
      title: Text("Course",
          style: const TextStyle(fontFamily: "OpenSans", color: Colors.white)
              .size16() //const PoppinsTextStyle.medium(color: Colors.white).size16(),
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
              Intro.of(context).start(reset: true);
            },
            child: const Text("ũ",
                style: TextStyle(
                    fontFamily: 'Robo', fontSize: 25, color: Colors.white)),
          ),
        ),
        Stack(
          children: [
            IntroStepBuilder(
              order: 1,
              overlayBuilder: (params) {
                return buildHelperOverlay(params, bloc.sync);
              },
              builder: (context, key) => IconButton(
                key: key,
                onPressed: () {
                  handleSyncActionBar();
                },
                icon: const Text(
                  "S",
                  style: TextStyle(
                    fontFamily: 'Robo',
                    fontSize: 25,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            if (homeBloc.state.syncCountIsVisible)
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
                      homeBloc.state.syncCountValue ?? "",
                      style:
                          PoppinsTextStyle.medium(color: Colors.white).size12(),
                    ),
                  ),
                ),
              )
            /* IconButton(
              onPressed: () {
                handleSyncActionBar();
              },
              icon: const Text(
                "S",
                style: TextStyle(
                  fontFamily: 'Robo',
                  fontSize: 25,
                  color: Colors.white,
                ),
              ),
            ),
            if (homeBloc.state.syncCountIsVisible)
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
                      homeBloc.state.syncCountValue ?? "",
                      style:
                          PoppinsTextStyle.medium(color: Colors.white).size12(),
                    ),
                  ),
                ),
              )*/
          ],
        )
      ],
    );
  }

  PreferredSizeWidget _tabBarView(key) {
    return TabBar(
      key: key,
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
      onTap: () {
        courseModuleItemHandler(item);
      },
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

  courseModuleItemHandler(ChapterModuleModel chapterModule) {
    showLoader(context);
    try {
      SessionManager.instance.selectedChapterModule = chapterModule;
      videoBloc
          .getContentTypeCode(
              modelCode:
                  SessionManager.instance.selectedChapterModule?.moduleCode ??
                      "")
          .then((value) async {
        if (value) {
          await Future.wait([
            videoBloc.playOnlineVideo(),
            videoBloc.fetchVideoPauseDuration()
          ]).then((result) async {
            if (context.deviceType() == ScreenType.mobile) {
              await Navigator.pushNamed(context, Routes.videoPlayScreen,
                  arguments: {
                    'chapterModuleDisplayName': chapterModule.moduleDisplayName,
                    'chapterCode': chapterModule.moduleDisplayName,
                  });
            }
          });
        }
      });
      hideLoader(context);
    } catch (e) {
      hideLoader(context);
      AppMessage.errorMessage("$e");
    }
  }

  Future<void> handleSearchDisable() async {
    await bloc.disableSearchItems();
    await getChapterList();
  }

  void _handleTabSelection() {
     try{
    SessionManager.instance.selectedSubjectIndex = _tabController?.index??0;
    SessionManager.instance.selectedSubject= SessionManager.instance.listSubject.elementAtOrNull(_tabController?.index ?? 0);

    getChapterList();
    setState(() {});}catch(e){
       AppLogger.log(e.toString());
     }
  }

  Future<void> getChapterList() async {
    showLoader(context);
    await  subBloc.getChapterList().then((value) {
      hideLoader(context);
    }, onError: (error) {
      hideLoader(context);
      AppMessage.errorMessage(error);
    });
  }

  void handleSyncActionBar() {
    if (isConnectionAvailable) {
      showLoader(context);
      homeBloc.handleSyncActionBar().then((value) {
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
