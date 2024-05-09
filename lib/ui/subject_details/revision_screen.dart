import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/bloc/subject_details/revision_bloc.dart';
import 'package:robomate/ui/widgets/revision_item_container.dart';
import 'package:flutter/material.dart';

import '../../bloc/subject_details/subject_detail_bloc.dart';
import '../../bloc/subject_details/test_bloc.dart';
import '../../helpers/app_common.dart';
import '../../helpers/app_message.dart';
import '../../models/revision_model.dart';
import '../../models/subject_list_model.dart';
import '../../utils/session_manager.dart';

class RevisionListScreen extends BasePage {
  const RevisionListScreen({super.key});

  @override
  State<RevisionListScreen> createState() => _RevisionListScreenState();
}

class _RevisionListScreenState extends BaseState<RevisionListScreen>
    with SingleTickerProviderStateMixin {
  late RevisionListBloc bloc;
  var isPlayMode = true;
  SubjectDetailsBloc subBloc = SubjectDetailsBloc();

  TabController? _tabController;
  bool isReOrderMode = false;
  bool orderChanged = false;

  List<Tab> _tabs = [];
  List<SubjectListModel> _listSubject = [];

  List<RevisionModel>? tempRevisionList = [];

  @override
  void initState() {
    bloc = context.read<RevisionListBloc>();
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
    bloc.refresh(isPlayMode, false, 0);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    if (_tabController != null) {
      _tabController?.animateTo(
          _listSubject.indexOf(SessionManager.instance.selectedSubject!));
    }
    return Scaffold(
      appBar: buildAppBar(context),
      body: BlocBuilder<RevisionListBloc, RevisionListState>(
          bloc: bloc,
          builder: (context, state) {
            return Column(
              mainAxisSize: MainAxisSize.max,
              children: [
                Expanded(
                    flex: 9,
                    child: BlocBuilder<SubjectDetailsBloc, SubjectDetailsState>(
                        bloc: subBloc,
                        builder: (context, subState) {
                          return TabBarView(
                              controller: _tabController,
                              children: _tabs.map((tab) {
                                return buildChapterContainer(subState, state);
                              }).toList());
                        })),
                Expanded(
                    flex: 1,
                    child: orderChanged == true
                        ? buildArrangeDone()
                        : buildReArrangeMode())
              ],
            );
          }),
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
        "Revision List",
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

  Widget buildChapterContainer(
      SubjectDetailsState subState, RevisionListState state) {
    return Container(
      margin: EdgeInsets.all(10),
      child: state.revisionList != null
          ? state.revisionList!.length > 0
              ? isReOrderMode == false
                  ? buildGridView(state)
                  : reOrderableListView(state.revisionList)
              : buildEmptyChapter()
          : buildEmptyChapter(),
    );
  }

  Widget buildGridContainer(RevisionListState state) {
    return Container(
      padding: EdgeInsets.all(8),
      child: Column(
        children: [buildGridView(state), buildReArrangeMode()],
      ),
    );
  }

  Widget buildReArrangeMode() {
    return TextButton(
        onPressed: () {
          setState(() {
            isReOrderMode = !isReOrderMode;
          });
        },
        child: RichText(
          text: TextSpan(
            style: DefaultTextStyle.of(context).style,
            children: [
              const TextSpan(
                text: 'ł',
                style: TextStyle(fontFamily: "Robo"),
              ),
              TextSpan(
                text: isReOrderMode == false
                    ? 'Tap to enable Re-arrange mode'
                    : 'Move a tile to re-arrange your revision list.',
                style: const PoppinsTextStyle.semiBold().size14(),
              ),
            ],
          ),
        ));
  }

  Widget buildArrangeDone() {
    return ElevatedButton(
      onPressed: () {
        setState(() {
          orderChanged = !orderChanged;
          isReOrderMode = false;
          bloc.setRevisionSequence(tempRevisionList);
        });
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.green,
        foregroundColor: Colors.green,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30.0),
        ),
      ),
      child: RichText(
        text: TextSpan(
          style: DefaultTextStyle.of(context).style,
          children: [
            const TextSpan(
              text: ' Ɔ ',
              style: TextStyle(fontFamily: "Robo", color: Colors.white),
            ),
            TextSpan(
              text: '  Done  ',
              style:
                  const PoppinsTextStyle.medium(color: Colors.white).size14(),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildEmptyChapter() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "ż",
            style: TextStyle(fontFamily: "Robo", fontSize: 30),
          ),
          Text(
            "You have not yet added any lecture of this subject's Revision List",
            style: PoppinsTextStyle.medium(color: Colors.black54).size14(),
          )
        ],
      ),
    );
  }

  Widget reOrderableListView(List<RevisionModel>? revisionList) {
    if (revisionList != null) {
      tempRevisionList?.clear();
      tempRevisionList?.addAll(revisionList);
    }

    return Expanded(
      child: ReorderableListView(
        scrollDirection: Axis.vertical,
        children: <Widget>[
          if (revisionList != null)
            for (int index = 0; index < revisionList.length; index += 1)
              Container(
                height: 100,
                width: 10.w,
                key: ValueKey(revisionList[index]),
                child: RevisionItemContainer(
                  // Provide a key here
                  revisionList.elementAtOrNull(index),
                ),
              )
        ],
        onReorder: (int oldIndex, int newIndex) {
          setState(() {
            if (oldIndex < newIndex) {
              newIndex -= 1;
            }
            orderChanged = true;
            final RevisionModel item = revisionList!.removeAt(oldIndex);
            revisionList.insert(newIndex, item);
            tempRevisionList?.insert(newIndex, item);
          });
        },
      ),
    );
  }

  Widget buildGridView(RevisionListState state) {
    return GridView.builder(
      itemCount: state.revisionList?.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          childAspectRatio: (1 / .3),
          crossAxisCount: 1,
          crossAxisSpacing: 4.0,
          mainAxisSpacing: 4.0),
      itemBuilder: (BuildContext context, int index) {
        return RevisionItemContainer(
            state.revisionList?.elementAtOrNull(index));
      },
    );
  }

  void _handleTabSelection() async {
    SessionManager.instance.selectedSubject = SessionManager
        .instance.listSubject
        .elementAtOrNull(_tabController?.index ?? 0);
    await getChapterList();
    bloc.refresh(isPlayMode, false, 0);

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
