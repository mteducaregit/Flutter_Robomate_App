import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class TextureVideoPlayer extends StatefulWidget {
  final String videoUrl;

  const TextureVideoPlayer({Key? key, required this.videoUrl}) : super(key: key);

  @override
  _TextureVideoPlayerState createState() => _TextureVideoPlayerState();
}

class _TextureVideoPlayerState extends State<TextureVideoPlayer> {
  static const MethodChannel _channel = MethodChannel('video_player_channel');
  int? _textureId;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    try {
      // Call the native method to create the video player
      final int? textureId = await _channel.invokeMethod<int>(
        'create',
        {'url': widget.videoUrl},
      );

      if (textureId != null) {
        setState(() {
          _textureId = textureId;
        });
      }
    } on PlatformException catch (e) {
      print('Error creating video player: ${e.message}');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_textureId == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return AspectRatio(
      aspectRatio: 16 / 9, // Adjust to match your video's aspect ratio
      child: Texture(textureId: _textureId!),
    );
  }

  @override
  void dispose() {
    super.dispose();
    _disposeVideo();
  }

  Future<void> _disposeVideo() async {
    if (_textureId != null) {
      await _channel.invokeMethod('dispose', {'textureId': _textureId});
    }
  }
}
