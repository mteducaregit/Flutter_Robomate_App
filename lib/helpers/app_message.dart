import 'dart:io';

import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:overlay_support/overlay_support.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:robomate/bloc/subject_details/video_play_bloc.dart';
import 'package:robomate/bloc/sync_bloc.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/helpers/widgets/app_textfield.dart';
import 'package:robomate/helpers/widgets/checkBox.dart';
import 'package:robomate/models/VNoteModel.dart';
import 'package:robomate/models/revision_model.dart';
import 'package:sprintf/sprintf.dart';
import 'package:sqflite/sqflite.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../bloc/base_bloc.dart';
import '../bloc/filter_bloc.dart';
import '../klt/util/rate_dialog.dart';
import '../ui/widgets/information_dialog.dart';
import '../ui/widgets/revision_add_layout_container.dart';
import '../ui/widgets/test_option_radio.dart';
import '../ui/widgets/vNote_dialog_view.dart';
import '../utils/enums/dynamic_test_filter.dart';
import '../utils/enums/performance_test_filter.dart';
import '../utils/extensions.dart';
import '../utils/mt_constants.dart';
import '../utils/session_manager.dart';
import '../utils/utils.dart';
import 'db_helper/course_db_helper.dart';

class AppMessage {
  static errorMessage(String message) {
    AppLogger.log(message);
    showSimpleNotification(Text(message),
        leading: const Icon(Icons.warning_amber),
        background: Colors.red,
        position: NotificationPosition.top);
  }

  static successMessage(String message) {
    showSimpleNotification(Text(message),
        leading: const Icon(Icons.check),
        background: Colors.green,
        position: NotificationPosition.top);
  }

