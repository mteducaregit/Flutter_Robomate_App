
import 'package:flutter/material.dart';

import 'package:mtcomman/theme/themes.dart';
import 'package:mtcomman/utils/extensions.dart';

class WelcomeTopAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String color;

  const WelcomeTopAppBar({super.key, required this.color});

  @override
  Widget build(BuildContext context) {
    Color background =
        color.isNotEmpty ? HexColor.fromHex(color) : Colors.redAccent;
    return AppBar(
      elevation: 0,
      backgroundColor: background,
      flexibleSpace: Image.asset(
        "assets/images/subject_bg.png",
        fit: BoxFit.cover,
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
        onPressed: () {
          Navigator.pop(context);
        },
      ),
      title: Text(
        "Select your Category",
        style: const PoppinsTextStyle.medium(color: Colors.white).size16(),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
