class CourseDBTableColumn {
  //table
  static const tableDBVersion = "DatabaseVersion";
  static const tableQuestion = "Question";
  static const tableTest = "Test";
  static const tableSubject = "Subject";
  static const tableChapter = "Chapter";
  static const tableTopic = "Topic";
  static const tableSubTopic = "SubTopic";
  static const tableModule = "Module";
  static const tableLessonPlan = "LESSONPLAN";
  static const tableContentStructure = "ContentStructure";
  static const tableEOLSubjAnswerSheetDetails = "EOLSubjAnswersheetDetails";
  static const tableEOCSubjAnswerSheetDetails = "EOCSubAnswersheetDetails";
  static const tableHTMLContent = "HtmlContents";
  static const tableSubjectTestSummaryDetails =
      "SubjectiveTestScoreSummaryDetails";
  static const String tableRevision = "Revision";
  static const String tableLectureAttendanceDetails =
      "StudentLectureAttendanceDetails";
  static const String tableStudentConActIndDetails =
      "StudentContentActivityIndividualDetails";
  static const String tableStudentConActSumDetails =
      "StudentContentActivitySummaryDetails";

  static const String tableTestScoreIndividualDetails =
      "TestScoreIndividualDetails";

  static const String tableVNote = "VNote";
  static const String tableVideoTime= "VideoTime";

  //table for Gamification

  static const String tableGamification= "Gamification";


  //table for TEST summary details

  static const String tableTestSummaryDetails = "TestScoreSummaryDetails";

  //table for EOMTestResultDetails, EOL, EOC Test result details

  static const String tableEOMTestResultDetails = "EOMTestResultDetails";
  static const String tableEOLObjTestResultDetails = "EOLObjTestResultDetails";
  static const String tableEOCObjTestResultDetails = "EOCObjTestResultDetails";

  //table for TimeTable
  static const String tableUserTimeTable = "TimeTable";

  //table info for Custom Schedule
  static const String tableCustomLessonPlan = "CustomLessonPlan";
  //table for QuestionImage
  static const String tableQuestionImage = "QuestionImageTable";
  static const String testScoreIndividualDetails = "TestScoreIndividualDetails";
  static const String tableTestScoreSummaryDetails = "TestScoreSummaryDetails";
  static const String TABLE_EOMTESTRESULTDETAILS = "EOMTestResultDetails";
  static const String TABLE_EOLTESTRESULTDETAILS = "EOLObjTestResultDetails";
  static const String TABLE_EOCTESTRESULTDETAILS = "EOCObjTestResultDetails";


  //column
  static const columnDBVersion = "DBVersion";

  static const columnSubjectAnswerSheetSequenceName = "SheetSequenceName";
  static const columnContentAVChanged = "ProductContentAVChanged";
  static const columnContentDownloadState = "ProductContentDownloadState";
  static const columnContentVideoPlayResumePosition =
      "ProductContentVidPlayResumePos";
  static const columnContentVideoPlayResumeWindow =
      "ProductContentVidPlayResumeWindow";
  static const columnHTMLContentProductCode = "ProductContentCode";

  static const columnProductContentCode = "ProductContentCode";
  static const columnProductSubjectCode = "SubjectCode";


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

  static const String columnStudentConActIndDetailsProductContentCode =
      "ProductContentCode";
  static const String columnStudentConActIndDetailsAccessDateTime =
      "AccessDateTime";
  static const String columnStudentConActIndDetailsAccessDuration =
      "AccessDuration";
  static const String columnStudentConActIndDetailsIndividualId =
      "StudentContentActivityIndividualId";
  static const String columnStudentConActIndDetailsStudentUserCode =
      "StudentUserCode";
  static const String columnStudentConActIndDetailsCenterCode = "CenterCode";
  static const String columnStudentConActIndDetailsBatchCode = "BatchCode";
  static const String columnStudentConActIndDetailsProductCode = "ProductCode";
  static const String columnStudentConActIndDetailsIsSync = "IsSync";

  static const String columnStudentConActSummaryId =
      "StudentContentActivitySummaryId";


  //column for EOMTestResultDetails, EOL, EOC Test result details

  static const String columnEOMTestResultDetailsId = "EOMTestResultDetailsId";
  static const String columnEOMTestScoreIndividualDetailsId =
      "EOMTestScoreIndividualDetailsId";

  static const String columnEOLObjTestResultDetailsId =
      "EOLObjTestResultDetailsId";
  static const String columnEOLObjTestScoreIndividualDetailsId =
      "EOLObjTestScoreIndividualDetailsId";

