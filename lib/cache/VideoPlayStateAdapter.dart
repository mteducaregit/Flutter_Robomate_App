import 'package:hive/hive.dart';

import '../bloc/subject_details/video_play_bloc.dart';
import 'package:mtcomman/models/VNoteModel.dart';
import 'package:mtcomman/models/product_content_details_model.dart';

class VideoPlayStateAdapter extends TypeAdapter<VideoPlayState> {
  @override
  final int typeId = 1;

  @override
  VideoPlayState read(BinaryReader reader) {
    final status = reader.readByte();
    final contentTypeCode = reader.readStringList();
    final avTotalLectureContent = reader.readList();
    final avLecture = reader.readList();
    final avLectureTest = reader.readList();
    final isLoading = reader.readBool();
    final testIsLock = reader.readBool();
    final testSolutionIsLock = reader.readBool();
    final isHtmlContentAvl = reader.readBool();
    final htmlUrl = reader.readString();
    final viewHTMLContainer = reader.readBool();
    final avFileUrlOnline = reader.readString();
    final playableUrl = reader.readString();
    final avFileUrlOffline = reader.readString();
    final isHasToken = reader.readBool();
    final subtitleUrl = reader.readString();
    final authUrl = reader.readString();
    final isAddedInRevision = reader.readBool();
    final viewText = reader.readInt();
    final vNoteList = reader.readList();
    final videoPosition = reader.readInt();
    final showSampleRate = reader.readBool();
    final overAllRating = reader.readString();
    final pauseVideo = reader.readBool();

    return VideoPlayState(
      status: VideoPlayStatus.values[status],
      contentTypeCode: contentTypeCode,
      avTotalLectureContent: avTotalLectureContent.cast<List<ProductContentDetailModel>>(),
      avLecture: avLecture.cast<ProductContentDetailModel>(),
      avLectureTest: avLectureTest.cast<ProductContentDetailModel>(),
      isLoading: isLoading,
      testIsLock: testIsLock,
      testSolutionIsLock: testSolutionIsLock,
      htmlUrl: htmlUrl,
      isHtmlContentAvl: isHtmlContentAvl,
      viewHTMLContainer: viewHTMLContainer,
      avFileUrlOnline: avFileUrlOnline,
      playableUrl: playableUrl,
      avFileUrlOffline: avFileUrlOffline,
      isHasToken: isHasToken,
      subtitleUrl: subtitleUrl,
      authUrl: authUrl,
      isAddedInRevision: isAddedInRevision,
      viewText: viewText,
      vNoteList: vNoteList.cast<VNotesModel>(),
      videoPosition: videoPosition,
      showSampleRate: showSampleRate,
      overAllRating: overAllRating,
      pauseVideo: pauseVideo,
    );
  }

  @override
  void write(BinaryWriter writer, VideoPlayState obj) {
    writer.writeByte(obj.status.index);
    writer.writeStringList(obj.contentTypeCode ?? []);
    writer.writeList(obj.avTotalLectureContent ?? []);
    writer.writeList(obj.avLecture ?? []);
    writer.writeList(obj.avLectureTest ?? []);
    writer.writeBool(obj.isLoading ?? false);
    writer.writeBool(obj.testIsLock ?? false);
    writer.writeBool(obj.testSolutionIsLock ?? false);
    writer.writeBool(obj.isHtmlContentAvl ?? false);
    writer.writeString(obj.htmlUrl ?? '');
    writer.writeBool(obj.viewHTMLContainer ?? false);
    writer.writeString(obj.avFileUrlOnline ?? '');
    writer.writeString(obj.playableUrl ?? '');
    writer.writeString(obj.avFileUrlOffline ?? '');
    writer.writeBool(obj.isHasToken ?? false);
    writer.writeString(obj.subtitleUrl ?? '');
    writer.writeString(obj.authUrl ?? '');
    writer.writeBool(obj.isAddedInRevision ?? false);
    writer.writeInt(obj.viewText ?? 0);
    writer.writeList(obj.vNoteList ?? []);
    writer.writeInt(obj.videoPosition ?? 0);
    writer.writeBool(obj.showSampleRate ?? false);
    writer.writeString(obj.overAllRating ?? '');
    writer.writeBool(obj.pauseVideo ?? false);
  }
}
