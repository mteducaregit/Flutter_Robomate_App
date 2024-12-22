// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:native_video_player/native_video_player.dart';

class VideoPlayerListenerManager {
  final NativeVideoPlayerController controller;
  final BuildContext context;
  final VoidCallback onLoaderComplete;
  final Function(int) onVideoDurationUpdate;
  final Function(int) onPlaybackPositionUpdate;
  final Function(bool) onPlaybackEndUpdate;
  final Function(bool) onPlayPauseUpdate;

  bool isPlaying = false;

  VideoPlayerListenerManager({
    required this.controller,
    required this.context,
    required this.onLoaderComplete,
    required this.onVideoDurationUpdate,
    required this.onPlaybackPositionUpdate,
    required this.onPlaybackEndUpdate,
    required this.onPlayPauseUpdate,
    this.isPlaying = false,
  }) {
    _initializeListeners();
  }

  void _initializeListeners() {
    controller.onPlaybackStatusChanged.addListener(_onPlaybackStatusChanged);
    controller.onPlaybackPositionChanged
        .addListener(_onPlaybackPositionChanged);
    controller.onPlaybackSpeedChanged.addListener(_onPlaybackSpeedChanged);
    controller.onVolumeChanged.addListener(_onPlaybackVolumeChanged);
    controller.onPlaybackReady.addListener(_onPlaybackReady);
    controller.onPlaybackEnded.addListener(_onPlaybackEnded);
    controller.onError.addListener(_onError);
  }

  void removeListeners() {
    controller.stop();
    controller.onPlaybackStatusChanged.removeListener(_onPlaybackStatusChanged);
    controller.onPlaybackPositionChanged
        .removeListener(_onPlaybackPositionChanged);
    controller.onPlaybackSpeedChanged.removeListener(_onPlaybackSpeedChanged);
    controller.onVolumeChanged.removeListener(_onPlaybackVolumeChanged);
    controller.onPlaybackReady.removeListener(_onPlaybackReady);
    controller.onPlaybackEnded.removeListener(_onPlaybackEnded);
    controller.onError.removeListener(_onError);
  }

  void _onPlaybackStatusChanged() {}

  void _onPlaybackPositionChanged() {
    int currentPosition = controller.playbackInfo?.position ?? 0;
    onPlaybackPositionUpdate(currentPosition);
  }

  void _onPlaybackSpeedChanged() {}

  void _onPlaybackVolumeChanged() {}

  void _onPlaybackReady() {
    int duration = controller.videoInfo?.duration ?? 0;
    onLoaderComplete();
    onVideoDurationUpdate(duration);
  }

  void _onError() {
    final error = controller.playbackInfo?.error;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('An error occurred: $error')),
    );
  }

  void _onPlaybackEnded() {
    onPlaybackEndUpdate(false); // Notify that playback has ended
  }

  Future<void> togglePlayPause() async {
    final isCurrentlyPlaying = await controller.isPlaying();
    log('isCurrentlyPlaying: $isCurrentlyPlaying');
    if (isCurrentlyPlaying) {
      await controller.pause();
      onPlayPauseUpdate(false); // Notify that playback has paused
    } else {
      await controller.play();
      onPlayPauseUpdate(true); // Notify that playback has resumed
    }
  }
}
