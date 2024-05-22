import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/klt/features/questions/bloc/questions_bloc.dart';
import 'package:robomate/klt/features/questions/event/questions_one_time_bloc.dart';
import 'package:robomate/klt/features/questions/model/questions_model.dart';
import 'package:robomate/klt/features/questions/timer/timer_cubit.dart';
import 'package:robomate/klt/features/welcome/widgets/welcome_body.dart';
import 'package:robomate/klt/features/welcome/widgets/welcome_header.dart';
import 'package:robomate/klt/features/welcome/widgets/welcome_top_app_bar.dart';
import 'package:robomate/klt/util/confirm_dialog.dart';
import 'package:robomate/klt/util/prompt_dialog.dart';

import '../../util/loading_dialog.dart';
import 'bloc/welcome_bloc.dart';
import 'event/welcome_one_time_bloc.dart';

class KTWelcomeScreen extends StatefulWidget {
  const KTWelcomeScreen({super.key});

  @override
  State<StatefulWidget> createState() => KTWelcomeScreenState();
}

class KTWelcomeScreenState extends State<KTWelcomeScreen> {
  @override
  void initState() {
    BlocProvider.of<KTWelcomeBloc>(context).add(
      KTWelcomeLoadAttemptEvent(),
    );
    BlocProvider.of<KTWelcomeBloc>(context).add(
      KTWelcomeLoadTestModelEvent(),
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
                      BlocProvider.of<WelcomeOneTimeBloc>(context).add(
                        WelcomeOneTimeWillUpdateEvent(shouldShow: false),
                      );
                    },
                    onConfirm: () {
                      BlocProvider.of<WelcomeOneTimeBloc>(context).add(
                        WelcomeOneTimeWillUpdateEvent(shouldShow: false),
                      );
                      BlocProvider.of<KTWelcomeBloc>(context).add(
                        KTWelcomeFetchQuestionsEvent(
                            oneTimeBloc:
                                BlocProvider.of<WelcomeOneTimeBloc>(context)),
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
                      BlocProvider.of<WelcomeOneTimeBloc>(context).add(
                        WelcomeOneTimeNotAvailableEvent(shouldShow: false),
                      );
                    },
                    btnText: 'OK',
                  ),
                ))
        : Navigator.of(context).pop();
  }

  void _navigate(
      {required String route, required Map<String, String>? arguments}) {
    Navigator.of(context).pushReplacementNamed(route, arguments: arguments);
  }

  void _passQuestions({required KTQuestionsModel data}) {
    BlocProvider.of<KTQuestionsBloc>(context).add(
      KTQuestionsSetDataEvent(data: data),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<WelcomeOneTimeBloc, WelcomeOneTimeState>(
      listener: (context, state) {
        switch (state) {
          case WelcomeOneTimeInitial():
            break;
          case WelcomeOneTimePassQuestions():
            _passQuestions(data: state.data);
            break;
          case WelcomeOneTimeNavigate():
            _navigate(route: state.route, arguments: state.arguments);
            break;
          case WelcomeOneTimeSnackBar():
            _showSnackBar(message: state.message);
            break;
          case WelcomeOneTimeLoadingDialog():
            _showLoading(shouldShow: state.shouldShow);
            break;
          case WelcomeOneTimeWillUpdateDialog():
            _showWillUpdate(shouldShow: state.shouldShow);
            break;
          case WelcomeOneTimeNotAvailableDialog():
            _showNotAvailable(shouldShow: state.shouldShow);
            break;
        }
      },
      child: BlocBuilder<KTWelcomeBloc, KTWelcomeState>(
        builder: (context, state) {
          return Scaffold(
              appBar: WelcomeTopAppBar(color: state.color),
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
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
                      BlocProvider.of<KTWelcomeBloc>(context).add(
                        KTWelcomeClickStartEvent(
                          oneTimeBloc:
                              BlocProvider.of<WelcomeOneTimeBloc>(context),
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
