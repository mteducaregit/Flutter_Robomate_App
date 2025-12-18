import 'dart:io';

import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import 'package:mtcomman/helpers/app_logger.dart';
import 'package:mtcomman/utils/roboassess_db_table_column.dart';

class RoboAssessDBManager {
  RoboAssessDBManager._privateConstructor();

  static final RoboAssessDBManager instance =
      RoboAssessDBManager._privateConstructor();

  static Future<RoboAssessDBManager> getInstance() async {
    return RoboAssessDBManager.instance;
  }

  static late Database _roboAssessDatabase;

  static const _databaseVersion = 1;
  static const databaseName = "roboassess.db";

  ///RoboAssess DB


  String createDynamicTestTableQuery = '''
  CREATE TABLE IF NOT EXISTS ${RoboAssessDBTableColumn.tableDynamicTest} (
    ${RoboAssessDBTableColumn.colDynamicTestOnlineStudentAssignmentId} INTEGER,
    ${RoboAssessDBTableColumn.colDynamicTestTestId} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestOnlineAssignTestId} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestStudentUserCode} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestTestActualDuration} INTEGER,
    ${RoboAssessDBTableColumn.colDynamicTestTestAttemptedDuration} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestTestTotalMarks} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestMarksObtained} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestTotalQuestion} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestSkipQuestionCount} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestRightAnswerCount} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestIncorrectAnswerCount} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestTestAttemptedDate} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestTestCompletedDate} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestTestCode} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestTestName} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestAssignTestDescription} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestSubjectCode} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestSubjectName} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestChapterCode} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestTestAssignStartDate} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestStartDate} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestStartTime} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestTestAssignEndDate} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestEndDate} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestEndTime} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestNoOfAttempt} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestTestPaperId} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestTestCategoryId} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestTestCategoryName} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestPaperId} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestProductCode} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestIsDemo} INTEGER DEFAULT 0,
    ${RoboAssessDBTableColumn.colDynamicTestIsShowFeedback} INTEGER DEFAULT 0,
    ${RoboAssessDBTableColumn.colDynamicTestIsShowSolutionImmediate} INTEGER DEFAULT 0,
    ${RoboAssessDBTableColumn.colDynamicTestAppliedTemplate} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestIsShowSolutionAfterTest} INTEGER DEFAULT 0,
    ${RoboAssessDBTableColumn.colDynamicTestIsTestResume} INTEGER DEFAULT 0,
    ${RoboAssessDBTableColumn.colDynamicTestOnlineStudentAssignmentPaperId} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestActive} INTEGER DEFAULT 0,
    ${RoboAssessDBTableColumn.colDynamicTestLastAttemptNumber} INTEGER DEFAULT 0,
    ${RoboAssessDBTableColumn.colDynamicTestSolutionActive} INTEGER DEFAULT 0,
    ${RoboAssessDBTableColumn.colDynamicTestFirstAttempt} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestLastAttempt} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestBestAttempt} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestSubjectivePaperHtml} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestSubjectiveSolutionHtml} TEXT,
    ${RoboAssessDBTableColumn.colDynamicIsViewSolution} INTEGER DEFAULT 0,
    ${RoboAssessDBTableColumn.colDynamicViewSolution} TEXT,
    ${RoboAssessDBTableColumn.colDynamicIsViewReport} INTEGER DEFAULT 0,
    ${RoboAssessDBTableColumn.colDynamicViewReport} TEXT,
    ${RoboAssessDBTableColumn.colDynamicIsViewDiagnostic} INTEGER DEFAULT 0,
    ${RoboAssessDBTableColumn.colDynamicViewDiagnostic} TEXT,
    ${RoboAssessDBTableColumn.colDynamicIsEmailDiagnostic} INTEGER DEFAULT 0,
    ${RoboAssessDBTableColumn.colDynamicEmailDiagnostic} TEXT,
    ${RoboAssessDBTableColumn.colDynamicIsDownloadDiagnostic} INTEGER DEFAULT 0,
    ${RoboAssessDBTableColumn.colDynamicDownloadDiagnostic} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestIsDeleted} INTEGER DEFAULT 0,
    ${RoboAssessDBTableColumn.colDynamicTestStatus} TEXT,
    ${RoboAssessDBTableColumn.colDynamicIsShowOmr} INTEGER DEFAULT 0,
    ${RoboAssessDBTableColumn.colDynamicIsShowQuestionSinglePage} INTEGER DEFAULT 0,
    ${RoboAssessDBTableColumn.colDynamicIsDownloadQuestions} INTEGER DEFAULT 0,
    ${RoboAssessDBTableColumn.colDynamicIsDownloadOmrPdf} INTEGER DEFAULT 0,
    ${RoboAssessDBTableColumn.colDynamicIsQuestionRandom} INTEGER DEFAULT 0,
    ${RoboAssessDBTableColumn.colDynamicHasOptionalQuestions} INTEGER DEFAULT 0,
    ${RoboAssessDBTableColumn.colDynamicMaxAnswerAllowed} INTEGER DEFAULT 0
  )
''';

