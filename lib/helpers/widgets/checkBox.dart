import 'package:flutter/gestures.dart';

import '../app_common.dart';

class LinkedLabelCheckbox extends StatelessWidget {
  const LinkedLabelCheckbox({
    super.key,
    required this.label,
    required this.padding,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final EdgeInsets padding;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        children: <Widget>[
          Expanded(
              child: Text(label,
                  style: PoppinsTextStyle.medium(color: Colors.blueAccent)
                      .size16())),
          SizedBox(
            height: 25,
            child: Checkbox(
              value: value,
              onChanged: (bool? newValue) {
                onChanged(newValue!);
              },
            ),
          ),
        ],
      ),
    );
  }
}
