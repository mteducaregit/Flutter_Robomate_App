import 'package:hive/hive.dart';

import '../bloc/subject_details/video_play_bloc.dart';

class VideoFileCache{

  Future<void> saveVideoPlayState(String moduleCode,VideoPlayState state) async {
    final box = await Hive.openBox('videoPlayState');
    await box.put(moduleCode, state);
  }

  Future<VideoPlayState?> getVideoPlayState(String moduleCode) async {
      try {
        final box = await Hive.openBox('videoPlayState');
        return box.get(moduleCode);
      }catch(e)
    {
      print("error in  getVideoPlayState  --> :${e.toString()}");
    }
  }
}