  static const String createUserDetailsTableQuery = '''
   CREATE TABLE IF NOT EXISTS ${RoboAssessDBTableColumn.tableUserDetails} (
      ${RoboAssessDBTableColumn.colUserDetailsCustomerCode}   TEXT ,
            ${RoboAssessDBTableColumn.colUserDetailsUserCode}   TEXT ,
                        ${RoboAssessDBTableColumn.colUserDetailsCurrentCenter}   TEXT ,
            ${RoboAssessDBTableColumn.colUserDetailsDateOfAdmission}   TEXT ,
            ${RoboAssessDBTableColumn.colUserDetailsTotalFees}   TEXT ,
            ${RoboAssessDBTableColumn.colUserDetailsPaymentMade}   TEXT ,
            ${RoboAssessDBTableColumn.colUserDetailsPaymentPending}   TEXT ,
            ${RoboAssessDBTableColumn.colUserDetailsJoiningCenter}   TEXT ,
            ${RoboAssessDBTableColumn.colUserDetailsFName}  TEXT ,
            ${RoboAssessDBTableColumn.colUserDetailsMName}  TEXT ,
            ${RoboAssessDBTableColumn.colUserDetailsLName}  TEXT ,
            ${RoboAssessDBTableColumn.colUserDetailsEmailId}  TEXT ,
            ${RoboAssessDBTableColumn.colUserDetailsContactNo1}  TEXT ,
            ${RoboAssessDBTableColumn.colUserDetailsContactNo2}  TEXT ,
            ${RoboAssessDBTableColumn.colUserDetailsLocation}  TEXT ,
            ${RoboAssessDBTableColumn.colUserDetailsPincode}  TEXT ,
            ${RoboAssessDBTableColumn.colUserDetailsCityCode}  TEXT ,
            ${RoboAssessDBTableColumn.colUserDetailsCityName}  TEXT ,
            ${RoboAssessDBTableColumn.colUserDetailsStateCode}  TEXT ,
            ${RoboAssessDBTableColumn.colUserDetailsStateName}  TEXT ,
            ${RoboAssessDBTableColumn.colUserDetailsCountryCode}  TEXT ,
            ${RoboAssessDBTableColumn.colUserDetailsCountryName}  TEXT ,
            ${RoboAssessDBTableColumn.colUserDetailsSBEntryCode}  TEXT ,
            ${RoboAssessDBTableColumn.colUserDetailsStudentCode}  TEXT ,
            ${RoboAssessDBTableColumn.colUserDetailsLoginId}  TEXT ,
            ${RoboAssessDBTableColumn.colUserDetailsPassword} TEXT ,
            ${RoboAssessDBTableColumn.colUserDetailsDeviceOs} TEXT ,
            ${RoboAssessDBTableColumn.colUserDetailsDeviceMacId} TEXT ,
            ${RoboAssessDBTableColumn.colUserDetailsDeviceName} TEXT ,
            ${RoboAssessDBTableColumn.colUserDetailsDeviceModel} TEXT ,
            ${RoboAssessDBTableColumn.colUserDetailsDevicePlatform} TEXT ,
            ${RoboAssessDBTableColumn.colUserDetailsDeviceSerialNo} TEXT ,
            ${RoboAssessDBTableColumn.colUserDetailsDeviceVersion} TEXT ,
            ${RoboAssessDBTableColumn.colUserDetailsDeviceWifiMac} TEXT ,
            ${RoboAssessDBTableColumn.colAppVersion} TEXT ,
            ${RoboAssessDBTableColumn.colUserDetailsAcademicYear} TEXT ,
            ${RoboAssessDBTableColumn.colDistributedDomainName} TEXT ,
            ${RoboAssessDBTableColumn.colDistributedPortNo} TEXT ,
            ${RoboAssessDBTableColumn.colCloudDomainName} TEXT ,
            ${RoboAssessDBTableColumn.colUserDetailsLastSyncDT} TEXT ,
            ${RoboAssessDBTableColumn.colUserDetailsIsDeleted} TEXT ,
            ${RoboAssessDBTableColumn.colUserDetailsLoggedIn} INTEGER ,
      ${RoboAssessDBTableColumn.colUserDetailsAddress}  TEXT
    )
  ''';

