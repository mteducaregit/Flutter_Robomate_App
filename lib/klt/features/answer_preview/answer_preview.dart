import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:path/path.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/helpers/app_message.dart';
import 'package:robomate/klt/features/answer_preview/bloc/event/preview_bloc.dart';
import 'package:robomate/klt/features/answer_preview/widget/answer_preview_container.dart';
import 'package:robomate/klt/features/upload/widget/upload_loaded_screen.dart';

import 'package:mtcomman/models/subjective_answer_sheet_model.dart';
import '../answer_preview/bloc/answer_preview_bloc.dart';
import '../upload/bloc/event/answer_upload_bloc.dart';
import '../upload/bloc/upload_bloc.dart';


class KTAnswerPreviewScreen extends StatefulWidget {
  const KTAnswerPreviewScreen({super.key});

  @override
  State<StatefulWidget> createState() => KTAnswerPreviewScreenState();
}

class KTAnswerPreviewScreenState extends State<KTAnswerPreviewScreen>  with TickerProviderStateMixin {

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 0, vsync: this); // Length will be updated dynamically

  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return    BlocListener<AnswerPreviewBloc, AnswerPreviewState>(
        listener: (context, parentState) {
      switch (parentState) {
        case AnswerPreviewInitial():
          break;
        case AnswerPreviewOkDialog():
           _handleDeleteDialog(
               context: context,
               title: parentState.title,
               message: parentState.message,index: parentState.index );
          break;
        case AnswerPreviewItemDeleted():
          _handleItemDeleted(context);
          break;

      }},

    child:   BlocBuilder<KTAnswerPreviewBloc, KTAnswerPreviewState>(
            builder: (context, state) {
              if (state.imageList?.isNotEmpty == true) {
                // Update TabController length dynamically
                 try {
                   _tabController = TabController(
                     length: state.imageList!.length,
                     vsync: this,
                     initialIndex: state.currentIndex ?? 0,
                   );
                   _tabController.addListener(() {
                     BlocProvider.of<KTAnswerPreviewBloc>(context).add(
                       KTAnswerPreviewUpdateIndexEvent(
                           index: _tabController.index),
                     );
                   });
                 }catch(e){
                   AppLogger.log(e.toString());
                 }
              }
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
                      "Preview",
                      style:
                      const PoppinsTextStyle.medium(color: Colors.black).size16(),
                    ),
                    actions: [
                      InkWell(
                        onTap: () => _cropImage( context: context, imagePath:state.imageList?[state.currentIndex].answerSheetImagePath ?? "",state: state),
                        child: const Text("Ƈ",style: TextStyle(fontFamily: "Robo",color: Colors.black54,fontSize: 30),),
                      ),
                      SizedBox(width: 20),

                      InkWell(
                        onTap: () => _rotateImage(context: context, imagePath:state.imageList?[state.currentIndex].answerSheetImagePath ?? "" , state: state),
                        child: const Text("Ƅ",style: TextStyle(fontFamily: "Robo",color: Colors.black54,fontSize: 30),),
                      ),
                      SizedBox(width: 20),
                      InkWell(
                        onTap: (){
                          _handleDelete(context, state.currentIndex);
                        },
                        child: const Text("Ù",style: TextStyle(fontFamily: "Robo",color: Colors.black54,fontSize: 30),),
                      )
                    ],
                  ),
                  body: state.imageList?.isNotEmpty==true ?  DefaultTabController(
                      length:state.imageList?.length ??0 ,
                      child:Column(
                        children: [
                          Expanded(
                            child: TabBarView(
                              controller: _tabController,
                              children:state.imageList!.map(
                                    (image) => KTAnswerPreviewContainerScreen(model: image),
                              ).toList()
                            ),
                          ),
                          Container(
                            width: 200,
                            child: TabBar(
                              labelPadding: EdgeInsets.all(2) ,
                              controller: _tabController,
                              indicator: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.black87,
                              ),
                              labelColor: Colors.black45,
                              unselectedLabelColor: Colors.black45,
                              tabs: List.generate(
                                state.imageList!.length,
                                    (index) =>
                                        Container(
                                          height: 10,
                                          width: 10,
                                          child: CircleAvatar(
                                            backgroundColor: index == state.currentIndex? Colors.black87 : Colors.grey ,
                                          ),
                                        )
                              ),
                            ),
                          )
                        ],
                      )
                  ):
                  const Center(
                    child: Text('No images available'),
                  )
                  );
            },
          )
    );
  }
  Widget _buildImage(String? imagePath){
    return Image.file(File(imagePath??""),fit: BoxFit.cover,);
  }

  void _handleDelete(BuildContext context, int index){
    BlocProvider.of<AnswerPreviewBloc>(context).add(AnswerPreviewOkDialogEvent(
      title: "Delete AnswerSheet",
      message: "Delete AnswerSheet",
    index: index
    ),);

  }
 void  _handleItemDeleted(BuildContext context){
   BlocProvider.of<KTAnswerUploadBloc>(context).add(
     KTAnswerUploadLoadImageDataEvent(answerUpload: BlocProvider.of<AnswerUploadBloc>(context) ),
   );
 }

  Future<void> _cropImage({
     required BuildContext context,
    required String imagePath ,
    required KTAnswerPreviewState state}) async {
    // Ensure the image path exists
    if (File(imagePath).existsSync()) {
      try {
        // Crop the image
        CroppedFile? cropped = await ImageCropper().cropImage(
          sourcePath: imagePath,
          aspectRatioPresets: [
            CropAspectRatioPreset.square,
            CropAspectRatioPreset.ratio3x2,
            CropAspectRatioPreset.original,
            CropAspectRatioPreset.ratio4x3,
            CropAspectRatioPreset.ratio16x9,
          ],
          uiSettings: [
            AndroidUiSettings(
              toolbarTitle: 'Crop Image',
              cropGridColor: Colors.black,
              initAspectRatio: CropAspectRatioPreset.original,
              lockAspectRatio: false,
            ),
            IOSUiSettings(
              title: 'Crop Image',
              aspectRatioLockEnabled: false,
            ),
          ],
        );
        if (cropped != null) {
          BlocProvider.of<KTAnswerPreviewBloc>(context).add(
            KTAnswerPreviewLoadUpdatedImageEvent(destinationPath: imagePath, imagePath:cropped.path ,index: state.currentIndex),
          );

       /*   File(cropped.path).copySync(imagePath);
          File(cropped.path).deleteSync();
      */
        }
      } catch (e) {
        print('Error cropping image: $e');
      }
    }
  }

   void _handleDeleteDialog({
     required BuildContext context,
     required String title,
     required String message,
      required int index

   }) {
     AppMessage.showAlertDialog(context, title: title, content:  message,
         negativeButtonText: 'No',
         positiveButtonText:'yes',
     onNegativePressed: (){
       Navigator.pop(context);
     },
     onPositivePressed: (){
        BlocProvider.of<KTAnswerPreviewBloc>(context).add(
           KTAnswerPreviewDeleteEvent(index: index,
             previewBloc:BlocProvider.of<AnswerPreviewBloc>(context)
           )
       );

     }
     );

   }

  Future<void> _rotateImage({
    required BuildContext context,
    required String imagePath , required KTAnswerPreviewState state}) async {
    // Ensure the image path exists
    if (File(imagePath).existsSync()) {
      try {
        CroppedFile? cropped = await ImageCropper().cropImage(
          sourcePath: imagePath,
          aspectRatioPresets: [
            CropAspectRatioPreset.square,
            CropAspectRatioPreset.ratio3x2,
            CropAspectRatioPreset.original,
            CropAspectRatioPreset.ratio4x3,
            CropAspectRatioPreset.ratio16x9,
          ],
          uiSettings: [
            AndroidUiSettings(
              toolbarTitle: 'Rotate',
              cropGridColor: Colors.black,
              initAspectRatio: CropAspectRatioPreset.original,
              lockAspectRatio: false,
            ),
            IOSUiSettings(
              title: 'Rotate',
              aspectRatioLockEnabled: false,
            ),
          ],
        );
        if (cropped != null) {
          BlocProvider.of<KTAnswerPreviewBloc>(context).add(
            KTAnswerPreviewLoadUpdatedImageEvent(destinationPath: imagePath, imagePath:cropped.path ,index:state.currentIndex )
          );

        }
      } catch (e) {
        print('Error cropping image: $e');
      }
    }


  }
}
