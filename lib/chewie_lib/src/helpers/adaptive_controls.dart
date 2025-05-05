import 'package:flutter/material.dart';

import 'package:mtcomman/models/VNoteModel.dart';
import '../../../utils/listener/video_click_listener.dart';
import '../cupertino/cupertino_controls.dart';
import '../material/material_controls.dart';
import '../material/material_desktop_controls.dart';

class AdaptiveControls extends StatelessWidget {
  AdaptiveControls({Key? key, required this.listener,
  }) : super(key: key);

  VideoClickListener listener;

  @override
  Widget build(BuildContext context) {
    switch (Theme.of(context).platform) {
      case TargetPlatform.android:
      case TargetPlatform.fuchsia:
        return MaterialControls(listener: listener);

      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
        return MaterialDesktopControls(listener: listener);

      case TargetPlatform.iOS:
        return CupertinoControls(
            backgroundColor: Color.fromRGBO(41, 41, 41, 0.7),
            iconColor: Color.fromARGB(255, 200, 200, 200),
            listener: listener,
        );
      default:
        return MaterialControls(listener: listener);
    }
  }
}