  static const String createUserRoboAssesProductDetailsTableQuery = '''
    CREATE TABLE IF NOT EXISTS ${RoboAssessDBTableColumn.tableUserRoboassesProductDetails} (
      ${RoboAssessDBTableColumn.colUserRoboassesProductDetailsUserCode}  TEXT,
      ${RoboAssessDBTableColumn.colUserRoboassesProductDetailsProductCode} TEXT,
      ${RoboAssessDBTableColumn.colUserRoboassesProductDetailsProductName}colUserRoboAssesProductDetailsProductName TEXT,
      ${RoboAssessDBTableColumn.colUserRoboassesProductDetailsType} TEXT,
      ${RoboAssessDBTableColumn.colUserRoboassesProductDetailsProductValidity} TEXT
    )
  ''';

  static const String createDynamicQuestionImageTableQuery = '''
  CREATE TABLE IF NOT EXISTS ${RoboAssessDBTableColumn.tableDynamicQuestionImage} (
      ${RoboAssessDBTableColumn.colDynamicQuestionImageCode} TEXT,
      ${RoboAssessDBTableColumn.colDynamicQuestionImageName} TEXT,
      ${RoboAssessDBTableColumn.colDynamicQuestionImageDataUri} TEXT
    )
  ''';

  static const String createUserAnalyticsTableQuery = '''
    CREATE TABLE IF NOT EXISTS ${RoboAssessDBTableColumn.tableUserAnalytics} (
      ${RoboAssessDBTableColumn.colUserAnalyticsId} INTEGER  PRIMARY KEY AUTOINCREMENT,
      ${RoboAssessDBTableColumn.colUserDetailsUserCode} TEXT,
      ${RoboAssessDBTableColumn.colUserAnalyticsActivityName} TEXT,
      ${RoboAssessDBTableColumn.colUserAnalyticsEventName} TEXT,
      ${RoboAssessDBTableColumn.colUserAnalyticsProperties} TEXT,
      ${RoboAssessDBTableColumn.colUserAnalyticsScreenName} TEXT,
      ${RoboAssessDBTableColumn.colUserAnalyticsIsSynced} INTEGER
    )
  ''';

/*  static const String createDynamicTestTable = '''
    CREATE TABLE IF NOT EXISTS ${RoboAssessDBTableColumn.tableDynamicTest} (
      ${RoboAssessDBTableColumn.colDynamicTestOnlineStudentAssignmentId} INTEGER ,
      ${RoboAssessDBTableColumn.colDynamicTestTestId} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestOnlineAssignTestId} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestStudentUserCode} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestTestActualDuration} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestTestAttemptedDuration} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestTestTotalMarks} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestMarksObtained} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestTotalQuestion} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestSkipQuestionCount} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestRightAnswerCount} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestIncorrectAnswerCount} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestTestAttemptedDate} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestTestCompletedDate} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestTestCode} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestTestName} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestAssignTestDescription} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestSubjectCode} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestSubjectName} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestChapterCode} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestTestAssignStartDate} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestStartDate} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestStartTime} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestTestAssignEndDate} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestEndDate} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestEndTime} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestNoOfAttempt} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestTestPaperId} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestTestCategoryId} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestTestCategoryName} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestPaperId} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestProductCode} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestIsDemo} INTEGER DEFAULT 0,
      ${RoboAssessDBTableColumn.colDynamicTestIsShowFeedback} INTEGER DEFAULT 0,
      ${RoboAssessDBTableColumn.colDynamicTestIsShowSolutionImmediate} INTEGER DEFAULT 0,
      ${RoboAssessDBTableColumn.colDynamicTestAppliedTemplate} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestIsShowSolutionAfterTest} INTEGER DEFAULT 0,
      ${RoboAssessDBTableColumn.colDynamicTestIsTestResume} INTEGER DEFAULT 0,
      ${RoboAssessDBTableColumn.colDynamicTestOnlineStudentAssignmentPaperId} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestActive} INTEGER DEFAULT 0,
      ${RoboAssessDBTableColumn.colDynamicTestLastAttemptNumber} INTEGER DEFAULT 0,
      ${RoboAssessDBTableColumn.colDynamicTestSolutionActive} INTEGER DEFAULT 0,
      ${RoboAssessDBTableColumn.colDynamicTestFirstAttempt} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestLastAttempt} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestBestAttempt} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestSubjectivePaperHtml} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestSubjectiveSolutionHtml} TEXT,
      ${RoboAssessDBTableColumn.colDynamicIsViewSolution} INTEGER DEFAULT 0,
      ${RoboAssessDBTableColumn.colDynamicViewSolution} TEXT,
      ${RoboAssessDBTableColumn.colDynamicIsViewReport} INTEGER DEFAULT 0,
      ${RoboAssessDBTableColumn.colDynamicViewReport} TEXT,
      ${RoboAssessDBTableColumn.colDynamicIsViewDiagnostic} INTEGER DEFAULT 0,
      ${RoboAssessDBTableColumn.colDynamicViewDiagnostic} TEXT,
      ${RoboAssessDBTableColumn.colDynamicIsEmailDiagnostic} INTEGER DEFAULT 0,
      ${RoboAssessDBTableColumn.colDynamicEmailDiagnostic} TEXT,
      ${RoboAssessDBTableColumn.colDynamicIsDownloadDiagnostic} INTEGER DEFAULT 0,
      ${RoboAssessDBTableColumn.colDynamicDownloadDiagnostic} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestIsDeleted} INTEGER DEFAULT 0,
      ${RoboAssessDBTableColumn.colDynamicTestStatus} TEXT,
      ${RoboAssessDBTableColumn.colDynamicIsShowOmr} INTEGER DEFAULT 0,
      ${RoboAssessDBTableColumn.colDynamicIsShowQuestionSinglePage} INTEGER DEFAULT 0,
      ${RoboAssessDBTableColumn.colDynamicIsDownloadQuestions} INTEGER DEFAULT 0,
      ${RoboAssessDBTableColumn.colDynamicIsDownloadOmrPdf} INTEGER DEFAULT 0,
      ${RoboAssessDBTableColumn.colDynamicIsQuestionRandom} INTEGER DEFAULT 0,
      ${RoboAssessDBTableColumn.colDynamicHasOptionalQuestions} INTEGER DEFAULT 0,
      ${RoboAssessDBTableColumn.colDynamicMaxAnswerAllowed} INTEGER DEFAULT 0
    )
  ''';*/

