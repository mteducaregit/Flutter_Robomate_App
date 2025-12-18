import 'package:cached_network_image/cached_network_image.dart';
import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:robomate/bloc/class_schedule_bloc.dart';
import 'package:robomate/bloc/schedule_bloc.dart';
import 'package:mtcomman/models/lecture_model.dart';
import 'package:robomate/ui/widgets/lesson_lecture_item_container.dart';
import 'package:robomate/ui/widgets/month_list_item_container.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../../bloc/youtube_bloc.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/models/demo_video_model.dart';
import 'package:mtcomman/helpers/app_message.dart';
import '../routes/routes.dart';
import 'package:mtcomman/utils/enums/sub_scription_type.dart';
import 'package:mtcomman/utils/session_manager.dart';
import 'class_schedule_screen.dart';

class MyScheduleScreen extends BasePage {
  const MyScheduleScreen({super.key});

  @override
  State<MyScheduleScreen> createState() => _MyScheduleScreenState();
}

class _MyScheduleScreenState extends BaseState<MyScheduleScreen>
    with TickerProviderStateMixin {
  late final TabController _tabController;
  late ScheduleBloc bloc;
  late ClassScheduleBloc cScheduleBloc;
  var type = "Home";
  DateFormat formatterYYYYMMDD = DateFormat('yyyy-MM-dd');
  DateTime now = DateTime.now();
  final List<DateTime?> _rangeDatePickerWithActionButtonsWithValue = [];

  @override
  void initState() {
    bloc = context.read<ScheduleBloc>();
    cScheduleBloc = context.read<ClassScheduleBloc>();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_handleTabSelection);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar(),
      body: BlocBuilder<ScheduleBloc, ScheduleState>(
          bloc: bloc,
          builder: (context, state) {
            return body(state);
          }),
    );
  }

  appBar() {
    return AppBar(
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.lightBlue[800],
      ),
      leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
          ),
          onPressed: () {
            Navigator.of(context).pop();
          }),
      title: Text(
        "My Schedule",
        style: PoppinsTextStyle.medium(color: Colors.white).size16(),
      ),
      backgroundColor: Colors.redAccent[700],
    );
  }

  Widget body(ScheduleState state) {
    return Column(
      children: [
        buildDateSelectorHeader(state),
        const Divider(
          color: Colors.grey,
          thickness: 1,
        ),
        buildLessonPlanDates(state),
        buildTabBar(),
        /*  if (context.deviceType() == ScreenType.tablet) buildMyScheduleRow(),*/
        buildTabBarView(state),
        buildPlanBottom()
      ],
    );
  }

  Widget buildDateSelectorHeader(ScheduleState state) {
    return Container(
      height: 50,
      width: 100.w,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            state.monthAndYear,
            style: PoppinsTextStyle.medium(color: HexColor.fromHex("#195370"))
                .size16(),
          ),
          InkWell(
            onTap: () {
              showTimePicker();
            },
            child: Text(
              "ð",
              style: TextStyle(
                  fontFamily: "Robo",
                  fontSize: 30,
                  color: HexColor.fromHex("#195370")),
            ),
          )
        ],
      ),
    );
  }

  Widget buildLessonPlanDates(ScheduleState state) {
    //  _animateToIndex(state.lessonPlanSelectedIndex ?? 0);
    return Container(
      height: 100,
      child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: state.lessonPlanDates?.length,
          itemBuilder: (context, index) {
            return InkWell(
                onTap: () {
                  handleLessonPlanTap(
                      type,
                      state.lessonPlanDates?.elementAt(index).dayMonthYear ??
                          "",
                      index);
                },
                child: MonthListItem(
                    lessonDate: state.lessonPlanDates?.elementAt(index),
                    selectedIndex: state.lessonPlanSelectedIndex,
                    index: index));
          }),
    );
  }

  Widget buildTabBar() {
    return Container(
      height: 50,
      child: TabBar(
          labelColor: HexColor.fromHex("#195370"),
          indicatorColor: HexColor.fromHex("#195370"),
          unselectedLabelColor: Colors.grey,
          controller: _tabController,
          tabs: const <Widget>[
            Tab(text: "Home"),
            Tab(text: "Class"),
          ]),
    );
  }

  Widget buildMyScheduleRow() {
    return InkWell(
      onTap: () {
        goToRoboLearningScreen();
      },
      child: SizedBox(
        height: 20,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Text(
              "Schedule",
              style: PoppinsTextStyle.medium(color: Colors.blueAccent).size16(),
            ),
            Text(
              ">",
              style: TextStyle(fontFamily: "Robo", fontSize: 25),
            )
          ],
        ),
      ),
    );
  }

  Widget buildTabBarView(ScheduleState state) {
    return Flexible(
      child: TabBarView(
        controller: _tabController,
        children: <Widget>[
          state.lessonType == "Home"
              ? buildHomeTabView(state)
              : buildClassTabView(state)
        ],
      ),
    );
  }

  Widget buildHomeTabView(ScheduleState state) {
    return state.lessonLecture != null
        ? state.lessonLecture!.isNotEmpty
            ? ListView.builder(
                itemCount: state.lessonLecture?.length,
                itemBuilder: (context, index) {
                  return InkWell(
                    onTap: () {
                      handleLessonTap(state.lessonLecture?.elementAt(index));
                    },
                    child: LessonLectureItem(
                        lesson: state.lessonLecture?.elementAt(index),
                        type: type,
                        selectedDate: state.selectedDate),
                  );
                })
            : buildEmptyContainer()
        : buildEmptyContainer();
  }

  Widget buildClassTabView(ScheduleState state) {
    return state.lessonLecture != null
        ? state.lessonLecture!.isNotEmpty
            ? ListView.builder(
                itemCount: state.lessonLecture?.length,
                itemBuilder: (context, index) {
                  return InkWell(
                    onTap: () {
                      handleLessonTap(state.lessonLecture?.elementAt(index));
                    },
                    child: LessonLectureItem(
                        lesson: state.lessonLecture?.elementAt(index),
                        type: type,
                        selectedDate: state.selectedDate),
                  );
                })
            : buildEmptyContainer()
        : buildEmptyContainer();
  }

  Widget buildPlanBottom() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        TextButton(
          onPressed: () {
            handleTodayButton();
          },
          child: Text(
            "Today",
            style: PoppinsTextStyle.medium().size14(),
          ),
        ),

        /* OutlinedButton(
            onPressed: () {
              handleTodayButton();
            },
            child: Text(
              "Today",
              style: PoppinsTextStyle.medium().size14(),
            )),*/
        buildPlanedText(),
        buildCompletedText()
      ],
    );
  }

  Widget buildPlanedText() {
    return Row(
      children: [
        Container(
          color: HexColor.fromHex("#1983a5"),
          child: SizedBox(
            height: 8,
            width: 8,
          ),
        ),
        SizedBox(
          width: 5,
        ),
        Text(
          "Planed",
          style: PoppinsTextStyle.medium().size14(),
        )
      ],
    );
  }

  Widget buildCompletedText() {
    return Row(
      children: [
        Container(
          color: HexColor.fromHex("#dd849e"),
          child: const SizedBox(
            height: 8,
            width: 8,
          ),
        ),
        const SizedBox(
          width: 5,
        ),
        Text(
          "Completed",
          style: PoppinsTextStyle.medium().size14(),
        )
      ],
    );
  }

  Widget buildEmptyContainer() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          "d",
          style: TextStyle(
              fontFamily: "Robo",
              fontSize: 50,
              color: HexColor.fromHex("#91a0b5")),
        ),
        Text(
          "No lecture scheduled for this date.",
          style: PoppinsTextStyle.medium().size16(),
        )
      ],
    );
  }

  void _handleTabSelection() async {
    if (_tabController.index == 0) {
      type = "Home";
      await bloc.getLessons(type);
      setState(() {});
    } else {
      type = "Class";
      if (SessionManager.instance.selectedProduct.getSubscriptionType() ==
          SubScriptionType.PRIMIUM.getStringName) {
        type = "Home";
      } else {
        await bloc.getLessons(type);
        setState(() {});
      }
    }
  }

  handleTodayButton() {
    pref.calenderSelectedDate = formatterYYYYMMDD.format(now);
    bloc.initData();
  }

  handleLessonPlanTap(String type, String date, int index) {
    bloc.selectDate(type, date, index);
  }

  handleLessonTap(LectureModel? lecture) async {
    if (!(lecture?.isCancelled == true)) {
      var studLecture =
          await bloc.getStudentLectureDetails(lecture?.lectureCode ?? "");

      goToClassSchedule(studLecture, lecture);
    }
  }

  goToClassSchedule(
    LectureModel? studlecture,
    LectureModel? lecture,
  ) async {
    String contentTypeCode;
    if (type.equalsIgnoreCase("Home")) {
      contentTypeCode = "CLOC01";
    } else {
      contentTypeCode = "CLOC02";
    }
    AppLogger.log("goToClassSchedule  : ${type}");
/*    arguments: {
      "type": type,
    "ContentTypeCode": contentTypeCode,
    "studentLecture": studlecture,
    "lecture": lecture
  }*/
    await cScheduleBloc
        .goToClassSchedule(type, contentTypeCode, studlecture, lecture)
        .then((value) {
      if (value) {
        Navigator.of(context).pushNamed(Routes.classScheduleScreen);
      }
    });
  }

  goToShowPremiumFeatureScreen() {
    Navigator.of(context).pushNamed(Routes.myScheduleScreen);
  }

  goToRoboLearningScreen() {
    Navigator.of(context).pushNamed(Routes.myScheduleScreen);
  }

  showTimePicker() {
    final config = CalendarDatePicker2WithActionButtonsConfig(
        calendarType: CalendarDatePicker2Type.single,
        disableModePicker: true,
        currentDate: now);
    AppMessage.showTimePicker(context,
        initValue: _rangeDatePickerWithActionButtonsWithValue,
        config: config, valueChanged: (date) async {
      await bloc.calenderPick(date.first, type);
    });
  }
}
