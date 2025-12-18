import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/bloc/subject_details/course_bloc.dart';
import 'package:mtcomman/helpers/app_message.dart';
import 'package:mtcomman/models/chapter_model.dart';
import 'package:mtcomman/models/subject_list_model.dart';
import 'package:robomate/routes/routes.dart';
import 'package:robomate/ui/tablet_view/video_play_tablet_screen.dart';

import '../../bloc/qrcode_bloc.dart';
import '../../bloc/subject_details/subject_detail_bloc.dart';
import '../../bloc/subject_details/video_play_bloc.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/models/chapter_module_model.dart';
import 'package:mtcomman/utils/session_manager.dart';
import '../subject_details/video_play_screen.dart';
import '../widgets/chapter_list_item_container.dart';
import '../widgets/gamification_view.dart';

class CourseTabletScreen extends BasePage {
  const CourseTabletScreen({super.key});

  @override
  State<CourseTabletScreen> createState() => _CourseTabletScreenState();
}

class _CourseTabletScreenState extends BaseState<CourseTabletScreen>
    with SingleTickerProviderStateMixin {
  SubjectDetailsBloc subBloc = SubjectDetailsBloc();
  CourseBloc bloc = CourseBloc();
  TabController? _tabController;
  late VideoPlayBloc videoBloc;

  List<Tab> _tabs = [];
  List<SubjectListModel> _listSubject = [];

  @override
  void initState() {
    getChapterList();
    bloc.createController();
    videoBloc = context.read<VideoPlayBloc>();

    _listSubject = SessionManager.instance.listSubject;
    _tabs = _listSubject.map((subject) {
      return Tab(
        child: Text(
          subject.subjectName?.trim() ?? "",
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
    try {
      if (_tabController != null) {
        _tabController!.animateTo(SessionManager.instance.selectedSubjectIndex);

        //  _tabController?.animateTo(_listSubject.indexOf(SessionManager.instance.selectedSubject!));
      }
    } catch (e) {}
    return BlocBuilder<CourseBloc, CourseState>(
        bloc: bloc,
        builder: (context, state) {
          return BlocBuilder<ChapterCodeCubit, String?>(
              builder: (context, chapterCodeFromCubit) {
                final chapterCodeToUse = chapterCodeFromCubit;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.max,
                children: [
                  Container(
                    padding: EdgeInsets.all(10),
                    color: HexColor.fromHex(
                        SessionManager.instance.selectedSubject?.subjectColor ??
                            ""),
                    child: _tabBarView(),
                  ),
                  Expanded(
                    flex: 1,
                    child: BlocBuilder<SubjectDetailsBloc, SubjectDetailsState>(
                        bloc: subBloc,
                        builder: (context, subState) {
                          return Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: TabBarView(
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
                                                      hintStyle: TextStyle(
                                                              fontFamily:
                                                                  "OpenSans")
                                                          .size16(),
                                                      /* const PoppinsTextStyle
                                                                  .medium()
                                                              .size16(),*/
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
                                                        child:SingleChildScrollView(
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

                                                      ),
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
                                    }).toList()),
                              ),
                              Expanded(flex: 3, child: VideoPlayTabletScreen()),
                            ],
                          );
                        }),
                  ),
                ],
              );
            }
          );
        });
  }

  PreferredSizeWidget _tabBarView() {
    return TabBar(
      unselectedLabelStyle: const PoppinsTextStyle.regular()
          .size16()
          .copyWith(color: Colors.white),
      labelStyle: const PoppinsTextStyle.regular()
          .size16()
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
      onTap: () => chapterModuleItemHandler(item),
      child: Container(
        padding: const EdgeInsets.only(top: 10, right: 10, left: 20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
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

  chapterModuleItemHandler(ChapterModuleModel chapterModule) {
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
          var response = await Future.wait([
            videoBloc.playOnlineVideo(context: context),
            videoBloc.fetchVideoPauseDuration()
          ]);

          if (response.indexOf(1) != null) {
            hideLoader(context);
          }
        }
      });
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
    SessionManager.instance.selectedSubjectIndex = _tabController?.index ?? 0;

    SessionManager.instance.selectedSubject = SessionManager
        .instance.listSubject
        .elementAtOrNull(_tabController?.index ?? 0);
    getChapterList();
    AppLogger.log("Selected Tab Index: ${_tabController?.index}");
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
}
