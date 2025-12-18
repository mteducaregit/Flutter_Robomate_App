import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/models/chapter_model.dart';
import 'package:mtcomman/utils/session_manager.dart';

import '../../bloc/subject_details/test_bloc.dart';
import '../../bloc/subject_details/test_list_bloc.dart';
import 'package:mtcomman/helpers/app_message.dart';
import '../../klt/features/chapters/bloc/chapters_test_bloc.dart';
import '../../routes/routes.dart';

class TestListItemContainer extends BasePage {
  final ChapterModel? chapter;

  const TestListItemContainer({Key? key, required this.chapter})
      : super(key: key);

  @override
  State<TestListItemContainer> createState() => _TestListItemContainer();
}

class _TestListItemContainer extends BaseState<TestListItemContainer> {
  Color? subjectColor = HexColor.fromHex("#478fcc");
  TestBloc? bloc;
  int selected = 0;
  late TestListBloc testListBloc;

  @override
  void initState() {
    testListBloc = context.read<TestListBloc>();
    bloc = context.read<TestBloc>();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TestBloc, TestState>(
        bloc: bloc,
        builder: (context, state) {
          final percentage = widget.chapter?.avPercentage ?? 0.0;
          final percentageText = percentage.toStringAsFixed(2);

          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: InkWell(
              onTap: () {
                chapterItemHandler(widget.chapter?.chapterCode);
              },
              child: Column(
                children: [
                  Row(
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
                              backgroundImage: const AssetImage(
                                  "assets/images/circular.png"),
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
                    width: 75.w,
                    child: Row(
                      children: [
                        Expanded(
                          child: LinearProgressIndicator(
                            value: (widget.chapter!.avPercentage! / 100),
                            valueColor: AlwaysStoppedAnimation<Color>(
                                HexColor.fromHex(SessionManager.instance
                                        .selectedSubject?.subjectColor ??
                                    "")),
                            color: HexColor.fromHex(SessionManager.instance
                                        .selectedSubject?.subjectColor ??
                                    "")
                                .withOpacity(0.5),
                            backgroundColor: HexColor.fromHex(SessionManager
                                        .instance
                                        .selectedSubject
                                        ?.subjectColor ??
                                    "")
                                .withOpacity(0.5),
                            semanticsLabel: 'Linear progress indicator',
                          ),
                        ),
                        hSpace(2.w),
                        Text(
                          "$percentageText%",
                          style:
                              const PoppinsTextStyle.medium(color: Colors.grey)
                                  .size14(),
                        )
                      ],
                    ),
                  ),
                  Divider()
                ],
              ),
            ),
          );
        });
  }

/*  Widget buildChapterModuleItem(ChapterModuleModel item) {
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
  }*/

  chapterItemHandler(String? chapterCode) {
    testListBloc
        .checkAvailableTestForTab(chapterCode: chapterCode)
        .then((value) {
      if (value.isNotEmpty) {
        if (context.deviceType() == ScreenType.mobile) {
          AppLogger.debug(
              tag: "lee.bal.item.click.mobile",
              message: "$value : $chapterCode");
          goToTestChapterListScreen(chapterCode: chapterCode ?? "");
        } else {
          AppLogger.debug(
              tag: "lee.bal.item.click.tablet",
              message: "$value : $chapterCode");
          BlocProvider.of<KTChaptersBloc>(context).add(
            KTChaptersDataEvent(
                chapterCode: chapterCode ?? '', availableTest: value),
          );
        }
      }
    });
  }

  getModelList(String chapterCode) {
    showLoader(context);
    bloc
        ?.getModelList(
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

  goToTestChapterListScreen({required String chapterCode}) {
    SessionManager.instance.chapterCode = chapterCode;
    Navigator.pushNamed(context, Routes.testChapterListScreen);
  }
}
