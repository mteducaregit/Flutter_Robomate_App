import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/klt/welcome/widgets/welcome_body.dart';
import 'package:robomate/klt/welcome/widgets/welcome_header.dart';
import 'package:robomate/klt/welcome/widgets/welcome_top_app_bar.dart';

import 'bloc/welcome_bloc.dart';

class KWelcomeScreen extends StatefulWidget {
  const KWelcomeScreen({super.key});

  @override
  State<StatefulWidget> createState() => KWelcomeScreenState();
}

class KWelcomeScreenState extends State<KWelcomeScreen> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<KWelcomeBloc, KWelcomeState>(
      builder: (context, state) {
        return Scaffold(
            appBar: WelcomeTopAppBar(color: state.data.color),
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                WelcomeHeader(
                    name: state.data.testDisplayName, color: state.data.color),
                WelcomeBody(
                  category: state.data.testCategory,
                  noOfQuestion: state.data.noOfQuestion,
                  duration: state.data.duration,
                  appName: state.appName,
                  onCancel: () {},
                  onStart: () {},
                  color: state.data.color,
                )
              ],
            ));
      },
    );
  }
}
