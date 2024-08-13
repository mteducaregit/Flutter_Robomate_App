import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/services.dart';

import '../../helpers/app_common.dart';

class ProfilePic extends StatelessWidget {
  final String url;

  ProfilePic({required this.url});
  var platform = const MethodChannel("example.robomate/channel");

  Future<Uint8List?> _getProfilePicBytes(String url) async {
    try {
      return await callNativeEncryption(url);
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
        if (snapshot.connectionState == ConnectionState.waiting) {
          return CircleAvatar(
            radius: 50,
            backgroundImage: AssetImage('assets/placeholder.png'), // Placeholder while loading
          );
        } else if (snapshot.hasError) {
          return CircleAvatar(
            radius: 50,
            backgroundImage: AssetImage('assets/error.png'), // Error placeholder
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

  Future<Uint8List?> callNativeEncryption(String url) async {
    try {
      var arguments = {'response': url,};
      var v = await   platform.invokeMethod("nativeEncryption", arguments);
      return v as Uint8List?;
    } catch (e) {
      AppLogger.log("error in  callNativeEncryption : -->"+e.toString());
    }
    return null;
  }
}
