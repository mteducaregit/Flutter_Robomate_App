// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:io';

import 'package:native_video_player/native_video_player.dart';
import 'package:robomate/helpers/app_logger.dart';
import 'package:robomate/helpers/app_message.dart';
import 'package:robomate/models/VNoteModel.dart';
import 'package:robomate/utils/listener/video_click_listener.dart';
import 'package:robomate/utils/session_manager.dart';
import 'package:robomate/utils/utils.dart';
import 'package:video_player/video_player.dart';

class Methods {
  VideoPlayerController? androidController;
  NativeVideoPlayerController? iosController;
  Methods({this.androidController, this.iosController});

  handleVNote({
    List<VNotesModel> vNoteList = const [],
    VideoClickListener? listener,
  }) async {
    int currentPositionInSec = 0;
    if (Platform.isIOS) {
      currentPositionInSec = iosController!.playbackInfo?.position ?? 0;
    } else {
      currentPositionInSec = androidController?.value.position.inSeconds ?? 0;
    }

    if (androidController != null || (currentPositionInSec > 0) == true) {
      (Platform.isIOS) ? androidController?.pause() : iosController?.pause();

      /*    int? vNoteMinimumPosition = int.tryParse(
          SessionManager.instance.appConfigurationModel
              ?.vNotesMinimumPosition ?? "1000");*/

      int? currentPosition = ((currentPositionInSec) + 1);
      int? dLowerLimit = currentPosition - 1;
      int? dUpperLimit = currentPosition + 1;

      int intExistVNotesPosition = -1;
      for (int i = 0; i <= vNoteList.length; i++) {
        try {
          if ((vNoteList[i].seekBarProgress ?? 0) >= dLowerLimit &&
              (vNoteList[i].seekBarProgress ?? 0) <= dLowerLimit) {
            intExistVNotesPosition = i;
            break;
          }
        } catch (e) {}
      }

      if (intExistVNotesPosition == -1) {
        try {
          VNotesModel vNote = VNotesModel();
          vNote.id = Utils.getUniqueID(
              SessionManager.instance.userModel.userCode ?? "", "VNOTES_ID");

          if (Platform.isIOS) {
            vNote.seekBarProgress = iosController?.playbackInfo?.position ?? 0;
            vNote.totalDuration = iosController?.videoInfo?.duration ?? 0;
            vNote.position = double.tryParse(
                (iosController!.playbackInfo?.position ??
                        0 / iosController!.videoInfo!.duration)
                    .toString());
          } else {
            vNote.seekBarProgress = androidController?.value.position.inSeconds;
            vNote.totalDuration = androidController?.value.duration.inSeconds;
            vNote.position = double.tryParse(
                (androidController!.value.position.inSeconds /
                        androidController!.value.duration.inSeconds)
                    .toString());
          }

          vNote.isImportant = false;

          listener?.addVNoteClick(vNote, vNoteList);
        } catch (e) {
          AppLogger.log(
              " error in handleVNote intExistVNotesPosition==-1  :  $e");
        }
      } else {
        listener?.addVNoteClick(vNoteList[intExistVNotesPosition], vNoteList);
      }
    } else {
      AppMessage.errorMessage("To add video note, you have to play first.");
    }
  }
}
