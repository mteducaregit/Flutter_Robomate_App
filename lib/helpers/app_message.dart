import 'dart:io';

import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:overlay_support/overlay_support.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:robomate/bloc/subject_details/video_play_bloc.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/helpers/widgets/app_textfield.dart';
import 'package:robomate/helpers/widgets/checkBox.dart';
import 'package:robomate/models/revision_model.dart';
import 'package:sqflite/sqflite.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../bloc/base_bloc.dart';
import '../bloc/filter_bloc.dart';
import '../ui/widgets/revision_add_layout_container.dart';
import '../ui/widgets/test_option_radio.dart';
import '../utils/enums/dynamic_test_filter.dart';
import '../utils/extensions.dart';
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
        background: Colors.black,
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
        );
      },
    );
  }

  static void showTestFilterAlertDialog(
    BuildContext context, {
    String? positiveButtonText,
    String? negativeButtonText,
    Function? onPositivePressed,
    Function? onNegativePressed,
    required Function? Function(FilterBloc bloc) onTimePickerPressed,
  }) {
    FilterBloc bloc = FilterBloc();
    bloc.createController();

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
}
