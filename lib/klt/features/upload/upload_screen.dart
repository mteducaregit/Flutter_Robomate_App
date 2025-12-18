import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/helpers/app_message.dart';
import 'package:robomate/klt/features/upload/widget/upload_assessment_screen.dart';
import 'package:robomate/klt/features/upload/widget/upload_loaded_screen.dart';
import 'package:robomate/routes/routes.dart';

import 'package:mtcomman/models/subjective_answer_sheet_model.dart';
import 'package:mtcomman/theme/themes.dart';
import '../answer_preview/bloc/answer_preview_bloc.dart';
import 'bloc/event/answer_upload_bloc.dart';
import 'bloc/upload_bloc.dart';

class KTAnswerUploadScreen extends StatefulWidget {
  const KTAnswerUploadScreen({super.key});

  @override
  State<StatefulWidget> createState() => KTAnswerUploadScreenState();
}

class KTAnswerUploadScreenState extends State<KTAnswerUploadScreen> {
  bool _isBackButtonEnabled = true;

  void _passPreview({required SubjectiveAnswerSheetModel? data, required int index}) {
    BlocProvider.of<KTAnswerPreviewBloc>(context).add(
      KTAnswerPreviewPassDataEvent(data: data , index:index ),
    );
  }

  void _navigate(
      {required String route, required Map<String, String>? arguments}) {
Navigator.of(context).pushNamed(route, arguments: arguments);


  }

   void handleLoading(String message ){
     if(message.isNotEmpty){
     showLoaderWithText(
       context,
       message,
     );
     }else{
       showLoader(context);
     }
   }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AnswerUploadBloc, AnswerUploadState>(
        listener: (context, state) {
      switch (state) {
        case AnswerUploadInitial():
          break;
        case AnswerUploadLoading():
          _isBackButtonEnabled=false;
          handleLoading(state.message);
        break;
        case AnswerUploadSnack():
          _isBackButtonEnabled=true;
          hideLoader(context);
           if(state.isSuccess!=true) {
             AppMessage.errorMessage(state.message);
           }else{
             AppMessage.successMessage(state.message);
           }
        break;
        case AnswerUploadClearMemoryDialog():
          break;
        case AnswerUploadNavigate():
          _isBackButtonEnabled=true;

          _navigate(route: state.route, arguments: state.arguments);
          break;
        case AnswerUploadAlertOkDialog():
          _isBackButtonEnabled=true;

          AppMessage.showAlertDialog(context, title: state.title, content:  state.message, positiveButtonText: "OK");
        break;
        case AnswerUploadPassPreview():
          _isBackButtonEnabled=true;

          _passPreview(data: state.data , index: state.index);
        break;
        case AnswerUploadDialog():
          _isBackButtonEnabled=true;

          _handleOkDialog(context, title: state.title, content:  state.message);
        break;

        case AnswerUploadShowPopUp():
          _isBackButtonEnabled=true;
          _showPopUp();
        break;
      }},

      child: BlocBuilder<KTAnswerUploadBloc, KTAnswerUploadState>(
        builder: (context, state) {
          return WillPopScope(
            onWillPop: () async {
              return _isBackButtonEnabled;
            },
            child: Scaffold(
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
                    inVisibleBottomScreen: state.inVisibleBottomSheet,
                    visibleCancelContainer:state.visibleCancelContainer,
                    visibleCameraContainer:state.visibleCameraContainer,
                    visibleAlreadyUploadContainer:state.visibleAlreadyUploadContainer,
                    textAlreadyUploadContainer:state.textAlreadyUploadContainer,
                    textSubmitContainer:state.textSubmitContainer,
                    isCompleted: state.isCompleteSubmitted,
                    reArrangeTap: () {
                         if(state.imageList?.isNotEmpty==true) {
                           goToReArrangeScreen(state.imageList);
                         }else{
                           BlocProvider.of<AnswerUploadBloc>(context).add(AnswerUploadSnackEvent(message: 'Please add AnswerSheet to rearrange.') );
                         }
                    },
                    answerSheetTap: (int index) {
                      BlocProvider.of<KTAnswerUploadBloc>(context).add(
                        KTAnswerUploadAnswerSheetTapEvent(answerUpload:  BlocProvider.of<AnswerUploadBloc>(context), index: index),
                      );
                    },
                    submitAnswer: () {
                      if(state.imageList?.isNotEmpty==true) {

                        BlocProvider.of<KTAnswerUploadBloc>(context).add(
                      KTAnswerUploadSubmitAnswerSheetDialogEvent(answerUpload:  BlocProvider.of<AnswerUploadBloc>(context)),
                    );
                        } else{
                        BlocProvider.of<AnswerUploadBloc>(context).add(AnswerUploadSnackEvent(message: 'Image is empty ') );

                      }
                  },

                    answerSheetLongPress: () {},
                  ),
                }),
          );
        },
      ),
    );
  }

   void _showPopUp(){
    showDialog(
       context: context,
       barrierDismissible: false,
       builder: (BuildContext context) {
         return Dialog(
           backgroundColor: Colors.transparent,
           insetPadding: EdgeInsets.zero,
           child: Container(
             width: MediaQuery.of(context).size.width,
             height: MediaQuery.of(context).size.height,
             color: Colors.transparent,
             child: Center(
               child: UploadAssessmentScreen(okTap: () {
                 Navigator.pop(context);
               },),
             ),
           ),
         );
       },
     );
   }

void _handleOkDialog(
  BuildContext context, {
      required String title,
      required String content,
    }
    ){

  AppMessage.showAlertDialog(context, title: title, content:  content,
      positiveButtonText: "yes",
    negativeButtonText: "No",
    onPositivePressed: (){
      BlocProvider.of<KTAnswerUploadBloc>(context).add(
        KTAnswerUploadSubmitAnswerSheetEvent(answerUpload:  BlocProvider.of<AnswerUploadBloc>(context)),
      );
    },
    onNegativePressed: (){
    Navigator.pop(context);
    }
  );

}
    void goToReArrangeScreen(List<SubjectiveAnswerSheetModel>? imageList){
    var arg={
      "imageList" :imageList
    };
      Navigator.of(context).pushNamed(Routes.answerReArrangeScreen, arguments: arg);
    }

}
