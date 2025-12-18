import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:robomate/bloc/subject_details/video_play_bloc.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/helpers/app_message.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mtcomman/models/VNoteModel.dart';
import 'package:mtcomman/utils/session_manager.dart';
import 'package:robomate_video_player/robomate_video_player.dart';

import '../../utils/listener/video_click_listener.dart';
import 'package:mtcomman/utils/utils.dart';
import 'animated_play_pause.dart';

class CenterPlayButton extends StatefulWidget {
  CenterPlayButton(
      {Key? key,
      required this.backgroundColor,
      this.iconColor,
      required this.show,
      required this.isPlaying,
      required this.isFinished,
      required this.listener,
      this.onPressed,
      this.controller,
      this.speeds,
      this.selected,
      this.showRevision,
      this.showVnote,
      required this.vNoteList})
      : super(key: key);

  final Color backgroundColor;
  final Color? iconColor;
  final bool show;
  final bool isPlaying;
  final bool isFinished;
  final VoidCallback? onPressed;
  final VideoClickListener? listener;
  VideoPlayerController? controller;
  List<double>? speeds;
  double? selected;
  bool? showRevision;
  bool? showVnote;
  List<VNotesModel> vNoteList = [];
  @override
  State<CenterPlayButton> createState() => _CenterPlayButtonState();
}

