import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../../helpers/app_logger.dart';
import '../../helpers/app_message.dart';
import '../../models/VNoteModel.dart';
import '../../utils/listener/video_click_listener.dart';
import '../../utils/session_manager.dart';
import '../../utils/utils.dart';
import 'chewie_player.dart';
import 'chewie_progress_colors.dart';

class VideoProgressBar extends StatefulWidget {
  VideoProgressBar(
    this.controller, {
    ChewieProgressColors? colors,
    this.onDragEnd,
    this.onDragStart,
    this.onDragUpdate,
    Key? key,
    required this.barHeight,
    required this.handleHeight,
    required this.drawShadow,
        required    this.listener,
         required this.vNoteList
  })  : colors = colors ?? ChewieProgressColors(),
        super(key: key);

  final VideoPlayerController controller;
  final ChewieProgressColors colors;
  final Function()? onDragStart;
  final Function()? onDragEnd;
  final Function()? onDragUpdate;

  final double barHeight;
  final double handleHeight;
  final bool drawShadow;


  List<VNotesModel>?  vNoteList=[];

  VideoClickListener listener;

  @override
  // ignore: library_private_types_in_public_api
  _VideoProgressBarState createState() {
    return _VideoProgressBarState();
  }
}

class _VideoProgressBarState extends State<VideoProgressBar> {
  void listener() {
    if (!mounted) return;
    setState(() {});
  }

  bool _controllerWasPlaying = false;

  Offset? _latestDraggableOffset;

