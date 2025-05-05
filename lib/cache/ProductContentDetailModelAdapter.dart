import 'package:hive/hive.dart';

import 'package:mtcomman/models/VNoteModel.dart';
import 'package:mtcomman/models/product_content_details_model.dart';

class ProductContentDetailModelAdapter
    extends TypeAdapter<ProductContentDetailModel> {
  @override
  final int typeId = 3;

  @override
  ProductContentDetailModel read(BinaryReader reader) {
    final videoDownloadStatus = reader.readInt();
    final videoPlayedResumePosition = reader.readDouble();
  //  final videoPlayedResumeWindow = reader.readDouble();
    final isRevisionAdded = reader.readBool();
    final isAvChanged = reader.readBool();
    final isQuestionUpdated = reader.readBool();
    final testAttemptCount = reader.readInt();

    final productContentCode = reader.readString();
    final productContentName = reader.readString();
    final productContentDisplayName = reader.readString();
    final productContentDescription = reader.readString();
    final productCode = reader.readString();
    final productName = reader.readString();
    final versionId = reader.readString();
    final productContentFileUrl = reader.readString();
    final contentLocationCode = reader.readString();
    final contentLocationName = reader.readString();
    final courseCode = reader.readString();
    final courseName = reader.readString();
    final subjectCode = reader.readString();
    final chapterCode = reader.readString();
    final topicCode = reader.readString();
    final subTopicCode = reader.readString();
    final moduleCode = reader.readString();
    final lpcc = reader.readString();
    final contentTypeCode = reader.readString();
    final contentTypeName = reader.readString();
    final isAssessment = reader.readString();
    final testCode = reader.readString();
    final testCategoryCode = reader.readString();
    final testCategoryName = reader.readString();
    final dimension1 = reader.readString();
    final dimension1Unit = reader.readString();
    final dimension1Value = reader.readString();
    final dimension2 = reader.readString();
    final dimension2Unit = reader.readString();
    final dimension2Value = reader.readString();
    final dimension3 = reader.readString();
    final dimension3Unit = reader.readString();
    final dimension3Value = reader.readString();
    final dimension4 = reader.readString();
    final dimension4Unit = reader.readString();
    final dimension4Value = reader.readString();
    final dimension5 = reader.readString();
    final dimension5Unit = reader.readString();
    final dimension5Value = reader.readString();
    final contentStatus = reader.readString();
    final solutionStatus = reader.readString();
    final isStantdardTest = reader.readString();
    final isDeleted = reader.readString();
    final paperTotalMarks = reader.readString();
    final contentAccessCount = reader.readString();
    final totalRating = reader.readString();
    final myRating = reader.readString();
    final isTextSolution = reader.readString();
    final isAvSolution = reader.readString();
    final questionPaperCode = reader.readString();

    final vNoteList = reader.readList().cast<VNotesModel>();

    return ProductContentDetailModel(
      videoDownloadStatus: videoDownloadStatus,
      videoPlayedResumePosition: videoPlayedResumePosition,
      //videoPlayedResumeWindow: videoPlayedResumeWindow,

      isRevisionAdded: isRevisionAdded,
      isAvChanged: isAvChanged,
      isQuestionUpdated: isQuestionUpdated,
      testAttemptCount: testAttemptCount,
      productContentCode: productContentCode,
      productContentName: productContentName,
      productContentDisplayName: productContentDisplayName,
      productContentDescription: productContentDescription,
      productCode: productCode,
      productName: productName,
      versionId: versionId,
      productContentFileUrl: productContentFileUrl,
      contentLocationCode: contentLocationCode,
      contentLocationName: contentLocationName,
      courseCode: courseCode,
      courseName: courseName,
      subjectCode: subjectCode,
      chapterCode: chapterCode,
      topicCode: topicCode,
      subTopicCode: subTopicCode,
      moduleCode: moduleCode,
      lpcc: lpcc,
      contentTypeCode: contentTypeCode,
      contentTypeName: contentTypeName,
      isAssessment: isAssessment,
      testCode: testCode,
      testCategoryCode: testCategoryCode,
      testCategoryName: testCategoryName,
      dimension1: dimension1,
      dimension1Unit: dimension1Unit,
      dimension1Value: dimension1Value,
      dimension2: dimension2,
      dimension2Unit: dimension2Unit,
      dimension2Value: dimension2Value,
      dimension3: dimension3,
      dimension3Unit: dimension3Unit,
      dimension3Value: dimension3Value,
      dimension4: dimension4,
      dimension4Unit: dimension4Unit,
      dimension4Value: dimension4Value,
      dimension5: dimension5,
      dimension5Unit: dimension5Unit,
      dimension5Value: dimension5Value,
      contentStatus: contentStatus,
      solutionStatus: solutionStatus,
      isStantdardTest: isStantdardTest,
      isDeleted: isDeleted,
      paperTotalMarks: paperTotalMarks,
      contentAccessCount: contentAccessCount,
      totalRating: totalRating,
      myRating: myRating,
      isTextSolution: isTextSolution,
      isAvSolution: isAvSolution,
      questionPaperCode: questionPaperCode,
      //vNoteList: vNoteList,

    );
  }

  @override
  void write(BinaryWriter writer, ProductContentDetailModel obj) {
    writer.writeInt(obj.videoDownloadStatus ?? 0);
    writer.writeDouble(obj.videoPlayedResumePosition ?? 0.0);
    writer.writeDouble(obj.videoPlayedResumeWindow ?? 0.0);
    writer.writeBool(obj.isRevisionAdded ?? false);
    writer.writeBool(obj.isAvChanged ?? false);
    writer.writeBool(obj.isQuestionUpdated ?? false);
    writer.writeInt(obj.testAttemptCount ?? 0);

    writer.writeString(obj.productContentCode ?? "");
    writer.writeString(obj.productContentName ?? "");
    writer.writeString(obj.productContentDisplayName ?? "");
    writer.writeString(obj.productContentDescription ?? "");
    writer.writeString(obj.productCode ?? "");
    writer.writeString(obj.productName ?? "");
    writer.writeString(obj.versionId ?? "");
    writer.writeString(obj.productContentFileUrl ?? "");
    writer.writeString(obj.contentLocationCode ?? "");
    writer.writeString(obj.contentLocationName ?? "");
    writer.writeString(obj.courseCode ?? "");
    writer.writeString(obj.courseName ?? "");
    writer.writeString(obj.subjectCode ?? "");
    writer.writeString(obj.chapterCode ?? "");
    writer.writeString(obj.topicCode ?? "");
    writer.writeString(obj.subTopicCode ?? "");
    writer.writeString(obj.moduleCode ?? "");
    writer.writeString(obj.lpcc ?? "");
    writer.writeString(obj.contentTypeCode ?? "");
    writer.writeString(obj.contentTypeName ?? "");
    writer.writeString(obj.isAssessment ?? "");
    writer.writeString(obj.testCode ?? "");
    writer.writeString(obj.testCategoryCode ?? "");
    writer.writeString(obj.testCategoryName ?? "");
    writer.writeString(obj.dimension1 ?? "");
    writer.writeString(obj.dimension1Unit ?? "");
    writer.writeString(obj.dimension1Value ?? "");
    writer.writeString(obj.dimension2 ?? "");
    writer.writeString(obj.dimension2Unit ?? "");
    writer.writeString(obj.dimension2Value ?? "");
    writer.writeString(obj.dimension3 ?? "");
    writer.writeString(obj.dimension3Unit ?? "");
    writer.writeString(obj.dimension3Value ?? "");
    writer.writeString(obj.dimension4 ?? "");
    writer.writeString(obj.dimension4Unit ?? "");
    writer.writeString(obj.dimension4Value ?? "");
    writer.writeString(obj.dimension5 ?? "");
    writer.writeString(obj.dimension5Unit ?? "");
    writer.writeString(obj.dimension5Value ?? "");
    writer.writeString(obj.contentStatus ?? "");
    writer.writeString(obj.solutionStatus ?? "");
    writer.writeString(obj.isStantdardTest ?? "");
    writer.writeString(obj.isDeleted ?? "");
    writer.writeString(obj.paperTotalMarks ?? "");
    writer.writeString(obj.contentAccessCount ?? "");
    writer.writeString(obj.totalRating ?? "");
    writer.writeString(obj.myRating ?? "");
    writer.writeString(obj.isTextSolution ?? "");
    writer.writeString(obj.isAvSolution ?? "");
    writer.writeString(obj.questionPaperCode ?? "");
   // writer.writeList(obj.vNoteList!);
  }
}
