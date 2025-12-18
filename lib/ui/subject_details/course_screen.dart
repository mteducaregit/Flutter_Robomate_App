import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/bloc/home_bloc.dart';
import 'package:robomate/bloc/subject_details/course_bloc.dart';
import 'package:mtcomman/helpers/app_message.dart';
import 'package:mtcomman/models/subject_list_model.dart';
import 'package:robomate/routes/routes.dart';

import '../../bloc/qrcode_bloc.dart';
import '../../bloc/subject_details/subject_detail_bloc.dart';
import '../../bloc/subject_details/video_play_bloc.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/models/chapter_module_model.dart';
import 'package:mtcomman/utils/session_manager.dart';
import '../widgets/chapter_list_item_container.dart';
import '../widgets/gamification_view.dart';

class CourseScreen extends BasePage {
  const CourseScreen({
    Key? key,
  }) : super(key: key);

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
    setState(() {});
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
    return BlocBuilder<CourseBloc, CourseState>(
        bloc: bloc,
        builder: (context, state) {
          return BlocBuilder<ChapterCodeCubit, String?>(
              builder: (context, chapterCodeFromCubit) {
            final chapterCodeToUse = chapterCodeFromCubit;
            return Scaffold(
              appBar: buildAppBar(context, state),
              body: Column(
                mainAxisSize: MainAxisSize.max,
                children: [
                  Expanded(
                      child: BlocBuilder<SubjectDetailsBloc,
                              SubjectDetailsState>(
                          bloc: subBloc,
                          builder: (context, subState) {
                            return TabBarView(
                                controller: _tabController,
                                children: _tabs.map((tab) {
                                  return subState.chapterList != null
                                      ? Column(
                                          children: [
                                            Container(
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
                                                  hintStyle:
                                                      const PoppinsTextStyle
                                                              .medium()
                                                          .size16(),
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
                                            state.isSearchEnable == true
                                                ? Expanded(
                                                    child: ListView.builder(
                                                    itemCount: state
                                                        .chapterModuleList
                                                        .length,
                                                    itemBuilder:
                                                        (context, index) {
                                                      return buildChapterModuleItem(
                                                          state
                                                              .chapterModuleList
                                                              .elementAt(
                                                                  index));
                                                    },
                                                  ))
                                                : Expanded(
                                  child: SingleChildScrollView(
                                    child: Column(
                                    children: List.generate(
                                    subState.chapterList?.length ?? 0,
                                    (index) {
                                    final matchingIndex = subState.chapterList![index].chapterCode == chapterCodeToUse;
                                    return ChapterListItemContainer(
                                    chapterCode: chapterCodeToUse.toString(),
                                    chapter: subState.chapterList![index],
                                    isIndexExpanded: matchingIndex,
                                    );
                                    },
                                    ),
                                    ),
                                  )


                                  /*  ListView.builder(
                                                      itemCount: subState
                                                              .chapterList
                                                              ?.length ??
                                                          0,
                                                      itemBuilder:
                                                          (context, index) {
                                                        final matchingIndex =subState
                                                            .chapterList!
                                                            .elementAt(
                                                            index).chapterCode==chapterCodeToUse;
                                                        return ChapterListItemContainer(
                                                            chapterCode:
                                                                chapterCodeToUse
                                                                    .toString(),
                                                            chapter: subState
                                                                .chapterList!
                                                                .elementAt(
                                                                    index),
                                                            isIndexExpanded: matchingIndex);
                                                      },
                                                    )*/,
                                                  ),

                                            /* Expanded(
                                                      child: ListView.builder(
                                                        itemCount: subState
                                                                .chapterList
                                                                ?.length ??
                                                            0,
                                                        itemBuilder:
                                                            (context, index) {
                                                          return ChapterListItemContainer(
                                                              chapterCode: widget
                                                                  .chapterCode,
                                                              chapter: subState
                                                                  .chapterList!
                                                                  .elementAt(
                                                                      index));
                                                        },
                                                      ),
                                                    ),*/
                                          ],
                                        )
                                      : Center(
                                          child: Text(
                                            "Empty Chapters",
                                            style:
                                                const PoppinsTextStyle.medium(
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
      bottom: _tabBarView(),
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
            onTap: () {},
            child: const Text("ũ",
                style: TextStyle(
                    fontFamily: 'Robo', fontSize: 25, color: Colors.white)),
          ),
        ),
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
          ],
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
}
