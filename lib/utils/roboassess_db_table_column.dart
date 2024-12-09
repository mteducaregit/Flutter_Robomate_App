class RoboAssessDBTableColumn {
  static const int databaseVersion = 12;


  static const String colAppVersion = "AppVersion";
  static const String colDistributedDomainName = "DistributedDomainName";
  static const String colDistributedPortNo = "DistributedPortNo";
  static const String colCloudDomainName = "CloudDomainName";


  // Table info for student details
  static const String tableUserDetails = "UserDetails";
  static const String colUserDetailsCustomerCode = "CustomerCode";
  static const String colUserDetailsUserCode = "UserCode";
  static const String colUserDetailsCurrentCenter = "CurrentCenter";
  static const String colUserDetailsDateOfAdmission = "DateOfAdmission";
  static const String colUserDetailsTotalFees = "TotalFees";
  static const String colUserDetailsPaymentMade = "PaymentMade";
  static const String colUserDetailsPaymentPending = "PaymentPending";
  static const String colUserDetailsJoiningCenter = "JoiningCenter";
  static const String colUserDetailsFName = "FName";
  static const String colUserDetailsMName = "MName";
  static const String colUserDetailsLName = "LName";
  static const String colUserDetailsEmailId = "EmailId";
  static const String colUserDetailsContactNo1 = "ContactNo1";
  static const String colUserDetailsContactNo2 = "ContactNo2";
  static const String colUserDetailsLocation = "Location";
  static const String colUserDetailsAddress = "Address";
  static const String colUserDetailsPincode = "Pincode";
  static const String colUserDetailsCityCode = "CityCode";
  static const String colUserDetailsCityName = "CityName";
  static const String colUserDetailsStateCode = "StateCode";
  static const String colUserDetailsStateName = "StateName";
  static const String colUserDetailsCountryCode = "CountryCode";
  static const String colUserDetailsCountryName = "CountryName";
  static const String colUserDetailsSBEntryCode = "SBEntryCode";
  static const String colUserDetailsStudentCode = "StudentCode";
  static const String colUserDetailsLoginId = "LoginId";
  static const String colUserDetailsPassword = "Password";
  static const String colUserDetailsDeviceOs = "DeviceOS";
  static const String colUserDetailsDeviceMacId = "DeviceMacId";
  static const String colUserDetailsDeviceName = "DeviceName";
  static const String colUserDetailsDeviceModel = "DeviceModel";
  static const String colUserDetailsDevicePlatform = "DevicePlatform";
  static const String colUserDetailsDeviceSerialNo = "DeviceSerialNo";
  static const String colUserDetailsDeviceVersion = "DeviceVersion";
  static const String colUserDetailsDeviceWifiMac = "DeviceWifiMac";
  static const String colUserDetailsAcademicYear = "AcademicYear";
  static const String colUserDetailsLoggedIn = "IsLoggedIn";
  static const String colUserDetailsLastSyncDT = "LastSyncDT";
  static const String colUserDetailsIsDeleted = "IsDeleted";

  // Table info for student product details
  static const String tableUserRoboassesProductDetails = "UserProductDetails";
  static const String colUserRoboassesProductDetailsUserCode = "UserCode";
  static const String colUserRoboassesProductDetailsProductCode = "ProductCode";
  static const String colUserRoboassesProductDetailsProductName = "ProductName";
  static const String colUserRoboassesProductDetailsType = "ProductType";
  static const String colUserRoboassesProductDetailsProductValidity =
      "ProductValidity";

  static const String tableUserAnalytics = "UserAnalytics";
  static const String colUserAnalyticsId = "id";
  static const String colUserAnalyticsScreenName = "screenName";
  static const String colUserAnalyticsEventName = "eventName";
  static const String colUserAnalyticsProperties = "eventProperties";
  static const String colUserAnalyticsActivityName = "activityName";
  static const String colUserAnalyticsIsSynced = "isSynced";

  static const String tableDynamicQuestion = "DynamicQuestionTable";
  static const String colDynamicQuestionCode = "QuestionCode";
  static const String colDynamicQuestionTestCode = "TestCode";
  static const String colDynamicQuestionText = "QuestionText";
  static const String colDynamicQuestionType = "QuestionType";
  static const String colDynamicQuestionLevel = "QuestionLevel";
  static const String colDynamicQuestionOption1 = "Option1";
  static const String colDynamicQuestionOption2 = "Option2";
  static const String colDynamicQuestionOption3 = "Option3";
  static const String colDynamicQuestionOption4 = "Option4";
  static const String colDynamicQuestionOption5 = "Option5";
  static const String colDynamicQuestionOption6 = "Option6";
  static const String colDynamicQuestionRightAns = "RightAns";
  static const String colDynamicQuestionWrongAns = "WrongAns";
  static const String colDynamicQuestionSkipMarks = "SkipMarks";
  static const String colDynamicQuestionParagraphCode = "ParagraphCode";
  static const String colDynamicQuestionParagraphText = "ParagraphText";
  static const String colDynamicQuestionIsTextualExpl = "IsTextualExpl";
  static const String colDynamicQuestionIsAVExpl = "IsAVExpl";
  static const String colDynamicQuestionIsTATExpl = "IsTATExpl";
  static const String colDynamicQuestionAnswerText = "AnswerText";
  static const String colDynamicQuestionExplanation = "Explanation";
  static const String colDynamicQuestionProductContentCodeAV =
      "ProductContentCodeAV";
  static const String colDynamicQuestionProductContentCodeTAT =
      "ProductContentCodeTAT";
  static const String colDynamicQuestionStartTime = "StartTime";
  static const String colDynamicQuestionEndTime = "EndTime";
  static const String colDynamicQuestionIsSync = "IsSync";
  static const String colDynamicQuestionIsDeleted = "IsDeleted";
  static const String colDynamicQuestionIsNew = "IsNew";
  static const String colDynamicQuestionUpdatedOn = "UpdatedOn";
  static const String colDynamicUserOptionSelected = "AttemptedAnswer";
  static const String colDynamicIsQuestionSkip = "IsQuestionSkipped";
  static const String colDynamicIsAnswerCorrect = "IsAnsweredCorrect";
  static const String colDynamicQuestionInsturction = "Instructions";
  static const String colDynamicQuestionMatchA = "MatchA";
  static const String colDynamicQuestionMatchB = "MatchB";
  static const String colDynamicQuestionMatchC = "MatchC";
  static const String colDynamicQuestionSectionId = "DynamicQueSectionID";
  static const String colDynamicQuestionSectionName = "DynamicQueSectionName";
  static const String colDynamicQuestionSectionSeq = "DynamicQueSectionSeq";
  static const String colDynamicQuestionNumber = "DynamicQuestionNum";
  static const String colDynamicQuestionId = "QuestionID";
  static const String colDynamicPaperQuestionId = "PaperQuestionID";
  static const String colDynamicPaperId = "PaperID";
  static const String colDynamicQuestionFibType = "DynamicQuestionFIBType";
  static const String colDynamicQuestionOnlineStudentAssignmentId =
      "DynamicQuestionOnlineassgnID";
  static const String colDynamicOptionCount = "OmrOptionCount";
  static const String colDynamicColumnACount = "OmrColumnACount";
  static const String colDynamicColumnBCount = "OmrColumnBCount";
  static const String colDynamicColumnCCount = "OmrColumnCCount";
  static const String colDynamicIsEncrypted = "isEncrypted";
  static const String colDynamicHasOptionalQuestions = "hasoptionalquestions";
  static const String colDynamicMaxAnswerAllowed = "maxanswerallowed";

  // Table for QuestionImage
  static const String tableDynamicQuestionImage = "QuestionImageTable";
  static const String colDynamicQuestionImageCode = "QuestionCode";
  static const String colDynamicQuestionImageName = "ImageName";
  static const String colDynamicQuestionImageDataUri = "DataUri";

  static const String tableDynamicTest = "DynamicTestDetails";
  static const String colDynamicTestOnlineStudentAssignmentId =
      "OnlineStudentAssignmentId";
  static const String colDynamicTestTestId = "TestId";
  static const String colDynamicTestOnlineAssignTestId = "OnlineAssignTestId";
  static const String colDynamicTestStudentUserCode = "StudentUserCode";
  static const String colDynamicTestTestActualDuration = "TestActualDuration";
  static const String colDynamicTestTestAttemptedDuration =
      "TestAttemptedDuration";
  static const String colDynamicTestTestTotalMarks = "TestTotalMarks";
  static const String colDynamicTestMarksObtained = "MarksObtained";
  static const String colDynamicTestTotalQuestion = "TotalQuestion";
  static const String colDynamicTestSkipQuestionCount = "SkipQuestionCount";
  static const String colDynamicTestRightAnswerCount = "RightAnswerCount";
  static const String colDynamicTestIncorrectAnswerCount =
      "IncorrectAnswerCount";
  static const String colDynamicTestTestAttemptedDate = "TestAttemptedDate";
  static const String colDynamicTestTestCompletedDate = "TestCompletedDate";
  static const String colDynamicTestTestCode = "TestCode";
  static const String colDynamicTestTestName = "TestName";
  static const String colDynamicTestAssignTestDescription =
      "AssignTestDescription";
  static const String colDynamicTestSubjectCode = "SubjectCode";
  static const String colDynamicTestSubjectName = "SubjectName";
  static const String colDynamicTestChapterCode = "ChapterCode";
  static const String colDynamicTestTestAssignStartDate = "TestAssignStartDate";
  static const String colDynamicTestStartDate = "StartDate";
  static const String colDynamicTestStartTime = "Starttime";
  static const String colDynamicTestTestAssignEndDate = "TestAssignEndDate";
  static const String colDynamicTestEndDate = "EndDate";
  static const String colDynamicTestEndTime = "Endtime";
  static const String colDynamicTestNoOfAttempt = "NoOfAttempt";
  static const String colDynamicTestTestPaperId = "TestPaperId";
  static const String colDynamicTestTestCategoryId = "TestCategoryId";
  static const String colDynamicTestTestCategoryName = "TestCategoryName";
  static const String colDynamicTestPaperId = "PaperId";
  static const String colDynamicTestProductCode = "ProductCode";
  static const String colDynamicTestIsDemo = "IsDemo";
  static const String colDynamicTestIsShowFeedback = "IsShowFeedback";
  static const String colDynamicTestIsShowSolutionImmediate =
      "IsShowSolutionImmediate";
  static const String colDynamicTestAppliedTemplate = "AppliedTemplate";
  static const String colDynamicTestIsShowSolutionAfterTest =
      "IsShowSolutionAfterTest";
  static const String colDynamicTestIsTestResume = "IsTestResume";
  static const String colDynamicTestOnlineStudentAssignmentPaperId =
      "OnlineStudentAssignmentPaperId";
  static const String colDynamicTestActive = "Active";
  static const String colDynamicTestLastAttemptNumber = "LastAttemptNumber";
  static const String colDynamicTestSolutionActive = "SolutionActive";
  static const String colDynamicTestFirstAttempt = "Firstattempt";
  static const String colDynamicTestLastAttempt = "Lastattempt";
  static const String colDynamicTestBestAttempt = "Bestattempt";
  static const String colDynamicTestSubjectivePaperHtml = "SubjPaper";
  static const String colDynamicTestSubjectiveSolutionHtml = "SubjSolution";
  static const String colDynamicTestIsDeleted = "Isdelete";
  static const String colDynamicIsViewSolution = "IsViewSolution";
  static const String colDynamicViewSolution = "ViewSolution";
  static const String colDynamicIsViewReport = "IsViewReport";
  static const String colDynamicViewReport = "ViewReport";
  static const String colDynamicIsViewDiagnostic = "IsViewDiagnostic";
  static const String colDynamicViewDiagnostic = "ViewDiagnostic";
  static const String colDynamicIsEmailDiagnostic = "IsEmailDiagnostic";
  static const String colDynamicEmailDiagnostic = "EmailDiagnostic";
  static const String colDynamicIsDownloadDiagnostic = "IsDownloadDiagnostic";
  static const String colDynamicDownloadDiagnostic = "DownloadDiagnostic";
  static const String colDynamicTestStatus = "TestStatus";
  static const String colDynamicIsShowOmr = "IsShowEOMR";
  static const String colDynamicIsShowQuestionSinglePage =
      "IsShowQuestionInSinglePage";
  static const String colDynamicIsDownloadQuestions = "IsDownloadQuestions";
  static const String colDynamicIsDownloadOmrPdf = "IsDownloadPdf";
  static const String colDynamicIsQuestionRandom = "IsQuestionRandom";

  static const String tableDynamicTestSummeryDetails =
      "DynamicTestSummeryDetails";
  static const String colDynamicTestSummeryStudentAssignmentId =
      "OnlineStudentAssignmentId";
  static const String colDynamicTestSummeryTestId = "TestId";
  static const String colDynamicSubjectDisplayName = "SubjectDisplayName";
  static const String colDynamicTestSummeryTestCode = "TestCode";
  static const String colDynamicTestSummeryTestName = "TestName";
  static const String colDynamicTestSummeryAssignmentTestId =
      "OnlineAssignTestId";
  static const String colDynamicTestSummeryUserCode = "StudentUserCode";
  static const String colDynamicTestSummeryProductCode = "ProductCode";
  static const String colDynamicTestSummeryTestActualDuration =
      "TestActualDuration";
  static const String colDynamicTestSummeryTestTotalMarks = "TestTotalMarks";
  static const String colDynamicTestSummeryTestTotalQuestion = "TotalQuestion";
  static const String colDynamicTestSummeryFirstAttemptMarks =
      "FirstAttemptMarks";
  static const String colDynamicTestSummeryLastAttemptMarks =
      "LastAttemptMarks";
  static const String colDynamicTestSummeryBestAttemptMarks =
      "BestAttemptMarks";
  static const String colDynamicTestSummeryBestAttemptNumber =
      "BestAttemptNumber";
  static const String colDynamicTestSummeryAttemptCount = "AttemptCount";

  static const String tableDynamicTestIndividualDetails =
      "DynamicTestIndividualDetails";
  static const String colDynamicTestIndividualDeviceUniqueId = "DeviceUniqueID";
  static const String colDynamicTestIndividualStudentAssignmentId =
      "OnlineStudentAssignmentId";
  static const String colDynamicTestIndividualStudentAssignmentPaperId =
      "OnlineStudentAssignmentPaperId";
  static const String colDynamicTestIndividualUserCode =
      "DyTEstIndDetailsUserCode";
  static const String colDynamicTestIndividualTestPaperId = "TestPaperId";
  static const String colDynamicTestIndividualAttemptNumber = "AttemptNumber";
  static const String colDynamicTestIndividualTotalMarks = "TotalMarks";
  static const String colDynamicTestIndividualMarksObtained = "MarksObtained";
  static const String colDynamicTestIndividualTotalQuestion = "TotalQuestion";
  static const String colDynamicTestIndividualSkipQuestionCount =
      "SkipQuestionCount";
  static const String colDynamicTestIndividualRightAnswerCount =
      "RightAnswerCount";
  static const String colDynamicTestIndividualWrongAnswerCount =
      "WrongAnswerCount";
  static const String colDynamicTestIndividualAttemptedDate = "AttemptedDate";
  static const String colDynamicTestIndividualCompletedDate = "CompletedDate";
  static const String colDynamicTestIndividualSolutionViewed =
      "IsSolutionViewed";
  static const String colDynamicTestIndividualTestSubmitted = "IsTestSubmitted";
  static const String colDynamicTestIndividualTestTime = "TestTime";
  static const String colDynamicTestIndividualTotalTimeConsume =
      "TotalTimeConsume";
  static const String colDynamicTestIndividualIsStartedByUser = "IsStarted";
  static const String colDynamicTestIndividualIsSync = "IsSync";
  static const String colDynamicTestIndividualIsTestAutoSubmitted =
      "IsAutoSubmitted";
  static const String colDynamicTestIndividualIsShowQuestionInSinglePage =
      "IsShowQuestionInSinglePage";

  static const String tableDynamicTestQuestionDetails =
      "DynamicTestQuestionDetails";
  static const String colDynamicTestQuestionUniqueDeviceId = "DeviceUniqueID";
  static const String colDynamicTestQuestionPaperQuestionId = "PaperQuestionId";
  static const String colDynamicTestQuestionStudentAssignmentPaperId =
      "OnlineStudentAssignmentPaperId";
  static const String colDynamicTestQuestionPaperId = "PaperId";
  static const String colDynamicTestQuestionPaperSectionId = "PaperSectionId";
  static const String colDynamicTestQuestionQuestionId = "QuestionId";
  static const String colDynamicTestQuestionStudentAnswer = "StudentAnswer";
  static const String colDynamicTestQuestionAnswerSelected = "AnswerSelected";
  static const String colDynamicTestQuestionTimeSpent = "TimeSpent";
  static const String colDynamicTestQuestionSkipped = "IsQuestionSkipped";
  static const String colDynamicTestQuestionAttemptedAnswer = "AttemptedAnswer";
  static const String colDynamicTestQuestionAnsweredCorrect =
      "IsAnsweredCorrect";
  static const String colDynamicTestQuestionMarks = "QuestionMarks";
  static const String colDynamicTestQuestionMarksObtained =
      "QuestionMarksObtained";
  static const String colDynamicTestQuestionTextualSolutionViewed =
      "IsTextualSolnViewed";
  static const String colDynamicTestQuestionAvSolutionView = "IsAVSolnViewed";
  static const String colDynamicTestQuestionTaTsolutionViewed =
      "IsTATSolnViewed";
  static const String colDynamicTestQuestionQuestionSubmitted =
      "IsQuestonSubmitted";
  static const String colDynamicTestQuestionCorrectToIncorrect =
      "CorrectToIncorrect";
  static const String colDynamicTestQuestionIncorrectToCorrect =
      "IncorrectToCorrect";
  static const String colDynamicTestQuestionIncorrectToIncorrect =
      "IncorrectToIncorrect";
  static const String colDynamicTestQuestionCorrectToUnanswered =
      "CorrectToUnanswered";
  static const String colDynamicTestQuestionIncorrectToUnanswered =
      "InCorrectToUnanswered";
  static const String colDynamicTestQuestionMarkForReview = "MarkforReview";
  static const String colDynamicTestQuestionAnsweredMarkedForReview =
      "AnsweredMarkedforReview";
  static const String colDynamicTestQuestionBonusMark = "BonusMark";

  static const String tableDynamicTestRandomSequence = "DynamicTestRandomSeq";
  static const String colDynamicTestRandomSequenceOnlineUserAssignmentId =
      "RandomSeqUserAssignmentID";
  static const String colDynamicTestRandomSequenceQuestionId =
      "RandomSeqQuestionID";
  static const String colDynamicTestRandomSequenceNumber = "RandomSeqNo";
}
