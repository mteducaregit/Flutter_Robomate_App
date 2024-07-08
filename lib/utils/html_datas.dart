import 'dart:io';
import 'package:path_provider/path_provider.dart';


class HTMLDatas {

  static  String loadHTMLData(String data, bool screenTypeMobile) {
    StringBuffer str = StringBuffer();
    str.write('<!DOCTYPE html>');
    str.write('<html>');
    str.write('<head>');
    str.write(
        '<meta http-equiv="content-type" content="text/html; charset=UTF-8">');
    if (screenTypeMobile) {
      str.write(
          '<link rel="stylesheet" href="file:///android_asset/mt_template.css" type="text/css" />');
    } else {
      str.write(
          '<link rel="stylesheet" href="file:///android_asset/mt_template_tablet.css" type="text/css" />');
    }
    str.write(
        '<link rel="stylesheet" href="file:///android_asset/style.css" type="text/css" />');
    if (data.toLowerCase().contains("akrutidevnatraj") ||
        data.toLowerCase().contains("akruti_marathi")) {
      str.write('<style type="text/css">\n'
          '@font-face {font-family:"Akruti";\n'
          'src: url("file:///android_asset/fonts/AakritiRegular.ttf");}' +
          '\n' +
          '@font-face {font-family:"Akruti_Marathi";\n'
              'src: url("file:///android_asset/fonts/AKRUTI_L.ttf");}' +
          '\n' +
          '@font-face {font-family:"akrutidevnatraj";' +
          'src: url("file:///android_asset/fonts/akrutidevnatrajnormal.ttf");}' +
          '\n');
      str.write(applySymbolFont());
      str.write('\n');
      str.write('p {\n'
          '    margin: 0 0 10px;\n'
          '}\n');
      str.write(
          '#questionTemplateQuestion > table > tbody > tr:first-child > td:first-child {\n'
              '            min-width: 30px;\n'
              '        #questionTemplateQuestion > table > tbody > tr > td:last-child {\n'
              '            min-width: 15px;\n'
              '            text-align: left !important;\n'
              '        }');
      str.write('</style>');
    }
    // Replace "your_mathjax_delimeter" with your actual MathJax delimiter
    String delimiter = "your_mathjax_delimiter";
    if (data.contains(delimiter)) {
      str.write(getMathJaxData(delimiter));
    }
    str.write(
        '<script src="file:///android_asset/appjs/jquery-2.2.0.min.js"></script>');
    str.write('</head>');
    str.write('<body>');
    str.write(data);
    str.write('</body></html>');
    return str.toString();
  }

