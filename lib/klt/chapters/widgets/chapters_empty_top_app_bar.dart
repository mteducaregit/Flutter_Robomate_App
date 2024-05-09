import 'package:robomate/helpers/app_common.dart';

class KChaptersEmptyTopAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  final String title;
  final String subTitle;
  final String color;

  const KChaptersEmptyTopAppBar({
    super.key,
    required this.title,
    required this.subTitle,
    required this.color,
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
        onPressed: () {
          Navigator.pop(context);
        },
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: InkWell(
            onTap: () {},
            child: const Text("S",
                style: TextStyle(
                    fontFamily: 'Robo', fontSize: 25, color: Colors.white)),
          ),
        )
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