  static const String createDynamicQuestionTableQuery = '''
    CREATE TABLE IF NOT EXISTS ${RoboAssessDBTableColumn.tableDynamicQuestion} (
      ${RoboAssessDBTableColumn.colDynamicQuestionCode} TEXT,
      ${RoboAssessDBTableColumn.colDynamicQuestionText} TEXT,
      ${RoboAssessDBTableColumn.colDynamicQuestionType} TEXT,
      ${RoboAssessDBTableColumn.colDynamicQuestionLevel} TEXT,
      ${RoboAssessDBTableColumn.colDynamicQuestionOption1} TEXT,
      ${RoboAssessDBTableColumn.colDynamicQuestionOption2} TEXT,
      ${RoboAssessDBTableColumn.colDynamicQuestionOption3} TEXT,
      ${RoboAssessDBTableColumn.colDynamicQuestionOption4} TEXT,
      ${RoboAssessDBTableColumn.colDynamicQuestionOption5} TEXT,
      ${RoboAssessDBTableColumn.colDynamicQuestionOption6} TEXT,
      ${RoboAssessDBTableColumn.colDynamicQuestionRightAns} TEXT,
      ${RoboAssessDBTableColumn.colDynamicQuestionWrongAns} TEXT,
      ${RoboAssessDBTableColumn.colDynamicQuestionSkipMarks} TEXT,
      ${RoboAssessDBTableColumn.colDynamicQuestionParagraphCode} TEXT,
      ${RoboAssessDBTableColumn.colDynamicQuestionParagraphText} TEXT,
      ${RoboAssessDBTableColumn.colDynamicQuestionIsTextualExpl} NUMERIC,
      ${RoboAssessDBTableColumn.colDynamicQuestionIsAVExpl} NUMERIC,
      ${RoboAssessDBTableColumn.colDynamicQuestionIsTATExpl} NUMERIC,
      ${RoboAssessDBTableColumn.colDynamicQuestionAnswerText} TEXT,
      ${RoboAssessDBTableColumn.colDynamicQuestionExplanation} TEXT,
      ${RoboAssessDBTableColumn.colDynamicQuestionProductContentCodeAV} TEXT,
      ${RoboAssessDBTableColumn.colDynamicQuestionStartTime} TEXT,
      ${RoboAssessDBTableColumn.colDynamicQuestionEndTime} TEXT,
      ${RoboAssessDBTableColumn.colDynamicQuestionIsSync} INTEGER,
      ${RoboAssessDBTableColumn.colDynamicQuestionIsDeleted} INTEGER,
      ${RoboAssessDBTableColumn.colDynamicQuestionIsNew} INTEGER,
      ${RoboAssessDBTableColumn.colDynamicQuestionUpdatedOn} TEXT,
      ${RoboAssessDBTableColumn.colDynamicQuestionInsturction} TEXT,
      ${RoboAssessDBTableColumn.colDynamicQuestionMatchA} TEXT,
      ${RoboAssessDBTableColumn.colDynamicQuestionMatchB} TEXT,
      ${RoboAssessDBTableColumn.colDynamicQuestionMatchC} TEXT,
      ${RoboAssessDBTableColumn.colDynamicQuestionSectionId} INTEGER DEFAULT 0,
      ${RoboAssessDBTableColumn.colDynamicQuestionSectionName} TEXT,
      ${RoboAssessDBTableColumn.colDynamicQuestionSectionSeq} INTEGER DEFAULT 0,
      ${RoboAssessDBTableColumn.colDynamicQuestionNumber} INTEGER DEFAULT 0,
      ${RoboAssessDBTableColumn.colDynamicQuestionFibType} INTEGER DEFAULT 0,
      ${RoboAssessDBTableColumn.colDynamicQuestionOnlineStudentAssignmentId} INTEGER ,
      ${RoboAssessDBTableColumn.colDynamicQuestionTestCode} TEXT,
      ${RoboAssessDBTableColumn.colDynamicQuestionId} INTEGER DEFAULT 0,
      ${RoboAssessDBTableColumn.colDynamicPaperQuestionId} INTEGER DEFAULT 0,
      ${RoboAssessDBTableColumn.colDynamicPaperId} INTEGER DEFAULT 0,
      ${RoboAssessDBTableColumn.colDynamicOptionCount} INTEGER DEFAULT 0,
      ${RoboAssessDBTableColumn.colDynamicColumnACount} INTEGER DEFAULT 0,
      ${RoboAssessDBTableColumn.colDynamicColumnBCount} INTEGER DEFAULT 0,
      ${RoboAssessDBTableColumn.colDynamicColumnCCount} INTEGER DEFAULT 0,

      ${RoboAssessDBTableColumn.colDynamicMaxAnswerAllowed} INTEGER DEFAULT 0,
      ${RoboAssessDBTableColumn.colDynamicHasOptionalQuestions} INTEGER DEFAULT 0,
      ${RoboAssessDBTableColumn.colDynamicIsEncrypted} INTEGER DEFAULT 0

    )
  ''';

