import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:native_video_player/native_video_player.dart';
import 'package:robomate/bloc/subject_details/video_play_bloc.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/models/VNoteModel.dart';
import 'package:robomate/utils/listener/video_click_listener.dart';
import 'package:robomate/utils/video_player_utils/controller_widgets.dart';
import 'package:robomate/utils/video_player_utils/methods.dart';

class PlayerControlWidgets extends StatefulWidget {
  final NativeVideoPlayerController? controller;
  final bool isPlaying;
  final bool isFullScreen;
  final void Function(double)? onSeek;
  final void Function()? onPlayTap;
  final void Function()? onTapFullScreen;
  final String videoDuration;
  final String? videoPlayingTime;
  final List<VNotesModel> vNoteList;
  final VideoClickListener? listener;

  const PlayerControlWidgets({
    super.key,
    required this.isFullScreen,
    required this.controller,
    required this.isPlaying,
    required this.onSeek,
    required this.videoDuration,
    required this.videoPlayingTime,
    required this.onPlayTap,
    required this.onTapFullScreen,
    required this.vNoteList,
    required this.listener,
  });

  @override
  State<PlayerControlWidgets> createState() => _PlayerControlWidgetsState();
}

class _PlayerControlWidgetsState extends State<PlayerControlWidgets>
    with SingleTickerProviderStateMixin {
  int choosedSpeed = 0;
  bool showControls = true;
  bool isFullScreen = false;
  var isAddedInRevision;
  late VideoPlayBloc videoPlayBloc;
  late AnimationController _animationController;
  Timer? _hideControlsTimer;

  @override
  void initState() {
    super.initState();
    videoPlayBloc = context.read<VideoPlayBloc>();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    if (widget.isPlaying) {
      _animationController.forward();
    }

    _startHideControlsTimer();
  }

  void _startHideControlsTimer() {
    _hideControlsTimer?.cancel(); // Cancel any existing timer
    if (widget.isPlaying) {
      _hideControlsTimer = Timer(const Duration(seconds: 3), () {
        setState(() {
          showControls = false;
        });
      });
    }
  }

  void _resetHideControlsTimer() {
    _startHideControlsTimer(); // Restart the timer
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: InkWell(
        splashColor: Colors.transparent,
        onTap: () {
          setState(() {
            showControls = !showControls;
          });
          if (showControls) {
            _resetHideControlsTimer(); // Reset timer when controls are shown
          }
        },
        child: Container(
          color: (!widget.isPlaying) ? Colors.black.withOpacity(0.5) : null,
          width: size.width,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (showControls) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: () {
                        widget.onPlayTap?.call();
                        setState(() {
                          if (widget.isPlaying) {
                            _animationController.reverse();
                          } else {
                            _animationController.forward();
                          }
                        });
                      },
                      child: AnimatedIcon(
                        icon: AnimatedIcons.play_pause,
                        progress: _animationController,
                        size: 23.sp,
                        color: Colors.yellow,
                      ),
                    ),
                    SizedBox(width: size.width * 0.08),
                    ControllerWidgets.buildAddNote(onTap: () {
                      Methods methods =
                          Methods(iosController: widget.controller);
                      methods.handleVNote(
                        listener: widget.listener,
                        vNoteList: widget.vNoteList,
                      );
                    }),
                    SizedBox(width: size.width * 0.04),
                    BlocBuilder<VideoPlayBloc, VideoPlayState>(
                      bloc: videoPlayBloc,
                      builder: (context, state) {
                        isAddedInRevision = state.isAddedInRevision;
                        if (state.isAddedInRevision == true) {
                          return ControllerWidgets.buildRemoveRevisionList(
                            context: context,
                            onTap: () {
                              widget.listener
                                  ?.revisionRemoveClick(isAddedInRevision);
                            },
                          );
                        } else {
                          return ControllerWidgets.buildAddRevisionList(
                            onTap: () {
                              widget.listener
                                  ?.revisionAddClick(isAddedInRevision);
                            },
                          );
                        }
                      },
                    ),
                  ],
                ),
                SizedBox(height: size.height * 0.01),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(width: size.width * 0.05),
                    ActionChip(
                      elevation: 0,
                      backgroundColor: (choosedSpeed == 0)
                          ? Colors.yellowAccent
                          : Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(50),
                        side: BorderSide(
                          color: (choosedSpeed == 0)
                              ? Colors.transparent
                              : Colors.grey,
                          width: 1.0,
                        ),
                      ),
                      label: Text(
                        "1.0x",
                        style: TextStyle(
                          fontSize: 12.sp,
                        ),
                      ),
                      onPressed: () {
                        setState(() {
                          choosedSpeed = 0;
                        });
                        widget.controller?.setPlaybackSpeed(1.0);
                        _resetHideControlsTimer();
                      },
                    ),
                    SizedBox(width: size.width * 0.05),
                    ActionChip(
                      elevation: 0,
                      backgroundColor:
                          (choosedSpeed == 1) ? Colors.yellowAccent : null,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(50),
                      ),
                      label: Text(
                        "1.5x",
                        style: TextStyle(
                          fontSize: 12.sp,
                        ),
                      ),
                      onPressed: () {
                        setState(() {
                          choosedSpeed = 1;
                        });
                        widget.controller?.setPlaybackSpeed(1.5);
                        _resetHideControlsTimer();
                      },
                    ),
                    SizedBox(width: size.width * 0.05),
                    ActionChip(
                      elevation: 0,
                      backgroundColor:
                          (choosedSpeed == 2) ? Colors.yellowAccent : null,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(50),
                      ),
                      label: Text(
                        "2.0x",
                        style: TextStyle(
                          fontSize: 12.sp,
                        ),
                      ),
                      onPressed: () {
                        setState(() {
                          choosedSpeed = 2;
                        });
                        widget.controller?.setPlaybackSpeed(2.0);
                        _resetHideControlsTimer();
                      },
                    ),
                  ],
                ),
                if (widget.isFullScreen) SizedBox(height: size.height * 0.2),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "${widget.videoPlayingTime}/${widget.videoDuration}",
                      style: TextStyle(color: Colors.yellow, fontSize: 15.sp),
                    ),
                    SizedBox(
                      width: size.width * 0.6,
                      child: Slider(
                        label: widget.controller?.playbackInfo?.position
                            .toString(),
                        activeColor: Colors.yellow,
                        max: (widget.controller?.videoInfo?.duration ?? 0)
                            .toDouble(),
                        value: (widget.controller?.playbackInfo?.position ?? 0)
                            .toDouble(),
                        onChanged: widget.onSeek,
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                          (widget.isFullScreen == false)
                              ? Icons.fullscreen
                              : Icons.fullscreen_exit,
                          color: Colors.yellow),
                      onPressed: toggleFullScreen,
                    ),
                  ],
                ),
                if (widget.isFullScreen) SizedBox(height: size.height * 0.02),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void toggleFullScreen() {
    final currentPosition =
        widget.controller?.playbackInfo?.position ?? 0; // Get current time

    widget.onTapFullScreen?.call();

    setState(() {
      isFullScreen = !isFullScreen;
    });

    if (!isFullScreen) {
      widget.controller?.seekTo(currentPosition);
    }

    _resetHideControlsTimer(); // Reset the timer on fullscreen toggle
  }

  Widget addRevisonButton() {
    return GestureDetector(
      onTap: () => widget.listener?.revisionAddClick(isAddedInRevision),
      child: SizedBox(
        width: 20.w,
        child: Column(
          children: [
            const Text(
              "ż",
              style: TextStyle(
                  fontFamily: "Robo", color: Colors.yellowAccent, fontSize: 20),
            ),
            Text(
              "Add to Revision List",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.yellow,
                fontSize: 12.sp,
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget removeRevisonButton() {
    return GestureDetector(
      onTap: () => widget.listener?.revisionRemoveClick(isAddedInRevision),
      child: SizedBox(
        width: 20.w,
        child: Column(
          children: [
            const Text(
              "ƌ",
              style: TextStyle(
                  fontFamily: "Robo", color: Colors.yellowAccent, fontSize: 20),
            ),
            Text(
              "Remove from Revision List",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.yellow,
                fontSize: 12.sp,
              ),
            )
          ],
        ),
      ),
    );
  }
}
