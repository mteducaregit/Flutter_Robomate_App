import 'package:mtcomman/helpers/app_common.dart';

class RoboListTile extends StatelessWidget {
  final Icon? leadingIcon;
  final Text title;
  final VoidCallback? onTap;

  const RoboListTile({
    this.leadingIcon,
    required this.title,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return onTap != null
        ? GestureDetector(
            onTap: () {
              onTap!();
            },
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 10.0, horizontal: 16.0),
              child: Row(
                children: [
                  leadingIcon != null ? leadingIcon! : SizedBox(width: 0),
                  SizedBox(width: 16.0),
                  title
                ],
              ),
            ),
          )
        : Container(
            padding: EdgeInsets.symmetric(vertical: 10.0, horizontal: 16.0),
            child: Row(
              children: [
                leadingIcon != null ? leadingIcon! : SizedBox(width: 0),
                SizedBox(width: 16.0),
                title
              ],
            ),
          );
  }
}
