import 'package:flutter/material.dart';
import 'package:robomate/klt/chapters/widgets/chapters_empty_top_app_bar.dart';

class KChaptersEmptyScreen extends StatelessWidget {
  final String title;
  final String subTitle;
  final String color;
  final VoidCallback onSyncClick;
  final VoidCallback onBackClick;

  const KChaptersEmptyScreen({
    super.key,
    required this.title,
    required this.subTitle,
    required this.color,
    required this.onSyncClick,
    required this.onBackClick,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: KChaptersEmptyTopAppBar(
          title: title,
          subTitle: subTitle,
          color: color,
          onSyncClick: onSyncClick,
          onBackClick: onBackClick,
        ),
        body: const SizedBox(
          width: double.maxFinite,
          height: double.maxFinite,
          child: Center(
            child: Text("No Test Available"),
          ),
        ));
  }
}
