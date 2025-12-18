import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/services.dart';

import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/utils/base64_util.dart';

class ProfilePic extends StatelessWidget {
  final String url;

  const ProfilePic({
    super.key,
    required this.url,
  });

  Future<Uint8List?> _getProfilePicBytes(String url) async {
    try {
      return await _decodeToBase64(url);
    } catch (e) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List?>(
      future: _getProfilePicBytes(url),
      builder: (BuildContext context, AsyncSnapshot<Uint8List?> snapshot) {
        // AppLogger.debug(tag: "mgmg.real", message: snapshot.data);
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const CircleAvatar(
            radius: 50,
            backgroundImage: AssetImage("assets/images/book_placeholder.png"),
          );
        } else if (snapshot.hasError) {
          return const CircleAvatar(
            radius: 50,
            backgroundImage: AssetImage("assets/images/book_placeholder.png"),
          );
        } else if (snapshot.hasData && snapshot.data != null) {
          return CircleAvatar(
            radius: 50,
            backgroundImage: MemoryImage(snapshot.data!),
          );
        } else {
          return const CircleAvatar(
            radius: 50,
            backgroundImage: AssetImage("assets/images/book_placeholder.png"),
          );
        }
      },
    );
  }

  Future<Uint8List?> _decodeToBase64(String url) async {
    try {
      final decodedAry = await Base64Utils.decodeBase64Image(url);
      return decodedAry;
    } catch (e) {
      return null;
    }
  }
}
