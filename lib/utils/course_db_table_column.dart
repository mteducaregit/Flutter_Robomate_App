class CourseDBTableColumn {
  //table
  static const tableQuestion = "Question";
  static const tableTest = "Test";
  static const tableSubject = "Subject";
  static const tableContentStructure = "ContentStructure";
  static const tableEOLSubjAnswerSheetDetails = "EOLSubjAnswersheetDetails";
  static const tableEOCSubjAnswerSheetDetails = "EOCSubAnswersheetDetails";
  static const tableHTMLContent = "HtmlContents";
  static const tableSubjectTestSummaryDetails =
      "SubjectiveTestScoreSummaryDetails";
  static const String tableRevision = "Revision";
  static const String testScoreIndividualDetails = "TestScoreIndividualDetails";
  static const String tableTestScoreSummaryDetails = "TestScoreSummaryDetails";
  static const String TABLE_EOMTESTRESULTDETAILS = "EOMTestResultDetails";
  static const String TABLE_EOLTESTRESULTDETAILS = "EOLObjTestResultDetails";
  static const String TABLE_EOCTESTRESULTDETAILS = "EOCObjTestResultDetails";


  //column
  static const columnQuestionInstruction = "Instructions";
  static const columnQuestionMatchA = "MatchA";
  static const columnQuestionMatchB = "MatchB";
  static const columnQuestionMatchC = "MatchC";
  static const columnSubjectAnswerSheetSequenceName = "SheetSequenceName";
  static const columnTestUpdateStatus = "TestUpdateStatus";
  static const columnSubjectIsNew = "IsNew";
  static const columnContentAVChanged = "ProductContentAVChanged";
  static const columnContentDownloadState = "ProductContentDownloadState";
  static const columnContentVideoPlayResumePosition =
      "ProductContentVidPlayResumePos";
  static const columnContentVideoPlayResumeWindow =
      "ProductContentVidPlayResumeWindow";
  static const columnHTMLContentProductCode = "ProductContentCode";

  static const columnProductContentCode = "ProductContentCode";

  static const String columnEolSubjectAnswerSheetId =
      "EOLSubjPaperCorrectionAnswersheetId";
  static const String columnEocSubjectAnswerSheetId =
      "EOCSubjPaperCorrectionAnswersheetId";

  static const String columnSheetSequenceNo = "SheetSequenceNo";

  static const String columnRevisionName = "RevisionName";
  static const String columnRevisionProductContentCode = "ProductContentCode";
  static const String columnRevisionSubjectCode = "SubjectCode";
  static const String columnRevisionUserCode = "UserCode";
  static const String columnRevisionSequence = "Sequence";
  static const String columnRevisionThumbPath = "ThumbPath";


  //test result
  //todo: refactor name
  static const String colTestResultDetailsUserCode = "StudentUserCode";
  static const String colTestResultDetailsCenterCode = "CenterCode";
  static const String colTestResultDetailsBatchCode = "BatchCode";
  static const String COL_TESTRESULTDETAILS_PRODUCTCODE = "ProductCode";
  static const String COL_TESTRESULTDETAILS_PRODUCTCONTENTCODE = "ProductContentCode";
  static const String COL_TESTRESULTDETAILS_TESTCODE = "TestCode";
  static const String COL_TESTRESULTDETAILS_QUESTIONCODE = "QuestionCode";
  static const String COL_TESTRESULTDETAILS_ISQUESTIONSKIPPED = "IsQuestionSkipped";
  static const String COL_TESTRESULTDETAILS_ISANSWEREDCORRECT = "IsAnsweredCorrect";
  static const String COL_TESTRESULTDETAILS_ATTEMPTEDANSWER = "AttemptedAnswer";
  static const String COL_TESTRESULTDETAILS_QUESTIONMARKS = "QuestionMarks";
  static const String COL_TESTRESULTDETAILS_QUESTIONMARKSOBTAINED = "QuestionMarksObtained";
  static const String COL_TESTRESULTDETAILS_QUESTIONDURATION = "QuestionDuration";
  static const String COL_TESTRESULTDETAILS_ANSORDERSEQ = "AnswerOrderSeq";
  static const String COL_TESTRESULTDETAILS_ATTEMPTEDTESTDATE = "AttemptedTestDate";
  static const String COL_IS_SYNC = "IsSync";
}