  static const String createDynamicTestSummeryDetailsTableQuery = '''
   CREATE TABLE IF NOT EXISTS ${RoboAssessDBTableColumn.tableDynamicTestSummeryDetails} (
      ${RoboAssessDBTableColumn.colDynamicTestSummeryStudentAssignmentId} INTEGER,
      ${RoboAssessDBTableColumn.colDynamicTestSummeryTestId} TEXT,
      ${RoboAssessDBTableColumn.colDynamicSubjectDisplayName} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestSummeryTestCode} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestSummeryTestName} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestSummeryAssignmentTestId} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestSummeryUserCode} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestSummeryProductCode} TEXT,
            ${RoboAssessDBTableColumn.colDynamicTestSummeryTestActualDuration} TEXT,
            ${RoboAssessDBTableColumn.colDynamicTestSummeryTestTotalMarks} TEXT,
            ${RoboAssessDBTableColumn.colDynamicTestSummeryTestTotalQuestion} TEXT,
            ${RoboAssessDBTableColumn.colDynamicTestSummeryFirstAttemptMarks} TEXT,
            ${RoboAssessDBTableColumn.colDynamicTestSummeryLastAttemptMarks} TEXT,
            ${RoboAssessDBTableColumn.colDynamicTestSummeryBestAttemptMarks} TEXT,
            ${RoboAssessDBTableColumn.colDynamicTestSummeryBestAttemptNumber} TEXT,
            ${RoboAssessDBTableColumn.colDynamicTestSummeryAttemptCount} TEXT
    )
  ''';