  VideoPlayerController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    controller.addListener(listener);
  }

  @override
  void deactivate() {
    controller.removeListener(listener);
    super.deactivate();
  }

  void _seekToRelativePosition(Offset globalPosition) {
    controller.seekTo(context.calcRelativePosition(
      controller.value.duration,
      globalPosition,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final ChewieController chewieController = ChewieController.of(context);
    final child = Center(
      child: StaticProgressBar(
          controller:controller,
        value: controller.value,
        colors: widget.colors,
        barHeight: widget.barHeight,
        handleHeight: widget.handleHeight,
        drawShadow: widget.drawShadow,
        latestDraggableOffset: _latestDraggableOffset,
          listener:widget.listener,
          vNoteList:widget.vNoteList??[]
      ),
    );

    return chewieController.draggableProgressBar
        ? GestureDetector(
            onHorizontalDragStart: (DragStartDetails details) {
              if (!controller.value.isInitialized) {
                return;
              }
              _controllerWasPlaying = controller.value.isPlaying;
              if (_controllerWasPlaying) {
                controller.pause();
              }

              widget.onDragStart?.call();
            },
            onHorizontalDragUpdate: (DragUpdateDetails details) {
              if (!controller.value.isInitialized) {
                return;
              }
              _latestDraggableOffset = details.globalPosition;
              listener();

              widget.onDragUpdate?.call();
            },
            onHorizontalDragEnd: (DragEndDetails details) {
              if (_controllerWasPlaying) {
                controller.play();
              }

              if (_latestDraggableOffset != null) {
                _seekToRelativePosition(_latestDraggableOffset!);
                _latestDraggableOffset = null;
              }

              widget.onDragEnd?.call();
            },
            onTapDown: (TapDownDetails details) {
              if (!controller.value.isInitialized) {
                return;
              }
              _seekToRelativePosition(details.globalPosition);
            },
            child: child,
          )
        : child;
  }
}

class StaticProgressBar extends StatelessWidget {
   StaticProgressBar(
 {
    Key? key,
   required this.controller,
    required this.value,
    required this.colors,
    required this.barHeight,
    required this.handleHeight,
    required this.drawShadow,
    this.latestDraggableOffset,
     required this.listener,
      required this.vNoteList
  }) : super(key: key);

  final Offset? latestDraggableOffset;
  final VideoPlayerValue value;
  final ChewieProgressColors colors;

  final double barHeight;
  final double handleHeight;
  final bool drawShadow;

   final VideoPlayerController controller;
  VideoClickListener listener;
List<VNotesModel> vNoteList=[];

  @override
  Widget build(BuildContext context) {
    return   LayoutBuilder(
        builder: (context, constraints) {
        return Stack(
          children: [
        Expanded(
              child: Container(
                height: MediaQuery.of(context).size.height,
                width: MediaQuery.of(context).size.width,
                color: Colors.transparent,
                child: CustomPaint(
                  painter: _ProgressBarPainter(
                    value: value,
                    draggableValue: latestDraggableOffset != null
                        ? context.calcRelativePosition(
                            value.duration,
                            latestDraggableOffset!,
                          )
                        : null,
                    colors: colors,
                    barHeight: barHeight,
                    handleHeight: handleHeight,
                    drawShadow: drawShadow,
                  ),
                ),
              ),
            ),

            ...vNoteList.map((vNote) {
            /*   final positionSeconds= (vNote.position! * value.duration.inMilliseconds );

              final position = (vNote.position??5000) /  value.duration.inMilliseconds;*/
              return Positioned(
                left: ((vNote.position??0.1 * 100) * constraints.maxWidth) -6,
                // position * constraints.maxWidth - 8,
                bottom: 0,
                child: InkWell(
                  onTap: () {
                    handleVNote(vNote);
                  },
                  child: Container(
                    width: 40,
                    height: 40,
                    child: Text(
                      "Ë",
                      style: TextStyle(
                        fontFamily: 'Robo',
                        color: Colors.yellowAccent,
                        fontSize: 20,
                      ),
                    ),
                  ),
                ),
              );
            }),

       /*     Positioned(
              left: (45 / value.duration.inSeconds) * constraints.maxWidth,
              // position * constraints.maxWidth - 8,
             bottom:3,
              child: InkWell(
                onTap: () {
                  // Handle tap

                },
                child: Container(
                  width: 40,
                  height: 40,
                  child: Text(
                    "Ë",
                    style: TextStyle(
                      fontFamily: 'Robo',
                      color: Colors.yellowAccent,
                      fontSize: 20,
                    ),
                  ),
                ),
              ),
            )*/
          ],
        );
      }
    );
  }

   handleVNote(VNotesModel vNote) async{
     controller.pause();
     listener!.addVNoteClick(vNote, vNoteList);
      }
}

class _ProgressBarPainter extends CustomPainter {
  _ProgressBarPainter({
    required this.value,
    required this.colors,
    required this.barHeight,
    required this.handleHeight,
    required this.drawShadow,
    required this.draggableValue,
  });

  VideoPlayerValue value;
  ChewieProgressColors colors;

  final double barHeight;
  final double handleHeight;
  final bool drawShadow;

  /// The value of the draggable progress bar.
  /// If null, the progress bar is not being dragged.
  final Duration? draggableValue;

  @override
  bool shouldRepaint(CustomPainter painter) {
    return true;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final baseOffset = size.height / 2 - barHeight / 2;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromPoints(
          Offset(0.0, baseOffset),
          Offset(size.width, baseOffset + barHeight),
        ),
        const Radius.circular(4.0),
      ),
      colors.backgroundPaint,
    );
    if (!value.isInitialized) {
      return;
    }
    final double playedPartPercent = (draggableValue != null
            ? draggableValue!.inMilliseconds
            : value.position.inMilliseconds) /
        value.duration.inMilliseconds;
    final double playedPart =
        playedPartPercent > 1 ? size.width : playedPartPercent * size.width;
    for (final DurationRange range in value.buffered) {
      final double start = range.startFraction(value.duration) * size.width;
      final double end = range.endFraction(value.duration) * size.width;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromPoints(
            Offset(start, baseOffset),
            Offset(end, baseOffset + barHeight),
          ),
          const Radius.circular(4.0),
        ),
        colors.bufferedPaint,
      );
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromPoints(
          Offset(0.0, baseOffset),
          Offset(playedPart, baseOffset + barHeight),
        ),
        const Radius.circular(4.0),
      ),
      colors.playedPaint,
    );

    if (drawShadow) {
      final Path shadowPath = Path()
        ..addOval(
          Rect.fromCircle(
            center: Offset(playedPart, baseOffset + barHeight / 2),
            radius: handleHeight,
          ),
        );

      canvas.drawShadow(shadowPath, Colors.black, 0.2, false);
    }

    canvas.drawCircle(
      Offset(playedPart, baseOffset + barHeight / 2),
      handleHeight,
      colors.handlePaint,
    );
  }
}

extension RelativePositionExtensions on BuildContext {
  Duration calcRelativePosition(
    Duration videoDuration,
    Offset globalPosition,
  ) {
    final box = findRenderObject()! as RenderBox;
    final Offset tapPos = box.globalToLocal(globalPosition);
    final double relative = (tapPos.dx / box.size.width).clamp(0, 1);
    final Duration position = videoDuration * relative;
    return position;
  }
}
