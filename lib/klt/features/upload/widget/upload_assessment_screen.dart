import 'package:flutter/material.dart';
import 'package:robomate/helpers/app_common.dart';

class UploadAssessmentScreen extends StatelessWidget {

  VoidCallback okTap;

  UploadAssessmentScreen({
    required this.okTap
});
   var bodyList=["Write on the answer sheet shared by teacher.",
   "Once you are done with it tap on Upload 'Answer Sheet' button." ,
"Capture answersheets.",
"If needed re-arrange your answer sheets.",
     "Once you are sure with the answer sheet order tap on 'Submit Answer Sheet' button."
   ];

   var bodyIcon=[
     "\\",
     "ý",
    "à",
     "ł",
    "Ö"
   ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Container(
          height: 60.h,
          width: 100.w,
          padding: EdgeInsets.all(10.0),
          decoration: BoxDecoration(
            color: HexColor.fromHex("#17a8de"),
            borderRadius: BorderRadius.circular(10.0), // Customize as needed
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 5.0,
                offset: Offset(0, 5),
              ),
            ],
         
          ),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: Text(
                    'Lets Upload the answer paper', // Replace with localized string
                    style: TextStyle(
                      fontSize: 20.0, // Assuming textAppearanceLarge
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              ...List.generate(bodyList.length, (index) {
                return Padding(
                  padding: const EdgeInsets.only(top: 10.0), // Assuming ap_popup_text_margin_top
                  child: Row(
                    children: [
                      Container(
                        width: 25,
                        height: 25,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white),
                        ),
                        child: Text(
                          '${index + 1}',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        flex: 7,
                        child: Text(
                          bodyList[index], // Replace with localized strings
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            bodyIcon[index],
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontFamily:"Robo",
                              fontSize: 18.0, // Assuming icon_appearence_large
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(top: 10.0, right: 10.0),
                  child: ElevatedButton(
                    onPressed: okTap,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF119748), // Button background color
                      elevation: 5.0,
                      fixedSize: Size(
                        MediaQuery.of(context).size.width * 0.3, // Assuming button width
                        48.0, // Assuming ?android:attr/actionBarSize
                      ),
                    ),
                    child: Text(
                      'Got It',
                      style: TextStyle(
                        fontSize: 16.0, // Assuming textAppearanceMedium
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
