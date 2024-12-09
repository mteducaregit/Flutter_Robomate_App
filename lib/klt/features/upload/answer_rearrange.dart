import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:reorderable_grid_view/reorderable_grid_view.dart';
import 'package:robomate/helpers/app_message.dart';
import 'package:robomate/klt/features/upload/widget/answer_sheet_image_container.dart';
import 'package:sqflite/sqflite.dart';

import '../../../helpers/app_common.dart';
import '../../../helpers/db_helper/course_db_helper.dart';
import '../../../models/subjective_answer_sheet_model.dart';
import '../../../utils/session_manager.dart';
import '../../../utils/utils.dart';
import '../../repository/test_module_repo.dart';
import 'bloc/event/answer_upload_bloc.dart';
import 'bloc/upload_bloc.dart';

class AnswerRearrange extends StatefulWidget {
  const AnswerRearrange({super.key});

  @override
  State<AnswerRearrange> createState() => _AnswerRearrangeState();
}

class _AnswerRearrangeState extends State<AnswerRearrange> {
  List<SubjectiveAnswerSheetModel>? imageList;

  List<SubjectiveAnswerSheetModel>? tempImageList;
  bool isReOrderMode = false;
  bool orderChanged = false;
  var arg;

  @override
  void initState() {
    Future.delayed(const Duration(milliseconds: 10)).then((value) {
      arg = context.arguments as Map?;
      imageList = arg["imageList"] as List<SubjectiveAnswerSheetModel>?;
      tempImageList = imageList;
      setState(() {});
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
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
          "Long press on thumbnails to arrange your sheets.",
          style: const PoppinsTextStyle.medium(color: Colors.black).size16(),
        ),
      ),
      body: Container(
        child: Column(
          children: [
            if (imageList?.isNotEmpty == true) _reOrderGridView(),
            SizedBox(
              height: 60,
              width: 100.w,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  InkWell(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: _buildCancelButton()),
                  InkWell(
                      onTap: () {
                        _handleSubmit();
                      },
                      child: _buildSubmitButton())
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: 100,
      child: Row(
        children: [
          // Submit icon
          Container(
            width: 20,
            alignment: Alignment.center,
            child: const Text(
              '8',
              style: TextStyle(
                color: Colors.black,
                fontFamily: 'Robo',
                fontSize: 20, // Adjust size as per dimen
              ),
            ),
          ),
          // Submit text
          const Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Ok',
                style: TextStyle(color: Colors.black),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCancelButton() {
    return SizedBox(
      width: 100,
      child: Row(
        children: [
          // Submit icon
          Container(
            width: 20,
            alignment: Alignment.center,
            child: const Text(
              'x',
              style: TextStyle(
                color: Colors.black,
                fontFamily: 'Robo',
                fontSize: 20, // Adjust size as per dimen
              ),
            ),
          ),
          // Submit text
          const Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Cancel',
                style: TextStyle(color: Colors.black),
              ),
            ),
          ),
        ],
      ),
    );
  }

/*  Widget _reOrderGridView(){
     return Expanded(
       child: ReorderableListView(
         scrollDirection: Axis.vertical,
         children: <Widget>[
           if (imageList != null)
             for (int index = 0; index < imageList!.length; index += 1)
               Container(
                 height: 100,
                 width: 10.w,
                 key: ValueKey(imageList?[index]),
                 child:AnswerSheetContainer(imagePath: imageList?[index].answerSheetImagePath??"",
                     imageSize:Utils.getFileSize(imageList?[index].answerSheetImagePath??"" ) ,
                     imagePosition:imageList?[index].answerSheetImageName??"" )

               )
         ],
         onReorder: (int oldIndex, int newIndex) {
           setState(() {
             if (oldIndex < newIndex) {
               newIndex -= 1;
             }
             orderChanged = true;
             final SubjectiveAnswerSheetModel item = imageList!.removeAt(oldIndex);
             imageList!.insert(newIndex, item);
             tempImageList?.insert(newIndex, item);
           });
         },
       ),
     );
  }*/

  Widget _reOrderGridView() {
    return Expanded(
      child: ReorderableGridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 8.0,
          mainAxisSpacing: 8.0,
        ),
        itemCount: imageList?.length,
        itemBuilder: (context, index) {
          final item = imageList?[index];
          return SizedBox(
            height: 150,
            key: ValueKey(item),
            child: AnswerSheetContainer(
              imagePath: item?.answerSheetImagePath ?? "",
              imageSize: Utils.getFileSize(item?.answerSheetImagePath ?? ""),
              imagePosition: item?.answerSheetImageName ?? "",
            ),
          );
        },
        onReorder: (oldIndex, newIndex) {
          setState(() {
            if (oldIndex < newIndex) {
              newIndex -= 1;
            }
            orderChanged = true;
            final item = imageList!.removeAt(oldIndex);
            imageList?.insert(newIndex, item);
          });
        },
      ),
    );
  }

  Future<void> _handleSubmit() async {
    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';
    if (imageList?.isNotEmpty == true) {
      for (int i = 0; i < imageList!.length; i++) {
        var model = imageList![i];
        model.sheetSequenceNo = i + 1;
        await CourseDBHelper.manipulateIndSubjectiveAnswerSheetPaper(
            model: model);
      }
      AppMessage.successMessage("Re-Arranged Successful!");
      BlocProvider.of<KTAnswerUploadBloc>(context).add(
        KTAnswerUploadLoadImageDataEvent(
            answerUpload: BlocProvider.of<AnswerUploadBloc>(context)),
      );
      Navigator.pop(context);
    } else {
      Navigator.pop(context);
    }
  }
}

Future<String?> getProductDatabasePath() async {
  try {
    String? externalDir = await getDatabasesPath();
    if (Platform.isIOS) {
      externalDir = (await getApplicationSupportDirectory()).path;
    }
    String directory =
        "$externalDir${Platform.pathSeparator}${SessionManager.instance.selectedProduct.productCode}";
    AppLogger.log("getProductDatabasePath directory:$directory");
    return directory;
  } catch (e) {
    AppLogger.log(e.toString());
    return null;
  }
}
