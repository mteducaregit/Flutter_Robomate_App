import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/helpers/app_message.dart';
import 'package:robomate/klt/features/upload/widget/upload_loaded_screen.dart';

import 'package:mtcomman/models/subjective_answer_sheet_model.dart';

class KTAnswerPreviewContainerScreen extends BasePage {

  SubjectiveAnswerSheetModel model ;

   KTAnswerPreviewContainerScreen({super.key , required  this.model});

  @override
  State<KTAnswerPreviewContainerScreen> createState() => _KTAnswerPreviewContainerScreenState();
}

class _KTAnswerPreviewContainerScreenState extends BaseState<KTAnswerPreviewContainerScreen> {
  Widget _buildImage(){
    return Image.file(File(widget.model.answerSheetImagePath??""));
  }

   Widget _buildImageName(){
     return Text(widget.model.answerSheetImageName??"",style: PoppinsTextStyle.semiBold(),);
   }

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Column(
        children: [
          Container(
      height: 80.h,
              child: _buildImage()),
          _buildImageName()
        ],
      ),
    );
  }
}