  static const String columnEOCObjTestResultDetailsId =
      "EOCObjTestResultDetailsId";
  static const String columnEOCObjTestScoreIndividualDetailsId =
      "EOCObjTestScoreIndividualDetailsId";

  static const String columnTestResultDetailsStudentUserCode =
      "StudentUserCode";
  static const String columnTestResultDetailsCenterCode = "CenterCode";
  static const String columnTestResultDetailsBatchCode = "BatchCode";
  static const String columnTestResultDetailsProductCode = "ProductCode";
  static const String columnTestResultDetailsProductContentCode =
      "ProductContentCode";
  static const String columnTestResultDetailsTestCode = "TestCode";
  static const String columnTestResultDetailsQuestionCode = "QuestionCode";
  static const String columnTestResultDetailsIsQuestionSkipped =
      "IsQuestionSkipped";
  static const String columnTestResultDetailsIsAnsweredCorrect =
      "IsAnsweredCorrect";
  static const String columnTestResultDetailsAttemptedAnswer =
      "AttemptedAnswer";
  static const String columnTestResultDetailsQuestionMarks = "QuestionMarks";
  static const String columnTestResultDetailsQuestionMarksObtained =
      "QuestionMarksObtained";
  static const String columnTestResultDetailsAttemptedTestDate =
      "AttemptedTestDate";
  static const String columnTestResultDetailsIsTextualSolnViewed =
      "IsTextualSolnViewed";
  static const String columnTestResultDetailsIsAVSolnViewed = "IsAVSolnViewed";
  static const String columnTestResultDetailsIsTATSolnViewed =
      "IsTATSolnViewed";
  static const String columnTestResultDetailsIsSync = "IsSync";
  static const String columnTestResultDetailsQuestionDuration =
      "QuestionDuration";
  static const String columnTestResultDetailsAnswerOrderSeq = "AnswerOrderSeq";

  //table for TEST individual details
  static const String columnTestIndividualID = "TestScoreIndividualDetailsId";
  static const String columnTestIndividualTestTypeCode = "TestTypeCode";
  static const String columnTestIndividualStudentUserCode = "StudentUserCode";
  static const String columnTestIndividualCenterCode = "CenterCode";
  static const String columnTestIndividualBatchCode = "BatchCode";
  static const String columnTestIndividualProductCode = "ProductCode";
  static const String columnTestIndividualProductContentCode =
      "ProductContentCode";
  static const String columnTestIndividualTestCode = "TestCode";
  static const String columnTestIndividualActualDuration = "TestActualDuration";
  static const String columnTestIndividualAttemptedDuration =
      "TestAttemptedDuration";
  static const String columnTestIndividualTotalMarks = "TestTotalMarks";
  static const String columnTestIndividualMarksObtained = "MarksObtained";
  static const String columnTestIndividualTotalQuestion = "TotalQuestion";
  static const String columnTestIndividualSkipQuestionCount =
      "SkipQuestionCount";
  static const String columnTestIndividualRightAnswerCount = "RightAnswerCount";
  static const String columnTestIndividualWrongAnswerCount = "WrongAnswerCount";
  static const String columnTestIndividualPercentage = "Percentage";
  static const String columnTestIndividualAttemptedTestDate =
      "AttemptedTestDate";
  static const String columnTestIndividualIsSync = "IsSync";

  //column for TEST summary details

  static const String columnTestSummaryTestId = "TestScoreSummaryDetailsId";
  static const String columnTestSummaryAttemptedDuration =
      "TestTotalAttemptedDuration";
  static const String columnTestSummaryActualDuration = "TestActualDuration";
  static const String columnTestSummaryMarksObtained = "TotalMarksObtained";
  static const String columnTestSummaryAttemptedCount = "TestAttemptedCount";
  static const String columnTestSummarySkipCount = "TotalSkipQuestionCount";
  static const String columnTestSummaryRightANSCount = "TotalRightAnswerCount";
  static const String columnTestSummaryWrongANSCount = "TotalWrongAnswerCount";
  static const String columnTestSummaryLastIndividualId =
      "LastTestScoreIndividualDetailsId";
  static const String columnTestSummaryBestScoreObtained =
      "TestBestScoreObtained";
  static const String columnTestSummaryTimeTableId = "TimeTableId";
  static const String columnTestSummaryFirstIndividualID =
      "FirstTestScoreIndividualDetailsId";
  static const String columnTestSummaryTestStatus = "TestStatus";
  static const String columnTestSummarySolutionStatus = "SolutionStatus";
  static const String columnTestSummaryTestProductContentCode =
      "ProductContentCode";
  static const String columnTestSummaryId = "SubjPaperCorrectionSummaryId";

