import 'package:flutter/cupertino.dart';
import 'package:robomate/helpers/app_common.dart';

class StructureTitleSection extends StatelessWidget {
  final String chapterName;
  final String size;
  final String duration;
  final String view;

  const StructureTitleSection(
      {super.key,
      required this.chapterName,
      required this.size,
      required this.duration,
      required this.view});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _info(),
        const Divider(
          thickness: 1,
          color: Colors.grey,
        )
      ],
    );
  }

  Widget _info() {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            chapterName,
            style: const PoppinsTextStyle.bold().size16(),
          ),
          Row(
            children: [
              Expanded(
                  child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Size:$size",
                    style: const PoppinsTextStyle.regular().size16(),
                  ),
                  Text(
                    "Duration:$duration",
                    style: const PoppinsTextStyle.regular().size16(),
                  ),
                  Text(
                    "View:$view",
                    style: const PoppinsTextStyle.regular().size16(),
                  ),
                ],
              )),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    IconButton(
                        onPressed: () {},
                        icon: const Icon(CupertinoIcons.arrow_down_circle)),
                    Text(
                      "Save\nOffline",
                      style: const PoppinsTextStyle.medium().size16(),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    IconButton(
                        onPressed: () {},
                        icon: const Icon(Icons.content_paste_sharp)),
                    Text(
                      "Rate\nVideo",
                      style: const PoppinsTextStyle.medium().size16(),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
