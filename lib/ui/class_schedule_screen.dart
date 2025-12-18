import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:robomate/bloc/class_schedule_bloc.dart';
import 'package:mtcomman/helpers/app_message.dart';
import 'package:mtcomman/models/lecture_model.dart';
import 'package:mtcomman/models/product_content_details_model.dart';
import 'package:robomate/ui/widgets/class_scheduler_item_container.dart';
import 'package:mtcomman/utils/enums/sub_scription_type.dart';
import 'package:mtcomman/utils/session_manager.dart';
import 'package:mtcomman/utils/utils.dart';

import '../bloc/schedule_bloc.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/models/subject_test_summary_model.dart';
import 'package:mtcomman/models/subjective_answer_sheet_model.dart';
import 'package:mtcomman/models/test_model.dart';
import '../routes/routes.dart';
import 'package:mtcomman/utils/enums/switch_test.dart';
import '../utils/listener/scheduler_click_listener.dart';

class ClassScheduleScreen extends BasePage {
  const ClassScheduleScreen({super.key});

  @override
  State<ClassScheduleScreen> createState() => _ClassScheduleScreenState();
}

class _ClassScheduleScreenState extends BaseState<ClassScheduleScreen>
    implements SchedulerClickListener {
  String? type;
  LectureModel? lecture;
  LectureModel? studLecture;

  late ClassScheduleBloc bloc;

  final DateFormat formatterHMMA = DateFormat('h:mm a');
  final DateFormat formatterHHMMA = DateFormat('h:mm a');

  final DateFormat formatterYYYYMMDD = DateFormat('yyyy-MM-dd HH:mm');
  final DateFormat formatterDDMMMMYYYY = DateFormat('dd MMM yyyy');

  final List<List<dynamic>> _companies = [
    ["11", 'Select'],
    ["12", 'Not well'],
    ["13", 'Out of town'],
    ["14", 'Attending school/college lecture'],
    ["15", 'Personal reason'],
    ["06", 'Others'],
  ];

  late List<DropdownMenuItem<String>> _dropdownMenuItems;
  late String _selectedItem;

  @override
  void initState() {
    bloc = context.read<ClassScheduleBloc>();
    _dropdownMenuItems = buildDropdownMenuItems(_companies);
    _selectedItem = _dropdownMenuItems[0].value!;

    Future.delayed(const Duration(milliseconds: 100)).then((value) {
      bloc.iniDataLoad();
    });

    super.initState();
  }

  List<DropdownMenuItem<String>> buildDropdownMenuItems(
      List<List<dynamic>> itemsList) {
    List<DropdownMenuItem<String>>? items = [];
    for (List<dynamic> item in itemsList) {
      items.add(
        DropdownMenuItem(
          value: item.elementAt(0).toString(),
          child: Text(
            item.elementAt(1).toString(),
            style:
                const PoppinsTextStyle.medium(color: Colors.black87).size14(),
          ),
        ),
      );
    }
    return items;
  }

  void onChangeDropdownItem(String? selectedItem, ClassScheduleState state) {
    if (selectedItem != null) {
      AppMessage.showContentTokenDialog(
          context: context,
          cancelCallback: () {
            Navigator.pop(context);
          },
          okayCallback: (text) async {
            var batchCode = SessionManager.instance.listBatchModel
                    .elementAtOrNull(0)
                    ?.batchCode ??
                "";
            var centerCode = SessionManager.instance.userModel.centerCode ?? "";
            var batchCodeFromLocal = bloc.lectureBatchCode;
            if (batchCodeFromLocal != null) {
              batchCode = batchCodeFromLocal;
            }
            await bloc.insertStudentLectureAttendanceDetails(
                lectureID: Utils.getUniqueID(
                    SessionManager.instance.userModel.userCode ?? "",
                    "ACT-ATTENDENCE-ID"),
                userCode: SessionManager.instance.userModel.userCode ?? "",
                lectureDetailsCode: state.lecture?.lectureCode ?? "",
                status: "AB",
                inTime: "",
                outTime: "",
                reasonCode: selectedItem,
                reason: text,
                createdOn: formatterYYYYMMDD.format(DateTime.now()),
                centerCode: centerCode,
                batchCode: batchCode,
                sync: 0);

            Navigator.pop(context);
          });
      setState(() {
        _selectedItem = selectedItem;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ClassScheduleBloc, ClassScheduleState>(
        bloc: bloc,
        builder: (context, state) {
          return Scaffold(
            appBar: appBar(state),
            body: body(state),
          );
        });
  }

  appBar(ClassScheduleState state) {
    return AppBar(
      backgroundColor: lightYellow,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
        onPressed: () {
          Navigator.pop(context);
        },
      ),
      title: Text(
        "${state.lessonType} Schedule",
        style: PoppinsTextStyle.medium(color: HexColor.fromHex("#50726E52"))
            .size16(),
      ),
      actions: [
        if (state.startDate != null && state.endDate != null)
          Text(formatterDDMMMMYYYY.format(state.startDate!),
              style:
                  PoppinsTextStyle.medium(color: HexColor.fromHex("#50726E52"))
                      .size16()),
        IconButton(
          icon: const Icon(
            Icons.cloud_sync,
            color: Colors.white,
          ),
          onPressed: () {},
        )
      ],
    );
  }

  Widget body(ClassScheduleState state) {
    return Container(
      margin: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildCSInfoContainer(state),
          const SizedBox(
            height: 10,
          ),
          if (state.attendanceVisible == true) buildAttendance(state),
          const SizedBox(
            height: 10,
          ),
          if (state.spinReason == true) buildDropDownContainer(state),
          const SizedBox(
            height: 10,
          ),
          buildClassScheduleList(state)
        ],
      ),
    );
  }

  Widget buildCSInfoContainer(ClassScheduleState state) {
    return Container(
      padding: EdgeInsets.all(20),
      color: lightYellow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(state.lecture?.lessonPlan?.lessonPlanDisplayName ?? "",
              style:
                  PoppinsTextStyle.medium(color: HexColor.fromHex("#50726E52"))
                      .size14()),
          Text(state.lecture?.subjectDisplayName ?? "",
              style:
                  PoppinsTextStyle.medium(color: HexColor.fromHex("#50726E52"))
                      .size14()),
          const SizedBox(
            height: 15,
          ),
          if (state.teacherVisible == true)
            Text(state.lecture?.teacherName ?? "",
                style: PoppinsTextStyle.medium(
                        color: HexColor.fromHex("#50726E52"))
                    .size14()),
          const SizedBox(
            height: 15,
          ),
          if (state.locationVisible == true) buildLocation(state)
        ],
      ),
    );
  }

  Widget buildLocation(ClassScheduleState state) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Text(
            " Location : ${SessionManager.instance.userModel.centerName ?? ""}",
            style: PoppinsTextStyle.medium(color: HexColor.fromHex("#50726E52"))
                .size14()),
        const Spacer(),
        Text(
            "${formatterHMMA.format(state.startDate ?? DateTime.now()).toString()}-${formatterHMMA.format(state.endDate ?? DateTime.now()).toString()}",
            style: PoppinsTextStyle.medium(color: HexColor.fromHex("#50726E52"))
                .size14())
      ],
    );
  }

  Widget buildAttendance(ClassScheduleState state) {
    return Column(
      children: [
        Text(
            studLecture?.feedback == null
                ? studLecture?.inTime != null
                    ? "Attendance :"
                    : ""
                : "Attendance : Absent (${studLecture?.feedback})",
            style: PoppinsTextStyle.medium(color: HexColor.fromHex("#50726E52"))
                .size14()),
        const SizedBox(
          height: 10,
        ),
        if (state.inContainerVisible == true) buildAttendanceIn(state),
        const SizedBox(
          height: 10,
        ),
        if (state.outContainerVisible == true) buildAttendanceOut(state),
        const SizedBox(
          height: 10,
        ),
        if (state.unStableContainerVisible == true) buildAttendanceUnable(state)
      ],
    );
  }

  Widget buildAttendanceIn(ClassScheduleState state) {
    final TextStyle defaultStyle = DefaultTextStyle.of(context).style;

    return InkWell(
      onTap: state.inContainerClickable == true
          ? () {
              inContainerTap(state);
            }
          : null,
      child: RichText(
        text: TextSpan(
          style: DefaultTextStyle.of(context).style,
          children: [
            const TextSpan(
              text: "õ",
              style: TextStyle(fontFamily: 'Robo', fontSize: 25),
            ),
            TextSpan(
              text: '  In   ',
              style: const PoppinsTextStyle.semiBold().size14(),
            ),
            if (studLecture?.inTime != null)
              TextSpan(
                text:
                    'In Time: ${getTimeInFormatKMMA(studLecture?.inTime ?? "")}',
                style: const PoppinsTextStyle.semiBold().size14(),
              ),
          ],
        ),
      ),
    );
  }

  Widget buildAttendanceOut(ClassScheduleState state) {
    final TextStyle defaultStyle = DefaultTextStyle.of(context).style;

    return InkWell(
      onTap: state.outContainerClickable == true
          ? () {
              outContainerTap(state);
            }
          : null,
      child: RichText(
        text: TextSpan(
          children: [
            const TextSpan(
              text: "õ",
              style: TextStyle(fontFamily: 'Robo', fontSize: 25),
            ),
            TextSpan(
              text: '  Out   ',
              style: const PoppinsTextStyle.semiBold().size14(),
            ),
            if (studLecture?.outTime != null)
              TextSpan(
                text:
                    ' Out Time: ${formatterHHMMA.format(state.endDate ?? DateTime.now())}',
                style: const PoppinsTextStyle.semiBold().size14(),
              ),
          ],
        ),
      ),
    );
  }

  Widget buildAttendanceUnable(ClassScheduleState state) {
    final TextStyle defaultStyle = DefaultTextStyle.of(context).style;

    return InkWell(
      onTap: state.unStableContainerClickable == true
          ? () {
              unStableContainerTap();
            }
          : null,
      child: RichText(
        text: TextSpan(
          style: DefaultTextStyle.of(context).style,
          children: [
            const TextSpan(
              text: "õ",
              style: TextStyle(fontFamily: 'Robo', fontSize: 25),
            ),
            if (studLecture?.outTime != null)
              TextSpan(
                text:
                    ' Unable Time: ${getTimeInFormatKMMA(studLecture?.outTime ?? "")}',
                style: const PoppinsTextStyle.semiBold().size14(),
              ),
          ],
        ),
      ),
    );
  }

  Widget buildDropDownContainer(ClassScheduleState state) {
    return DropdownButton(
      value: _selectedItem,
      items: _dropdownMenuItems,
      onChanged: (value) {
        onChangeDropdownItem(value, state);
      },
    );
  }

  Widget buildClassScheduleList(ClassScheduleState state) {
    return ListView.builder(
        itemCount: state.classSchedulerList?.length,
        itemBuilder: (context, index) {
          return ClassSchedulerItem(
            item: state.classSchedulerList?.elementAt(index),
            listner: this,
          );
        });
  }

  inContainerTap(ClassScheduleState state) {
    bloc.inContainerHandle(state.endDate);
  }

  outContainerTap(ClassScheduleState state) {
    bloc.outContainerHandle(state.endDate);
  }

  unStableContainerTap() {
    bloc.onStableContainerHandle();
  }

  String getTimeInFormatKMMA(String date) {
    String time = "";
    try {
      var _date = formatterYYYYMMDD.parse(date);
      time = formatterHMMA.format(_date).toString();
    } catch (e) {}
    return time;
  }

  @override
  void schedulerTestClick(ProductContentDetailModel? model, bool isTest) async {
    pref.testType = SwitchTest.NORMAL.getString;

    var userCode = SessionManager.instance.userModel.userCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    if (model?.isAssessment?.isNotEmpty ?? false) {
      if ((model!.isAssessment.toString().equalsIgnoreCase("1") ||
          model.isAssessment.toString().equalsIgnoreCase("True"))) {
        if (SessionManager.instance.selectedProduct.subscriptionType
            .toString()
            .equalsIgnoreCase(SubScriptionType.PRIMIUM.getStringName)) {
          goToFeaturePremiumScreen();
        } else if (model.testCategoryName
            .toString()
            .equalsIgnoreCase("Objective")) {
          if (isTest) {
            goToTestWelcomeScreen(model, isTest);
          } else {
            TestModel? test = await bloc.getTestCodeWiseTestList(model, isTest);
            if (test != null) {
              gotToTestDisplayScreen(model, test, isTest);
            }
          }
        } else {
          bool isSubjectiveTestUploaded =
              await bloc.isSubjectiveTestUploaded(model.testCode) ?? false;

          if (isSubjectiveTestUploaded) {
            if (!isTest) {
              SubjectiveTestSummaryModel? summeryData =
                  await bloc.getSubjectiveAnswerSummeryVo(model.testCode);
              summeryData
                  ?.setProductContentName(model.productContentDisplayName);
              List<SubjectiveAnswerSheetModel>? subAnswer =
                  await bloc.getSubjectiveAnswersheetList(
                      model.testCode ?? '', model.contentTypeCode ?? '');

              bool isCorrectionDataAvailable = false;
              if (subAnswer != null) {
                for (var subjective in subAnswer) {
                  if (subjective.correctionDetails?.isNotEmpty ?? false) {
                    isCorrectionDataAvailable = true;
                    break;
                  }
                }
              }

              if (isCorrectionDataAvailable) {
                goToSubjectAnswerView(summeryData);
              } else {
                bloc
                    .getCorrectedAnswerDetails(testSummary: summeryData)
                    .then((value) {
                  if (value == true) {
                    goToSubjectAnswerView(summeryData);
                  } else {
                    AppMessage.errorMessage(
                        "Paper correction data not available.");
                  }
                });
              }
            } else {
              goToAnswerUploadScreen(model);
            }
          } else {
            goToAnswerUploadScreen(model);
          }
        }
      } else {
        // AV Lecture
        goToVideoScreen();
      }
    }
  }

  goToTestWelcomeScreen(ProductContentDetailModel model, bool isTest) {
    Navigator.pushNamed(context, Routes.testWelcomeScreen, arguments: {
      "noOfQuestion": model.dimension2Value,
      "testCategory": model.testCategoryName,
      "chapterCode": model.chapterCode,
      "testDisplayName": model.productContentDisplayName,
      "contentTypeCode": model.contentTypeCode,
      "testCode": model.contentTypeCode,
      "productContentCode": model.productContentCode,
      "duration": int.parse(model.dimension3Value ?? "0"),
      "isTest": isTest,
      "testTypeCode": model.contentTypeCode,
      "solutionStatus": model.solutionStatus,
      "isquestionChanged": model.isQuestionUpdated
    });
  }

  gotToTestDisplayScreen(
      ProductContentDetailModel model, TestModel test, bool isTest) {
    AppLogger.log("gotToTestDisplayScreen");
  }

  goToSubjectAnswerView(SubjectiveTestSummaryModel? summeryData) {
    AppLogger.log("goToSubjectAnswerView");
  }

  goToAnswerUploadScreen(ProductContentDetailModel model) {
    AppLogger.log("goToAnswerUploadScreen");
  }

  goToVideoScreen() {
    AppLogger.log("goToVideoScreen");
  }

  goToFeaturePremiumScreen() {
    List<String> str = [
      "images/groups_concept_small.png@Study Groups@Your subscription provides read only access to Study Groups." +
          "Upgrade to Premium version to get complete access.",
      "images/performance_concept_small.png@Performance Reports@It provides detailed Topic/Chapter/Subject wise performance along with rankings.  ",
      "images/schedule_concept_small.png@Time Table@It provides Day & Subject wise study schedule prepared by experienced teachers",
      "images/test_concept_small.png@Various Tests@These short tests evaluates your preparedness on each topic/subject and " +
          "provides detailed insights."
    ];

    Navigator.of(context).pushNamed(Routes.showPremiumFeatureScreen,
        arguments: {"pageViewValue": str, "position": 5});
  }
}
