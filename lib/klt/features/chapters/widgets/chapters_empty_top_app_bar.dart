import 'package:mtcomman/helpers/app_common.dart';

class KChaptersEmptyTopAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  final String title;
  final String subTitle;
  final String color;
  final VoidCallback onSyncClick;
  final VoidCallback onBackClick;

  const KChaptersEmptyTopAppBar({
    super.key,
    required this.title,
    required this.subTitle,
    required this.color, required this.onSyncClick, required this.onBackClick,
  });

  @override
  Widget build(BuildContext context) {
    Color background = HexColor.fromHex(color);

    return AppBar(
      shadowColor: background,
      elevation: 0,
      backgroundColor: background,
      title: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const PoppinsTextStyle.medium(color: Colors.white).size16(),
          ),
          Text(
            subTitle,
            style: const PoppinsTextStyle.medium(color: Colors.white).size20(),
          ),
        ],
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
        onPressed: onBackClick,
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onSyncClick,
            child: const Padding(
              padding: EdgeInsets.all(8.0),
              child: Text("S",
                  style: TextStyle(
                      fontFamily: 'Robo', fontSize: 25, color: Colors.white)),
            ),
          ),
        )
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