  static const String createDynamicTestIndividualDetailsTableQuery = '''
   CREATE TABLE IF NOT EXISTS ${RoboAssessDBTableColumn.tableDynamicTestIndividualDetails} (
      ${RoboAssessDBTableColumn.colDynamicTestIndividualDeviceUniqueId} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestIndividualStudentAssignmentId} INTEGER,
      ${RoboAssessDBTableColumn.colDynamicTestIndividualTestPaperId} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestIndividualAttemptNumber} INTEGER,
      ${RoboAssessDBTableColumn.colDynamicTestIndividualTotalMarks} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestIndividualMarksObtained} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestIndividualTotalQuestion} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestIndividualSkipQuestionCount} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestIndividualRightAnswerCount} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestIndividualWrongAnswerCount} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestIndividualAttemptedDate} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestIndividualCompletedDate} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestIndividualSolutionViewed} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestIndividualTestSubmitted} INTEGER,
      ${RoboAssessDBTableColumn.colDynamicTestIndividualTestTime} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestIndividualTotalTimeConsume} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestIndividualIsStartedByUser} INTEGER DEFAULT 0 ,
      ${RoboAssessDBTableColumn.colDynamicTestIndividualUserCode} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestIndividualIsSync} INTEGER DEFAULT 0,
      ${RoboAssessDBTableColumn.colDynamicTestIndividualStudentAssignmentPaperId} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestIndividualIsShowQuestionInSinglePage} INTEGER DEFAULT 0,
      ${RoboAssessDBTableColumn.colDynamicTestIndividualIsTestAutoSubmitted} INTEGER DEFAULT 0  ) ''';

