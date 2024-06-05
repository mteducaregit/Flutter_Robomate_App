import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/bloc/subject_details/course_bloc.dart';
import 'package:robomate/bloc/subject_details/video_play_bloc.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/models/chapter_model.dart';
import 'package:robomate/models/chapter_module_model.dart';
import 'package:robomate/utils/session_manager.dart';

import '../../helpers/app_message.dart';
import '../../routes/routes.dart';

class ChapterListItemContainer extends BasePage {
  final ChapterModel? chapter;

  const ChapterListItemContainer({Key? key, required this.chapter})
      : super(key: key);

  @override
  State<ChapterListItemContainer> createState() => _ChapterListItemContainer();
}

class _ChapterListItemContainer extends BaseState<ChapterListItemContainer> {
  Color? subjectColor = HexColor.fromHex("#478fcc");
  CourseBloc bloc = CourseBloc();
  late VideoPlayBloc videoBloc;
  int selected = 0;


  @override
  void initState() {
    videoBloc = context.read<VideoPlayBloc>();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CourseBloc, CourseState>(
        bloc: bloc,
        builder: (context, state) {
          final percentage = widget.chapter?.avPercentage?? 0.0;
          final percentageText = percentage.toStringAsFixed(2);
          return ExpansionTile(
            title: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 1,
                      child: Center(
                        child: Container(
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
                                        color: Colors.black54)
                                    .size14(),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                        flex: 9,
                        child: Text(
                          "${widget.chapter?.chapterDisplayName}",
                          style: const PoppinsTextStyle.semiBold(
                                  color: Colors.black54)
                              .size16(),
                        )),
                  ],
                ),
                SizedBox(
                  width: 65.w,
                  child: Row(
                    children: [
                      Expanded(
                        child: LinearProgressIndicator(
                          value: 0,
                          valueColor: AlwaysStoppedAnimation<Color>(
                              HexColor.fromHex(SessionManager
                                      .instance.selectedSubject?.subjectColor ??
                                  "")),
                          color: HexColor.fromHex(SessionManager
                                      .instance.selectedSubject?.subjectColor ??
                                  "")
                              .withOpacity(1),
                          backgroundColor: HexColor.fromHex(SessionManager
                                      .instance.selectedSubject?.subjectColor ??
                                  "")
                              .withOpacity(1),
                          semanticsLabel: 'Linear progress indicator',
                        ),
                      ),
                      hSpace(2.w),
                      Text(
                        "$percentageText%",
                        style: const PoppinsTextStyle.medium(color: Colors.grey)
                            .size14(),
                      )
                    ],
                  ),
                ),
              ],
            ),
            onExpansionChanged: (bool expanded) {
              if (expanded) {
                getModelList(widget.chapter?.chapterCode ?? "");
              }
            },
            children: List.generate(state.chapterModuleList.length, (index) {
              return buildChapterModuleItem(
                  state.chapterModuleList.elementAt(index));
            }),
          );
        });
  }

  Widget buildChapterModuleItem(ChapterModuleModel item) {
    return InkWell(
      onTap: () => courseModuleItemHandler(item),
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
          .then((value)  async{
        if (value) {
          await videoBloc.playOnlineVideo().then((value) async{
            await   videoBloc.fetchVideoPauseDuration().then((position) async{
            await Navigator.pushNamed(context, Routes.videoPlayScreen, arguments: {
                 'chapterModuleDisplayName': widget.chapter?.chapterDisplayName,
                 'chapterCode': widget.chapter?.chapterCode,
                 'videoPosition' : position
               });
             });
          });
        }
      });
      hideLoader(context);
    } catch (e) {
      hideLoader(context);
      //   AppMessage.errorMessage("$e");
    }
  }

  getModelList(String chapterCode) {
    showLoader(context);
    bloc
        .getModelList(
            chapterCode: chapterCode,
            topicCode: "",
            subTopicCode: "",
            type: "chapter",
            userCode: SessionManager.instance.userModel.userCode ?? "")
        .then((value) {
      hideLoader(context);
    }, onError: (error) {
      hideLoader(context);
      AppMessage.errorMessage(error);
    });
  }
}