class _CenterPlayButtonState extends State<CenterPlayButton> {
  late VideoPlayBloc videoBloc;
  var isAddedInRevision;
  @override
  void initState() {
    videoBloc = context.read<VideoPlayBloc>();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VideoPlayBloc, VideoPlayState>(
        bloc: videoBloc,
        builder: (context, state) {
          isAddedInRevision = state.isAddedInRevision;
          return ColoredBox(
            color: Colors.transparent,
            child: Center(
              child: UnconstrainedBox(
                child: AnimatedOpacity(
                  opacity: widget.show ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 300),
                  child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: widget.backgroundColor,
                        shape: BoxShape.circle,
                      ),
                      child: Column(
                        children: [
                          Row(children: [
                            IconButton(
                              iconSize: 32,
                              padding: const EdgeInsets.all(12.0),
                              icon: widget.isFinished
                                  ? Icon(Icons.replay, color: widget.iconColor)
                                  : AnimatedPlayPause(
                                      color: widget.iconColor,
                                      playing: widget.isPlaying,
                                    ),
                              onPressed: widget.onPressed,
                            ),
                            const SizedBox(
                              width: 10,
                            ),
                            if (widget.showVnote == true) _buildAddNote(),
                            const SizedBox(
                              width: 10,
                            ),
                            if (widget.showRevision == true)
                              state.isAddedInRevision == true
                                  ? _buildRemoveRevisionList(context)
                                  : _buildAddRevisionList(context),
                          ]),
                          Container(height: 25, child: _buildSpeed())
                        ],
                      )),
                ),
              ),
            ),
          );
        });
  }

  Widget _buildAddNote() {
    return Center(
        child: GestureDetector(
      onTap: () {
        handleVNote();
      },
      child: const Column(
        children: [
          Text(
            "X",
            style: TextStyle(
                fontFamily: "Robo", color: Colors.yellowAccent, fontSize: 20),
          ),
          Text("Add\nNote",
              style: TextStyle(color: Colors.yellowAccent, fontSize: 10))
        ],
      ),
    ));
  }

  Widget _buildAddRevisionList(BuildContext context) {
    return Center(
        child: GestureDetector(
      onTap: () {
        widget.listener?.revisionAddClick(isAddedInRevision);
        // AppMessage.showAddRevisionListDialog(context);
      },
      child: const Column(
        children: [
          Text(
            "ż",
            style: TextStyle(
                fontFamily: "Robo", color: Colors.yellowAccent, fontSize: 20),
          ),
          Text("Add to \nRevision List",
              style: TextStyle(color: Colors.yellowAccent, fontSize: 10))
        ],
      ),
    ));
  }

  Widget _buildSpeed() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        OutlinedButton(
            onPressed: () {
              if (widget.speeds != null) {
                widget.controller?.setPlaybackSpeed(widget.speeds?[0] ?? 1);
              }
            },
            style: ButtonStyle(
                side: MaterialStateProperty.all(BorderSide(
                    color: widget.selected == widget.speeds?[0]
                        ? Colors.black87
                        : Colors.yellowAccent,
                    width: 1.0,
                    style: BorderStyle.solid)),
                backgroundColor:
                    MaterialStateProperty.resolveWith<Color>((states) {
                  if (widget.selected == widget.speeds?[0]) {
                    return Colors.yellowAccent;
                  }
                  return Colors.transparent;
                })),
            child: Text(
              "1.0 x",
              style: TextStyle(
                  color: widget.selected == widget.speeds?[0]
                      ? Colors.black87
                      : Colors.white),
            )),
        const SizedBox(width: 10),
        OutlinedButton(
            onPressed: () {
              if (widget.speeds != null) {
                widget.controller?.setPlaybackSpeed(widget.speeds?[1] ?? 1);
              }
            },
            style: ButtonStyle(
              side: MaterialStateProperty.all(BorderSide(
                  color: widget.selected == widget.speeds?[1]
                      ? Colors.black87
                      : Colors.yellowAccent,
                  width: 1.0,
                  style: BorderStyle.solid)),
              backgroundColor:
                  MaterialStateProperty.resolveWith<Color>((states) {
                if (widget.selected == widget.speeds?[1]) {
                  return Colors.yellowAccent;
                }
                return Colors.transparent;
              }),
            ),
            child: Text(
              "1.5 x",
              style: TextStyle(
                  color: widget.selected == widget.speeds?[1]
                      ? Colors.black87
                      : Colors.white),
            )),
        const SizedBox(
          width: 10,
        ),
        OutlinedButton(
            onPressed: () {
              if (widget.speeds != null) {
                widget.controller?.setPlaybackSpeed(widget.speeds?[2] ?? 1);
              }
            },
            style: ButtonStyle(
                side: MaterialStateProperty.all(BorderSide(
                    color: widget.selected == widget.speeds?[2]
                        ? Colors.black87
                        : Colors.yellowAccent,
                    width: 1.0,
                    style: BorderStyle.solid)),
                backgroundColor:
                    MaterialStateProperty.resolveWith<Color>((states) {
                  if (widget.selected == widget.speeds?[2]) {
                    return Colors.yellowAccent;
                  }
                  return Colors.transparent;
                })),
            child: Text(
              "2.0 x",
              style: TextStyle(
                  color: widget.selected == widget.speeds?[2]
                      ? Colors.black87
                      : Colors.white),
            )),
      ],
    );
  }

  Widget _buildRemoveRevisionList(BuildContext context) {
    return Center(
        child: GestureDetector(
      onTap: () {
        widget.listener?.revisionRemoveClick(isAddedInRevision);
      },
      child: Column(
        children: [
          Text(
            "ƌ",
            style: TextStyle(
                fontFamily: "Robo", color: Colors.yellowAccent, fontSize: 20),
          ),
          Text("Remove from\nRevision List",
              style: TextStyle(color: Colors.yellowAccent, fontSize: 10))
        ],
      ),
    ));
  }

  handleRemoveItem() async {
    /*  await videoBloc
        .deleteRevisionListItem(widget.revisionItem?.productContentCode ?? "");*/
  }

  handleVNote() async {
    if (widget.controller != null ||
        (widget.controller!.value.position.inSeconds > 0) == true) {
      widget.controller?.pause();

      /*    int? vNoteMinimumPosition = int.tryParse(
          SessionManager.instance.appConfigurationModel
              ?.vNotesMinimumPosition ?? "1000");*/

      int? currentPosition =
          ((widget.controller?.value.position.inSeconds ?? 0) + 1);
      int? dLowerLimit = currentPosition - 1;
      int? dUpperLimit = currentPosition + 1;

      int intExistVNotesPosition = -1;
      for (int i = 0; i <= widget.vNoteList.length; i++) {
        try {
          if ((widget.vNoteList[i].seekBarProgress ?? 0) >= dLowerLimit &&
              (widget.vNoteList[i].seekBarProgress ?? 0) <= dLowerLimit) {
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
          vNote.seekBarProgress = widget.controller?.value.position.inSeconds;
          vNote.totalDuration = widget.controller?.value.duration.inSeconds;
          vNote.isImportant = false;
          vNote.position = double.tryParse(
              (widget.controller!.value.position.inSeconds /
                      widget.controller!.value.duration.inSeconds)
                  .toString());

          widget.listener?.addVNoteClick(vNote, widget.vNoteList);
        } catch (e) {
          AppLogger.log(
              " error in handleVNote intExistVNotesPosition==-1  :  ${e}");
        }
      } else {
        widget.listener?.addVNoteClick(
            widget.vNoteList[intExistVNotesPosition], widget.vNoteList);
      }
    } else {
      AppMessage.errorMessage("To add video note, you have to play first.");
    }
  }
}
