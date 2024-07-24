package io.flutter.plugins.videoplayer;

import static androidx.media3.exoplayer.util.SntpClient.isInitialized;

import android.content.Context;
import android.net.Uri;
import android.os.Handler;
import android.os.Looper;
import android.text.TextUtils;
import android.util.Log;
import android.view.Surface;

import androidx.annotation.NonNull;
import androidx.annotation.OptIn;
import androidx.annotation.VisibleForTesting;

import io.flutter.plugin.common.EventChannel;
import io.flutter.view.TextureRegistry;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Objects;

import androidx.media3.common.C;
import androidx.media3.common.Format;
import androidx.media3.common.MediaItem;
import androidx.media3.common.MimeTypes;
import androidx.media3.common.PlaybackException;
import androidx.media3.common.PlaybackParameters;
import androidx.media3.common.Player;
import androidx.media3.common.util.UnstableApi;
import androidx.media3.common.util.Util;
import androidx.media3.datasource.DataSource;
import androidx.media3.datasource.DefaultDataSource;
import androidx.media3.datasource.DefaultHttpDataSource;
import androidx.media3.exoplayer.DefaultLoadControl;
import androidx.media3.exoplayer.DefaultRenderersFactory;
import androidx.media3.exoplayer.ExoPlayer;
import androidx.media3.exoplayer.LoadControl;
import androidx.media3.exoplayer.hls.HlsMediaSource;
import androidx.media3.exoplayer.source.MediaSource;
import androidx.media3.exoplayer.source.MergingMediaSource;
import androidx.media3.exoplayer.source.ProgressiveMediaSource;
import androidx.media3.exoplayer.source.SingleSampleMediaSource;
import androidx.media3.exoplayer.trackselection.DefaultTrackSelector;
import androidx.media3.exoplayer.upstream.DefaultBandwidthMeter;

final class VideoPlayer {

  private ExoPlayer exoPlayer;
  private Surface surface;
  private final TextureRegistry.SurfaceTextureEntry textureEntry;
  private QueuingEventSink eventSink;
  private final EventChannel eventChannel;
  private final VideoPlayerOptions options;
  private DataSource.Factory mediaDataSourceFactory;
  private Uri uris;
  private Handler mainHandler;
  private String mSubTitleUrl;
  private int resumeWindow = C.INDEX_UNSET;
  private long resumePosition = C.TIME_UNSET;
  private boolean isInitialized;
  @OptIn(markerClass = UnstableApi.class)
  VideoPlayer(
          Context context,
          EventChannel eventChannel,
          TextureRegistry.SurfaceTextureEntry textureEntry,
          String dataSource,
          @NonNull Map<String, String> httpHeaders,
          VideoPlayerOptions options,
          boolean isHasToken,
          String authUrl) {
    this.eventChannel = eventChannel;
    this.textureEntry = textureEntry;
    this.options = options;

    mainHandler = new Handler(Objects.requireNonNull(Looper.myLooper()));

    DefaultBandwidthMeter.Builder bandwidthMeterBuilder = new DefaultBandwidthMeter.Builder(context);
    DefaultBandwidthMeter bandwidthMeter = bandwidthMeterBuilder.build();

    Uri videoUrl = Uri.parse(dataSource);

    DataSource.Factory mediaDataSourceFactory = buildDataSourceFactory(context, true, bandwidthMeter);

    initializePlayer(context, videoUrl, authUrl, isHasToken, mediaDataSourceFactory, bandwidthMeter,true);
  }

  DefaultHttpDataSource.Factory buildHttpDataSourceFactory(DefaultBandwidthMeter bandwidthMeter) {
    return new DefaultHttpDataSource.Factory();
  }

  @OptIn(markerClass = UnstableApi.class)
  public DataSource.Factory buildDataSourceFactory(Context context, boolean cache, DefaultBandwidthMeter bandwidthMeter) {
    DefaultHttpDataSource.Factory httpDataSourceFactory = buildHttpDataSourceFactory(bandwidthMeter);
    DataSource.Factory baseDataSourceFactory = new DefaultHttpDataSource.Factory()
            .setAllowCrossProtocolRedirects(true);

    return new DefaultDataSource.Factory(context, baseDataSourceFactory);
  }

