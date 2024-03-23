import 'package:chewie/src/animated_play_pause.dart';
import 'package:flutter/material.dart';

class CenterPlayButton extends StatelessWidget {
  const CenterPlayButton({
    Key? key,
    required this.backgroundColor,
    this.iconColor,
    required this.show,
    required this.isPlaying,
    required this.isFinished,
    this.onPressed,
  }) : super(key: key);

  final Color backgroundColor;
  final Color? iconColor;
  final bool show;
  final bool isPlaying;
  final bool isFinished;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.transparent,
      child: Center(
        child: UnconstrainedBox(
          child: AnimatedOpacity(
            opacity: show ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 300),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: backgroundColor,
                shape: BoxShape.circle,
              ),
              // Always set the iconSize on the IconButton, not on the Icon itself:
              // https://github.com/flutter/flutter/issues/52980
              child: Row(
             children:[
             IconButton(
                iconSize: 32,
                padding: const EdgeInsets.all(12.0),
                icon: isFinished
                    ? Icon(Icons.replay, color: iconColor)
                    : AnimatedPlayPause(
                        color: iconColor,
                        playing: isPlaying,
                      ),
                onPressed: onPressed,
              ),
               SizedBox(
                 width: 10,
               ),
               _buildAddNote(),
               SizedBox(
                 width: 10,
               ),
               _buildAddRevisionList(),
             ]
              )
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAddNote()
  {
    return  Center(
        child:
        GestureDetector(
          onTap: (){

          },
          child:Column(
            children: [
              Text("X",style: TextStyle(fontFamily: "Robo",color: Colors.yellowAccent,fontSize: 25),),
              Text("Add\nNote",style:TextStyle(color: Colors.yellowAccent))
            ],
          ) ,
        ));
  }

  Widget _buildAddRevisionList()
  {
    return  Center(
        child:
        GestureDetector(
          onTap: (){

          },
          child:Column(
            children: [
              Text("ż",style: TextStyle(fontFamily: "Robo",color: Colors.yellowAccent,fontSize: 25),),
              Text("Add to \nRevision List",style:TextStyle(color: Colors.yellowAccent))
            ],
          ) ,
        ));
  }
}
