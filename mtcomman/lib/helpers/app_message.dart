import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:mtcomman/helpers/widgets/revision_add_layout_container.dart';
import 'package:overlay_support/overlay_support.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/models/VNoteModel.dart';
import 'package:mtcomman/helpers/widgets/app_textfield.dart';
import 'package:mtcomman/helpers/widgets/checkBox.dart';
import 'package:mtcomman/utils/enums/state_types.dart';
import 'package:sprintf/sprintf.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../bloc/filter_bloc.dart';
import '../dialog/rate_dialog.dart';
import '../../dialog/information_dialog.dart';
import 'package:mtcomman/helpers/widgets/revision_add_layout_container.dart';
import 'package:mtcomman/helpers/widgets/test_option_radio.dart';
import 'package:mtcomman/helpers/widgets/vNote_dialog_view.dart';
import '../utils/enums/dynamic_test_filter.dart';
import '../utils/enums/performance_test_filter.dart';
import '../utils/mt_constants.dart';
import 'package:mtcomman/utils/session_manager.dart';

class AppMessage {
  static errorMessage(String message) {
    // AppLogger.log(message);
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
                style: const TextStyle(fontFamily: 'Robo', fontSize: 50),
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
                    style:
                        const PoppinsTextStyle.medium(color: Colors.greenAccent)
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
            padding: const EdgeInsets.all(10),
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
                        style: const PoppinsTextStyle.medium().size18(),
                      ),
                      const Spacer(),
                      InkWell(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: Text(
                          iconText,
                          style:
                              const TextStyle(fontFamily: 'Robo', fontSize: 20),
                        ),
                      )
                    ],
                  ),
                  Text(
                    content1 ?? "",
                    style: const PoppinsTextStyle.medium().size16(),
                  ),
                  Text(
                    content2 ?? "",
                    style: const PoppinsTextStyle.medium().size16(),
                  ),
                  content3 != null
                      ? Text(
                          content3,
                          style: const PoppinsTextStyle.medium().size16(),
                        )
                      : const SizedBox(height: 0),
                  Center(
                    child: MaterialButton(
                        minWidth: 150,
                        height: 50,
                        onPressed: () {
                          Navigator.of(context).pop();
                          if (onPositivePressed != null) onPositivePressed();
                        },
                        color: Colors.green,
                        child: Text(
                          buttonText!,
                          style: const TextStyle(color: Colors.white),
                        )),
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
    required Function? Function(FilterBloc bloc) onTimePickerPressedTo,
  }) {
    //  FilterBloc bloc = FilterBloc();

    Widget groupFirstCheckBox(FilterState state) {
      return Padding(
        padding: const EdgeInsets.all(8.0),
        child: Container(
          color: Colors.grey.shade300,
          child: Column(children: [
            LinkedLabelCheckbox(
              label: '${DynamicTestFilter.ATTEMPTED.getName}',
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              value: state.isAttemptedChecked ?? false,
              onChanged: (bool newValue) {
                bloc.changeCheckedBoxValue(
                    DynamicTestFilter.ATTEMPTED, newValue);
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
        ),
      );
    }

    Widget groupSecondCheckBox(FilterState state) {
      return Padding(
        padding: const EdgeInsets.all(8.0),
        child: Container(
          color: Colors.grey.shade300,
          child: Column(children: [
            LinkedLabelCheckbox(
              label: '${DynamicTestFilter.OBJECTIVE.getName}',
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              value: state.isObjectiveChecked ?? false,
              onChanged: (bool newValue) {
                bloc.changeCheckedBoxValue(
                    DynamicTestFilter.OBJECTIVE, newValue);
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
        ),
      );
    }

    Widget groupRadioBox(FilterState state) {
      return Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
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
        ),
      );
    }

    Widget datesTextContainer(FilterState state) {
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: InkWell(
              onTap: () async {
                if (state.isAllChecked == false) {
                  AppLogger.log("timePicker open");
                  onTimePickerPressed(bloc);
                } else {
                  null;
                }
              },
              child: Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: Text(
                      "From",
                      style: PoppinsTextStyle.medium().size16(),
                    ),
                  ),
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
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: InkWell(
              onTap: () async {
                if (state.isAllChecked == false) {
                  AppLogger.log("timePicker open");
                  onTimePickerPressedTo(bloc);
                } else {
                  null;
                }
                /*  if (onTimePickerPressed != null &&
                    !(state.isAllChecked ?? true)) {
                  DateTime? selectedToDate = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (selectedToDate != null) {
                    DateTime? fromDate = bloc.fromDateController.text.isNotEmpty
                        ? DateTime.parse(bloc.fromDateController.text)
                        : null;

                    if (fromDate != null && selectedToDate.isBefore(fromDate)) {
                      AppLogger.log(
                          "Invalid To Date: Must be after From Date.");
                      return;
                    }

                    bloc.toDateController.text =
                        selectedToDate.toLocal().toString().split(' ')[0];
                    AppLogger.log(
                        "To Date Selected: ${bloc.toDateController.text}");
                  }
                }*/
              },
              child: Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: Text(
                      "To",
                      style: PoppinsTextStyle.medium().size16(),
                    ),
                  ),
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
            ),
          ),
        ],
      );
    }

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return BlocBuilder<FilterBloc, FilterState>(
          bloc: bloc,
          builder: (context, state) {
            return Dialog(
              insetPadding: EdgeInsets.zero, // Removes default padding
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.zero, // Removes rounded corners
              ),
              child: Container(
                width: MediaQuery.of(context).size.width, // Full width
                constraints: BoxConstraints(
                  maxWidth:
                      MediaQuery.of(context).size.width, // Prevent overflow
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(
                            20.0), // Add padding for content
                        child: Text(
                          "Filter By",
                          style: const PoppinsTextStyle.medium().size16(),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: LinkedLabelCheckbox(
                          label: '${DynamicTestFilter.ALL.getName}',
                          padding: const EdgeInsets.symmetric(horizontal: 20.0),
                          value: state.isAllChecked ?? false,
                          onChanged: (bool newValue) {
                            bloc.changeCheckedBoxValue(
                              DynamicTestFilter.ALL,
                              !(state.isAllChecked ?? true),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 10),
                      groupFirstCheckBox(state),
                      const SizedBox(height: 10),
                      groupSecondCheckBox(state),
                      const SizedBox(height: 10),
                      groupRadioBox(state),
                      datesTextContainer(state),
                      const SizedBox(height: 20),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () {
                                Navigator.of(context).pop();
                                if (onNegativePressed != null)
                                  onNegativePressed();
                              },
                              child: Text(
                                negativeButtonText!,
                                style: TextStyle(color: Colors.grey),
                              ),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.of(context).pop();
                                if (onPositivePressed != null)
                                  onPositivePressed();
                              },
                              style: ElevatedButton.styleFrom(
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius
                                      .zero, // Removes rounded corners
                                ),
                                backgroundColor: Colors.blueAccent,
                              ),
                              child: Text(
                                positiveButtonText!,
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ],
                        ),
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
      BuildContext context,
      bool isRemoveInRevision,
      final Future<void> Function(String note, bool isRemove) onAdd) {
    showGeneralDialog(
        barrierColor: Colors.black.withOpacity(0.5),
        transitionBuilder: (context, a1, a2, widget) {
          return Transform.scale(
            scale: a1.value,
            child: Opacity(
              opacity: a1.value,
              child: AlertDialog(
                  shape: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16.0)),
                  content: RevisionAddLayoutContainer(
                    isRemoveInRevision: isRemoveInRevision,
                    initialText: SessionManager.instance.selectedChapterModule
                            ?.moduleDisplayName ??
                        "",
                    onCancel: () => Navigator.pop(context),
                    onAdd: (note, isRemove) {
                      return onAdd(note, isRemove);
                    },
                  )),
            ),
          );
        },
        transitionDuration: Duration(milliseconds: 400),
        barrierDismissible: true,
        barrierLabel: '',
        context: context,
        pageBuilder: (context, animation1, animation2) {
          return Text('PAGE BUILDER');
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
                        toolbarOptions: const ToolbarOptions(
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

  static void showDownloadPopup(
      {required BuildContext context,
      required String content,
      required Function(String dbVersion) updatedDBVersion,
      required Function(String url) serviceUrl}) {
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
      if (arrString[1].isNotEmpty) {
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
        updatedDBVersion(downloadDestils[12]);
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
        serviceUrl(url);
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
                    margin: const EdgeInsets.all(20),
                    child: Table(
                      defaultColumnWidth: const FixedColumnWidth(90),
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
                      child: const Text(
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
    required Function? Function(FilterBloc bloc) onTimePickerPressedTo,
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
          AppLogger.log("timePicker  ${state.isCustomChecked}");

          if (onTimePickerPressed != null && state.isCustomChecked == true) {
            AppLogger.log("timePicker open");
            onTimePickerPressed(bloc);
          } else {
            null;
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
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: InkWell(
                  onTap: () {
                    AppLogger.log("timePicker To  ${state.isCustomChecked}");

                    if (onTimePickerPressed != null &&
                        state.isCustomChecked == true) {
                      AppLogger.log("timePicker open");
                      onTimePickerPressedTo(bloc);
                    } else {
                      null;
                    }
                  },
                  child: Row(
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
                ),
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
                        backgroundColor: Colors.blueAccent),
                    child: Text(
                      positiveButtonText!,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              );
            });
      },
    );*/
  }

  static void showVNoteDialog({
    required BuildContext context,
    required VNotesModel vNote,
    required List<VNotesModel> vNoteList,
    required Future<void> Function(
        List<VNotesModel> list,
        VNotesModel note,
        bool isDelete,
        String mode,
        ) onDelete,
    required Function(bool isUpdate, String note) onPositivePressed,
    Function? onNegativePressed,
  }) {
    final TextEditingController contentController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return PopScope(
          canPop: true,
          child: AlertDialog(
            content: VNoteDialogView(
              vNote: vNote,
              vNoteList: vNoteList,
              contentController: contentController,
              onDelete: onDelete,
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  onNegativePressed?.call();
                },
                child: const Text("Cancel"),
              ),
              TextButton(
                onPressed: () {
                  if (contentController.text.isNotEmpty) {
                    Navigator.of(context).pop();
                    onPositivePressed(
                      vNote.noteText?.isNotEmpty == true,
                      contentController.text.trim(),
                    );
                  } else {
                    AppMessage.errorMessage(
                        "Please Enter Mandatory Fields.");
                  }
                },
                child: Text(
                  vNote.noteText?.isNotEmpty == true
                      ? "Update Note"
                      : "Add Note",
                ),
              ),
            ],
          ),
        );
      },
    );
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
                          const Text('Message',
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
                              child: const Text(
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
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Message',
                        style: PoppinsTextStyle.medium(
                            fontSize: 12, color: Colors.black54)),
                  ],
                ),
                const SizedBox(height: 16.0), // Adjust spacing as needed
                Text(
                  '$appName is unable to locate the SDcard. Please ensure R+ SDCard is inserted in the device.\nSelect an apropriate action to continue.',
                  style: const PoppinsTextStyle.medium(
                      fontSize: 12, color: Colors.black87),
                ),
                const SizedBox(height: 16.0), // Adjust spacing as needed
                Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () {
                        if (onlinePressed != null) onlinePressed();
                      },
                      child: Text(
                        'Go Online',
                        style: PoppinsTextStyle.medium(
                          fontSize: 14,
                          color: HexColor.fromHex("#E68E24"),
                        ),
                      ),
                    ),
                    const SizedBox(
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
                          color: HexColor.fromHex("#E68E24"),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static Future showAlert(
      {required BuildContext context, String? message, StateType? stateType}) {
    IconData? showIcon;
    Color iconColor = Colors.black;
    if (stateType == StateType.success) {
      showIcon = Icons.check_circle_outline_outlined;
      iconColor = Colors.green;
    } else if (stateType == StateType.warning) {
      showIcon = Icons.warning_amber_outlined;
      iconColor = Colors.orange;
    } else {
      showIcon = Icons.clear_rounded;
      iconColor = Colors.red;
    }
    return showDialog(
      barrierDismissible: true,
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          elevation: 10,
          icon: (showIcon != null)
              ? Icon(showIcon, size: 80, color: iconColor)
              : SpinKitCircle(
                  color: Colors.amber.shade700,
                ),
          title: (message != null) ? Text(message) : null,
          titleTextStyle: Theme.of(context).textTheme.bodyLarge,
          actionsAlignment: MainAxisAlignment.center,
          actions: (stateType != StateType.loader)
              ? [
                  ElevatedButton(
                    style: const ButtonStyle(
                      backgroundColor: WidgetStatePropertyAll(Colors.black),
                    ),
                    child: const Text(
                      "OK",
                      style: TextStyle(color: Colors.white),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
                ]
              : null,
        );
      },
    );
  }

  static void showResumeDialog(
      BuildContext context,
      String answered,
      String unanswered,
      String timeRemaining,
      bool startButtonISVisible,
      Function resume,
      Function start) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return PopScope(
          child: AlertDialog(
            contentPadding: EdgeInsets.all(16),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "You can resume unsubmitted test.",
                  style: PoppinsTextStyle.bold(),
                ),
                SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Answered",
                        style: PoppinsTextStyle.medium(color: Colors.green)),
                    Text(answered,
                        style: PoppinsTextStyle.medium(color: Colors.green)),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Un Answered",
                        style: PoppinsTextStyle.medium(color: Colors.red)),
                    Text(unanswered,
                        style: PoppinsTextStyle.medium(color: Colors.red)),
                  ],
                ),
                SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Time Remaining", style: PoppinsTextStyle.medium()),
                    Text(timeRemaining, style: PoppinsTextStyle.medium()),
                  ],
                ),
                SizedBox(height: 16),
                Text(
                    "Once you start New Test, you will not be able to attempt unsubmitted tests.",
                    style: PoppinsTextStyle.medium(color: Colors.blue)),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  resume();
                },
                child: const Text("Resume", style: PoppinsTextStyle.medium()),
              ),
              if (startButtonISVisible == true)
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    start();
                  },
                  child: const Text("Start Over",
                      style: PoppinsTextStyle.medium(color: Colors.green)),
                ),
            ],
          ),
        );
      },
    );
  }

  static void showTransactionSuccessDialog(
      BuildContext context, String? message) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showGeneralDialog(
        context: context,
        barrierDismissible: false,
        barrierColor: Colors.black54,
        transitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (BuildContext buildContext, Animation<double> animation,
            Animation<double> secondaryAnimation) {
          return PopScope(
            canPop: false,
            child: Align(
              alignment: Alignment.center,
              child: Material(
                type: MaterialType.card,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Icon(
                        Icons.check_circle_outline,
                        size: 64,
                        color: Colors.green,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        "Your request has been submitted successfully.",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.black87, fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "We'll send you a confirmation email shortly.",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.black54, fontSize: 14),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "For your reference, your transaction ID is ${message ?? ''}",
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: Colors.black54, fontSize: 14),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: 100,
                        child: TextButton(
                          onPressed: () {
                            if (context.mounted && Navigator.canPop(context)) {
                              Navigator.of(context).pop();
                            }
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.black,
                            backgroundColor: Colors.transparent,
                          ),
                          child:
                              const Text("OK", style: TextStyle(fontSize: 16)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
        transitionBuilder: (context, animation, secondaryAnimation, child) {
          return ScaleTransition(
            scale: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutBack,
            ),
            child: child,
          );
        },
      );
    });
  }

  static void showTransactionFailerDialog(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showGeneralDialog(
        context: context,
        barrierDismissible: false,
        barrierColor: Colors.black54,
        transitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (BuildContext buildContext, Animation<double> animation,
            Animation<double> secondaryAnimation) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
// Error icon
              const Image(
                image: AssetImage('assets/images/payement_failer.png'),
                width: 48.0,
                height: 48.0,
                semanticLabel: 'payment failer icon',
              ),
              const SizedBox(height: 16.0),

// Payment Declined Message
              Text(
                'Sorry your payment has been declined.',
                style: PoppinsTextStyle.medium(color: Colors.black54).size16(),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8.0),

// Error message description
              Text(
                'Due to some error has occurred.\nPlease try again in some time.',
                style: PoppinsTextStyle.regular(color: Colors.black54).size14(),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24.0),

// Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
// Cancel button
                  TextButton(
                    onPressed: () {
                      if (context.mounted && Navigator.canPop(context)) {
                        Navigator.of(context).pop();
                      }
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.black,
                    ),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 16.0),

// Try Again button
                  ElevatedButton(
                    onPressed: () {
                      if (context.mounted && Navigator.canPop(context)) {
                        Navigator.of(context).pop();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Try Again'),
                  ),
                ],
              ),
            ],
          );
        },
        transitionBuilder: (context, animation, secondaryAnimation, child) {
          return ScaleTransition(
            scale: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutBack,
            ),
            child: child,
          );
        },
      );
    });
  }
}
