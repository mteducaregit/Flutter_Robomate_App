import 'dart:convert';
import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:robomate/bloc/solution_popup_bloc.dart';
import 'package:mtcomman/helpers/app_message.dart';
import 'package:mtcomman/dialog/information_dialog.dart';
import 'package:mtcomman/utils/html_datas.dart';
import 'package:mtcomman/utils/utils.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/models/dynamic_test_tile_model.dart';

  class SolutionPopupMenuContainer {
  TestTileModel? testTile;
  BuildContext context;
  RelativeRect position ;
   SolutionPopupMenuContainer({required this.testTile, required this.context, required this.position});
  SolutionPopUpBloc? _bloc;

 showMenuItem()
     async {
       _bloc =context.read<SolutionPopUpBloc>();
       _bloc?.context=context;
       await  showMenu(
         context: context,
         position: position,
         items: [

           if(testTile?.instructions?.isNotEmpty==true)
             PopupMenuItem(
               child: Row(
                 children: [
                   Text("ũ",style: TextStyle(fontFamily: "Robo",fontSize: 20,color: Colors.blue),),
                   SizedBox(width: 20,),
                   Text('Information',style: PoppinsTextStyle.medium(color: Colors.black54).size12()),
                 ],
               ),
               onTap: ()
               {
      handleInformation();
               },
               value: true,
             ),

           if(testTile?.testCategoryId.toString().equalsIgnoreCase("4")==true ||testTile?.testCategoryId.toString().equalsIgnoreCase("3")==true)
             PopupMenuItem(
               child: Row(
                 children: [
                   Text("Š",style: TextStyle(fontFamily: "Robo",fontSize: 20,color: Colors.blue),),
                   SizedBox(width: 20,),
                   Text('View Solution',style: PoppinsTextStyle.medium(color: Colors.black54).size12()),
                 ],
               ),
               onTap: ()
               {
                 handleViewSolution();
               },
               value: true,
             ),
           if(testTile?.testCategoryId.toString().equalsIgnoreCase("4")==true)
             PopupMenuItem(
               child: Row(
                 children: [
                   Text("ŕ",style: TextStyle(fontFamily: "Robo",fontSize: 20,color: Colors.blue),),
                   SizedBox(width: 20,),
                   Text('View Report',style: PoppinsTextStyle.medium(color: Colors.black54).size12()),
                 ],
               ),
               onTap: ()
               {
                 handleViewReport();
               },
               value: true,
             ),
           if(testTile?.testCategoryId.toString().equalsIgnoreCase("4")==true)

             PopupMenuItem(
               child: Row(
                 children: [
                   Text("Ř",style: TextStyle(fontFamily: "Robo",fontSize: 20,color: Colors.blue),),
                   SizedBox(width: 20,),
                   Text('View Diagnostic Report',style: PoppinsTextStyle.medium(color: Colors.black54).size12()),
                 ],
               ),
               onTap: ()
               {
                 handleViewDiagnosticReport();
               },
               value: true,
             ),
           if(testTile?.testCategoryId.toString().equalsIgnoreCase("4")==true)

             PopupMenuItem(
               child: Row(
                 children: [
                   Text("Ŕ",style: TextStyle(fontFamily: "Robo",fontSize: 20,color: Colors.blue),),
                   SizedBox(width: 20,),
                   Text('Email Diagnostic Report',style: PoppinsTextStyle.medium(color: Colors.black54).size12()),
                 ],
               ),
               onTap: ()
               {
                 handleEmailDiagnosticReport();
               },
               value: true,
             ),
           if(testTile?.testCategoryId.toString().equalsIgnoreCase("4")==true)
             PopupMenuItem(
               child: Row(
                 children: [
                   Text("D",style: TextStyle(fontFamily: "Robo",fontSize: 20,color: Colors.blue),),
                 SizedBox(width: 20,),
                   Text('Download Diagnostic Report',style: PoppinsTextStyle.medium(color: Colors.black54).size12()),
                 ],
               ),
               onTap: ()
               {
                 handleDownloadDiagnosticReport();
               },
               value: true,
             ),
         ],
       );
    }

  void handleInformation() {
    AppMessage.showInformationDialog(testTile?.instructions,context);
  }

  void handleViewSolution() {
   showLoader(context);
    _bloc?.handleViewSolution(testTile);
  }

  void handleViewReport() {
    showLoader(context);
    _bloc?.viewReportSolutionScreen(testTile,"view");
  }


  void handleViewDiagnosticReport() {
    showLoader(context);
    _bloc?.viewReportSolutionScreen(testTile,"viewdiagnostic");
  }

  void handleEmailDiagnosticReport() {
    showLoader(context);
    _bloc?.viewReportSolutionScreen(testTile,"email");

  }

  void handleDownloadDiagnosticReport() {
     showLoader(context);
    _bloc?.viewReportSolutionScreen(testTile,"download");

  }



}
