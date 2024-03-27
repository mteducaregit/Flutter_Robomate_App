import 'package:flutter/material.dart';
import 'package:robomate/bloc/subject_details/video_play_bloc.dart';
import 'package:robomate/helpers/app_message.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../utils/listener/video_click_listener.dart';
import 'animated_play_pause.dart';

class CenterPlayButton extends StatefulWidget {
  CenterPlayButton({
    Key? key,
    required this.backgroundColor,
    this.iconColor,
    required this.show,
    required this.isPlaying,
    required this.isFinished,
    required this.listener,
    this.onPressed,
  }) : super(key: key);

  final Color backgroundColor;
  final Color? iconColor;
  final bool show;
  final bool isPlaying;
  final bool isFinished;
  final VoidCallback? onPressed;
  final VideoClickListener? listener;
  @override
  State<CenterPlayButton> createState() => _CenterPlayButtonState();
}

class _CenterPlayButtonState extends State<CenterPlayButton> {
  late VideoPlayBloc videoBloc;
  var isAddedInRevision;
  @override
  void initState() {
    videoBloc = context.read<VideoPlayBloc>();
    videoBloc.searchVideoInRevisionList();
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
                      child: Row(children: [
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
                        SizedBox(
                          width: 10,
                        ),
                        _buildAddNote(),
                        SizedBox(
                          width: 10,
                        ),
                        state.isAddedInRevision == true
                            ? _buildRemoveRevisionList(context)
                            : _buildAddRevisionList(context),
                      ])),
                ),
              ),
            ),
          );
        });
  }

  Widget _buildAddNote() {
    return Center(
        child: GestureDetector(
      onTap: () {},
      child: Column(
        children: [
          Text(
            "X",
            style: TextStyle(
                fontFamily: "Robo", color: Colors.yellowAccent, fontSize: 25),
          ),
          Text("Add\nNote", style: TextStyle(color: Colors.yellowAccent))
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
                fontFamily: "Robo", color: Colors.yellowAccent, fontSize: 25),
          ),
          Text("Add to \nRevision List",
              style: TextStyle(color: Colors.yellowAccent))
        ],
      ),
    ));
  }

  Widget _buildRemoveRevisionList(BuildContext context) {
    return Center(
        child: GestureDetector(
      onTap: () {
        widget.listener?.revisionRemoveClick(isAddedInRevision);

        // AppMessage.showAddRevisionListDialog(context);
      },
      child: Column(
        children: [
          Text(
            "ƌ",
            style: TextStyle(
                fontFamily: "Robo", color: Colors.yellowAccent, fontSize: 25),
          ),
          Text("Remove from\nRevision List",
              style: TextStyle(color: Colors.yellowAccent))
        ],
      ),
    ));
  }

  showRemoveAlert() {
    AppMessage.showAlertDialog(
      context,
      title: "Remove",
      content: 'Are you sure you want to  remove this from the Revision List?',
      positiveButtonText: 'YES',
      negativeButtonText: "NO",
      onPositivePressed: handleRemoveItem,
    );
  }

  handleRemoveItem() async {
    /*  await videoBloc
        .deleteRevisionListItem(widget.revisionItem?.productContentCode ?? "");*/
  }
}
