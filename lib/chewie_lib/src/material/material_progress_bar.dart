import 'package:flutter/material.dart';
import 'package:robomate_video_player/robomate_video_player.dart';

import '../../../utils/listener/video_click_listener.dart';
import '../chewie_progress_colors.dart';
import '../progress_bar.dart';
import 'package:mtcomman/models/VNoteModel.dart';


class MaterialVideoProgressBar extends StatelessWidget {
  MaterialVideoProgressBar(
    this.controller, {
    this.height = kToolbarHeight,
    ChewieProgressColors? colors,
    this.onDragEnd,
    this.onDragStart,
    this.onDragUpdate,
        required  this.listener,
    Key? key,
       required  this.vNoteList
  })  : colors = colors ?? ChewieProgressColors(),
        super(key: key);

  final double height;
  final VideoPlayerController controller;
  final ChewieProgressColors colors;
  final Function()? onDragStart;
  final Function()? onDragEnd;
  final Function()? onDragUpdate;

   VideoClickListener listener;


    List<VNotesModel>?  vNoteList=[];
  @override
  Widget build(BuildContext context) {
    return VideoProgressBar(
      controller,
      barHeight: 3,
      handleHeight: 3,
      drawShadow: true,
      colors: colors,
      onDragEnd: onDragEnd,
      onDragStart: onDragStart,
      onDragUpdate: onDragUpdate,
        listener:listener,
        vNoteList:vNoteList
    );
  }
}
