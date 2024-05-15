import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/klt/features/welcome/widgets/welcome_body.dart';
import 'package:robomate/klt/features/welcome/widgets/welcome_header.dart';
import 'package:robomate/klt/features/welcome/widgets/welcome_top_app_bar.dart';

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

  @override
  Widget build(BuildContext context) {
    return BlocListener<WelcomeOneTimeBloc, WelcomeOneTimeState>(
      listener: (context, state) {
        switch (state) {
          case WelcomeOneTimeInitial():
            break;
          case WelcomeOneTimePassQuestions():
            break;
          case WelcomeOneTimeNavigate():
            break;
          case WelcomeOneTimeSnackBar():
            _showSnackBar(message: state.message);
            break;
          case WelcomeOneTimeLoadingDialog():
            break;
          case WelcomeOneTimeWillUpdateDialog():
            break;
          case WelcomeOneTimeNotAvailableDialog():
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
                    noOfQuestion: state.data.noOfQuestion,
                    duration: state.data.duration,
                    appName: state.appName,
                    onCancel: () {
                      Navigator.pop(context);
                    },
                    onStart: () {
                      BlocProvider.of<KTWelcomeBloc>(context).add(
                        KTWelcomeClickStartEvent(
                            oneTimeBloc:
                                BlocProvider.of<WelcomeOneTimeBloc>(context)),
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