  static const String createDynamicTestQuestionDetailsTableQuery = '''
   CREATE TABLE IF NOT EXISTS ${RoboAssessDBTableColumn.tableDynamicTestQuestionDetails} (
      ${RoboAssessDBTableColumn.colDynamicTestQuestionUniqueDeviceId} TEXT ,
      ${RoboAssessDBTableColumn.colDynamicTestQuestionPaperQuestionId} INTEGER,
      ${RoboAssessDBTableColumn.colDynamicTestQuestionPaperId} INTEGER DEFAULT 0,
      ${RoboAssessDBTableColumn.colDynamicTestQuestionPaperSectionId} INTEGER DEFAULT 0,
      ${RoboAssessDBTableColumn.colDynamicTestQuestionQuestionId} INTEGER DEFAULT 0,
      ${RoboAssessDBTableColumn.colDynamicTestQuestionStudentAnswer} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestQuestionAnswerSelected} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestQuestionTimeSpent} INTEGER DEFAULT 0 ,
      ${RoboAssessDBTableColumn.colDynamicTestQuestionSkipped} INTEGER  ,
      ${RoboAssessDBTableColumn.colDynamicTestQuestionAttemptedAnswer} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestQuestionAnsweredCorrect} INTEGER DEFAULT 0 ,
      ${RoboAssessDBTableColumn.colDynamicTestQuestionMarks} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestQuestionMarksObtained} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestQuestionTextualSolutionViewed} INTEGER DEFAULT 0 ,
      ${RoboAssessDBTableColumn.colDynamicTestQuestionAvSolutionView} INTEGER DEFAULT 0 ,
      ${RoboAssessDBTableColumn.colDynamicTestQuestionTaTsolutionViewed} INTEGER DEFAULT 0 ,
      ${RoboAssessDBTableColumn.colDynamicTestQuestionQuestionSubmitted} INTEGER DEFAULT 0 ,
      ${RoboAssessDBTableColumn.colDynamicTestQuestionCorrectToIncorrect} INTEGER DEFAULT 0 ,
      ${RoboAssessDBTableColumn.colDynamicTestQuestionIncorrectToCorrect} INTEGER DEFAULT 0 ,
      ${RoboAssessDBTableColumn.colDynamicTestQuestionIncorrectToIncorrect} INTEGER DEFAULT 0 ,
      ${RoboAssessDBTableColumn.colDynamicTestQuestionCorrectToUnanswered} INTEGER DEFAULT 0 ,
      ${RoboAssessDBTableColumn.colDynamicTestQuestionIncorrectToUnanswered} INTEGER DEFAULT 0 ,
      ${RoboAssessDBTableColumn.colDynamicTestQuestionMarkForReview} INTEGER,
      ${RoboAssessDBTableColumn.colDynamicTestQuestionAnsweredMarkedForReview} INTEGER,
      ${RoboAssessDBTableColumn.colDynamicTestQuestionBonusMark} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestQuestionStudentAssignmentPaperId} TEXT  )
  ''';

  static const String createDynamicTestRandomSequenceTableQuery = '''
   CREATE TABLE IF NOT EXISTS ${RoboAssessDBTableColumn.tableDynamicTestRandomSequence} (
      ${RoboAssessDBTableColumn.colDynamicTestRandomSequenceOnlineUserAssignmentId} INTEGER,
      ${RoboAssessDBTableColumn.colDynamicTestRandomSequenceQuestionId} TEXT,
      ${RoboAssessDBTableColumn.colDynamicTestRandomSequenceNumber} INTEGER
    )
  ''';