  static const String columnTestSummaryTestTestTypeCode = "TestTypeCode";
  static const String columnTestSummaryTestStudentUserCode = "StudentUserCode";
  static const String columnTestSummaryTestCenterCode = "CenterCode";
  static const String columnTestSummaryTestBatchCode = "BatchCode";
  static const String columnTestSummaryTestProductCode = "ProductCode";
  static const String columnTestSummaryTestTestCode = "TestCode";
  static const String columnTestSummaryTestSubmissionDate = "SubmissionDate";
  static const String columnTestSummaryTestCorrectionStatus = "CorrectionStartup";
  static const String columnTestSummaryTestTotalPaperMark = "TotalPaperMark";
  static const String columnTestSummaryTestTestTotalMarksScored = "TotalMarksScored";
  static const String columnTestSummaryCorrectBy= "CorrectBy";
  static const String columnTestSummaryCorrectionDate= "CorrectionDate";
  static const String columnTestSummaryCreateOn= "CreatedOn";
  static const String columnTestSummaryCreateBy= "CreatedBy";
  static const String columnTestSummaryModifieOn= "ModifiedOn";
  static const String columnTestSummaryModifieBy= "ModifiedBy";
  static const String columnTestSummaryIsDeleted= "IsDeleted";

  static const String columnTestSummaryTestTestTotalQuestion =
      "TestTotalQuestion";
  static const String columnTestSummaryTestFirstAttemptMarksObtained =
      "FirstAttemptMarksObtained";
  static const String columnTestSummaryTestTestTotalMarks = "TestTotalMarks";
  static const String columnTestSummaryIsSynced= "IsSynced";

  //Table info for Vnote
  static const String columnVNoteProductContentCode = "VnoteProductContentCode";
  static const String columnVNoteId = "VnoteID";
  static const String columnVNoteText = "VnoteText";
  static const String columnVNoteUserCode = "VnoteUserCode";
  static const String columnVNoteImportant = "VnoteImportant";
  static const String columnVNoteSeekBarProgress = "VnoteSeekBarProgress";
  static const String columnVNoteTotalDuration = "VnoteTotalDuration";
  static const String columnVNotePosition = "VnotePosition";
  static const String columnVNoteDatetime = "VnoteDatetime";
  static const String columnVNoteMode = "VnoteMode";
  static const String columnVNoteIsSynced = "VnoteIsSynced";

  //column for TimeTable
  static const String columnUserTimeTableId = "TimeTableId";
  static const String columnUserTimeTableCourseCode = "CourseCode";
  static const String columnUserTimeTableAcademicYear = "AcademicYear";
  static const String columnUserTimeTableLectureCode = "LectureCode";
  static const String columnUserTimeTableClassRoomNo = "ClassRoomNo";
  static const String columnUserTimeTableClassRoomName = "ClassRoomName";
  static const String columnUserTimeTableSlotNo = "SlotNo";
  static const String columnUserTimeTableStartTime = "StartTime";
  static const String columnUserTimeTableStopTime = "StopTime";
  static const String columnUserTimeTableSubjectCode = "SubjectCode";
  static const String columnUserTimeTableChapterCode = "ChapterCode";
  static const String columnUserTimeTableTopicCode = "TopicCode";
  static const String columnUserTimeTableSubTopicCode = "SubTopicCode";
  static const String columnUserTimeTableModuleCode = "ModuleCode";
  static const String columnUserTimeTableTeacherCode = "TeacherCode";
  static const String columnUserTimeTableTeacherName = "TeacherName";
  static const String columnUserTimeTableLessonPlanCode = "LessonPlanCode";
  static const String columnTimeTableIsReschedule = "IsReschedule";
  static const String columnTimeTableRescheduleDate = "RescheduleDate";
  static const String columnTimeTableIsCancelled = "IsCancelled";
  static const String columnTimeTableIsTest = "IsTest";
  static const String columnTimeTableCancelledDate = "CancelledDate";
  static const String columnTimeTableIsDeleted = "IsDeleted";
  static const String columnTimeTableIsNew = "IsNew";
  static const String columnTimeTableUpdatedOn = "UpdatedOn";

  //column info for Custom Schedule
  static const String columnLPCode = "LPCode";
  static const String columnLPName = "LPName";
  static const String columnLPDisplayName = "LPDisplayName";
  static const String columnLPDescription = "LPDescription";
  static const String columnLPModuleJSON = "ModuleJSON";

