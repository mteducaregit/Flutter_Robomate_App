import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/subject_details/subject_detail_bloc.dart';
import '../../bloc/subject_details/test_bloc.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/helpers/app_message.dart';
import '../../klt/features/answers/bloc/answer_bloc.dart';
import '../../klt/features/answers/model/answer_model.dart';
import '../../klt/features/chapters/bloc/chapters_test_bloc.dart';
import '../../klt/features/chapters/event/chapters_one_time_bloc.dart';
import '../../klt/features/chapters/widgets/chapters_empty.dart';
import '../../klt/features/chapters/widgets/chapters_has_data.dart';
import '../../klt/features/structure/bloc/structure_bloc.dart';
import '../../klt/features/structure/event/structure_one_time_bloc.dart';
import '../../klt/features/upload/bloc/event/answer_upload_bloc.dart';
import '../../klt/features/upload/bloc/upload_bloc.dart';
import 'package:mtcomman/models/upload_model.dart';
import '../../klt/features/welcome/bloc/welcome_bloc.dart';
import 'package:mtcomman/models/welcome_model.dart';
import '../../klt/util/loading_dialog.dart';
import 'package:mtcomman/models/chapter_module_model.dart';
import 'package:mtcomman/models/product_content_details_model.dart';
import 'package:mtcomman/models/subject_list_model.dart';
import 'package:mtcomman/utils/session_manager.dart';
import '../widgets/test_list_item_container.dart';

class TestTabletScreen extends BasePage {
  const TestTabletScreen({super.key});

  @override
  State<TestTabletScreen> createState() => _TestTabletScreenState();
}

