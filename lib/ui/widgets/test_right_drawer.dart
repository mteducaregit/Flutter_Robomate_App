import 'package:flutter/material.dart';
import 'package:mtcomman/utils/extensions.dart';

import 'package:mtcomman/models/question_model.dart';

class TestRightDrawer extends StatefulWidget {
  final List<QuestionModel> questions;
  TabController? tabController;
  final Function(int, int) onTabItem;

  TestRightDrawer( {required this.questions ,
    required this.tabController,
     required this.onTabItem
  });

  @override
  State<TestRightDrawer> createState() => _TestRightDrawerState();
}

class _TestRightDrawerState extends State<TestRightDrawer> {

  @override
  void initState() {

    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    int answerCount = 0, skippedCount = 0, notVisitedCount = 0, markForReviewCount = 0, answeredMarkForReview = 0;

    for( var model in widget.questions){
      bool isMarkForReview=model.isMarkForReview??false;
      if(  model.userSelectedOption?.isEmpty==true ||model.userSelectedOption!=null ){
        if(isMarkForReview){
          markForReviewCount++;
        }else{
          if(model.isSkip==true){
            skippedCount++;
          }else{
            answerCount++;

          }
        }
      }else{
        if(isMarkForReview){
          answeredMarkForReview++;
        }else{
          notVisitedCount++;

        }
      }
    }

    return Scaffold(
      body: Container(
        color: Colors.white,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Row 1: Answered and Unanswered
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Row(
                children: [
                  _buildStatusWidget(
                    iconText: "ö",
                    iconColor: "#63B246",
                    count: "${answerCount}",
                    countColor: Colors.white,
                    title: "Answered",
                  ),
                  _buildStatusWidget(
                    iconText: "Ā",
                    iconColor: "#C42B27",
                    count: "${skippedCount}",
                    countColor: Colors.white,
                    title: "Unanswered",
                  ),
                ],
              ),
            ),
            // Row 2: Not Visited and Mark for Review
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                children: [
                  _buildStatusWidget(
                    iconText: "Ď",
                    iconColor: "#C1C1C1",
                    count: "${notVisitedCount}",
                    countColor: Colors.black87,

                    title: "Not Visited",
                  ),
                  _buildStatusWidget(
                    iconText: "Ã",
                    iconColor: "#FF8F00",
                    count: "${markForReviewCount}",
                    countColor: Colors.white,

                    title: "Mark for Review",
                  ),
                ],
              ),
            ),
            // Row 3: Answered and Marked for Review
            Padding(
              padding: const EdgeInsets.only(left: 10, right: 10, top: 10),
              child: Row(
                children: [
                  _buildStatusWidget(
                    iconText: "Ã",
                    iconColor: "#FF8F00",
                    count: "${answeredMarkForReview}",
                    countColor: Colors.white,
                    title: "Answered and Marked for Review",
                  ),
                ],
              ),
            ),
            // Choose Question
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Container(
                height: 35,
                color: Color(0xFFEBEAEA),
                padding: const EdgeInsets.only(left: 15),
                alignment: Alignment.centerLeft,
                child: Text(
                  "Choose a Question",
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
            // RecyclerView
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child:GridView.builder( itemCount: widget.questions.length,
                    gridDelegate:  SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 5,
                        crossAxisSpacing: 4.0,
                        mainAxisSpacing: 4.0), itemBuilder:  (context, index) {
                       var countValue="${index+1}";

                      if(widget.questions[index].isMarkForReview==true){
                        return    _buildRowWidget(
                          iconText: "Ã",
                          iconColor: "#FF8F00",
                          count: countValue,
                          countColor: Colors.white,
                            index: index
                        );
                      }else{
                        if(widget.questions[index].isSkip==true){
                          return    _buildRowWidget(
                            iconText: "Ā",
                            iconColor: "#C42B27",
                            count: countValue,
                            countColor: Colors.white,
                              index: index
                          );
                        }else if(widget.questions[index].isSubmit==true){
                          return    _buildRowWidget(
                            iconText: "ö",
                            iconColor: "#63B246",
                            count: countValue,
                            countColor: Colors.white,
                              index: index
                          );
                        }else if(!(widget.questions[index].isSubmit==true) && !(widget.questions[index].isSkip==true) && !(widget.questions[index].userSelectedOption?.isNotEmpty==true)){
                          return    _buildRowWidget(
                            iconText: "Ď",
                            iconColor: "#C1C1C1",
                            count: countValue,
                            countColor: Colors.black87,
                              index: index
                          );
                        }else if(widget.questions[index].isMarkForReview==true && !(widget.questions[index].userSelectedOption?.isNotEmpty==true)){
                          return    _buildRowWidget(
                            iconText: "Ã",
                            iconColor: "#63B246",
                            count: countValue,
                            countColor: Colors.white,
                              index: index
                          );
                        }else{
                          return    _buildRowWidget(
                            iconText: "Ď",
                            iconColor: "#C1C1C1",
                            count: countValue,
                            countColor: Colors.black87,
                            index: index
                          );
                        }

                      }



                    })


              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper function to build status widgets
  Widget _buildStatusWidget({
    required String iconText,
    required String iconColor,
required Color  countColor,
    required String count,
    required String title,
  }) {
    return Expanded(
      child: Row(
        children: [
          Stack(
            children: [
              Container(
                width: 25,
                height: 25,
                alignment: Alignment.center,
                child: Text(
                  iconText,
                  style: TextStyle(fontFamily: 'Robo',
                      fontSize: 20, color: HexColor.fromHex(iconColor)),
                ),
              ),
      Center(
        child: Container(
          width: 20,
          height: 20,
          alignment: Alignment.center,
          margin: EdgeInsets.only(left: 3, right: 2,top: 3),
          child: Text(
            count,
            style: TextStyle(fontSize: 10, color: countColor),
          ),
        ),
      )
            ],
          ),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                  fontSize: 10, color: Colors.black),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRowWidget({
    required String iconText,
    required String iconColor,
    required Color  countColor,
    required String count,
    required int index
  }) {
    return InkWell(
      onTap: (){
        widget.onTabItem( index , widget.tabController!.index);
      },
      child: Container(
        width: 30,
        height: 30,
        child: Stack(
          children: [
            Container(
              width: 25,
              height: 25,
              alignment: Alignment.center,
              child: Text(
                iconText,
                style: TextStyle(fontFamily: 'Robo',
                    fontSize: 20, color: HexColor.fromHex(iconColor)),
              ),
            ),
            Container(
              width: 20,
              height: 20,
              alignment: Alignment.center,
              margin: EdgeInsets.only(left: 3, right: 2,top: 3),
              child: Text(
                count,
                style: TextStyle(fontSize: 10, color: countColor),
              ),
            )
          ],
        ),
      ),
    );
  }
}

