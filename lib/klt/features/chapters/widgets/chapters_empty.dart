import 'package:flutter/material.dart';
import 'package:robomate/helpers/app_common.dart';

import '../../../../ui/base/base_page.dart';
import 'chapters_empty_top_app_bar.dart';

class KChaptersEmptyScreen extends BasePage {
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
  State<KChaptersEmptyScreen> createState() => _KChaptersEmptyScreenState();
}

class _KChaptersEmptyScreenState extends BaseState<KChaptersEmptyScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar:  context.deviceType()==ScreenType.mobile ? KChaptersEmptyTopAppBar(
          title: widget.title,
          subTitle: widget.subTitle,
          color: widget.color,
          onSyncClick: widget.onSyncClick,
          onBackClick: widget.onBackClick,
        ) : null,
        body: const SizedBox(
          width: double.maxFinite,
          height: double.maxFinite,
          child: Center(
            child: Text("No Test Available"),
          ),
        ));
  }
}
