import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/services.dart';

import '../../helpers/app_common.dart';
import '../../utils/base64_util.dart';

class ProfilePic extends StatelessWidget {
  final String url;

  ProfilePic({required this.url});

  Future<Uint8List?> _getProfilePicBytes(String url) async {
    try {
      return await _decodeToBase64(url);
    } catch (e) {
      print("Error fetching image bytes: $e");
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List?>(
      future: _getProfilePicBytes(url),
      builder: (BuildContext context, AsyncSnapshot<Uint8List?> snapshot) {
        AppLogger.debug(tag: "mgmg.real", message: snapshot.data);
        if (snapshot.connectionState == ConnectionState.waiting) {
          return CircleAvatar(
            radius: 50,
            backgroundImage: AssetImage(
                'assets/placeholder.png'), // Placeholder while loading
          );
        } else if (snapshot.hasError) {
          return CircleAvatar(
            radius: 50,
            backgroundImage:
                AssetImage('assets/error.png'), // Error placeholder
          );
        } else if (snapshot.hasData && snapshot.data != null) {
          return CircleAvatar(
            radius: 50,
            backgroundImage: MemoryImage(snapshot.data!),
          );
        } else {
          return CircleAvatar(
            radius: 50,
            backgroundImage: CachedNetworkImageProvider(""),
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
