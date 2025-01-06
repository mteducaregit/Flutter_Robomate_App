import 'dart:developer';
import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/bloc/subject_details/course_bloc.dart';
import 'package:robomate/bloc/subject_details/video_play_bloc.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/models/chapter_model.dart';
import 'package:robomate/models/chapter_module_model.dart';
import 'package:robomate/models/sub_topic_model.dart';
import 'package:robomate/utils/session_manager.dart';

import '../../bloc/subject_details/subject_detail_bloc.dart';
import '../../helpers/app_message.dart';
import '../../models/topic_model.dart';
import '../../routes/routes.dart';
import '../subject_details/video_play_screen.dart';

class ChapterListItemContainer extends BasePage {
  final ChapterModel? chapter;
  final String? chapterCode;
   final bool isIndexExpanded;

  const ChapterListItemContainer(
      {Key? key,
      required this.chapter,
      required this.chapterCode,
      required this.isIndexExpanded})
      : super(key: key);

  @override
  State<ChapterListItemContainer> createState() => _ChapterListItemContainer();
}

class _ChapterListItemContainer extends BaseState<ChapterListItemContainer> {
  Color? subjectColor = HexColor.fromHex("#478fcc");
  CourseBloc bloc = CourseBloc();
  late VideoPlayBloc videoBloc;
  int selected = 0;
  String? chapterCode;
  bool isExpanded = false;
  List<TopicModel>? topicList=[];

