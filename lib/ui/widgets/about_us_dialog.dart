import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/helpers/app_message.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';



class AboutUsDialog extends StatefulWidget {

  @override
  State<AboutUsDialog> createState() => _AboutUsDialogState();
}

class _AboutUsDialogState extends State<AboutUsDialog> {


   @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20.0),
            topRight: Radius.circular(20.0),
            bottomLeft: Radius.circular(20.0),
            bottomRight: Radius.circular(20.0),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              height: 150,
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/images/aboutus_banner_big.webp'),
                  fit: BoxFit.cover,
                ),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20.0),
                  topRight: Radius.circular(20.0),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/images/aboutus_back.webp'),
                  fit: BoxFit.cover,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(20.0),
                  bottomRight: Radius.circular(20.0),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Text(
                    'About Robomate+',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 200, // Adjust based on your needs
                    child:_buildWebView(),
                  ),
                  SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            vertical: 12.0, horizontal: 24.0),
                        decoration: BoxDecoration(
                          color: Colors.orange,
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        child: Text(
                          'OK',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

Widget _buildWebView()
{
   return  SingleChildScrollView(
     padding: EdgeInsets.all(16.0),
     child: Column(
       crossAxisAlignment: CrossAxisAlignment.start,
       children: [
         // Main Introduction
         Text(
           '‘ROBOMATE+’ is the world’s largest curriculum-based study platform and a complete learning solution for students. '
               'Robomate+ gives you the convenience to study and revise in the comfort of your homes.',
           style: TextStyle(fontSize: 16.0, color: Color(0xFF5B5657)),
         ),
         SizedBox(height: 16.0),

         // Robomate+ offers
         RichText(
           text: TextSpan(
             text: 'Robomate+ offers:\n',
             style: TextStyle(
               fontWeight: FontWeight.bold,
               fontSize: 16.0,
               color: Color(0xFF443F40),
             ),
             children: [
               TextSpan(
                 text:
                 'Detailed lectures and Practice test series of professional exams like CA Exams including CPT, IPCC, Engineering Entrance Exams such as JEE Mains and Advanced, MHT CET, Medical Entrance Exams including NEET, AIIMS, AIPMT and MBA Entrance CAT, CMAT, GMAT, XAT, MHCET. Students can also take the help of Robomate+ to prepare for NTSE and Olympiads.\n',
                 style: TextStyle(
                   fontSize: 16.0,
                   fontWeight: FontWeight.normal,
                   color: Color(0xFF5B5657),
                 ),
               ),
             ],
           ),
         ),
         SizedBox(height: 16.0),

         // Popular Study Tools
         RichText(
           text: TextSpan(
             text: 'Robomate+ is the most popular study tool for the following:\n',
             style: TextStyle(
               fontWeight: FontWeight.bold,
               fontSize: 16.0,
               color: Color(0xFF443F40),
             ),
             children: [
               TextSpan(
                 text:
                 'CBSE (8-10), ICSE (9-10), and SSC (Maharashtra State Board: 7-10), Commerce (11-12, FYBCom), Science (11-12), and Karnataka (PU1 & 2).\n',
                 style: TextStyle(
                   fontSize: 16.0,
                   fontWeight: FontWeight.normal,
                   color: Color(0xFF5B5657),
                 ),
               ),
             ],
           ),
         ),
         SizedBox(height: 16.0),

         // Platforms availability
         RichText(
           text: TextSpan(
             text: 'Robomate+ App is Available on Tablet, SD Card and Online Videos compatible with the following OS:\n',
             style: TextStyle(
               fontWeight: FontWeight.bold,
               fontSize: 16.0,
               color: Color(0xFF443F40),
             ),
             children: [
               TextSpan(
                 text: 'Android and iOS\n',
                 style: TextStyle(
                   fontSize: 16.0,
                   fontWeight: FontWeight.normal,
                   color: Color(0xFF5B5657),
                 ),
               ),
             ],
           ),
         ),
         SizedBox(height: 16.0),

         // Robomate+ Features
         RichText(
           text: TextSpan(
             text: 'Robomate+ Features:\n',
             style: TextStyle(
               fontWeight: FontWeight.bold,
               fontSize: 16.0,
               color: Color(0xFF443F40),
             ),
           ),
         ),
         SizedBox(height: 8.0),

         // Feature List
         Column(
           crossAxisAlignment: CrossAxisAlignment.start,
           children: [
             _buildFeatureListItem('Video Lectures by Expert Teachers'),
             _buildFeatureListItem('Mapped to the Curriculum'),
             _buildFeatureListItem('Oriented towards Examination'),
             _buildFeatureListItem('Well Organized by Chapter & Module'),
             _buildFeatureListItem('Short 5-7 min videos for easy understanding'),
             _buildFeatureListItem('Simply structured for easy navigation'),
             _buildFeatureListItem('Notes can be added to the Video Timeline'),
             _buildFeatureListItem('Tests After Every Module and Chapter'),
             _buildFeatureListItem('Performance Assessment Feature'),
             _buildFeatureListItem('Study Groups Forum to Clarify Doubts'),
             _buildFeatureListItem('Quick & Reliable Technical Support System'),
           ],
         ),
         SizedBox(height: 16.0),

         // Contact Info
         Row(
           children: [
             Text(
               'Contact:',
               style: TextStyle(fontSize: 16.0, color: Color(0xFF5B5657)),
             ),
             SizedBox(width: 8.0),
             GestureDetector(
               onTap: () async {
                 final Uri phoneUri = Uri(scheme: 'tel', path: '18002676622');
                 if (await canLaunchUrl(phoneUri)) {
                   await launchUrl(phoneUri);
                 } else {
                   AppMessage.successMessage('Could not launch phone dialer');
                 }
               },
               child: Text(
                 '18002676622',
                 style: TextStyle(fontSize: 16.0, color: Color(0xFF2D7FC2)),
               ),
             ),
           ],
         ),
         SizedBox(height: 24.0),
       ],
     ),
   );
}

   Widget _buildFeatureListItem(String feature) {
     return Padding(
       padding: const EdgeInsets.only(bottom: 8.0),
       child: Row(
         children: [
           Icon(Icons.check, color: Colors.orange, size: 20.0),
           SizedBox(width: 8.0),
           Expanded(
             child: Text(
               feature,
               style: TextStyle(fontSize: 16.0, color: Color(0xFF5B5657)),
             ),
           ),
         ],
       ),
     );
   }
}