import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/helpers/app_message.dart';
import 'package:robomate/klt/features/upload/widget/upload_loaded_screen.dart';

import '../../../../models/subjective_answer_sheet_model.dart';

class KTAnswerPreviewContainerScreen extends StatelessWidget {

  SubjectiveAnswerSheetModel model ;

   KTAnswerPreviewContainerScreen({super.key , required  this.model});

  Widget _buildImage(){
    return Image.file(File(model.answerSheetImagePath??""));
  }
   Widget _buildImageName(){
     return Text(model.answerSheetImageName??"",style: PoppinsTextStyle.semiBold(),);
   }
  @override
  Widget build(BuildContext context) {
    return Container(
      child: Column(
        children: [
          _buildImage(),
          SizedBox(height: 15),
          _buildImageName()
        ],
      ),
    );
  }


}




