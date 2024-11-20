import 'dart:io';

import 'package:flutter/material.dart';
import 'package:robomate/helpers/app_common.dart';

import '../../../../models/subjective_answer_sheet_model.dart';
import 'answer_sheet_image_container.dart';

class AnswerSheetBottomContainer extends StatelessWidget {
  VoidCallback addImageTap;
  List<SubjectiveAnswerSheetModel>? imageList;

  bool? visibleCancelContainer ;
  bool? visibleCameraContainer ;
  bool? visibleAlreadyUploadContainer ;
  String? textAlreadyUploadContainer ;
  String? textSubmitContainer ;

  VoidCallback reArrangeTap;

  Function(int  value) answerSheetTap;
  VoidCallback answerSheetLongPress;

  AnswerSheetBottomContainer({
  super.key,
    required this.addImageTap ,
    required this.imageList,
    required this.visibleCancelContainer,
    required this.visibleCameraContainer,
    required this.visibleAlreadyUploadContainer,
    required this.textAlreadyUploadContainer,
    required this.textSubmitContainer,
     required this.reArrangeTap,
    required this.answerSheetTap,
    required this.answerSheetLongPress


  });
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey[100],
      child: Column(
        children: [
          _imageListBuild(),
          _bottomContainerBuild()  ,
        ],
      ),
    );
  }


  Widget _imageListBuild(){
     return    Container(
       height: 150,
       color: Colors.grey.withOpacity(0.5),
       padding: const EdgeInsets.all(8.0),
       child: Row(
         children: [
           // ListView Section
           Expanded(
             child:visibleAlreadyUploadContainer==true ? Text("${textAlreadyUploadContainer}")  : ListView.builder(
               scrollDirection: Axis.horizontal,
               itemCount: imageList?.length,
               itemBuilder: (context, index) {
                 return Padding(
                   padding: const EdgeInsets.all(4.0),
                   child:InkWell(
                      onLongPress:answerSheetLongPress,
                       onTap: answerSheetTap(index),
                       child: AnswerSheetContainer(imagePath: imageList?[index].answerSheetImagePath??"",imageSize:_getFileSize(imageList?[index].answerSheetImagePath??"" ) ,imagePosition:imageList?[index].answerSheetImageName??""  ,)

                   ),
                 );
               },
             ),
           ),
           // Icon Section
           InkWell(
             onTap: (){
               addImageTap() ;
             },
             child: Container(
               width: 100.0,
               height: 150.0,
               decoration: BoxDecoration(
                 borderRadius: BorderRadius.circular(5),
                 color: Colors.grey.withOpacity(0.5),
               ),
               alignment: Alignment.center,
               child: const Text(
                 "ƛ",
                 style: TextStyle(color: Colors.white,fontFamily: 'Robo', fontSize: 40.0),
               ),
             ),
           ),
         ],
       ),
     );
  }


  Widget _bottomContainerBuild(){
     return Container(
       height: 100,
       padding: const EdgeInsets.symmetric(horizontal: 8.0),
       color: const Color(0xFFF2F2F2),
       child: Row(
         mainAxisAlignment: MainAxisAlignment.spaceAround,
         children: [
           // Cancel Button
           Expanded(
             child: ElevatedButton.icon(
               onPressed: visibleCancelContainer!=false ?null:reArrangeTap,
               icon:  Text(
                 "ł",
                 style: TextStyle(color: HexColor.fromHex("#878787"),fontFamily: 'Robo'),
               ) ,
               label:  Text("Re-arrange",style: PoppinsTextStyle().size12()),
               style: ElevatedButton.styleFrom(
                 backgroundColor: Colors.grey[200],
                 foregroundColor: Colors.black,
               ),
             ),
           ),
           const SizedBox(width: 16),
           // Submit Button
           Expanded(
             child: ElevatedButton(
               onPressed: () {},
               style: ElevatedButton.styleFrom(
                 backgroundColor: Colors.green,
                 foregroundColor: Colors.white,
               ),
               child:  Text(textSubmitContainer??  "Submit Answer Sheets",style: PoppinsTextStyle().size12(),),
             ),
           ),
         ],
       ),
     );
  }
  String _getFileSize(String filePath) {
    try {
      final file = File(filePath);
      if (file.existsSync()) {
        final bytes = file.lengthSync();
        return _formatFileSize(bytes);
      } else {
        return 'File not found';
      }
    } catch (e) {
      return 'Error';
    }
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    } else if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    } else {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
    }
  }
}