  //column info for subjects
  static const String columnSubjectCode = "SubjectCode";
  static const String columnSubjectName = "SubjectName";
  static const String columnSubjectDisplayName = "SubjectDisplayName";
  static const String columnSubjectSequenceNo = "SubjectSequenceNo";
  static const String columnSubjectIconText = "SubjectIconText";
  static const String columnSubjectBgColor = "SubjectbgColor";
  static const String columnSubjectIsDeleted = "IsDeleted";
  static const  String columnSubjectIsNew = "IsNew";

  //column info for chapter
  static const String columnChapterCode = "ChapterCode";

  //column info for topic
  static const String columnTopicCode = "TopicCode";

  //column info for subTopic
  static const String columnSubTopicCode = "SubTopic";

  //column info for moduleCode
  static const String columnModuleCode = "ModuleCode";

  //column info for LessonPlan
  static const String columnLessonPlanCode = "LessonPlanCode";
  static const String columnLessonPlanName = "LessonPlanName";
  static const String columnLessonPlanDisplayName = "LessonPlanDisplayName";
  static const String columnLessonPlanDesc = "LessonPlanDesc";
  static const String columnLessonPlanIsEOC = "IsEOC";
  static const String columnLessonPlanIsDeleted = "IsDeleted";

  //column info for  test

  static const String columnTestTestCode = "TestCode";
  static const String columnTestTestName = "TestName";
  static const String columnTestTestTypeCode = "TestTypeCode";
  static const String columnTestTestTypeName = "TestTypeName";
  static const String columnTestTestCategoryCode = "TestCategoryCode";
  static const String columnTestDifficultyLevel = "DifficultyLevel";
  static const String columnTestTestDirections = "TestDirections";
  static const String columnTestStartDate = "StartDate";
  static const String columnTestEndDate = "EndDate";
  static const String columnTestPaperCode = "PaperCode";
  static const String columnTestPaperName = "PaperName";
  static const String columnTestPMarksOnRightAnswer = "PMarksOnRightAnswer";
  static const String columnTestPaperTotalDuration = "PaperTotalDuration";
  static const String columnTestPaperTotalQuestion = "PaperTotalQuestion";
  static const String columnTestPaperTotalMarks = "PaperTotalMarks";
  static const String columnTestInstructions = "Instructions";
  static const String columnTestPaperQuestionCode = "PaperQuestionCode";
  static const String columnTestPQMarks = "PQMarks";
  static const String columnTestAtEndOfTestS = "AtEndOfTestS";
  static const String columnTestSubjectiveTestHtml = "SubjectiveTestHtml";
  static const String columnTestPaperTemplateMasterCode =
      "PaperTemplateMasterCode";
  static const String columnTestIsTextSolution = "IsTextSolution";
  static const String columnTestIsAVSolution = "IsAVSolution";
  static const String columnTestIsPPTSolution = "IsPPTSolution";
  static const String columnTestIsDeleted = "IsDeleted";
  static const String columnTestIsNew = "IsNew";
  static const String columnTestUpdatedOn = "UpdatedOn";
  static const String columnTestUpdateStatus = "TestUpdateStatus";

  //column for StudentContentActivitySummenryDetails
  static const String columnStudContActSummaryDetailsSummaryId =
      "StudentContentActivitySummaryId";
  static const String columnStudContActSummaryDetailsStudentUserCode =
      "StudentUserCode";
  static const String columnStudContActSummaryDetailsCenterCode = "CenterCode";
  static const String columnStudContActSummaryDetailsBatchCode = "BatchCode";
  static const String columnStudContActSummaryDetailsProductCode =
      "ProductCode";
  static const String columnStudContActSummaryDetailsProductContentCode =
      "ProductContentCode";
  static const String columnStudContActSummaryDetailsFirstAccessDuration =
      "FirstAccessDuration";
  static const String columnStudContActSummaryDetailsLastAccessDuration =
      "LastAccessDuration";
  static const String columnStudContActSummaryDetailsContentAccessCount =
      "ContentAccessCount";
  static const String columnStudContActSummaryDetailsContentStatus =
      "ContentStatus";
  static const String columnStudContActSummaryDetailsRating = "Rating";
  static const String columnStudContActSummaryDetailsIsSync = "IsSync";
  static const String columnStudContActSummaryDetailsIsRatingSync =
      "isRatingSync";
  static const String columnStudContActSummaryDetailsVNotesData = "VNotesData";

//colum for question

