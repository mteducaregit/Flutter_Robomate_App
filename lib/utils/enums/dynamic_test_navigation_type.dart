sealed class  DynamicTestNavigationType
{

}
class  TestWelcomeScreen  extends DynamicTestNavigationType{
  String? testStartedDeviceID;
  String? testStartedPaperID;
  int? lapsedTime;
  TestWelcomeScreen(this.testStartedDeviceID,this.testStartedPaperID,this.lapsedTime);

}
class  ShowGenericPopUp  extends DynamicTestNavigationType{
   int? duration;
   String? deviceID;
   String? startedTestAssignmentPaperID;
   String? answered;
   String? unanswered;
   String? strTimeRemaining;
   int? lapsedTime ;
   ShowGenericPopUp(this.duration,this.deviceID,this.startedTestAssignmentPaperID,this.answered,this.unanswered,this.strTimeRemaining,this.lapsedTime);
}
class  TestDisplayScreen  extends DynamicTestNavigationType{}

/*
enum  DynamicTestNavigationType
{


  TESTWELCOMSCREEN,
  SHOWGENERICPOPUP,
  TESTDISPLAYSCREEN;
}*/
