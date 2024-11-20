import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/helpers/app_message.dart';
import 'package:robomate/klt/features/upload/widget/upload_loaded_screen.dart';

import '../../../models/subjective_answer_sheet_model.dart';
import '../answer_preview/bloc/answer_preview_bloc.dart';
import 'bloc/event/answer_upload_bloc.dart';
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
  void _passPreview({required SubjectiveAnswerSheetModel? data}) {

    BlocProvider.of<KTAnswerPreviewBloc>(context).add(
      KTAnswerPreviewPassDataEvent(data: data),
    );

  }
  @override
  Widget build(BuildContext context) {
    return BlocListener<AnswerUploadBloc, AnswerUploadState>(
        listener: (context, state) {
      switch (state) {
        case AnswerUploadInitial():
          break;
        case AnswerUploadSnack():
          AppMessage.errorMessage(state.message);
        break;
        case AnswerUploadClearMemoryDialog():
          break;
        case AnswerUploadNavigate():
          break;
        case AnswerUploadOkDialog():
          AppMessage.showAlertDialog(context, title: state.title, content:  state.message, positiveButtonText: "OK");
        break;
        case AnswerUploadPassPreview():
          _passPreview(data: state.data);
        break;

      }},

      child: BlocBuilder<KTAnswerUploadBloc, KTAnswerUploadState>(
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
                    settingTap:(){
                      BlocProvider.of<KTAnswerUploadBloc>(context).add(
                        KTAnswerUploadSettingTapEvent(answerUpload:  BlocProvider.of<AnswerUploadBloc>(context)),
                      );
                    },
                    addImageTap: () {
                      BlocProvider.of<KTAnswerUploadBloc>(context).add(
                        KTAnswerUploadAddImageTapEvent(answerUpload:  BlocProvider.of<AnswerUploadBloc>(context)),
                      );
                    },
                    controller: (state.uiState as UploadUiLoaded).controller,
                  freeSpace: (state.uiState as UploadUiLoaded).freeSpace.toStringAsFixed(2),
                  diskSpace: (state.uiState as UploadUiLoaded).diskSpace.toStringAsFixed(2),
                  imageList: state.imageList,
                  visibleCancelContainer:state.visibleCancelContainer,
                  visibleCameraContainer:state.visibleCameraContainer,
                  visibleAlreadyUploadContainer:state.visibleAlreadyUploadContainer,
                  textAlreadyUploadContainer:state.textAlreadyUploadContainer,
                  textSubmitContainer:state.textSubmitContainer,
                  reArrangeTap: () {  },
                  answerSheetTap: (int index) {

                    BlocProvider.of<KTAnswerUploadBloc>(context).add(
                      KTAnswerUploadAnswerSheetTapEvent(answerUpload:  BlocProvider.of<AnswerUploadBloc>(context), index: index),
                    );

                  },
                  answerSheetLongPress: () {

                  },


                ),
              });
        },
      ),
    );
  }
}
