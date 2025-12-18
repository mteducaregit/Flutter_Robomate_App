import '../../helpers/app_common.dart';

class TestOptionRadio extends StatefulWidget {
  final String? text;
  final int index;
  final int? selectedButton;
  final Function press;

  const TestOptionRadio({
    super.key,
    required this.text,
    required this.index,
    required this.selectedButton,
    required this.press,
  });

  @override
  OptionRadioPage createState() => OptionRadioPage();
}

class OptionRadioPage extends State<TestOptionRadio> {
  // QuestionController controllerCopy =QuestionController();

  int id = 1;
  bool? _isButtonDisabled;

  @override
  void initState() {
    super.initState();
    _isButtonDisabled = false;
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        widget.press(widget.index);
      },
      child: Padding(
        padding: const EdgeInsets.only(left: 10, right: 18),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Theme(
                data: Theme.of(context).copyWith(
                    unselectedWidgetColor: Colors.grey,
                    disabledColor: Colors.blue),
                child: Column(children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          "${widget.text}",
                          style: PoppinsTextStyle.medium().size16(),
                          softWrap: true,
                        ),
                      ),
                      SizedBox(
                        height: 25,
                        child: Radio(
                            value: widget.index,
                            groupValue: widget.selectedButton,
                            onChanged: (index) {
                              widget.press(widget.index);
                            }),
                      ),
                    ],
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
