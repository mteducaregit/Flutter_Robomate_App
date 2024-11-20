import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/models/subjective_answer_sheet_model.dart';
import 'package:sprintf/sprintf.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../../../models/subject_test_summary_model.dart';
import '../../../../routes/routes.dart';
import '../../../../storage/app_shared_pref.dart';
import '../../../../utils/mt_constants.dart';
import '../../../../utils/session_manager.dart';
import '../../../../utils/utils.dart';
import '../../../repository/test_module_repo.dart';
import 'package:disk_space/disk_space.dart';

import '../../upload/model/upload_model.dart';

part 'answer_preview_event.dart';
part 'answer_preview_state.dart';

class KTAnswerPreviewBloc
    extends Bloc<KTAnswerPreviewEvent, KTAnswerPreviewState> {
  TestModuleRepository repository;
  AppSharedPref pref = AppSharedPref.instance;
  final connectivityResult = Connectivity().checkConnectivity();

  List< SubjectiveAnswerSheetModel> answerSheetModelList = [];

  KTAnswerPreviewBloc({required this.repository})
      : super(KTAnswerPreviewState.initial()) {
    on<KTAnswerPreviewEvent>((event, emit) async {
      switch (event) {
        case KTAnswerPreviewPassDataEvent():
        //  await _setupData(answerUpload: event.answerUpload , emitter: emit, data: event.data);
          break;

      }
    });
  }


}

String loadData(String data, bool screenTypeMobile, String delimiter) {
  final StringBuffer str = StringBuffer();
  str.write('<!DOCTYPE html>');
  str.write('<html>');
  str.write('<head>');
  str.write('<meta charset="UTF-8">');
  if (screenTypeMobile) {
    str.write(
        '<link rel="stylesheet" href="packages/your_app/assets/mt_template.css">');
  } else {
    str.write(
        '<link rel="stylesheet" href="packages/your_app/assets/mt_template_tablet.css">');
  }
  str.write(
      '<link rel="stylesheet" href="packages/your_app/assets/style.css">');
  if (data.toLowerCase().contains("akrutidevnatraj") ||
      data.toLowerCase().contains("akruti_marathi")) {
    str.write('<style>');
    str.write(
        '@font-face {font-family: "Akruti"; src: "packages/your_app/assets/fonts/AakritiRegular.ttf";}');
    str.write(
        '@font-face {font-family: "Akruti_Marathi"; src: "packages/your_app/assets/fonts/AKRUTI_L.ttf";}');
    str.write(
        '@font-face {font-family: "akrutidevnatraj"; src: "packages/your_app/assets/fonts/akrutidevnatrajnormal.ttf";}');
    // Assuming applySymbolFont() returns a String with CSS styles
    str.write(applySymbolFont());
    str.write('p { margin: 0 0 10px; }');
    str.write(
        '#questionTemplateQuestion > table > tbody > tr:first-child > td:first-child { min-width: 30px; }');
    str.write(
        '#questionTemplateQuestion > table > tbody > tr > td:last-child { min-width: 15px; text-align: left !important; }');
    str.write('</style>');
  }
  if (data.contains(delimiter)) {
    str.write(getMathJaxData(
        delimiter)); // Assuming getMathJaxData() returns a String
  }
  str.write(
      '<script src="packages/your_app/assets/appjs/jquery-2.2.0.min.js"></script>');
  str.write('</head>');
  str.write('<body>');
  str.write(data);
  str.write('</body></html>');
  return str.toString();
}

String applySymbolFont() {
  final strReturn = StringBuffer();
  // No need for API level check in Flutter, fonts are loaded from assets
  strReturn.write(
      '@font-face {font-family: "symbol"; src: "packages/your_app/assets/fonts/symbol.ttf";}');
  strReturn.write(
      '@font-face {font-family: "Renfrew"; src: "packages/your_app/assets/fonts/RENFREWN.ttf";}');
  strReturn.write(
      '@font-face {font-family: "Rupee Foradian"; src: "packages/your_app/assets/fonts/Rupee_Foradian_0.ttf";}');
  return strReturn.toString();
}

String getMathJaxData(String delimeter) {
  final StringBuffer str = StringBuffer();
  str.write(
      '<script type="text/x-mathjax-config">MathJax.Hub.Config({\n  tex2jax: {inlineMath: [["$delimeter","$delimeter"], ["\\\\(","\\\\)"]]},  webFont: "STIX-Web",  imageFont: null,  MathMenu: { showRenderer: false },  showMathMenu: false});</script>');
  str.write(
      '<script type="text/javascript" src="packages/your_app/assets/MathJax/MathJax.js?config=TeX-AMS_HTML-full"></script>');
  return str.toString();
}
