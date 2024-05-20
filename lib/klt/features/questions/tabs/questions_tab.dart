import 'package:robomate/helpers/app_common.dart';

class QuestionsTab extends StatefulWidget {
  final String title;
  final int currentIndex;
  final bool isSelected;
  final Color selectedColor, unSelectedColor;

  const QuestionsTab(
      {Key? key,
      required this.title,
      required this.currentIndex,
      required this.isSelected,
      required this.selectedColor,
      required this.unSelectedColor})
      : super(key: key);

  @override
  State<QuestionsTab> createState() => _QuestionsTabState();
}

class _QuestionsTabState extends State<QuestionsTab> {
  @override
  Widget build(BuildContext context) {
    String indicator = "${widget.currentIndex+1}";
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.isSelected ? widget.selectedColor : widget.unSelectedColor,
          ),
          padding: const EdgeInsets.all(12.0),
          child: Center(
            child:  Text(
              indicator,
              style: PoppinsTextStyle.medium(color: widget.selectedColor).size16(),
            ),
          ),
        ),
      ],
    );
  }
}
