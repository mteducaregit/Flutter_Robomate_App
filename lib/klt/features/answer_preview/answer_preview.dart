import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/helpers/app_message.dart';
import 'package:robomate/klt/features/answer_preview/widget/answer_preview_container.dart';
import 'package:robomate/klt/features/upload/widget/upload_loaded_screen.dart';

import '../../../models/subjective_answer_sheet_model.dart';
import '../answer_preview/bloc/answer_preview_bloc.dart';


class KTAnswerPreviewScreen extends StatefulWidget {
  const KTAnswerPreviewScreen({super.key});

  @override
  State<StatefulWidget> createState() => KTAnswerPreviewScreenState();
}

class KTAnswerPreviewScreenState extends State<KTAnswerPreviewScreen>  with TickerProviderStateMixin {

  late TabController _tabController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 0, vsync: this); // Length will be updated dynamically
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        setState(() {
          _currentIndex = _tabController.index;
        });
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<KTAnswerPreviewBloc, KTAnswerPreviewState>(
        builder: (context, state) {
          if (state.imageList?.isNotEmpty == true) {
            // Update TabController length dynamically
            _tabController = TabController(
              length: state.imageList!.length,
              vsync: this,
              initialIndex: _currentIndex,
            );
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
                  state.data.testName,
                  style:
                  const PoppinsTextStyle.medium(color: Colors.black).size16(),
                ),
                actions: [
                  InkWell(
                    onTap: () => _cropImage(imagePath:state.imageList?[_currentIndex].answerSheetImagePath ?? ""),
                    child: const Text("Ƈ",style: TextStyle(fontFamily: "Robo",color: Colors.black54),),
                  ),
                  InkWell(
                    onTap: (){},
                    child: const Text("Ƅ",style: TextStyle(fontFamily: "Robo",color: Colors.black54),),
                  ),
                  InkWell(
                    onTap: (){},
                    child: const Text("Ù",style: TextStyle(fontFamily: "Robo",color: Colors.black54),),
                  )
                ],
              ),
              body: state.imageList?.isNotEmpty==true ?  DefaultTabController(
                  length:state.imageList?.length ??0 ,
                  child:Expanded(
                    child: Column(
                      children: [
                        TabBarView(
                          children: state.imageList!.map((model) {
                            return KTAnswerPreviewContainerScreen(model: model);
                          }).toList(),
                        ),
                        const SizedBox(height: 15,),
                        TabBar(
                          indicator: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: CupertinoColors.inactiveGray,
                          ),
                          indicatorSize: TabBarIndicatorSize.tab,
                          isScrollable: true,
                          tabs: state.imageList!.map((_) {
                            return Tab(
                              icon: Container(
                                width: 10,
                                height: 10,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.grey,
                                ),
                              ),
                            );
                          }).toList(),
                        )

                      ],
                    ),
                  ),

              ):
              const Center(
                child: Text('No images available'),
              )


              );
        },
      );
  }

  Future<void> _cropImage({required String imagePath}) async {
    if (imagePath != null) {
      CroppedFile? cropped = await ImageCropper().cropImage(
          sourcePath:imagePath,
          aspectRatioPresets:
          [
            CropAspectRatioPreset.square,
            CropAspectRatioPreset.ratio3x2,
            CropAspectRatioPreset.original,
            CropAspectRatioPreset.ratio4x3,
            CropAspectRatioPreset.ratio16x9
          ],
          uiSettings: [
          AndroidUiSettings(
          toolbarTitle: 'Crop',
          cropGridColor: Colors.black,
          initAspectRatio: CropAspectRatioPreset.original,
          lockAspectRatio: false),
          IOSUiSettings(title: 'Crop')
    ]);

    if (cropped != null) {


    }
  }
  }
}
