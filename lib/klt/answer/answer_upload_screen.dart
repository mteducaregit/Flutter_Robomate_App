import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/klt/answer/bloc/answer_upload_bloc.dart';

class KTAnswerUploadScreen extends StatefulWidget {
  const KTAnswerUploadScreen({super.key});

  @override
  State<StatefulWidget> createState() => KTAnswerUploadScreenState();
}

class KTAnswerUploadScreenState extends State<KTAnswerUploadScreen> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<KTAnswerUploadBloc, KTAnswerUploadState>(
      builder: (context, state) {
        return Scaffold(
          body: SizedBox(
            width: double.maxFinite,
            height: double.maxFinite,
            child: Center(
              child: Text(state.data.testName),
            ),
          ),
        );
      },
    );
  }
}
