import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/klt/features/upload/widget/upload_loaded_screen.dart';

import '../../../theme/themes.dart';
import 'bloc/upload_bloc.dart';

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
            appBar: AppBar(
              elevation: 1,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black),
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
              title: Text(
                state.data.testName,
                style:
                    const PoppinsTextStyle.medium(color: Colors.black).size16(),
              ),
            ),
            body: switch (state.uiState) {
              UploadUiLoading() => const Center(
                  child: CircularProgressIndicator(),
                ),
              UploadUiError() => Container(),
              UploadUiLoaded() => UploadLoadedScreen(
                  controller: (state.uiState as UploadUiLoaded).controller,
              freeSpace: (state.uiState as UploadUiLoaded).freeSpace.toStringAsFixed(2),
                diskSpace: (state.uiState as UploadUiLoaded).diskSpace.toStringAsFixed(2) ,
              ),
            });
      },
    );
  }
}
