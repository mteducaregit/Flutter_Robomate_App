import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/helpers/app_message.dart';
import '../../bloc/solution_popup_bloc.dart';
import 'package:mtcomman/models/dynamic_test_tile_model.dart';

class DynamicTestListTabletItemContainer extends BasePage {
  TestTileModel? testTile;
  DynamicTestListTabletItemContainer(
      {Key? key, required this.testTile})
      : super(key: key);

  @override
  State<DynamicTestListTabletItemContainer> createState() => _DynamicTestListTabletItemContainer();
}

class _DynamicTestListTabletItemContainer extends BaseState<DynamicTestListTabletItemContainer> {

  final DateTime now = DateTime.now();
  final DateFormat formateYYYYMMDDHHMMSS = DateFormat('yyyy-MM-ddTHH:mm:ss');

  bool visibleTextStatus=false;
  bool visibleSubmitNow=false;

  String testStatusText="";
  String testStatusColor="#327EB3";
    double containerAlpha=1;
  SolutionPopUpBloc? _bloc;

  initData()
   {
     if(widget.testTile?.testStatus?.isNotEmpty==true)
       {
         visibleTextStatus=true;
         if(widget.testTile?.isShowQuestionInSinglePage==true && !(widget.testTile?.isShowEOMR==true)) {
             visibleTextStatus=false;
         } else {
             visibleTextStatus=true;
             if(widget.testTile?.testStatus?.equalsIgnoreCase("started")==true) {
               testStatusText = "Status: Test started";
                testStatusColor="#CE7B17";
               visibleSubmitNow=false;
             } else if(widget.testTile?.testStatus?.equalsIgnoreCase("finished")==true)
               {
                 testStatusText =  "Status: Test finished but not submitted";
                 testStatusColor="#E24F53";
                 visibleSubmitNow=true;
               }
              else if(widget.testTile?.testStatus?.equalsIgnoreCase("submitted")==true)
                {
                  testStatusText ="Status: Test submitted";
                  testStatusColor="#4DAC4A";
                  visibleSubmitNow=false;
                }
           }



       } else {
         visibleTextStatus=false;
       }


      try{
        if(( formateYYYYMMDDHHMMSS.parse(widget.testTile?.testAssignSEndDate ?? now.toString()).isBefore(now) ) )
        {
          containerAlpha=0.5;
          if( widget.testTile?.testStatus?.equalsIgnoreCase("finished")==true) {
            testStatusText =  "Status: Test finished but not submitted";
            testStatusColor="#E24F53";
            visibleSubmitNow=true;
            visibleTextStatus=true;
          }
           else  if( widget.testTile?.testStatus?.equalsIgnoreCase("started")==true)
             {
               testStatusText = "Status: Test started";
               testStatusColor="#CE7B17";
               visibleSubmitNow=true;
               visibleTextStatus=true;
             }
           else
             {
               testStatusText = "Test maximum attempt limit reached.";
               testStatusColor="#E24F53";
               visibleSubmitNow=false;
               visibleTextStatus=true;
             }
          }
         else
           {
              if((widget.testTile?.noOfAttempts??0>0)==true && (widget.testTile?.lastAttemptNumber??0>= (widget.testTile?.noOfAttempts??0))==true)
                {
                  containerAlpha=0.5;
                  if( widget.testTile?.testStatus?.equalsIgnoreCase("finished")==true) {
                    testStatusText =  "Status: Test finished but not submitted";
                    testStatusColor="#E24F53";
                    visibleSubmitNow=true;
                    visibleTextStatus=true;
                  }
                  else  if( widget.testTile?.testStatus?.equalsIgnoreCase("started")==true)
                  {
                    containerAlpha=1;
                    testStatusText = "Status: Test started";
                    testStatusColor="#CE7B17";
                    visibleSubmitNow=false;
                    visibleTextStatus=true;
                  }
                  else
                  {
                    testStatusText = "Test maximum attempt limit reached.";
                    testStatusColor="#E24F53";
                    visibleSubmitNow=false;
                    visibleTextStatus=true;
                  }
                }
              else
                {
                  containerAlpha=1;
                }

           }
      } catch(e)
     {

     }

   }
   @override
  void initState() {
     _bloc =context.read<SolutionPopUpBloc>();
     _bloc?.context=context;
     initData();
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Expanded(
              flex: 1,
              child: buildTestData(widget.testTile)),
          Expanded(
            flex: 3,
             child: Row(
               children: [
                 Expanded(flex: 1,child: buildQMAContainer(widget.testTile)),
                 Expanded( flex: 1,child: buildPlayContainer(widget.testTile))
               ],
             ),
           ),

          InkWell(
              onTap: (){
                handlePlayContainer(widget.testTile) ;
              },
              child: Text("Đ",style: TextStyle(fontFamily: "Robo",fontSize: 40),)
          )
        ],
      ),
    );
  }

 Widget buildTestData(TestTileModel? testTile)
 {
    return  Expanded(
      flex: 1,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
      children: [
      Text(testTile?.testName??"N/A",style: PoppinsTextStyle.medium().size14(),maxLines: 2,),
       SizedBox(height: 10,),
        Text(testTile?.categoryName??"N/A",style: PoppinsTextStyle.medium().size14()),
        SizedBox(height: 10,),
        buildTestStatusContainer(testTile),
        buildStartDateToEndDate(testTile)
      ],
          ),
    );
 }

  Widget buildPlayContainer(TestTileModel? testTile)
  {
     return  Expanded(
         flex: 1,
       child: Row(
         children: [
           Expanded(
             flex: 1,
             child: InkWell(
                 onTap: (){
                   handleView(testTile);
                 },
                 child: Text("ŕ",style: TextStyle(fontFamily: "Robo",fontSize: 30,color: HexColor.fromHex("#53AED5")),)
             ),
           ),
           Expanded(
             flex: 1,
             child: InkWell(
                 onTap: (){
                   handleDetails(testTile);
                 },
                 child: Text("Ř",style: TextStyle(fontFamily: "Robo",fontSize: 30,color: HexColor.fromHex("#53AED5")),)
             ),
           ),
           Expanded(
             flex: 1,
             child: InkWell(
                 onTap: (){
                    handleEmail(testTile);
                 },
                 child: Text("Ŕ",style: TextStyle(fontFamily: "Robo",fontSize: 30,color: HexColor.fromHex("#53AED5")))
             ),
           ),
           Expanded(
             flex: 1,
             child: InkWell(
                 onTap: (){
                   handleDownload(testTile);
                 },
                 child: Text("D",style: TextStyle(fontFamily: "Robo",fontSize: 30,color: HexColor.fromHex("#53AED5")))
             ),
           ),
         ],
       ));
  }
 
  Widget buildTestStatusContainer(TestTileModel? testTile)
  {
     return Row(
       mainAxisAlignment: MainAxisAlignment.spaceBetween,
       children: [
      if(visibleTextStatus)
          Text("${testStatusText}",style: PoppinsTextStyle.medium(color: HexColor.fromHex(testStatusColor)).size14(),),
       if(visibleSubmitNow)
         InkWell(
       onTap: ()
       {
        handleSubmit(testTile);
       },
        child: Text("Submit Now",style: PoppinsTextStyle.medium(color: Colors.redAccent).size14(),),
     )

       ],
     );
  }

   Widget buildStartDateToEndDate(TestTileModel? testTile)
   {
      return  Row(
        children: [
          Text("From : ${testTile?.startDate}\n${testTile?.startTime}",style: PoppinsTextStyle.medium(color: Colors.blueAccent).size12(),),
       SizedBox(width: 10),
          Text("To : ${testTile?.endDate}\n${testTile?.endTime}",style: PoppinsTextStyle.medium(color: Colors.blueAccent).size12(),),
        ],
      );
   }

 Widget buildQMAContainer(TestTileModel? testTile)
 {
   int totalTestAttemptCount=testTile?.noOfAttempts??0;
   int testAttemptedCount=testTile?.lastAttemptNumber??0;
   if(totalTestAttemptCount>0 && testAttemptedCount>totalTestAttemptCount)
     {
       testAttemptedCount=totalTestAttemptCount;
     }

   String noOfAttempt=totalTestAttemptCount.toString();
   if(totalTestAttemptCount==0)
     {
       noOfAttempt="&#8734;";
     }


  return    Row(
    mainAxisAlignment: MainAxisAlignment.start,
       mainAxisSize: MainAxisSize.min,
       children: [
         Expanded(
             flex: 1,child: Center(child: buildTestDetailColumn(value: testTile?.paperTotalQuestion??0))),
         Expanded(
             flex: 1,child: Center(child: buildTestDetailColumn(value:testTile?.paperTotalMarks??0 ))),
         Expanded(
             flex: 1,child: Center(child: buildTestDetailColumn(value: "${testAttemptedCount}/${noOfAttempt}"))),
         Expanded(
             flex: 1,child:  InkWell(
             onTap: ()
             {
               handleViewSolution(testTile);
             },
             child: Text("Š",style: TextStyle(fontFamily: "Robo",fontSize: 30,color:HexColor.fromHex("#1AB799") ),))),

       ],
     ) ;
 }
  Widget buildTestDetailColumn({ value}) {
    return Text(value, style: const PoppinsTextStyle.medium().size14());
  }


  void handlePlayContainer(TestTileModel? testTile) {
    AppMessage.showInformationDialog(testTile?.instructions, context);
  }

  void handleDetails(TestTileModel? testTile) {
    _bloc?.viewReportSolutionScreen(testTile,"viewdiagnostic");

  }

  void handleView(TestTileModel? testTile) {
    _bloc?.handleViewSolution(testTile);
  }

  void handleViewSolution(TestTileModel? testTile) {
    _bloc?.viewReportSolutionScreen(testTile,"view");
  }

  void handleDownload(TestTileModel? testTile) {
    _bloc?.viewReportSolutionScreen(testTile,"download");

  }

  void handleEmail(TestTileModel? testTile) {
    _bloc?.viewReportSolutionScreen(testTile,"email");

  }

  void handleSubmit(TestTileModel? testTile) {
    if(isConnectionAvailable==true) {
      _bloc?.submitFinishedTest(testTile, false);
    }
    else
    {
      AppMessage.errorMessage("Internet connection unavailable.");
    }
  }



}


