import 'package:flutter/material.dart';

class KTLoadingDialog extends StatelessWidget {
  final String title;

  const KTLoadingDialog({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(title),
      content: const Wrap(
        children: [Center(child: CircularProgressIndicator())],
      ),
    );
  }
}