  static webViewDialog({
    required BuildContext context,
    required String url,
    required WebViewController webViewController,
    required String? buttonName,
    bool barrierDismissible = true,
    required VoidCallback onPressedCallback,
  }) {
    webViewController.setBackgroundColor(Colors.white);
    showDialog(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (BuildContext context) {
        return PopScope(
          canPop: false, // prevent back
          child: AlertDialog(
            backgroundColor: Colors.white,
            contentPadding:
                const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
            surfaceTintColor: Colors.white,
            content: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 40.h,
                  width: double.maxFinite,
                  child: WebViewWidget(
                    controller: webViewController..loadRequest(Uri.parse(url)),
                  ),
                ),
                SizedBox(
                  height: 1.h,
                ),
                TextButton(
                    onPressed: () async {
                      Navigator.pop(context);
                      onPressedCallback();
                    },
                    child: Text(buttonName.toString(),
                        style: const PoppinsTextStyle.semiBold().size14())),
              ],
            ),
          ),
        );
      },
    );
  }

  static void showAlertDialog(
    BuildContext context, {
    required String title,
    required String content,
    required String positiveButtonText,
    String? negativeButtonText,
    Function? onPositivePressed,
    Function? onNegativePressed,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return PopScope(
          canPop: false, // prevent back
          child: AlertDialog(
            surfaceTintColor: Colors.white,
            backgroundColor: Colors.white,
            title: Text(title),
            content: Text(content),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            actions: <Widget>[
              if (negativeButtonText != null)
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    if (onNegativePressed != null) onNegativePressed();
                  },
                  child: Text(negativeButtonText),
                ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  if (onPositivePressed != null) onPositivePressed();
                },
                child: Text(positiveButtonText),
              ),
            ],
          ),
        );
      },
    );
  }

  static void showSingleButtonWithIconAlertDialog(
    BuildContext context, {
    required String title,
    required String content,
    required String iconText,
    String? buttonText,
    Function? onPositivePressed,
  }) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return PopScope(
          child: AlertDialog(
            surfaceTintColor: Colors.white,
            backgroundColor: Colors.white,
            icon: Center(
              child: Text(
                iconText,
                style: TextStyle(fontFamily: 'Robo', fontSize: 50),
              ),
            ),
            title: Text(title),
            content: Text(content),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            actions: <Widget>[
              if (buttonText != null)
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    if (onPositivePressed != null) onPositivePressed();
                  },
                  child: Text(
                    buttonText,
                    style: PoppinsTextStyle.medium(color: Colors.greenAccent)
                        .size14(),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  static void showMySubscriptionAlertDialog(
    BuildContext context, {
    required String title,
    required String? content1,
    required String? content2,
    String? content3,
    required String iconText,
    String? buttonText,
    Function? onPositivePressed,
  }) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20.0)), //this right here
          child: Container(
            height: 250,
            padding: EdgeInsets.all(10),
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Text(
                        title,
                        style: PoppinsTextStyle.medium().size18(),
                      ),
                      Spacer(),
                      InkWell(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: Text(
                          iconText,
                          style: TextStyle(fontFamily: 'Robo', fontSize: 20),
                        ),
                      )
                    ],
                  ),
                  Text(
                    content1 ?? "",
                    style: PoppinsTextStyle.medium().size16(),
                  ),
                  Text(
                    content2 ?? "",
                    style: PoppinsTextStyle.medium().size16(),
                  ),
                  content3 != null
                      ? Text(
                          content3,
                          style: PoppinsTextStyle.medium().size16(),
                        )
                      : SizedBox(height: 0),
                  Center(
                    child: MaterialButton(
                        minWidth: 150,
                        height: 50,
                        onPressed: () {
                          Navigator.of(context).pop();
                          if (onPositivePressed != null) onPositivePressed();
                        },
                        child: Text(
                          buttonText!,
                          style: TextStyle(color: Colors.white),
                        ),
                        color: Colors.green),
                  )
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  static void showTestFilterAlertDialog(
    BuildContext context, {
    required FilterBloc bloc,
    String? positiveButtonText,
    String? negativeButtonText,
    Function? onPositivePressed,
    Function? onNegativePressed,
    required Function? Function(FilterBloc bloc) onTimePickerPressed,
  }) {
    //  FilterBloc bloc = FilterBloc();

    Widget groupFirstCheckBox(FilterState state) {
      return Container(
        color: Colors.grey.shade300,
        child: Column(children: [
          LinkedLabelCheckbox(
            label: '${DynamicTestFilter.ATTEMPTED.getName}',
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            value: state.isAttemptedChecked ?? false,
            onChanged: (bool newValue) {
              bloc.changeCheckedBoxValue(DynamicTestFilter.ATTEMPTED, newValue);
            },
          ),
          LinkedLabelCheckbox(
            label: '${DynamicTestFilter.UNATTEMPTED.getName}',
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            value: state.isUnAttemptedChecked ?? false,
            onChanged: (bool newValue) {
              bloc.changeCheckedBoxValue(
                  DynamicTestFilter.UNATTEMPTED, newValue);
            },
          )
        ]),
      );
    }

    Widget groupSecondCheckBox(FilterState state) {
      return Container(
        color: Colors.grey.shade300,
        child: Column(children: [
          LinkedLabelCheckbox(
            label: '${DynamicTestFilter.OBJECTIVE.getName}',
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            value: state.isObjectiveChecked ?? false,
            onChanged: (bool newValue) {
              bloc.changeCheckedBoxValue(DynamicTestFilter.OBJECTIVE, newValue);
            },
          ),
          LinkedLabelCheckbox(
            label: '${DynamicTestFilter.SUBJECTIVE.getName}',
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            value: state.isSubjectiveChecked ?? false,
            onChanged: (bool newValue) {
              bloc.changeCheckedBoxValue(
                  DynamicTestFilter.SUBJECTIVE, newValue);
            },
          ),
        ]),
      );
    }

    Widget groupRadioBox(FilterState state) {
      return Column(
        children: [
          TestOptionRadio(
            text: "${DynamicTestFilter.LASTWEEK.getName}",
            index: 1,
            selectedButton: state.selectedButton,
            press: (val) {
              bloc.changeCheckedBoxValue(DynamicTestFilter.LASTWEEK, true);
            },
          ),
          TestOptionRadio(
              text: "${DynamicTestFilter.LASTMONTH.getName}",
              index: 2,
              selectedButton: state.selectedButton,
              press: (val) {
                bloc.changeCheckedBoxValue(DynamicTestFilter.LASTMONTH, true);
              }),
          TestOptionRadio(
              text: "${DynamicTestFilter.CUSTOM.getName}",
              index: 3,
              selectedButton: state.selectedButton,
              press: (val) {
                bloc.changeCheckedBoxValue(DynamicTestFilter.CUSTOM, true);
              }),
        ],
      );
    }

    Widget datesTextContainer(FilterState state) {
      return InkWell(
        onTap: () {
          if (onTimePickerPressed != null && state.isAllChecked == false) {
            AppLogger.log("timePicker open");
            onTimePickerPressed(bloc);
          } else {
            null;
          }
        },
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  flex: 1,
                  child: Text(
                    "From",
                    style: PoppinsTextStyle.medium().size16(),
                  ),
                ),
                const SizedBox(
                  width: 10,
                ),
                Expanded(
                  flex: 4,
                  child: ReadOnlyTextField(
                    isReadOnly: true,
                    controller: bloc.fromDateController,
                    keyboardType: TextInputType.text,
                    hintText: state.labelText,
                  ),
                )
              ],
            ),
            Row(
              children: [
                Expanded(
                  flex: 1,
                  child: Text(
                    "To",
                    style: PoppinsTextStyle.medium().size16(),
                  ),
                ),
                const SizedBox(
                  width: 10,
                ),
                Expanded(
                  flex: 4,
                  child: ReadOnlyTextField(
                    isReadOnly: true,
                    controller: bloc.toDateController,
                    keyboardType: TextInputType.text,
                    hintText: state.labelText,
                  ),
                )
              ],
            ),
          ],
        ),
      );
    }

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return BlocBuilder<FilterBloc, FilterState>(
            bloc: bloc,
            builder: (context, state) {
              return AlertDialog(
                title: Text(
                  "Filter By",
                  style: const PoppinsTextStyle.medium().size16(),
                ),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LinkedLabelCheckbox(
                        label: '${DynamicTestFilter.ALL.getName}',
                        padding: const EdgeInsets.symmetric(horizontal: 20.0),
                        value: state.isAllChecked ?? false,
                        onChanged: (bool newValue) {
                          bloc.changeCheckedBoxValue(DynamicTestFilter.ALL,
                              !(state.isAllChecked ?? true));
                        },
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      groupFirstCheckBox(state),
                      const SizedBox(
                        height: 10,
                      ),
                      groupSecondCheckBox(state),
                      const SizedBox(
                        height: 10,
                      ),
                      groupRadioBox(state),
                      datesTextContainer(state)
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      if (onNegativePressed != null) onNegativePressed();
                    },
                    child: Text(
                      negativeButtonText!,
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      if (onPositivePressed != null) onPositivePressed();
                    },
                    style: ElevatedButton.styleFrom(
                        shape: StadiumBorder(),
                        backgroundColor: Colors.blueAccent),
                    child: Text(
                      positiveButtonText!,
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              );
            });
      },
    );
  }

  static void showTimePicker(BuildContext context,
      {required initValue,
      required config,
      required Function(List<DateTime?> dates) valueChanged}) {
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return Dialog(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CalendarDatePicker2WithActionButtons(
                  config: config,
                  value: initValue,
                  onValueChanged: (dates) {
                    valueChanged(dates);
                  },
                  onOkTapped: () {
                    Navigator.pop(context);
                  },
                  onCancelTapped: () {
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          );
        });
  }

  static void showAddRevisionListDialog(
      BuildContext context, bool isRemoveInRevision) {
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return Dialog(
            child: RevisionAddLayoutContainer(isRemoveInRevision),
          );
        });
  }

  static void showContentTokenDialog(
      {required BuildContext context,
      required VoidCallback? cancelCallback,
      required Future<void> Function(String text) okayCallback}) {
    final TextEditingController contentController = TextEditingController();

    showDialog(
        context: context,
        builder: (BuildContext context) {
          return Dialog(
            child: Container(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Content Token",
                      style: const PoppinsTextStyle.bold(color: Colors.black87)
                          .size16(),
                    ),
                    SizedBox(
                      width: 200,
                      child: TextField(
                        minLines: 1,
                        maxLines: 12,
                        toolbarOptions: ToolbarOptions(
                          copy: false,
                          cut: false,
                          paste: false,
                          selectAll: false,
                        ),
                        enableInteractiveSelection: false,
                        controller: contentController,
                        decoration: const InputDecoration(
                          hintText: 'Enter content token no.',
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        InkWell(
                          onTap: cancelCallback,
                          child: Text(
                            "Cancel",
                            style: const PoppinsTextStyle.medium(
                                    color: Colors.black87)
                                .size18(),
                          ),
                        ),
                        const SizedBox(width: 20),
                        InkWell(
                          onTap: () async {
                            await okayCallback(contentController.text);
                          },
                          child: Text(
                            "Ok",
                            style: const PoppinsTextStyle.medium(
                                    color: Colors.orange)
                                .size18(),
                          ),
                        )
                      ],
                    )
                  ],
                )),
          );
        });
  }

  static void showDownloadPopup({
    required BuildContext context,
    required String content,
    required SyncBloc bloc,
  }) {
    String subjectUpdateValue = "0";
    String subjectDeleteValue = "0";

    String chapterUpdateValue = "0";
    String chapterDeleteValue = "0";

    String topicUpdateValue = "0";
    String topicDeleteValue = "0";

    String subTopicUpdateValue = "0";
    String subTopicDeleteValue = "0";

    String moduleUpdateValue = "0";
    String moduleDeleteValue = "0";

    String lessonUpdateValue = "0";
    String lessonDeleteValue = "0";

    String updateDBVersion = "1.0";
    try {
      List<String> arrString = content.split("#");
      if (arrString[1].length > 0) {
        List<String> downloadDestils = arrString[1].split(",");
        subjectUpdateValue = downloadDestils[0];
        subjectDeleteValue = downloadDestils[1];

        chapterUpdateValue = downloadDestils[2];
        chapterDeleteValue = downloadDestils[3];

        topicUpdateValue = downloadDestils[4];
        topicDeleteValue = downloadDestils[5];

        subTopicUpdateValue = downloadDestils[6];
        subTopicDeleteValue = downloadDestils[7];

        moduleUpdateValue = downloadDestils[8];
        moduleDeleteValue = downloadDestils[9];

        lessonUpdateValue = downloadDestils[10];
        lessonDeleteValue = downloadDestils[11];
        bloc.updatedDBVersion = downloadDestils[12];
      }

      List<String> noOfTest = arrString[0].split(",");
      String testCode;
      for (String _testCode in arrString) {
        testCode = _testCode;

        if (testCode.contains("[")) {
          testCode = testCode.replaceAll("[", "");
        }
        if (testCode.contains("]")) {
          testCode = testCode.replaceAll("]", "");
        }
        String baseUrl =
            SessionManager.instance.appConfigurationModel?.apiRootUrl ??
                MtConstants.baseUrl;
        String url = sprintf(
            "${baseUrl}product/getLMSTestDetails?TestCode=%1\$s", [testCode]);
        bloc.getServiceData(url);
      }
    } catch (e) {}
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return Dialog(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                      "Your app is updating course content. Please don't interrupt the process for its successful completion."),
                  Container(
                    margin: EdgeInsets.all(20),
                    child: Table(
                      defaultColumnWidth: FixedColumnWidth(90),
                      border: TableBorder.all(
                          color: Colors.black,
                          style: BorderStyle.solid,
                          width: 2),
                      children: const [
                        TableRow(children: [
                          Column(children: [
                            Text('', style: TextStyle(fontSize: 20.0))
                          ]),
                          Column(children: [
                            Text('Added/Updated',
                                style: TextStyle(fontSize: 20.0))
                          ]),
                          Column(children: [
                            Text('Deleted', style: TextStyle(fontSize: 20.0))
                          ]),
                        ]),
                        TableRow(children: [
                          Column(children: [Text('Subjects')]),
                          Column(children: [Text('0')]),
                          Column(children: [Text('0')]),
                        ]),
                        TableRow(children: [
                          Column(children: [Text('Chapters')]),
                          Column(children: [Text('0')]),
                          Column(children: [Text('0')]),
                        ]),
                        TableRow(children: [
                          Column(children: [Text('Topics')]),
                          Column(children: [Text('0')]),
                          Column(children: [Text('0')]),
                        ]),
                        TableRow(children: [
                          Column(children: [Text('SubTopics')]),
                          Column(children: [Text('0')]),
                          Column(children: [Text('0')]),
                        ]),
                        TableRow(children: [
                          Column(children: [Text('modules')]),
                          Column(children: [Text('0')]),
                          Column(children: [Text('0')]),
                        ]),
                        TableRow(children: [
                          Column(children: [Text('LessonPlans')]),
                          Column(children: [Text('0')]),
                          Column(children: [Text('0')]),
                        ]),
                        TableRow(children: [
                          Column(children: [Text('Tests')]),
                          Column(children: [Text('0')]),
                          Column(children: [Text('0')]),
                        ]),
                      ],
                    ),
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: MaterialButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      textColor: Colors.blue,
                      child: Text(
                        "OK",
                      ),
                    ),
                  )
                ],
              ),
            ),
          );
        });
  }

  static void showPerformanceFilterAlertDialog(
    BuildContext context, {
    String? positiveButtonText,
    String? negativeButtonText,
    Function? onPositivePressed,
    Function? onNegativePressed,
    required Function? Function(FilterBloc bloc) onTimePickerPressed,
  }) {
    FilterBloc bloc = context.read<FilterBloc>();
    bloc.createController();

    Widget groupRadioBox(FilterState state) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.max,
        children: [
          TestOptionRadio(
            text: "${PerformanceTestFilter.TILLDATE.getName}",
            index: 1,
            selectedButton: state.selectedButton,
            press: (val) {
              bloc.changeTestCheckedBoxValue(
                  PerformanceTestFilter.TILLDATE, true);
            },
          ),
          TestOptionRadio(
            text: "${PerformanceTestFilter.TODAY.getName}",
            index: 2,
            selectedButton: state.selectedButton,
            press: (val) {
              bloc.changeTestCheckedBoxValue(PerformanceTestFilter.TODAY, true);
            },
          ),
          TestOptionRadio(
            text: "${PerformanceTestFilter.LAST7DAYS.getName}",
            index: 3,
            selectedButton: state.selectedButton,
            press: (val) {
              bloc.changeTestCheckedBoxValue(
                  PerformanceTestFilter.LAST7DAYS, true);
            },
          ),
          TestOptionRadio(
            text: "${PerformanceTestFilter.LAST30DAYS.getName}",
            index: 4,
            selectedButton: state.selectedButton,
            press: (val) {
              bloc.changeTestCheckedBoxValue(
                  PerformanceTestFilter.LAST30DAYS, true);
            },
          ),
          TestOptionRadio(
            text: "${PerformanceTestFilter.CUSTOMDATES.getName}",
            index: 5,
            selectedButton: state.selectedButton,
            press: (val) {
              bloc.changeTestCheckedBoxValue(
                  PerformanceTestFilter.CUSTOMDATES, true);
            },
          ),
        ],
      );
    }

    Widget datesTextContainer(FilterState state) {
      return InkWell(
        onTap: () {
          if (state.isCustomChecked == true) {
            onTimePickerPressed(bloc);
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: Text(
                      "From",
                      style: const PoppinsTextStyle.medium().size16(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 4,
                    child: ReadOnlyTextField(
                      isReadOnly: true,
                      controller: bloc.fromDateController,
                      keyboardType: TextInputType.text,
                      hintText: state.labelText,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: Text(
                      "To",
                      style: const PoppinsTextStyle.medium().size16(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 4,
                    child: ReadOnlyTextField(
                      isReadOnly: true,
                      controller: bloc.toDateController,
                      keyboardType: TextInputType.text,
                      hintText: state.labelText,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    showDialog(
      context: context,
      builder: (BuildContext context) {
        bool isMobile = MediaQuery.of(context).size.width < 600;
        if (isMobile) {
          return BlocBuilder<FilterBloc, FilterState>(
            bloc: bloc,
            builder: (context, state) {
              return LayoutBuilder(
                builder: (context, constraints) {
                  return Dialog(
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.zero,
                    ),
                    insetPadding: EdgeInsets.symmetric(
                      horizontal: constraints.maxWidth * 0.05,
                      vertical: constraints.maxHeight * 0.05,
                    ),
                    child: SizedBox(
                      width: constraints.maxWidth * 0.9,
                      height: constraints.maxHeight * 0.6,
                      child: Padding(
                        padding: const EdgeInsets.all(15.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.max,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                "Filter By",
                                style: const PoppinsTextStyle.medium().size18(),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Expanded(
                              flex: 2,
                              child: groupRadioBox(state),
                            ),
                            const SizedBox(height: 10),
                            Expanded(
                              flex: 2,
                              child: datesTextContainer(state),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton(
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                    if (onNegativePressed != null) {
                                      onNegativePressed();
                                    }
                                  },
                                  child: Text(
                                    negativeButtonText!,
                                    style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: constraints.maxWidth * 0.04,
                                    ),
                                  ),
                                ),
                                SizedBox(width: constraints.maxWidth * 0.02),
                                ElevatedButton(
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                    if (onPositivePressed != null) {
                                      onPositivePressed();
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    shape: const RoundedRectangleBorder(
                                      borderRadius: BorderRadius.zero,
                                    ),
                                    backgroundColor: Colors.blueAccent,
                                  ),
                                  child: Text(
                                    positiveButtonText!,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: constraints.maxWidth * 0.04,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          );
        } else {
          return BlocBuilder<FilterBloc, FilterState>(
            bloc: bloc,
            builder: (context, state) {
              return AlertDialog(
                title: Text(
                  "Filter By",
                  style: const PoppinsTextStyle.medium().size16(),
                ),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      groupRadioBox(state),
                      datesTextContainer(state),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      if (onNegativePressed != null) onNegativePressed();
                    },
                    child: Text(
                      negativeButtonText!,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      if (onPositivePressed != null) onPositivePressed();
                    },
                    style: ElevatedButton.styleFrom(
                      shape: const StadiumBorder(),
                      backgroundColor: Colors.blueAccent,
                    ),
                    child: Text(
                      positiveButtonText!,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              );
            },
          );
        }
      },
    );
    /* showDialog(
      context: context,
      builder: (BuildContext context) {
        return BlocBuilder<FilterBloc, FilterState>(
            bloc: bloc,
            builder: (context, state) {
              return AlertDialog(
                title: Text(
                  "Filter By",
                  style: const PoppinsTextStyle.medium().size16(),
                ),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [groupRadioBox(state), datesTextContainer(state)],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      if (onNegativePressed != null) onNegativePressed();
                    },
                    child: Text(
                      negativeButtonText!,
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      if (onPositivePressed != null) onPositivePressed();
                    },
                    style: ElevatedButton.styleFrom(
                        shape: StadiumBorder(),
                        backgroundColor: Colors.blueAccent),
                    child: Text(
                      positiveButtonText!,
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              );
            });
      },
    );*/
  }

  static void showVNoteDialog(
      {required BuildContext context,
      required VNotesModel vNote,
      required List<VNotesModel> vNoteList,
      required Function? Function(bool isUpdate, String note) onPositivePressed,
      Function? onNegativePressed}) {
    TextEditingController? contentController = TextEditingController();

    showDialog(
        context: context,
        builder: (BuildContext context) {
          return PopScope(
              child: AlertDialog(
            content: VNoteDialogView(
                vNote: vNote,
                vNoteList: vNoteList,
                contentController: contentController),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  if (onNegativePressed != null) onNegativePressed();
                },
                child: Text("Cancel"),
              ),
              TextButton(
                onPressed: () {
                  if (contentController.text.isNotEmpty) {
                    Navigator.of(context).pop();
                    onPositivePressed(
                        vNote.noteText?.isNotEmpty == true ? true : false,
                        contentController.text.trim());
                  } else {
                    AppMessage.errorMessage("Please Enter Mandatory Fields.");
                  }
                },
                child: Text(vNote.noteText?.isNotEmpty == true
                    ? " Update Note"
                    : "Add Note"),
              ),
            ],
          ));
        });
  }

  static void showRatingDialog({
    required BuildContext context,
    required bool shouldShow,
    required RateIconSelection selectedType,
    required Function? Function(RateIconSelection select) onIconClick,
  }) {
    shouldShow
        ? showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => PopScope(
                  canPop: false,
                  child: KTRateDialog(
                    title: 'Rate this lecture by selecting an emotion',
                    onRateLaterClick: () {
                      Navigator.of(context).pop();
                    },
                    onIconClick: (RateIconSelection select) {
                      onIconClick(select);
                      Navigator.of(context).pop();
                    },
                    checkedType: selectedType,
                  ),
                ))
        : Navigator.of(context).pop();
  }

  static Future<void> showInformationDialog(
      String? info, BuildContext context) async {
    await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return InformationDialog(info: info);
        });
  }

  static showSDCardAlert(BuildContext context, String appName,
      Function? onlinePressed, Function? sdCartPressed) async {
    return await showDialog(
        context: context,
        builder: (BuildContext context) {
          return PopScope(
              child: AlertDialog(
                  surfaceTintColor: Colors.white,
                  backgroundColor: Colors.white,
                  content: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Message',
                              style: PoppinsTextStyle.medium(
                                  fontSize: 12, color: Colors.black54)),
                          GestureDetector(
                            onTap: () {
                              Navigator.pop(context);
                            },
                            child: Container(
                              width: 40.0,
                              height: 40.0,
                              alignment: Alignment.center,
                              child: Text(
                                'X',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 20.0, // Adjust text size as needed
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16.0), // Adjust spacing as needed
                      Text(
                          '${appName} is unable to locate the SDcard. Please ensure R+ SDCard is inserted in the device.\nSelect an apropriate action to continue.',
                          style: PoppinsTextStyle.medium(
                              fontSize: 12, color: Colors.black87)),
                      SizedBox(height: 16.0), // Adjust spacing as needed
                      Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () {
                              if (onlinePressed != null) onlinePressed();
                            },
                            child: Text('Go Online',
                                style: PoppinsTextStyle.medium(
                                    fontSize: 14,
                                    color: HexColor.fromHex("#E68E24"))),
                          ),
                          SizedBox(
                              width:
                                  16.0), // Adjust spacing between buttons as needed
                          TextButton(
                            onPressed: () async {
                              if (sdCartPressed != null) sdCartPressed();
                            },
                            child: Text(
                                'Browse & Locate "sdcardloc.txt" in SDCard',
                                style: PoppinsTextStyle.medium(
                                    fontSize: 14,
                                    color: HexColor.fromHex("#E68E24"))),
                          ),
                        ],
                      ),
                    ],
                  )));
        });
  }

  static showSDCardAlertWithOutCancel(BuildContext context, String appName,
      Function? onlinePressed, Function? sdCartPressed) async {
    return await showDialog(
        context: context,
        builder: (BuildContext context) {
          return PopScope(
              child: AlertDialog(
                  surfaceTintColor: Colors.white,
                  backgroundColor: Colors.white,
                  content: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Message',
                              style: PoppinsTextStyle.medium(
                                  fontSize: 12, color: Colors.black54)),
                        ],
                      ),
                      SizedBox(height: 16.0), // Adjust spacing as needed
                      Text(
                          '${appName} is unable to locate the SDcard. Please ensure R+ SDCard is inserted in the device.\nSelect an apropriate action to continue.',
                          style: PoppinsTextStyle.medium(
                              fontSize: 12, color: Colors.black87)),
                      SizedBox(height: 16.0), // Adjust spacing as needed
                      Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () {
                              if (onlinePressed != null) onlinePressed();
                            },
                            child: Text('Go Online',
                                style: PoppinsTextStyle.medium(
                                    fontSize: 14,
                                    color: HexColor.fromHex("#E68E24"))),
                          ),
                          SizedBox(
                              width:
                                  16.0), // Adjust spacing between buttons as needed
                          TextButton(
                            onPressed: () async {
                              if (sdCartPressed != null) sdCartPressed();
                            },
                            child: Text(
                                'Browse & Locate "sdcardloc.txt" in SDCard',
                                style: PoppinsTextStyle.medium(
                                    fontSize: 14,
                                    color: HexColor.fromHex("#E68E24"))),
                          ),
                        ],
                      ),
                    ],
                  )));
        });
  }
}
