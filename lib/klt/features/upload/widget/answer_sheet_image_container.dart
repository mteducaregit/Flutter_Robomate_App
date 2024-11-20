import 'package:flutter/material.dart';

class AnswerSheetContainer extends StatelessWidget {
 String imagePath;
 String imageSize;
 String imagePosition;

 AnswerSheetContainer({super.key,
   required this.imagePath,
   required this.imageSize,
   required this.imagePosition,

 });


  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.8, // Adjust as per `@dimen/sheet_width`
      margin: const EdgeInsets.only(left: 10),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            children: [
              Container(
                width: double.infinity,
                height: 200.0,
                child: Image.asset(imagePath, fit: BoxFit.cover,),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  width: double.infinity,
                  height: kToolbarHeight, // `?android:attr/actionBarSize`
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.grey.withOpacity(0.0),
                        Colors.grey, // Match `@drawable/gradient_grey_bottom`
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 5.0,
                left: 5.0,
                child: Text(imageSize, style: TextStyle(color: Colors.white,),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8.0),
          Text(
            imagePosition,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
