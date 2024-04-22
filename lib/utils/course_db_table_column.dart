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
  static const String tableLectureAttendanceDetails =
      "StudentLectureAttendanceDetails";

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

  static const String columnLectureAttendanceDetailsId =
      "StudentLectureAttendanceDetailsId";
  static const String columnLectureAttendanceDetailsUserCode =
      "StudentUserCode";
  static const String columnLectureAttendanceDetailsLectureCode =
      "LectureDetailsCode";
  static const String columnLectureAttendanceDetailsCenterCode = "CenterCode";
  static const String columnLectureAttendanceDetailsBatchCode = "BatchCode";
  static const String columnLectureAttendanceDetailsStatus = "Status";
  static const String columnLectureAttendanceDetailsInTime = "InTime";
  static const String columnLectureAttendanceDetailsOutTime = "OutTime";
  static const String columnLectureAttendanceDetailsReasonCode = "ReasonCode";
  static const String columnLectureAttendanceDetailsReason = "Reason";
  static const String columnLectureAttendanceDetailsCreatedOn = "CreatedOn";
  static const String columnLectureAttendanceDetailsIsSync = "IsSync";
}