   static String loadInfo(String info, bool isScreenTypeMobile) {
    StringBuffer str = StringBuffer();
    str.write('<!DOCTYPE html>');
    str.write('<html>');
    str.write('<head>');
    str.write('<meta http-equiv="content-type" content="text/html; charset=UTF-8">');
    if (isScreenTypeMobile) {
      str.write('<link rel="stylesheet" href="assets/mt_template.css" type="text/css" />');
    } else {
      str.write('<link rel="stylesheet" href="assets/mt_template_tablet.css" type="text/css" />');
    }
    str.write('<link rel="stylesheet" href="assets/style.css" type="text/css" />');
    if (info.toLowerCase().contains("akrutidevnatraj") || info.toLowerCase().contains("akruti_marathi")) {
      str.write('''
        <style type="text/css">
          @font-face {font-family:"Renfrew"; src:url("assets/fonts/RENFREWN.ttf");}
          @font-face {font-family:"Akruti"; src: url("assets/fonts/AakritiRegular.ttf");}
          @font-face {font-family:"Akruti_Marathi"; src: url("assets/fonts/AKRUTI_L.ttf");}
          @font-face {font-family:"akrutidevnatraj"; src: url("assets/fonts/akrutidevnatrajnormal.ttf");}
      ''');
      str.write(applySymbolFont());
      str.write('</style>');
    } else {
      str.write('''
        <script type="text/x-mathjax-config">
          MathJax.Hub.Config({
            tex2jax: {inlineMath: [["\$","\$\"],["\\(","\\)"]]},
            webFont: "STIX-Web",
            imageFont: null,
            MathMenu: { showRenderer: false },
            showMathMenu: false
          });
        </script>
        <style type="text/css">
          @font-face {font-family:"Renfrew"; src:url("assets/fonts/RENFREWN.ttf");}
      ''');
      str.write(applySymbolFont());
      str.write('</style>');
      str.write('<script type="text/javascript" src="assets/MathJax/MathJax.js?config=TeX-AMS_HTML-full"></script>');
    }
    str.write('<script src="assets/appjs/jquery-2.2.0.min.js"></script>');
    if (info.contains("\$\$")) {
      str.write("<script>\n\$(document).ready(function(){\n        \$(\"#div1\").fadeIn(3000);\n});</script>");
    } else {
      str.write(
          "<script>\n\$(document).ready(function(){\n        \$(\"#div1\").fadeIn(0);\n});</script>"

      );
    }
    str.write('</head>');
    str.write('<body>');
    str.write('<form id="sampleform">');
    str.write('<h3>');
    str.write('<div id="div1" style="font-size:16px; display:none;">$info</div>');
    str.write('</h3>');
    str.write('</form>');
    str.write('</body></html>');

    return str.toString();
  }

  static  String applySymbolFont() {
    String strReturn = "";
    // Implement your symbol font logic here
    strReturn = "@font-face {font-family:\"symbol\";" +
        "src: url(\"file:///android_asset/fonts/symbol.ttf\");}\n";
    strReturn = strReturn +
        "@font-face {font-family:\"Renfrew\";" +
        "src:url(\"file:///android_asset/fonts/RENFREWN.ttf\");}\n";
    strReturn = strReturn +
        "@font-face {font-family:\"Rupee Foradian\";" +
        "src: url(\"file:///android_asset/fonts/Rupee_Foradian_0.ttf\");}";
    return strReturn;
  }

  static String getMathJaxData(String delimiter) {
    StringBuffer str = StringBuffer();
    str.write('<script type="text/x-mathjax-config">\n');
    str.write('MathJax.Hub.Config({\n');
    str.write(
        'tex2jax: {inlineMath: [["$delimiter","$delimiter"],["\\\\(","\\\\)"]]},\n');
    str.write('webFont: "STIX-Web",\n');
    str.write('imageFont: null,\n');
    str.write('MathMenu: { showRenderer: false },\n');
    str.write('showMathMenu: false\n');
    str.write('});\n');
    str.write('</script>\n');
    str.write(
        '<script type="text/javascript" src="file:///android_asset/MathJax/MathJax.js?config=TeX-AMS_HTML-full"></script>\n');
    return str.toString();
  }


  static  Future<bool> createTestHtmlFile(String data, String fileName) async {
    bool isSuccess = true;
    try {
      Directory? externalDir = await getExternalStorageDirectory();
      if (externalDir == null) {
        return false;
      }

      String filePath = '${externalDir.path}${Platform.pathSeparator}TEST${Platform.pathSeparator}$fileName';

      if (await createDirIfNotExists(filePath)) {
        File testFile = File(filePath);
        if (await testFile.exists()) {
          await testFile.delete();
        }
        await testFile.create(recursive: true);
        await testFile.writeAsString(data, mode: FileMode.append);
      }
    } catch (ex) {
      print(ex.toString());
      isSuccess = false;
    }
    return isSuccess;
  }

   static Future<bool> createDirIfNotExists(String filePath) async {
    try {
      String dirPath = filePath.substring(0, filePath.lastIndexOf(Platform.pathSeparator));
      Directory dir = Directory(dirPath);
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      return true;
    } catch (e) {
      print(e.toString());
      return false;
    }
  }

}