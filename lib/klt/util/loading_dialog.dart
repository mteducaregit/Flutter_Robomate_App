import 'package:flutter/material.dart';

import 'package:mtcomman/theme/themes.dart';

class KTLoadingDialog extends StatelessWidget {
  final String title;

  const KTLoadingDialog({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(title,
          style: const PoppinsTextStyle.medium().size14().copyWith(
                color: Colors.black,
              )),
      content: const Wrap(
        children: [Center(child: CircularProgressIndicator())],
      ),
    );
  }
}