  @override
  void initState() {
    topicList=widget.chapter?.topicList ;
    videoBloc = context.read<VideoPlayBloc>();
  //  WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.isIndexExpanded) {
        _initializeManualChapter();
      }
   // });
    super.initState();
  }

  void _initializeManualChapter() {
    if (widget.chapterCode!.isNotEmpty) {
      setState(() {
        isExpanded = true;
      });
      widget.chapter?.isLock != true;
      getModelList(widget.chapterCode!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CourseBloc, CourseState>(
      bloc: bloc,
      builder: (context, state) {
        final percentage = widget.chapter?.avPercentage ?? 0.0;
        final percentageText = percentage.toStringAsFixed(2);
        return ExpansionTile(
          initiallyExpanded:widget.isIndexExpanded ,
          title: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 1,
                    child: Center(
                      child: SizedBox(
                        width: 30,
                        height: 30,
                        child: CircleAvatar(
                          radius: 10,
                          backgroundColor: Colors.white,
                          backgroundImage:
                              const AssetImage("assets/images/circular.png"),
                          child: Center(
                            child: Text(
                              "C",
                              style: const PoppinsTextStyle.medium(
                                      color: Colors.black)
                                  .size15(),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 8,
                    child: Padding(
                      padding: const EdgeInsets.all(5.0),
                      child: Text(
                        "${widget.chapter?.chapterDisplayName}",
                        style: const PoppinsTextStyle.semiBold(
                                color: Colors.black87)
                            .size16(),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(
                width: 65.w,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    hSpace(4.w),
                    Expanded(
                      child: LinearProgressIndicator(
                        value: percentage / 100,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          HexColor.fromHex(SessionManager
                                  .instance.selectedSubject?.subjectColor ??
                              ""),
                        ),
                        backgroundColor: HexColor.fromHex(SessionManager
                                    .instance.selectedSubject?.subjectColor ??
                                "")
                            .withOpacity(0.3),
                        semanticsLabel: 'Linear progress indicator',
                      ),
                    ),
                    hSpace(2.w),
                    Text(
                      "$percentageText%",
                      style: const PoppinsTextStyle.medium(color: Colors.grey)
                          .size14(),
                    ),
                  ],
                ),
              ),
            ],
          ),
          onExpansionChanged: (bool expanded) {
            if (expanded) {
              if (widget.chapter?.isLock != true) {

                getModelList(widget.chapter?.chapterCode ?? "");
              }
            }
          },
          children: List.generate(
            topicList?.isNotEmpty==true ?
            (topicList?.length??0)
                : (state.topicList.isNotEmpty
                ? state.topicList.length
                : widget.chapter?.chapterModuleList?.length ?? 0),
            (index) {
              return topicList?.isNotEmpty==true ?
              buildChapterModuleItem(
                  topicList!.elementAt(index), index)
               : (state.topicList.isNotEmpty
                  ? buildChapterModuleItem(
                      state.topicList.elementAt(index), index)
                  : buildModule(
                      widget.chapter?.chapterModuleList?.elementAt(index)));
            },
          ),
        );
      },
    );
  }

  Widget buildChapterModuleItem(TopicModel topic, int index) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        buildTopic(topic),
        if (topic.subTopic != null && topic.subTopic!.isNotEmpty)
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: topic.subTopic?.length,
            itemBuilder: (BuildContext context, int index) {
              return buildSubTopic(topic.subTopic?.elementAt(index));
            },
          ),
      ],
    );
  }

  Widget buildModule(ChapterModuleModel? chapterModule) {
    log(chapterModule!.contentCode.toString());
    return InkWell(
      onTap: () => courseModuleItemHandler(chapterModule),
      child: Container(
        padding: const EdgeInsets.fromLTRB(50.0, 15.0, 50.0,
            10.0), //const EdgeInsets.only(top: 10, right: 10, left: 20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            hSpace(1.w),
            Text(
              chapterModule.contentCode == "11"
                  ? "ρ"
                  : chapterModule.contentCode == "12"
                      ? "A"
                      : "j",
              style: TextStyle(
                fontFamily: "Robo",
                fontSize: 25,
                color: HexColor.fromHex("#2f667c"),
              ),
            ),
            hSpace(4.w),
            Expanded(
              child: Text(
                chapterModule.moduleDisplayName ?? "",
                style: TextStyle(
                  fontFamily: "OpenSans",
                  fontWeight: FontWeight.bold,
                  color: HexColor.fromHex("#2f667c"),
                ) // PoppinsTextStyle.medium(color: HexColor.fromHex("#2f667c"))
                    .size15(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildTopic(TopicModel topic) {
    return Container(
      margin: const EdgeInsets.fromLTRB(50.0, 15.0, 50.0, 10.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            flex: 1,
            child: Center(
              child: SizedBox(
                width: 30,
                height: 30,
                child: CircleAvatar(
                  radius: 10,
                  backgroundColor: Colors.white,
                  backgroundImage:
                      const AssetImage("assets/images/circular.png"),
                  child: Center(
                    child: Text(
                      "T",
                      style:
                          const PoppinsTextStyle.medium(color: Colors.black54)
                              .size16(),
                    ),
                  ),
                ),
              ),
            ),
          ),
          hSpace(3.w),
          Expanded(
            flex: 9,
            child: Text(
              topic.topicDisplayName ?? "",
              style: const TextStyle(
                      fontFamily: "OpenSans",
                      color: Colors
                          .blueGrey) //const PoppinsTextStyle.semiBold(color: Colors.blueGrey)
                  .size15(),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildSubTopic(SubTopicModel? subTopic) {
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.fromLTRB(50.0, 15.0, 50.0, 10.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Expanded(
                flex: 1,
                child: Center(
                  child: SizedBox(
                    width: 30,
                    height: 30,
                    child: CircleAvatar(
                      radius: 10,
                      backgroundColor: Colors.white,
                      backgroundImage:
                          const AssetImage("assets/images/circular.png"),
                      child: Center(
                        child: Text(
                          "S",
                          style: const PoppinsTextStyle.medium(
                                  color: Colors.black54)
                              .size15(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              hSpace(3.w),
              Expanded(
                flex: 9,
                child: Text(
                  maxLines: 2,
                  subTopic?.subTopicDisplayName ?? "",
                  style: const TextStyle(
                          fontFamily: "OpenSans",
                          color: Colors
                              .blueGrey) //const PoppinsTextStyle.semiBold(color: Colors.blueGrey)
                      .size15(),
                ),
              ),
            ],
          ),
        ),
        if (subTopic?.module != null && subTopic!.module!.isNotEmpty)
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: subTopic.module?.length,
            itemBuilder: (BuildContext context, int index) {
              return buildModule(subTopic.module?.elementAt(index));
            },
          ),
      ],
    );
  }

  Future<void> courseModuleItemHandler(ChapterModuleModel chapterModule) async{
    showLoader(context);
    try {
      SessionManager.instance.selectedChapterModule = chapterModule;

      await  videoBloc
          .getCachedVideoPlayState(
              SessionManager.instance.selectedChapterModule?.moduleCode ?? "")
          .then((value) async {
        if (value) {
          hideLoader(context);
          if (context.deviceType() == ScreenType.mobile) {
            await Navigator.pushNamed(context, Routes.videoPlayScreen,
                arguments: {
                  'chapterModuleDisplayName':
                      widget.chapter?.chapterDisplayName,
                  'chapterCode': widget.chapter?.chapterCode,
                });
          }
        } else {
         await videoBloc
              .getContentTypeCode(
                  modelCode: SessionManager
                          .instance.selectedChapterModule?.moduleCode ??
                      "")
              .then((value) async {
            if (value) {
              await Future.wait([
                videoBloc.playOnlineVideo(context: context),
                videoBloc.fetchVideoPauseDuration()
              ]).then((result) async {
                hideLoader(context);
                if (context.deviceType() == ScreenType.mobile) {
                  if (Platform.isIOS) {
                    await Navigator.pushNamed(
                      context,
                      Routes.iosVideoPlayScreen,
                      arguments: {
                        'chapterModuleDisplayName':
                            widget.chapter?.chapterDisplayName,
                        'chapterCode': widget.chapter?.chapterCode,
                      },
                    );
                  } else {
                    await Navigator.pushNamed(context, Routes.videoPlayScreen,
                        arguments: {
                          'chapterModuleDisplayName':
                              widget.chapter?.chapterDisplayName,
                          'chapterCode': widget.chapter?.chapterCode,
                        });
                  }
                }
              });
            }else{
              hideLoader(context);
          AppMessage.errorMessage("Unknown Error");
            }
          });
        }
      });
    } catch (e) {
      hideLoader(context);
      AppMessage.errorMessage("$e");
    }
  }

  Future< void> getModelList(String chapterCode) async{
    await  showLoader(context);
    await  bloc.getTopicList(
      chapterCode: chapterCode,
      subjectCode: SessionManager.instance.selectedSubject?.subjectCode ?? "",
      userCode: SessionManager.instance.userModel.userCode ?? "",
    )
        .then((value) async{
      await  hideLoader(context);
    }, onError: (error) async{
      await  hideLoader(context);
      AppMessage.errorMessage(error);
    });
  }
}