  static const String columnQuestionCode = "QuestionCode";
  static const String columnQuestionText = "QuestionText";
  static const String columnQuestionType = "QuestionType";
  static const String columnQuestionLevel = "QuestionLevel";
  static const String columnQuestionOption1 = "Option1";
  static const String columnQuestionOption2 = "Option2";
  static const String columnQuestionOption3 = "Option3";
  static const String columnQuestionOption4 = "Option4";
  static const String columnQuestionOption5 = "Option5";
  static const String columnQuestionOption6 = "Option6";
  static const String columnQuestionRightAns = "RightAns";
  static const String columnQuestionWrongAns = "WrongAns";
  static const String columnQuestionSkipMarks = "SkipMarks";
  static const String columnQuestionParagraphCode = "ParagraphCode";
  static const String columnQuestionParagraphText = "ParagraphText";
  static const String columnQuestionIsTextualExpl = "IsTextualExpl";
  static const String columnQuestionIsAVExpl = "IsAVExpl";
  static const String columnQuestionIsTATExpl = "IsTATExpl";
  static const String columnQuestionAnswerText = "AnswerText";
  static const String columnQuestionExplanation = "Explanation";
  static const String columnQuestionProductContentCodeAV =
      "ProductContentCodeAV";
  static const String columnQUESTIONProductContentCodeTAT =
      "ProductContentCodeTAT";
  static const String columnQuestionStartTime = "StartTime";
  static const String columnQuestionEndTime = "EndTime";
  static const String columnQuestionIsSync = "IsSync";
  static const String columnQuestionIsDeleted = "IsDeleted";
  static const String columnQuestionIsNew = "IsNew";
  static const String columnQuestionUpdatedOn = "UpdatedOn";
  static const String columnUserOptionSelected = "AttemptedAnswer";
  static const String columnIsQuestionSkipped = "IsQuestionSkipped";
  static const String columnIsAnsweredCorrect = "IsAnsweredCorrect";
  static const String columnQuestionInstruction = "Instructions";
  static const String columnQuestionMatchA = "MatchA";
  static const String columnQuestionMatchB = "MatchB";
  static const String columnQuestionMatchC = "MatchC";

  //column for QuestionImage
  static const String columnQuestionImageCode = "QuestionCode";
  static const String columnQuestionImageName = "ImageName";
  static const String columnQuestionImageDataUri = "DataUri";

  //column for  VideoTime
  static const String columnVideoTimeId = "videoTimeId";
  static const String columnVideoUserCode = "userCode";

  static const String columnVideoStartDuration = "videoStartDuration";
  static const String columnVideoEndDuration = "videoEndDuration";
  static const String columnVideoPosition = "videoPosition";

  //column for   Gamification
  static const String columnGamificationProductCode = "GamificationProductCode";
  static const String columnGamificationUserCode = "GamificationUserCode";
  static const String columnGamificationSubjectCode = "GamificationSubjectCode";
  static const String columnGamificationChapterCode = "GamificationChapterCode";
  static const String columnGamificationModuleCode = "GamificationModuleCode";
  static const String columnGamificationProductContentCode = "GamificationProductContentCode";
  static const String columnGamificationSessionId = "GamificationSessionID";
  static const String columnGamificationEventName = "GamificationEventName";
  static const String columnGamificationEventSeq = "GamificationEventSeq";
  static const String columnGamificationCreatedDateTime = "GamificationCreatedDateTime";
  static const String columnGamificationTestScore = "GamificationTestScore";
  static const String columnGamificationRating = "GamificationRating";
  static const String columnGamificationSessionTimespent = "GamificationSessionTimespent";
  static const String columnGamificationEventTimespent = "GamificationEventTimespent";
  static const String columnGamificationEventTotalTime = "GamificationEventTotalTime";
  static const String columnGamificationIsSynced = "GamificationIsSynced";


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


  // column  for  EOC Test Answersheet
  static const String colSubjAnswerServerId = "SubjAnswersheetServerId";
  static const String colSubjAnswerImagePath = "AnswersheetImagePath";
  static const String colSubjAnswerImageName = "AnswersheetImageName";
  static const String colSubjAnswerCorrectionDetails = "CorrectionDetails";
  static const String colSubjAnswerSheetSequenceNo = "SheetSequenceNo";
  static const String colSubjAnswerSheetSequenceName = "SheetSequenceName";
  static const String colSubjAnswerSheetCreatedOn = "CreatedOn";
  static const String colSubjAnswerSheetCreatedBy= "CreatedBy";
  static const String colSubjAnswerSheetModifiedOn= "ModifiedOn";
  static const String colSubjAnswerSheetModifiedBy= "ModifiedBy";
  static const String colSubjAnswerSheetIsDeleted= "IsDeleted";
  static const String colSubjAnswerSheetIsSync= "IsSynced";
  static const String colSubjAnswerSheetTestCode= "TestCode";
  static const String colSubjAnswerSheetTestTypeCode= "TestTypeCode";



}
