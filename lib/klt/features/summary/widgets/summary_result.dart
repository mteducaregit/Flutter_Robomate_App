import 'package:flutter/material.dart';

import '../../../../theme/themes.dart';

class SummaryResultSection extends StatelessWidget {
  const SummaryResultSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _item(icon: '', name: 'Questions', value: '1')),
              Expanded(child: _item(icon: '', name: 'Attempts', value: '1')),
            ],
          ),
          Row(
            children: [
              Expanded(
                  child: _item(icon: '', name: 'Right Answer', value: '1')),
              Expanded(
                  child: _item(icon: '', name: 'Wrong Answer', value: '1')),
            ],
          ),
          Row(
            children: [
              Expanded(child: _item(icon: '', name: 'Skipped', value: '1')),
              Expanded(child: _item(icon: '', name: 'Time Spent', value: '1')),
            ],
          )
        ],
      ),
    );
  }

  Widget _item(
      {required String icon, required String name, required String value}) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(Icons.add),
          const SizedBox(width: 20),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value,
                  style: const PoppinsTextStyle.medium().size18().colorBlack()),
              Text(name,
                  style:
                      const PoppinsTextStyle.light().size14().colorBlack()),
            ],
          )
        ],
      ),
    );
  }
}