  @OptIn(markerClass = UnstableApi.class)
  public void initializePlayer(Context context, Uri videoUrl, String authorizationKey, boolean isVideoEncrypted,
                               DataSource.Factory mediaDataSourceFactory, DefaultBandwidthMeter meter ,boolean isAutoStart) {

    this.mediaDataSourceFactory = mediaDataSourceFactory;

    DefaultTrackSelector trackSelector = new DefaultTrackSelector(context);
    LoadControl loadControl = new DefaultLoadControl();

    ExoPlayer player = new ExoPlayer.Builder(context)
            .setRenderersFactory(new DefaultRenderersFactory(context))
            .setTrackSelector(trackSelector)
            .setLoadControl(loadControl)
            .build();

    Player.Listener playerListener = new PlayerListener();
    player.addListener(playerListener);
    player.setPlayWhenReady(isAutoStart);

    MediaSource mediaSource = buildMediaSource(videoUrl, "");
    MediaItem.fromAuthKeyUrl(authorizationKey);
    setUpVideoPlayer(player, new QueuingEventSink(), mediaSource);
    player.setMediaSource(mediaSource);
    player.prepare();

    if (isAutoStart) {
      player.play();
    }
  }

  @OptIn(markerClass = UnstableApi.class)
  public MediaSource buildMediaSource(Uri uri, String overrideExtension) {
    int type;
    if (TextUtils.isEmpty(overrideExtension)) {
      type = Util.inferContentType(uri);
    } else {
      type = Util.inferContentTypeForExtension("." + overrideExtension);
    }

    switch (type) {
      case C.CONTENT_TYPE_HLS:
        if (TextUtils.isEmpty(mSubTitleUrl)) {
          return new HlsMediaSource.Factory(mediaDataSourceFactory)
                  .createMediaSource(MediaItem.fromUri(uri));
        } else {
          MediaSource videoSource = new HlsMediaSource.Factory(mediaDataSourceFactory)
                  .createMediaSource(MediaItem.fromUri(uri));

          Format subtitleFormat = new Format.Builder()
                  .setSampleMimeType(MimeTypes.APPLICATION_TTML)
                  .build();

          MediaItem.SubtitleConfiguration subtitleConfiguration =
                  new MediaItem.SubtitleConfiguration.Builder(Uri.parse(mSubTitleUrl))
                          .setMimeType(MimeTypes.APPLICATION_TTML)
                          .build();

          long durationUs = C.TIME_UNSET;

          MediaSource subtitleSource = new SingleSampleMediaSource.Factory(mediaDataSourceFactory)
                  .createMediaSource(subtitleConfiguration, durationUs);

          return new MergingMediaSource(videoSource, subtitleSource);
        }

      case C.CONTENT_TYPE_OTHER:
        return new ProgressiveMediaSource.Factory(mediaDataSourceFactory).createMediaSource(MediaItem.fromUri(uri));

      default:
        throw new IllegalStateException("Unsupported type: " + type);
    }
  }

  private void setUpVideoPlayer(ExoPlayer exoPlayer, QueuingEventSink eventSink, MediaSource mediaSource) {
    this.exoPlayer = exoPlayer;
    this.eventSink = eventSink;

    eventChannel.setStreamHandler(
            new EventChannel.StreamHandler() {
              @Override
              public void onListen(Object o, EventChannel.EventSink sink) {
                eventSink.setDelegate(sink);
              }

              @Override
              public void onCancel(Object o) {
                eventSink.setDelegate(null);
              }
            });

    surface = new Surface(textureEntry.surfaceTexture());
    exoPlayer.setVideoSurface(surface);

    exoPlayer.addListener(new PlayerListener());
  }

