import 'package:flutter/cupertino.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/models/subjective_answer_sheet_model.dart';
import 'answer_sheet_bottom_container.dart';

class UploadLoadedScreen extends StatelessWidget {
  final WebViewController controller;
final String? freeSpace;
  final String? diskSpace;
  List<SubjectiveAnswerSheetModel>? imageList;

  VoidCallback settingTap;
  VoidCallback addImageTap;

  bool? visibleCancelContainer ;
  bool? visibleCameraContainer ;
  bool? inVisibleBottomScreen ;

  bool? visibleAlreadyUploadContainer ;
  String? textAlreadyUploadContainer ;
  String? textSubmitContainer ;
  bool? isCompleted ;

  VoidCallback reArrangeTap;
  VoidCallback submitAnswer;

  Function(int  value) answerSheetTap;
  VoidCallback answerSheetLongPress;
  UploadLoadedScreen(
      {
        super.key,
        required this.settingTap ,
        required this.addImageTap ,
        required this.controller ,
        required this.freeSpace,
        required this.diskSpace,
         required this.imageList,

        required this.inVisibleBottomScreen,
        required this.visibleCancelContainer,
        required this.visibleCameraContainer,
        required this.visibleAlreadyUploadContainer,
        required this.textAlreadyUploadContainer,
        required this.textSubmitContainer,
         required this.reArrangeTap,
        required this.submitAnswer,
        required this.isCompleted,
        required this.answerSheetTap,
        required this.answerSheetLongPress,

      }
      );

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.maxFinite,
      height: double.maxFinite,
      child: Column(
        children: [
          Expanded(child: WebViewWidget(controller: controller)),
          if(!(inVisibleBottomScreen==true))
          _buildHeader(),
          if(!(inVisibleBottomScreen==true))
            AnswerSheetBottomContainer(
              addImageTap:addImageTap ,
              imageList:imageList,
            visibleCancelContainer:visibleCancelContainer,
            visibleCameraContainer:visibleCameraContainer,
            visibleAlreadyUploadContainer:visibleAlreadyUploadContainer,
            textAlreadyUploadContainer:textAlreadyUploadContainer,
            textSubmitContainer:textSubmitContainer, reArrangeTap: reArrangeTap,
            answerSheetTap: answerSheetTap,
            isCompleted: isCompleted,
            submitAnswer:submitAnswer,
            answerSheetLongPress:answerSheetLongPress,
          )
        ],
      ),
    );
  }
  Widget _buildHeader() {
    return  Container(
      color: Colors.grey[200],
        height:50,
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
         Text("Upload",style: const PoppinsTextStyle.bold().size14()),
          const Spacer(),
          Expanded(
            child: Text(
              'Total Usable Space: ${diskSpace}GB\nFree Space: ${freeSpace} GB',
              style: TextStyle(fontSize: 10, color: Colors.black87),
            ),
          ),
          SizedBox(width: 10),
          IconButton(onPressed:settingTap,icon:const Icon(Icons.settings, color: Colors.grey) )
        ],
      ),
    );
  }




}
