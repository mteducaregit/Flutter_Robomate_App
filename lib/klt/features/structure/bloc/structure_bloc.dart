import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/storage/app_shared_pref.dart';

import '../../../../models/product_content_details_model.dart';
import '../../../repository/test_module_repo.dart';

part 'structure_event.dart';
part 'structure_state.dart';

class KTStructureBloc extends Bloc<KTStructureEvent, KTStructureState> {
  TestModuleRepository repository;

  KTStructureBloc({required this.repository})
      : super(KTStructureState.initial()) {
    on<KTStructureEvent>((event, emit) async {
      switch (event) {
        case StructureLoadCodeEvent():
          await _getCode(emitter: emit);
          break;
        case StructureFetchProductContentEvent():
          await _getList(emitter: emit);
          break;
      }
    });
  }

  Future<void> _getCode({required Emitter<KTStructureState> emitter}) async {
    final pref = AppSharedPref.instance;
    final code =
        pref.getStringFromPref(key: pref.KEY_SELECTED_MODULE_CODE) ?? "";
    emitter(state.setCode(code: code));
    if (code.isEmpty) {
      emitter(state.setUiState(state: StructureEmpty()));
    } else if (code.contains('lock')) {
      final chaptersNames = code.split('_');
      String title = chaptersNames[1];
      String description = 'is Locked';
      emitter(state.setUiState(
          state: StructureLock(title: title, description: description)));
    } else {
      add(StructureFetchProductContentEvent());
    }
  }

  Future<void> _getList({required Emitter<KTStructureState> emitter}) async {
    final pref = AppSharedPref.instance;
    final contents =
        await repository.getContentType(moduleCode: state.moduleCode);

    List<ProductContentDetailModel> avLectures = [];
    List<ProductContentDetailModel> avLectureTest = [];
    List<List<ProductContentDetailModel>> totalContents = [];
    bool isHtml = false;
    if (contents.isNotEmpty) {
      for (int i = 0; i < contents.length; i++) {
        if (contents[i] == "11") {
          final arr = await repository.getContentList(
              moduleCode: state.moduleCode,
              contentTypeCode: contents[i].toString(),
              userCode: pref.userModel?.userCode ?? "");

          avLectures = arr;

          String htmlData = await repository.getHtmlData(
              productContentCode: arr[0].productContentCode ?? "");
          if (htmlData.isNotEmpty) {
            avLectures[0].productContentFileUrl = htmlData;
          }
          totalContents.add(avLectures);
          isHtml = true;
        } else if (contents[i] == "12") {
          final arr = await repository.getContentList(
              moduleCode: state.moduleCode,
              contentTypeCode: contents[i].toString(),
              userCode: pref.userModel?.userCode ?? "");
          avLectureTest = arr;
        } else if (contents[i] == "01" ||
            contents[i] == "09" ||
            contents[i] == "10") {
          final arr = await repository.getContentList(
              moduleCode: state.moduleCode,
              contentTypeCode: contents[i].toString(),
              userCode: pref.userModel?.userCode ?? "");

          avLectures = arr;
          totalContents.add(avLectures);
        } else if (contents[i] == "02") {
          final arr = await repository.getContentList(
              moduleCode: state.moduleCode,
              contentTypeCode: contents[i].toString(),
              userCode: pref.userModel?.userCode ?? "");
          avLectureTest = arr;
        }
      }

      if (!isHtml) {
        totalContents.add(avLectureTest);
      }
    }

    if (totalContents.length == 1) {
      List<ProductContentDetailModel> data = totalContents[0];

      if (data[0].contentTypeCode == "11") {
        if (data[0].productContentFileUrl?.isNotEmpty ?? false) {
          // todo : setup web view
          if (isHtml) {
            // load with base url
            data[0].productContentFileUrl;
          } else {
            data[0].productContentFileUrl;
          }
        } else {
          emitter(state.setUiState(state: StructureEmpty()));
        }
      } else if (data[0].contentTypeCode == "12") {
        final av = data[0];
        if (av.testCode?.isNotEmpty ?? false) {
          // solution view = true
          pref.setBooleanToPref(
              key: pref.KEY_TEST_SOLUTION_VIEWED, value: true);
          // todo : navigate to Welcome
        } else {
          // todo : show snack bar ( "Test not available!")
        }
      } else {
        emitter(state.setUiState(state: StructureEmpty()));
      }
    } else {
      List<ProductContentDetailModel> avLecture = totalContents[0];
      List<ProductContentDetailModel> avTest = totalContents[1];

      if (avLecture.isNotEmpty) {
        ProductContentDetailModel vo = avLecture[0];

        String title = vo.productContentDisplayName ?? "";
        String size = "${vo.dimension2Value} ${vo.dimension2Unit}";
        String duration = "${vo.dimension3Value} ${vo.dimension3Unit}";
        int view = vo.testAttemptCount ??
            0; //this is accessCount , but in flutter there is no accessCount field in DataClass.

        if (avTest.isNotEmpty) {
          emitter(state.setUiState(
              state: StructureHasData(
                  moduleName: title,
                  size: size,
                  duration: duration,
                  viewCount: view,
                  products: avTest)));
        } else {
          emitter(state.setUiState(
              state: StructureHasData(
                  moduleName: title,
                  size: size,
                  duration: duration,
                  viewCount: view,
                  products: [])));
        }
      } else {
        emitter(state.setUiState(state: StructureEmpty()));
      }
    }
  }
}