  void sendBufferingUpdate() {
    Map<String, Object> event = new HashMap<>();
    event.put("event", "bufferingUpdate");
    List<? extends Number> range = Arrays.asList(0, exoPlayer.getBufferedPosition());
    event.put("values", Collections.singletonList(range));
    eventSink.success(event);
  }

  void play() {
    exoPlayer.setPlayWhenReady(true);
  }

  void pause() {
    exoPlayer.setPlayWhenReady(false);
  }

  void setLooping(boolean value) {
    exoPlayer.setRepeatMode(value ? Player.REPEAT_MODE_ALL : Player.REPEAT_MODE_OFF);
  }

  void setVolume(double value) {
    float bracketedValue = (float) Math.max(0.0, Math.min(1.0, value));
    exoPlayer.setVolume(bracketedValue);
  }

  void setPlaybackSpeed(double value) {
    final PlaybackParameters playbackParameters = new PlaybackParameters(((float) value));
    exoPlayer.setPlaybackParameters(playbackParameters);
  }

  void seekTo(int location) {
    exoPlayer.seekTo(location);
  }

  long getPosition() {
    return exoPlayer.getCurrentPosition();
  }

  @OptIn(markerClass = UnstableApi.class)
  @SuppressWarnings("SuspiciousNameCombination")
  @VisibleForTesting
  void sendInitialized() {
    if (isInitialized) {
      Map<String, Object> event = new HashMap<>();
      event.put("event", "initialized");
      event.put("duration", exoPlayer.getDuration());

      if (exoPlayer.getVideoFormat() != null) {
        Format videoFormat = exoPlayer.getVideoFormat();
        int width = videoFormat.width;
        int height = videoFormat.height;
        int rotationDegrees = videoFormat.rotationDegrees;
        if (rotationDegrees == 90 || rotationDegrees == 270) {
          width = exoPlayer.getVideoFormat().height;
          height = exoPlayer.getVideoFormat().width;
        }
        event.put("width", width);
        event.put("height", height);

        if (rotationDegrees == 180) {
          event.put("rotationCorrection", rotationDegrees);
        }
      }

      eventSink.success(event);
    }
  }

  void dispose() {
    if (isInitialized) {
      exoPlayer.stop();
    }
    textureEntry.release();
    eventChannel.setStreamHandler(null);
    if (surface != null) {
      surface.release();
    }
    if (exoPlayer != null) {
      exoPlayer.release();
    }
  }

  private class PlayerListener implements Player.Listener {
    private boolean isBuffering = false;

    public void setBuffering(boolean buffering) {
      if (isBuffering != buffering) {
        isBuffering = buffering;
        Map<String, Object> event = new HashMap<>();
        event.put("event", isBuffering ? "bufferingStart" : "bufferingEnd");
        eventSink.success(event);
      }
    }

    @Override
    public void onPlaybackStateChanged(@Player.State int playbackState) {
      if (playbackState == Player.STATE_BUFFERING) {
        setBuffering(true);
        sendBufferingUpdate();
      } else if (playbackState == Player.STATE_READY) {
        if (! VideoPlayer.this.isInitialized) {
          VideoPlayer.this.isInitialized = true;
          sendInitialized();
        }
      } else if (playbackState == Player.STATE_ENDED) {
        Map<String, Object> event = new HashMap<>();
        event.put("event", "completed");
        eventSink.success(event);
      }

      if (playbackState != Player.STATE_BUFFERING) {
        setBuffering(false);
      }
    }

    @OptIn(markerClass = UnstableApi.class)
    @Override
    public void onPlayerError(@NonNull PlaybackException error) {
      setBuffering(false);
      if (error.errorCode == PlaybackException.ERROR_CODE_VIDEO_FRAME_PROCESSING_FAILED) {
        exoPlayer.seekToDefaultPosition();
      /*  int type = Util.inferContentType(String.valueOf(uris));
        MediaSource mediaSource = buildMediaSource(uris, String.valueOf(type));
        exoPlayer.prepare(mediaSource);*/
      } else if (eventSink != null) {
        eventSink.error("VideoError", "Video player had error " + error, null);
      }
    }
  }
} 