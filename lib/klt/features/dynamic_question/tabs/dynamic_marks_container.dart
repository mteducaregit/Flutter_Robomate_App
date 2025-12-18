import 'package:mtcomman/helpers/app_common.dart';

class DynamicMarksContainer extends StatefulWidget {
  final  bool isDrawerOpen ;
   DynamicMarksContainer({
     super.key, required this.isDrawerOpen});

  @override
  State<DynamicMarksContainer> createState() => _DynamicMarksContainerState();
}

class _DynamicMarksContainerState extends State<DynamicMarksContainer> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0, end: 90).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    if(widget.isDrawerOpen){
      _controller.reverse();

    }else{
      _controller.forward();

    }
    return  AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
        return Transform.rotate(
          angle: _animation.value * (3.141592653589793 / 180),
          child: Container(
            width: 30,
            padding: const EdgeInsets.only(bottom: 10),
            margin: const EdgeInsets.only(right: 10,top: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Top Row with tv_notvisit and tv_ans
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "ö", // tv_notvisit
                      style: TextStyle(
                        color:HexColor.fromHex("#63B246"),
                        fontFamily: "Robo",
                        fontSize: 10,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(width: 1),
                    Text(
                      "Ā", // tv_ans
                      style: TextStyle(
                        color:HexColor.fromHex("#C42B27"),
                        fontFamily: "Robo",

                        fontSize: 10,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
                SizedBox(width: 1),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Ď", // tv_unans
                      style: TextStyle(
                        color:HexColor.fromHex("#C1C1C1"),
                        fontFamily: "Robo",

                        fontSize: 10,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(width: 1),
                    Text(
                      "Ã", // tv_review
                      style: TextStyle(
                        color:HexColor.fromHex("#FF8F00"),
                        fontFamily: "Robo",

                        fontSize: 10,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      }
    );
  }
}
