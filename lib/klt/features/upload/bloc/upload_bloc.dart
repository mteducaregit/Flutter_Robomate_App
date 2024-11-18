import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../repository/test_module_repo.dart';
import '../model/upload_model.dart';
import 'package:flutter/services.dart';
import 'package:disk_space/disk_space.dart';
import 'package:path_provider/path_provider.dart';

part 'upload_event.dart';
part 'upload_state.dart';

class KTAnswerUploadBloc
    extends Bloc<KTAnswerUploadEvent, KTAnswerUploadState> {
  TestModuleRepository repository;

  KTAnswerUploadBloc({required this.repository})
      : super(KTAnswerUploadState.initial()) {
    on<KTAnswerUploadEvent>((event, emit) async {
      switch (event) {
        case KTAnswerUploadPassDataEvent():
          await _setupData(emitter: emit, data: event.data);
          break;
        case KTAnswerUploadLoadDataEvent():
          await _getDataForWebView(emitter: emit);
          break;
      }
    });
  }

  Future<void> _setupData(
      {required Emitter<KTAnswerUploadState> emitter,
      required KTAnswerUploadModel data}) async {
    emitter(state.setData(data: data));
    add(KTAnswerUploadLoadDataEvent());
  }

  Future<void> _getDataForWebView(
      {required Emitter<KTAnswerUploadState> emitter}) async {
    final data =
        await repository.getSubjectiveTest(testCode: state.data.testCode);
    AppLogger.debug(tag: 'sym.bloc', message: data);

    final url = '''
    <!DOCTYPE html>
    <html>
    <head>
    </head>
    <body>
    $data
    </body></html>
    ''';


    final controller = WebViewController();
    await controller.loadHtmlString(url);
    emitter(state.updateUiState(uiState: UploadUiLoaded(controller: controller,   freeSpace: 0,
        diskSpace: 0)));
  try {
    // Get total disk space in bytes
    double totalSpace = await DiskSpace.getTotalDiskSpace ?? 0;

    // Get free disk space in bytes
    double freeSpace = await DiskSpace.getFreeDiskSpace ?? 0;

    // Convert to GB for better readability
    double totalGB = totalSpace / (1024);
    double freeGB = freeSpace / (1024);


    emitter(state.updateUiState(uiState: UploadUiLoaded(controller: controller,
        freeSpace: freeGB,
        diskSpace: totalGB)));
  }catch(e){

  }

  }
}
Future<void> initDiskSpace() async {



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
