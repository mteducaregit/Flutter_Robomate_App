import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/helpers/app_message.dart';
import 'package:robomate/klt/features/welcome/widgets/welcome_body.dart';
import 'package:robomate/klt/features/welcome/widgets/welcome_header.dart';
import 'package:robomate/klt/features/welcome/widgets/welcome_top_app_bar.dart';
import 'package:robomate/klt/util/confirm_dialog.dart';
import 'package:robomate/klt/util/prompt_dialog.dart';
import '../../util/loading_dialog.dart';
import '../dynamic_question/bloc/dynamic_questions_bloc.dart';
import '../dynamic_question/model/dynamic_questions_model.dart';
import 'bloc/dynamic_welcome_bloc.dart';
import 'event/dynamic_welcome_one_time_bloc.dart';

class KTDynamicWelcomeScreen extends StatefulWidget {
  const KTDynamicWelcomeScreen({super.key});

  @override
  State<StatefulWidget> createState() => KTDynamicWelcomeScreenState();
}

class KTDynamicWelcomeScreenState extends State<KTDynamicWelcomeScreen> {
  @override
  void initState() {
    BlocProvider.of<KTDynamicWelcomeBloc>(context).add(
      KTDynamicWelcomeLoadAttemptEvent(),
    );
    BlocProvider.of<KTDynamicWelcomeBloc>(context).add(
      KTDynamicWelcomeLoadTestModelEvent(),
    );
    super.initState();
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

  void _showLoading({required bool shouldShow}) {
    shouldShow
        ? showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => const PopScope(
                  canPop: false,
                  child: KTLoadingDialog(
                      title:
                          "The questions of this test are getting downloaded. Please wait..."),
                ))
        : Navigator.of(context).pop();
  }

  void _showWillUpdate({required bool shouldShow}) {
    shouldShow
        ? showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => PopScope(
                  canPop: false,
                  child: KTConfirmDialog(
                    title: "Update Questions",
                    description:
                        'The questions of this test have been updated. Do you want to update the questions?',
                    onCancel: () {
                      BlocProvider.of<DynamicWelcomeOneTimeBloc>(context).add(
                        DynamicWelcomeOneTimeWillUpdateEvent(shouldShow: false),
                      );
                    },
                    onConfirm: () {
                      BlocProvider.of<DynamicWelcomeOneTimeBloc>(context).add(
                        DynamicWelcomeOneTimeWillUpdateEvent(shouldShow: false),
                      );
                      BlocProvider.of<KTDynamicWelcomeBloc>(context).add(
                        KTDynamicWelcomeFetchQuestionsEvent(
                            oneTimeBloc:
                                BlocProvider.of<DynamicWelcomeOneTimeBloc>(context)),
                      );
                    },
                  ),
                ))
        : Navigator.of(context).pop();
  }

  void _showNotAvailable({required bool shouldShow}) {
    shouldShow
        ? showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => PopScope(
                  canPop: false,
                  child: KTPromptDialog(
                    title:
                        "Questions of this test are not available. Please connect to the Internet and try again.",
                    onClick: () {
                      BlocProvider.of<DynamicWelcomeOneTimeBloc>(context).add(
                        DynamicWelcomeOneTimeNotAvailableEvent(shouldShow: false),
                      );
                    },
                    btnText: 'OK',
                  ),
                ))
        : Navigator.of(context).pop();
  }

  void _showTestUpdateAlertBox({required bool shouldShow})
  {
    AppMessage.showAlertDialog(context, title: "Update Questions", content: "The questions of this test have been updated.\nDo you want to update the questions?", positiveButtonText: "YES",
        onPositivePressed: ()
    {

    },onNegativePressed: ()
        {

        }

    );
  }
  void _navigate(
      {required String route, required Map<String, String>? arguments}) {
    Navigator.of(context).pushReplacementNamed(route, arguments: arguments);
  }

  void _passQuestions({required KTDynamicQuestionsModel data,required int? onlineAssignmentId}) {
    BlocProvider.of<KTDynamicQuestionsBloc>(context).add(
      KTDynamicQuestionsSetDataEvent(data: data,onlineAssignmentId:onlineAssignmentId),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<DynamicWelcomeOneTimeBloc, DynamicWelcomeOneTimeState>(
      listener: (context, state) {
        switch (state) {
          case DynamicWelcomeOneTimeInitial():
            break;
          case DynamicWelcomeOneTimePassQuestions():
            _passQuestions(data: state.data,onlineAssignmentId: state.onlineAssignmentId);
            break;
          case DynamicWelcomeOneTimeNavigate():
            _navigate(route: state.route, arguments: state.arguments);
            break;
          case DynamicWelcomeOneTimeSnackBar():
            _showSnackBar(message: state.message);
            break;
          case DynamicWelcomeOneTimeLoadingDialog():
            _showLoading(shouldShow: state.shouldShow);
            break;
          case DynamicWelcomeOneTimeWillUpdateDialog():
            _showWillUpdate(shouldShow: state.shouldShow);
            break;
          case DynamicWelcomeOneTimeNotAvailableDialog():
            _showNotAvailable(shouldShow: state.shouldShow);
            break;
          case DynamicWelcomeOneTimeTestUpdateAlertDialog():
            _showTestUpdateAlertBox(shouldShow: state.shouldShow);
            break;
        }
      },
      child: BlocBuilder<KTDynamicWelcomeBloc, KTDynamicWelcomeState>(
        builder: (context, state) {
          return Scaffold(
              appBar: WelcomeTopAppBar(color: state.color),
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  WelcomeHeader(
                      name: state.data.testDisplayName, color: state.color),
                  WelcomeBody(
                    category: state.data.testCategory,
                    noOfQuestion: '${state.data.noOfQuestion}',
                    duration: '${state.data.duration}',
                    appName: state.appName,
                    onCancel: () {
                      Navigator.pop(context);
                    },
                    onStart: () {
                      BlocProvider.of<KTDynamicWelcomeBloc>(context).add(
                        KTDynamicWelcomeClickStartEvent(
                          oneTimeBloc:
                              BlocProvider.of<DynamicWelcomeOneTimeBloc>(context),
                        ),
                      );
                    },
                    color: state.color,
                    bestAttempt: state.uiBestAttempt,
                    firstAttempt: state.uiFirstAttempt,
                    lastAttempt: state.uiLastAttempt,
                  )
                ],
              ));
        },
      ),
    );
  }
}