  //
  Future<Database> get roboAssessDatabase async {
    // if _database is null we instantiate it
    _roboAssessDatabase = await initDB();
    return _roboAssessDatabase;
  }

  /// initialize DB
  initDB() async {

      Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, databaseName);

        return await openDatabase(
            path, version: _databaseVersion, onOpen: (db) {},
            onCreate: (Database db, int version) async {
              await db.execute(createUserDetailsTableQuery);
              await db.execute(createUserRoboAssesProductDetailsTableQuery);
              await db.execute(createUserAnalyticsTableQuery);
              await db.execute(createDynamicTestTableQuery);
              await db.execute(createDynamicQuestionTableQuery);
              await db.execute(createDynamicQuestionImageTableQuery);
              await db.execute(createDynamicTestSummeryDetailsTableQuery);
              await db.execute(createDynamicTestIndividualDetailsTableQuery);
              await db.execute(createDynamicTestQuestionDetailsTableQuery);
              await db.execute(createDynamicTestRandomSequenceTableQuery);
            });

  }



  Future<List<Map<String, dynamic>>?> queryAllRows(
      String dBName, String table) async {
    try {
      Database db = await roboAssessDatabase;

      return await db.query(table);
    } catch (e) {
      print(" roboAssess queryAllRows error ---> : ${e.toString()}");
    }
    return null;
  }

  Future<List<Map<String, dynamic>>?> queryRows(String dBName, String table,
      String whereCondition, List<dynamic> arguments) async {
    try {
      Database db = await roboAssessDatabase;

      return await db.query(table, where: whereCondition, whereArgs: arguments);
    } catch (e) {
      print(" roboAssess queryRows error ---> : ${e.toString()}");
    }
    return null;
  }

  Future<List<Map<String, dynamic>>?> rawQueryRows(String query) async {
    try {
      Database db = await roboAssessDatabase;
      return await db.rawQuery(query);
    } catch (e) {
      AppLogger.log(e.toString());
    }
  }

  Future<int?> update(String dBName, String table, String whereCondition,
      List<dynamic> arguments, Map<String, dynamic> row) async {
    try {
      Database db = await roboAssessDatabase;
      final result = await db.update(table, row,
          where: whereCondition, whereArgs: arguments);
      return result;
    } catch (e) {
      print(" roboAssess update error ---> : ${e.toString()}");
    }
    return null;
  }
  Future<int?> insertWithConfig(String table, Map<String, dynamic> row) async {
    try {
      Database db = await roboAssessDatabase;
      final result = await db.insert(table, row,
          conflictAlgorithm: ConflictAlgorithm.ignore);
      return result;
    } catch (e) {
      print(" roboAssess insertWithConfig error ---> : ${e.toString()}");
    }
    return null;
  }

  Future<int?> updateWithConfig(
      String table,
      Map<String, dynamic> row,
      String? whereCondition,
      ) async {
    try {
      Database db = await roboAssessDatabase;
      final result = await db.update(table, row,
          where: whereCondition, conflictAlgorithm: ConflictAlgorithm.ignore);
      return result;
    } catch (e) {
      print(" roboAssess updateConfig error ---> : ${e.toString()}");
    }
    return null;
  }


   Future<void> rawUpdate(
      String row,
       List<dynamic> argument
       )
   async{
     try {
       Database db = await roboAssessDatabase;
       final result = await db.rawUpdate(row,[argument]);

     } catch (e) {
       print(" roboAssess rawUpdate error ---> : ${e.toString()}");
     }
   }

  Future<int?> delete(String dBName, String table, String whereCondition,
      List<dynamic> arguments) async {
    try {
      Database db = await roboAssessDatabase;
      final result =
          await db.delete(table, where: whereCondition, whereArgs: arguments);
      return result;
    } catch (e) {
      print(e);
    }
    return null;
  }

  Future<int?> deleteAll(String dBName, String table) async {
    try {
      Database db = await roboAssessDatabase;

      return await db.delete(table);
    } catch (e) {
      print(e);
    }
    return null;
  }
}
