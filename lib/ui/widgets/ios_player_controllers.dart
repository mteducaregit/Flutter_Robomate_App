



import 'package:native_video_player/native_video_player.dart';
import 'package:robomate/helpers/app_common.dart';

class PlayerControlWidgets extends StatefulWidget {
  final NativeVideoPlayerController? controller;
  final bool isPlaying;
  final bool showControls;
  final void Function(double)? onSeek;
  final void Function()? onPlayTap;
  final void Function()? onTapFullScreen;
  final String videoDuration;
  final String? videoPlayingTime;

  const PlayerControlWidgets({
    super.key,
    required this.controller,
    required this.isPlaying,
    required this.showControls,
    required this.onSeek,
    required this.videoDuration,
    required this.videoPlayingTime,
    required this.onPlayTap,
    required this.onTapFullScreen,
  });

  @override
  State<PlayerControlWidgets> createState() => _PlayerControlWidgetsState();
}

class _PlayerControlWidgetsState extends State<PlayerControlWidgets> {
  int choosedSpeed = 0;

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Container(
        color: (!widget.isPlaying) ? Colors.black.withOpacity(0.5) : null,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (widget.showControls) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: widget.onPlayTap,
                    child: Icon(
                      (!widget.isPlaying) ? Icons.play_arrow : Icons.pause,
                      size: 23.sp,
                      color: Colors.yellow,
                    ),
                  ),
                  SizedBox(width: size.width * 0.05),
                  GestureDetector(
                    child: SizedBox(
                      width: 20.w,
                      child: Column(
                        children: [
                          Icon(
                            Icons.note_add_outlined,
                            size: 20.sp,
                            color: Colors.yellow,
                          ),
                          Text(
                            "Add Note",
                            style: TextStyle(
                              color: Colors.yellow,
                              fontSize: 12.sp,
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                  SizedBox(width: size.width * 0.05),
                  GestureDetector(
                    child: SizedBox(
                      width: 20.w,
                      child: Column(
                        children: [
                          Icon(
                            Icons.edit_note_rounded,
                            size: 23.sp,
                            color: Colors.yellow,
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
                    backgroundColor: (choosedSpeed == 0) ? Colors.yellow : null,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(50),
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
                    },
                  ),
                  SizedBox(width: size.width * 0.05),
                  ActionChip(
                    elevation: 0,
                    backgroundColor: (choosedSpeed == 1) ? Colors.yellow : null,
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
                    },
                  ),
                  SizedBox(width: size.width * 0.05),
                  ActionChip(
                    elevation: 0,
                    backgroundColor: (choosedSpeed == 2) ? Colors.yellow : null,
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
                    },
                  ),
                ],
              ),
            ],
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
                    label: widget.controller?.playbackInfo?.position.toString(),
                    activeColor: Colors.yellow,
                    max: (widget.controller?.videoInfo?.duration ?? 0)
                        .toDouble(),
                    value: (widget.controller?.playbackInfo?.position ?? 0)
                        .toDouble(),
                    onChanged: widget.onSeek,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.fullscreen, color: Colors.yellow),
                  onPressed: widget.onTapFullScreen,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}