class _TestTabletScreenState extends BaseState<TestTabletScreen>
    with SingleTickerProviderStateMixin {
  SubjectDetailsBloc subBloc = SubjectDetailsBloc();
  late TestBloc bloc;
  TabController? _tabController;

  List<Tab> _tabs = [];
  List<SubjectListModel> _listSubject = [];

  @override
  void initState() {
    bloc = context.read<TestBloc>();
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

    BlocProvider.of<KTChaptersBloc>(context).add(
      KTChaptersInitEvent(),
    );
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    try{
      if (_tabController != null) {
       _tabController?.animateTo(SessionManager.instance.selectedSubjectIndex);

        //  _tabController?.animateTo(_listSubject.indexOf(SessionManager.instance.selectedSubject!));
      }}catch(e){

    }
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

  void _showSnackBar({required String message}) {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    scaffoldMessenger.showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _navigate(
      {required String route, required Map<String, dynamic>? arguments}) {
    Navigator.of(context).pushNamed(route, arguments: arguments);
  }

  void _passWelcome({required KTWelcomeModel data, required String color}) {
    BlocProvider.of<KTWelcomeBloc>(context).add(
      KTWelcomePassDataEvent(data: data, color: color),
    );
  }

  void _passStructure({required String color}) {
    BlocProvider.of<KTStructureBloc>(context).add(
      StructureLoadCodeEvent(
          color: color,
          oneTimeBloc: BlocProvider.of<StructureOneTimeBloc>(context)),
    );
  }

  void _passUpload({required KTAnswerUploadModel data}) {
    BlocProvider.of<KTAnswerUploadBloc>(context).add(
      KTAnswerUploadPassDataEvent(data: data , answerUpload: BlocProvider.of<AnswerUploadBloc>(context)),
    );

    BlocProvider.of<AnswerUploadBloc>(context).add(
      AnswerUploadPassDataEvent(data: data),
    );

  }

  void _passAnswers({required KTAnswerModel data}) {
    BlocProvider.of<KTAnswerBloc>(context).add(
      KTAnswerSetDataEvent(model: data),
    );
  }

  void _showLoadingDialog({required bool shouldShow}) {
    shouldShow
        ? showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => const PopScope(
                  canPop: false,
                  child: KTLoadingDialog(title: "Please wait..."),
                ))
        : Navigator.of(context).pop();
  }

  Widget buildChapterContainer(SubjectDetailsState subState, TestState state) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Column(
            children: [
              buildTextFormField(state),
              state.isSearchEnable == true
                  ? Expanded(
                      child: ListView.separated(
                      padding: const EdgeInsets.only(top: 10),
                      itemCount: state.chapterModuleList?.length ?? 0,
                      itemBuilder: (context, index) {
                        return buildChapterModuleItem(
                            state.chapterModuleList!.elementAt(index));
                      },
                      separatorBuilder: (BuildContext context, int index) {
                        return const Divider(
                          thickness: 1.5,
                          color: Colors.black54,
                        );
                      },
                    ))
                  : Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.only(top: 10),
                        itemCount: subState.chapterList?.length ?? 0,
                        itemBuilder: (context, index) {
                          return TestListItemContainer(
                              chapter: subState.chapterList!.elementAt(index));
                        },
                        separatorBuilder: (BuildContext context, int index) {
                          return const Divider(
                            thickness: 1.5,
                            color: Colors.black54,
                          );
                        },
                      ),
                    ),
            ],
          ),
        ),
        Expanded(
            flex: 3,
            child: BlocListener<ChaptersOneTimeBloc, ChaptersOneTimeState>(
              listener: (context, state) {
                switch (state) {
                  case ChapterOneTimeInitial():
                    break;
                  case ChapterOneTimeNavigate():
                    _navigate(route: state.route, arguments: state.arguments);
                    break;
                  case ChapterOneTimeDialog():
                    _showLoadingDialog(shouldShow: state.shouldShow);
                    break;
                  case ChapterOneTimeSnackBar():
                    _showSnackBar(message: state.message);
                    break;
                  case ChapterOneTimePassWelcome():
                    _passWelcome(data: state.model, color: state.color);
                    break;
                  case ChapterOneTimePassUpload():
                    _passUpload(data: state.model);
                    break;
                  case ChaptersOneTimePassAnswers():
                    _passAnswers(data: state.model);
                    break;
                  case ChaptersOneTimeStructure():
                    _passStructure(color: state.color);
                    break;
                }
              },
              child: BlocBuilder<KTChaptersBloc, KTChaptersState>(
                  builder: (BuildContext context, KTChaptersState state) {
                AppLogger.debug(
                    tag: state.uiState.toString(), message: "lee.bal.ui.state");
                AppLogger.debug(
                    tag: state.modules?.length.toString() ?? '',
                    message: "lee.bal.ui.modules");
                AppLogger.debug(
                    tag: state.lectures?.length.toString() ?? '',
                    message: "lee.bal.ui.lectures");
                AppLogger.debug(
                    tag: state.chapters?.length.toString() ?? '',
                    message: "lee.bal.ui.chapters");
                AppLogger.debug(
                    tag: state.tabs.length.toString() ?? '',
                    message: "lee.bal.ui.tabs");
                return switch (state.uiState) {
                  ChaptersUiLoading() =>
                    const Center(child: CircularProgressIndicator()),
                  ChaptersUiEmpty() => KChaptersEmptyScreen(
                      title: state.title,
                      subTitle: state.subTitle,
                      color: state.color,
                      onSyncClick: () {
                        BlocProvider.of<KTChaptersBloc>(context).add(
                          KTChaptersClickSyncEvent(
                              oneTimeBloc: BlocProvider.of<ChaptersOneTimeBloc>(
                                  context)),
                        );
                      },
                      onBackClick: () {
                        Navigator.pop(context);
                      },
                    ),
                  ChaptersUiHasData() => KChaptersHasData(
                      tabs: state.tabs,
                      title: state.title,
                      subTitle: state.subTitle,
                      color: state.color,
                      modules: state.modules ?? [],
                      lectures: state.lectures ?? [],
                      chapters: state.chapters ?? [],
                      hasUnlocked: state.hasEnabled,
                      isValidCourse: state.isValidCourse,
                      limit: state.limit,
                      isSubjectivePaperUploadEnabled:
                          state.isSubjectivePaperUploadEnabled,
                      onBackClick: () {
                        // BlocProvider.of<SubjectDetailsBloc>(context).getChapterList();
                        Navigator.pop(context);
                      },
                      onSyncClick: () {
                        BlocProvider.of<KTChaptersBloc>(context).add(
                          KTChaptersClickSyncEvent(
                              oneTimeBloc: BlocProvider.of<ChaptersOneTimeBloc>(
                                  context)),
                        );
                      },
                      onClickFab: () {
                        BlocProvider.of<KTChaptersBloc>(context).add(
                          KTChaptersClickFabEvent(
                              oneTimeBloc: BlocProvider.of<ChaptersOneTimeBloc>(
                                  context)),
                        );
                      },
                      onClickAttempt: (ProductContentDetailModel data) {
                        AppLogger.debug(
                            tag: "k.product.code.c",
                            message: data.productContentCode);

                        BlocProvider.of<KTChaptersBloc>(context).add(
                          KTChaptersClickAttemptEvent(
                              oneTimeBloc:
                                  BlocProvider.of<ChaptersOneTimeBloc>(context),
                              data: data),
                        );
                      },
                      onClickSolution: (ProductContentDetailModel data) {
                        BlocProvider.of<KTChaptersBloc>(context).add(
                          KTChaptersClickSolutionEvent(
                              oneTimeBloc:
                                  BlocProvider.of<ChaptersOneTimeBloc>(context),
                              data: data),
                        );
                      },
                    ),
                };
              }),
            )), // this is my code screen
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
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: InkWell(
            onTap: () {},
            child: const Text("ũ",
                style: TextStyle(
                    fontFamily: 'Robo', fontSize: 25, color: Colors.white)),
          ),
        ),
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
    //todo :
  }

  void _handleTabSelection() {
    SessionManager.instance.selectedSubjectIndex =_tabController?.index ?? 0;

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
}
