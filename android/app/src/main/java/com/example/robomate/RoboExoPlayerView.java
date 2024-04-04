package com.example.robomate;


import static com.example.robomate.ExoPlayerInternal.MTConstants.VIDEOSPEED.DEFAULT;
import static com.example.robomate.ExoPlayerInternal.MTConstants.VIDEOSPEED.FAST;
import static com.example.robomate.ExoPlayerInternal.MTConstants.VIDEOSPEED.MEDIUM;

import android.animation.AnimatorSet;
import android.animation.ObjectAnimator;
import android.animation.ValueAnimator;
import android.app.Activity;
import android.content.Context;
import android.graphics.Color;
import android.media.PlaybackParams;
import android.net.Uri;
import android.os.Handler;
import android.text.TextUtils;
import android.util.AttributeSet;
import android.util.Log;
import android.view.Gravity;
import android.view.LayoutInflater;
import android.view.MotionEvent;
import android.view.View;
import android.view.ViewGroup;
import android.view.ViewTreeObserver;
import android.view.animation.Animation;
import android.view.animation.AnimationUtils;
import android.widget.Chronometer;
import android.widget.FrameLayout;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.ProgressBar;
import android.widget.RelativeLayout;
import android.widget.TextView;
import android.widget.Toast;

import com.bumptech.glide.Glide;
import com.example.robomate.ExoPlayerInternal.MTConstants;
import com.example.robomate.ExoPlayerInternal.RoboExoplayerListners;
import com.example.robomate.ExoPlayerInternal.TypfaceUIConstants;
import com.example.robomate.ExoPlayerInternal.Utility;
import com.example.robomate.ExoPlayerInternal.VNotesDialog;
import com.example.robomate.ExoPlayerInternal.VNotesVo;
import com.example.robomate.ExoPlayerInternal.exoplayer.EventLogger;
import com.google.android.exoplayer2.C;
import com.google.android.exoplayer2.DefaultLoadControl;
import com.google.android.exoplayer2.ExoPlaybackException;
import com.google.android.exoplayer2.ExoPlayer;
import com.google.android.exoplayer2.ExoPlayerFactory;
import com.google.android.exoplayer2.Format;
import com.google.android.exoplayer2.SimpleExoPlayer;
import com.google.android.exoplayer2.Timeline;
import com.google.android.exoplayer2.drm.DrmSessionManager;
import com.google.android.exoplayer2.drm.FrameworkMediaCrypto;
import com.google.android.exoplayer2.extractor.DefaultExtractorsFactory;
import com.google.android.exoplayer2.source.ConcatenatingMediaSource;
import com.google.android.exoplayer2.source.ExtractorMediaSource;
import com.google.android.exoplayer2.source.MediaSource;
import com.google.android.exoplayer2.source.MergingMediaSource;
import com.google.android.exoplayer2.source.SingleSampleMediaSource;
import com.google.android.exoplayer2.source.TrackGroupArray;
import com.google.android.exoplayer2.source.hls.HlsMediaSource;
import com.google.android.exoplayer2.trackselection.AdaptiveTrackSelection;
import com.google.android.exoplayer2.trackselection.DefaultTrackSelector;
import com.google.android.exoplayer2.trackselection.TrackSelection;
import com.google.android.exoplayer2.trackselection.TrackSelectionArray;
import com.google.android.exoplayer2.ui.SimpleExoPlayerView;
import com.google.android.exoplayer2.upstream.BandwidthMeter;
import com.google.android.exoplayer2.upstream.DataSource;
import com.google.android.exoplayer2.util.MimeTypes;
import com.google.android.exoplayer2.util.Util;




import java.util.ArrayList;
import java.util.Collections;
import java.util.Timer;
import java.util.TimerTask;




public class RoboExoPlayerView extends SimpleExoPlayerView implements View.OnClickListener, VNotesDialog.UpdateListner, ExoPlayer.EventListener {
    Context mContext;
    public TextView mTvfullscreen, mTvVNotesPlay, mTvVNotes, mTvRevisionListIcon, mTvRevisionText,
            mTvAudioIcon;
    TextView mTvVideoLimit;
    public TextView mTvPlayPauseText;
    boolean mIsAVPlayEvent = false, mIsRevisionAdded = false, mIsVNoteOpenedEvent = false,
            mIsVNoteCreatedEvent = false, mIsRevisionVisible = true;
    private View mVideoContainer;
    protected CustomTimerTask mTimerTask;
    protected ArrayList<Integer> mArrPositions;
    protected Timer mCustomTimer;
    protected ArrayList<Integer> mArrDurations;
    private int mPreviousDuration, mPreviousPosition;
    public TextView mWaterMarkTextView;
    private Activity mActivity;
    private LinearLayout mVNotesIconContainer;
    ArrayList<VNotesVo> mVNoteVoList;
    String mProductContentCode, mUserCode;
    FrameLayout mVNoteCueContainer;
    RoboExoplayerListners mListner;
    public LinearLayout mPlayContainer, mVnoteContainer, mRevisionContainer;
    public TextView mTvNoVideoAvailable;
    public ProgressBar mProgressBar;
    Chronometer mChronometer;
    boolean mIsInSegmentWiseSolutionMode = false;
    private int resumeWindow;
    private long resumePosition;
    private DefaultTrackSelector trackSelector;
    private EventLogger eventLogger;
    private DataSource.Factory mediaDataSourceFactory;
    private Handler mainHandler;
    Uri[] uris;
    private boolean isInFullScreenMdoe = false, mIsAudioMute = true, mIsAudioVisible;
    private String mTitle;
    public TextView mTvNormalSpeed, mTvMediumSpeed, mTvFastSpped;
    private String mSelectedSpeed = DEFAULT.toString();
    public LinearLayout mVideoSpeedContainer;
    private boolean mIsVNoteVisible = true;
    private boolean mIsSpeedContainer = true;
    private boolean mIsSeekbarVisible = true;
    private boolean mIsFullscreenIconVisible = true;
    public ImageView mThumbImage;
    float currentVolume = 0.0f;
    private String mSubTitleUrl;

    public RoboExoPlayerView(Context context) {
        super(context);
        this.mContext = context;
        initView();
        setListners();
        togleButtonState(false);
    }

    public RoboExoPlayerView(Context context, AttributeSet attrs) {
        super(context, attrs);
        this.mContext = context;
        initView();
        setListners();
        togleButtonState(false);
    }

    public RoboExoPlayerView(Context context, AttributeSet attrs, int defStyleAttr) {
        super(context, attrs, defStyleAttr);
        this.mContext = context;
        initView();
        setListners();
        togleButtonState(false);
    }

    private void setListners() {
        mPlayContainer.setOnClickListener(this);
        mVnoteContainer.setOnClickListener(this);
        mRevisionContainer.setOnClickListener(this);
        mTvfullscreen.setOnClickListener(this);
        mTvNormalSpeed.setOnClickListener(this);
        mTvMediumSpeed.setOnClickListener(this);
        mTvFastSpped.setOnClickListener(this);
        mTvAudioIcon.setOnClickListener(this);
    }

    private void togleButtonState(boolean state) {
   /*     mPlayContainer.setEnabled(state);
        mVnoteContainer.setEnabled(state);
        mRevisionContainer.setEnabled(state);
        mTvfullscreen.setEnabled(state);
        mTvAudioIcon.setEnabled(state);*/
    }

    public void setActivity(Activity activity) {
        this.mActivity = activity;
    }

    private void initView() {
        LayoutInflater inflater = (LayoutInflater) mContext.getSystemService(Context.LAYOUT_INFLATER_SERVICE);
        mVideoContainer = inflater.inflate(R.layout.vnotes_icon_container, null);
        RelativeLayout.LayoutParams vNotesparams = new RelativeLayout.LayoutParams(RelativeLayout.LayoutParams.MATCH_PARENT,
                RelativeLayout.LayoutParams.MATCH_PARENT);
        addView(mVideoContainer, vNotesparams);
        mVNotesIconContainer = mVideoContainer.findViewById(R.id.icon_container);
        mTvfullscreen = mVideoContainer.findViewById(R.id.vcv_img_fullscreen);
        mTvfullscreen.setVisibility(GONE);
        mTvAudioIcon = findViewById(R.id.vcv_img_audio);
        mTvVNotesPlay = mVideoContainer.findViewById(R.id.vnotes_play_icon);
        mTvVNotes = mVideoContainer.findViewById(R.id.vnotes_stickynote_icon);
        mTvRevisionListIcon = mVideoContainer.findViewById(R.id.vnotes_revision_list);
        Utility.applyRoboTypface(mContext, mTvRevisionListIcon, TypfaceUIConstants.ADD_REVISION_ICON,
                mContext.getResources().getColor(R.color.play_button_color), Color.TRANSPARENT, -1);
        mTvRevisionListIcon.setTag(0);
        mTvRevisionText = mVideoContainer.findViewById(R.id.vnotes_revision_text);
        Utility.applyRoboTypface(mContext, mTvfullscreen, TypfaceUIConstants.FULL_SCREEN_ICON,
                mContext.getResources().getColor(R.color.play_button_color), Color.TRANSPARENT, -1);
        Utility.applyRoboTypface(mContext, mTvAudioIcon, TypfaceUIConstants.AUDIO_MUTE_ICON,
                mContext.getResources().getColor(R.color.play_button_color), Color.TRANSPARENT, -1);

        mTvVideoLimit = mVideoContainer.findViewById(R.id.tv_video_limit);
        Utility.applyRoboTypface(mContext, mTvVNotesPlay, TypfaceUIConstants.VIDEO_NOTE_PLAY_ICON,
                mContext.getResources().getColor(R.color.play_button_color), Color.TRANSPARENT, -1);
        Utility.applyRoboTypface(mContext, mTvVNotes, TypfaceUIConstants.ADD_VIDEO_NOTE_ICON,
                mContext.getResources().getColor(R.color.play_button_color), Color.TRANSPARENT, -1);
        mTvRevisionText.setText(getResources().getString(R.string.add_revision));
        mTvPlayPauseText = mVideoContainer.findViewById(R.id.vnotes_play_text);
        mWaterMarkTextView = mVideoContainer.findViewById(R.id.tv_watermark);
        mVNoteCueContainer = mVideoContainer.findViewById(R.id.vNotesCueConatiner);
        mPlayContainer = mVideoContainer.findViewById(R.id.play_container);
        mVnoteContainer = mVideoContainer.findViewById(R.id.stickynote_container);
        mRevisionContainer = mVideoContainer.findViewById(R.id.revision_container);
        mTvNoVideoAvailable = mVideoContainer.findViewById(R.id.no_video_avl);
        mProgressBar = mVideoContainer.findViewById(R.id.video_loading_progressbar);
        mChronometer = mVnoteContainer.findViewById(R.id.chronometer);
        mainHandler = new Handler();
        mVideoSpeedContainer = mVideoContainer.findViewById(R.id.video_speed_container);
        mTvNormalSpeed = mVideoContainer.findViewById(R.id.default_speed_tv);
        mTvMediumSpeed = mVideoContainer.findViewById(R.id.first_speed_tv);
        mTvFastSpped = mVideoContainer.findViewById(R.id.second_speed_tv);
        mThumbImage = mVideoContainer.findViewById(R.id.thumbImage);
    }

    public void showVedioLimitMessage(String message) {
        this.mTvVideoLimit.setVisibility(VISIBLE);
        this.mTvVideoLimit.setText(message);
        apply_ZoomIn_ZoomOut_Animation();
    }

    public void setVideoTumbnail(String path) {
        mThumbImage.setVisibility(VISIBLE);
        if (!TextUtils.isEmpty(path)) {
            Glide.with(mContext)
                    .load(path)
                    .into(mThumbImage);
        } else {
            mThumbImage.setImageDrawable(getResources().getDrawable(R.drawable.video_thumbnail));
        }
    }

    public void setSubTitleUrl(String url) {
        this.mSubTitleUrl = url;
    }

    public String getSubTitleUrl() {
        return mSubTitleUrl;
    }

    public void setVNotesData(ArrayList<VNotesVo> vNotesList, String productContentCode, String userCode) {
        this.mUserCode = userCode;
        this.mVNoteVoList = vNotesList;
        this.mProductContentCode = productContentCode;
        addVNotesCuePoint();
    }

    public void setVideoSpeed(MTConstants.VIDEOSPEED limit, boolean hideController) {
        if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.M) {
            mSelectedSpeed = limit.toString();
            PlaybackParams params = null;
            params = new PlaybackParams();
            switch (limit) {
                case DEFAULT:
                    params.setSpeed(1.0f);
                    mTvNormalSpeed.setBackground(getResources().getDrawable(R.drawable.circle_videospeed_selected));
                    mTvMediumSpeed.setBackground(getResources().getDrawable(R.drawable.circle_videospeed_unselected));
                    mTvFastSpped.setBackground(getResources().getDrawable(R.drawable.circle_videospeed_unselected));
                    mTvNormalSpeed.setTextColor(Color.BLACK);
                    mTvMediumSpeed.setTextColor(Color.WHITE);
                    mTvFastSpped.setTextColor(Color.WHITE);
                    break;
                case MEDIUM:
                    mTvNormalSpeed.setBackground(getResources().getDrawable(R.drawable.circle_videospeed_unselected));
                    mTvMediumSpeed.setBackground(getResources().getDrawable(R.drawable.circle_videospeed_selected));
                    mTvFastSpped.setBackground(getResources().getDrawable(R.drawable.circle_videospeed_unselected));
                    mTvNormalSpeed.setTextColor(Color.WHITE);
                    mTvMediumSpeed.setTextColor(Color.BLACK);
                    mTvFastSpped.setTextColor(Color.WHITE);
                    params.setSpeed(1.25f);
                    break;
                case FAST:
                    mTvNormalSpeed.setBackground(getResources().getDrawable(R.drawable.circle_videospeed_unselected));
                    mTvMediumSpeed.setBackground(getResources().getDrawable(R.drawable.circle_videospeed_unselected));
                    mTvFastSpped.setBackground(getResources().getDrawable(R.drawable.circle_videospeed_selected));
                    mTvNormalSpeed.setTextColor(Color.WHITE);
                    mTvMediumSpeed.setTextColor(Color.WHITE);
                    mTvFastSpped.setTextColor(Color.BLACK);
                    params.setSpeed(1.5f);
                    break;
            }
            if (getPlayer() != null) {
                getPlayer().setPlaybackParams(params);
            }
            if (hideController) {
                hideControls();
                hideController();
            }
        }

    }

    public void initializePlayer(Uri[] urilists, String autherizationKey, boolean mIsvideoEncrypted,
                                 @SimpleExoPlayer.ExtensionRendererMode int extensionRendererMode,
                                 DataSource.Factory mediaDataSourceFactory, BandwidthMeter meter, boolean isAutoStart) {
        if (getPlayer() == null) {
            releasePlayer();
        }this.mediaDataSourceFactory = mediaDataSourceFactory;
        this.uris = urilists;
        DrmSessionManager<FrameworkMediaCrypto> drmSessionManager = null;
        TrackSelection.Factory videoTrackSelectionFactory = new AdaptiveTrackSelection.Factory(meter);
        trackSelector = new DefaultTrackSelector(videoTrackSelectionFactory);
        SimpleExoPlayer player = ExoPlayerFactory.newSimpleInstance(mContext, "", trackSelector, new DefaultLoadControl(), drmSessionManager, extensionRendererMode);
        if (mIsvideoEncrypted) {
            player = ExoPlayerFactory.newSimpleInstance(mContext, autherizationKey, trackSelector, new DefaultLoadControl(), drmSessionManager, extensionRendererMode);
        }
        if (isAutoStart) {
            mThumbImage.setVisibility(GONE);
        }
        player.addListener(this);
        eventLogger = new EventLogger(trackSelector);
        player.addListener(eventLogger);
        player.setAudioDebugListener(eventLogger);
        player.setVideoDebugListener(eventLogger);
        player.setMetadataOutput(eventLogger);
        setPlayer(player);
        currentVolume = player.getVolume();
        MTConstants.VIDEOSPEED value = getSpeedEnumValue(mSelectedSpeed);
        setVideoSpeed(value, false);
     player.setPlayWhenReady(isAutoStart);
        if (Util.maybeRequestReadExternalStoragePermission(mActivity, uris)) {
            return ;
        }
        MediaSource[] mediaSources = new MediaSource[uris.length];
        for (int i = 0; i < uris.length; i++) {
            mediaSources[i] = buildMediaSource(uris[i], "");
        }
        MediaSource mediaSource = mediaSources.length == 1 ? mediaSources[0]
                : new ConcatenatingMediaSource(mediaSources);
        boolean haveResumePosition = resumeWindow != C.INDEX_UNSET;
        if (haveResumePosition) {
            getPlayer().seekTo(resumeWindow, resumePosition);
        }
        getPlayer().prepare(mediaSource, !haveResumePosition, false);
    }

    public MediaSource buildMediaSource(Uri uri, String overrideExtension) {
        int type = TextUtils.isEmpty(overrideExtension) ? Util.inferContentType(uri)
                : Util.inferContentType("." + overrideExtension);
        switch (type) {
            case C.TYPE_HLS:
                if (TextUtils.isEmpty(mSubTitleUrl)) {
                    return new HlsMediaSource(uri, mediaDataSourceFactory, mainHandler, eventLogger);
                } else {
                    MediaSource videoSource = new HlsMediaSource(uri, mediaDataSourceFactory, mainHandler, eventLogger);
                    Format subtitleFormat = Format.createTextSampleFormat(
                            null, // An identifier for the track. May be null.
                            MimeTypes.APPLICATION_TTML, // The mime type. Must be set correctly.
                            null,
                            Format.NO_VALUE,
                            Format.NO_VALUE,
                            null,
                            null);
                    MediaSource subtitleSource =
                            new SingleSampleMediaSource(Uri.parse(mSubTitleUrl), mediaDataSourceFactory, subtitleFormat, C.TIME_UNSET);
                    MergingMediaSource mergedSource =
                            new MergingMediaSource(videoSource, subtitleSource);
                    return mergedSource;
                }
            case C.TYPE_OTHER:
                return new ExtractorMediaSource(uri, mediaDataSourceFactory, new DefaultExtractorsFactory(),
                        mainHandler, eventLogger);
            default: {
                throw new IllegalStateException("Unsupported type: " + type);
            }
        }
    }

    public void setFullscreenMode(boolean isFullScreen) {
        this.isInFullScreenMdoe = isFullScreen;
        if (isInFullScreenMdoe) {
            Utility.applyRoboTypface(mContext, mTvfullscreen, TypfaceUIConstants.NORMAL_SCREEN_ICON,
                    mContext.getResources().getColor(R.color.play_button_color), Color.TRANSPARENT, -1);
        } else {
            Utility.applyRoboTypface(mContext, mTvfullscreen, TypfaceUIConstants.FULL_SCREEN_ICON,
                    mContext.getResources().getColor(R.color.play_button_color), Color.TRANSPARENT, -1);
        }
    }

    public void setAudioState(boolean isVisible, boolean isMute) {
        this.mIsAudioMute = isMute;
        this.mIsAudioVisible = isVisible;
        mTvAudioIcon.setVisibility(mIsAudioVisible == true ? VISIBLE : GONE);
        if (mIsAudioVisible) {
            if (mIsAudioMute) {
                Utility.applyRoboTypface(mContext, mTvAudioIcon, TypfaceUIConstants.AUDIO_MUTE_ICON,
                        mContext.getResources().getColor(R.color.play_button_color), Color.TRANSPARENT, -1);
            } else {
                Utility.applyRoboTypface(mContext, mTvAudioIcon, TypfaceUIConstants.AUDIO_ENABLED_ICON,
                        mContext.getResources().getColor(R.color.play_button_color), Color.TRANSPARENT, -1);
            }
        }

    }

    public void releasePlayer() {
        if (getPlayer() != null) {
            updateResumePosition();
            getPlayer().release();
            trackSelector = null;
            eventLogger = null;
        }
    }

    private MTConstants.VIDEOSPEED getSpeedEnumValue(String videoSpeed) {
        if (videoSpeed.equals("1")) {
            return DEFAULT;
        } else if (videoSpeed.equals("1.25")) {
            return MEDIUM;
        } else if (videoSpeed.equals("1.5")) {
            return FAST;
        }
        return null;
    }

    public void updateResumePosition() {
        if (getPlayer() != null) {
            resumeWindow = getPlayer().getCurrentWindowIndex();
            resumePosition = getPlayer().isCurrentWindowSeekable() ? Math.max(0, getPlayer().getCurrentPosition())
                    : C.TIME_UNSET;
        }
    }


    public int getResumeWindow() {
        return resumeWindow;
    }

    public long getResumePosition() {
        return resumePosition;
    }

    public String getSelectedVideoSpeed() {
        return mSelectedSpeed;
    }


    public void setIsRevisionVisible(boolean isRevisionVisible) {
        this.mIsRevisionVisible = isRevisionVisible;
    }

    public void setIsVnoteVisible(boolean isVnoteVisible) {
        this.mIsVNoteVisible = isVnoteVisible;
    }

    public void setIsSpeedContainerVisible(boolean isSpeedContainer) {
        this.mIsSpeedContainer = isSpeedContainer;
        if (mIsSpeedContainer) {
            mVideoSpeedContainer.setVisibility(VISIBLE);
        } else {
            mVideoSpeedContainer.setVisibility(GONE);
        }
    }

    public void setControllerVisibility(boolean isseekbarVisible, boolean isFullscreenIconVisible) {
        this.mIsSeekbarVisible = isseekbarVisible;
        this.mIsFullscreenIconVisible = isFullscreenIconVisible;
        if (!mIsSeekbarVisible) {
            hideController();
        }
        if (mIsFullscreenIconVisible) {
            mTvfullscreen.setVisibility(VISIBLE);
            setFullscreenVisibility(VISIBLE);
        } else {
            mTvfullscreen.setVisibility(GONE);
            setFullscreenVisibility(GONE);
        }


    }

    public void setVideoSolutionMod(final long endvideoDuration) {
        mIsInSegmentWiseSolutionMode = true;
        mChronometer.setOnChronometerTickListener(new Chronometer.OnChronometerTickListener() {

            @Override
            public void onChronometerTick(Chronometer chronometer) {
                if (mIsInSegmentWiseSolutionMode) {
                    if (getPlayer().getCurrentPosition() > endvideoDuration) {
                        mListner.onViewSolutionFinished();
                    }

                }
            }
        });
    }


    private void addVNotesCuePoint() {
        ViewTreeObserver viewTreeObserver = mVNoteCueContainer.getViewTreeObserver();
        viewTreeObserver.addOnGlobalLayoutListener(new ViewTreeObserver.OnGlobalLayoutListener() {
            @Override
            public void onGlobalLayout() {
                mVNoteCueContainer.getViewTreeObserver().removeOnGlobalLayoutListener(this);
                int width = mVNoteCueContainer.getWidth();
                mVNoteCueContainer.removeAllViews();
                if (mVNoteVoList != null) {
                    for (int i = 0; i < mVNoteVoList.size(); i++) {
                        TextView tvCuePoint = new TextView(mContext);
                        tvCuePoint.setTag(mVNoteVoList.get(i).getID());
                        final int finalI = i;
                        tvCuePoint.setOnClickListener(new OnClickListener() {
                            @Override
                            public void onClick(View v) {
                                if (getPlayer() != null && getPlayer().getPlayWhenReady() == true) {
                                    getPlayer().setPlayWhenReady(false);
                                    setPauseMode();
                                }
                                hideControls();
                                hideController();
                                VNotesDialog dialog = new VNotesDialog(mContext, R.style.CustomDialogTheme);
                                dialog.setData(mVNoteVoList.get(finalI), mVNoteVoList, RoboExoPlayerView.this);
                                dialog.show();
                            }
                        });
                        Utility.applyRoboTypface(mContext, tvCuePoint, "Ë", Color.parseColor("#f9f17d"),
                                Color.TRANSPARENT, mContext.getResources().getDimension(R.dimen.vnotes_cure_points_size));
                        if (mVNoteVoList.get(i).IsImportant()) {
                            tvCuePoint.setTextColor(Color.parseColor("#de5c57"));
                        }
                        Double d = mVNoteVoList.get(i).getPosition() * width;
                        Integer position = (d == null ? null : Integer.valueOf((int) Math.round(d)));
                        LayoutParams params = new LayoutParams(ViewGroup.LayoutParams.WRAP_CONTENT,
                                ViewGroup.LayoutParams.WRAP_CONTENT);
                        params.leftMargin = position;
                        mVNoteCueContainer.addView(tvCuePoint, params);
                        mVNoteCueContainer.requestLayout();
                    }
                }
            }
        });
    }

    private void apply_ZoomIn_ZoomOut_Animation() {
        ObjectAnimator scaleXAnimator = ObjectAnimator.ofFloat(this.mTvVideoLimit, "scaleX", 1.5f);
        scaleXAnimator.setRepeatMode(ValueAnimator.REVERSE);
        scaleXAnimator.setRepeatCount(1);
        scaleXAnimator.setDuration(500);

        ObjectAnimator scaleYAnimator = ObjectAnimator.ofFloat(this.mTvVideoLimit, "scaleY", 1.5f);
        scaleYAnimator.setRepeatMode(ValueAnimator.REVERSE);
        scaleYAnimator.setRepeatCount(1);
        scaleYAnimator.setDuration(500);

        AnimatorSet set = new AnimatorSet();
        set.playTogether(scaleXAnimator, scaleYAnimator);
        set.start();
    }

    @Override
    public void onClick(View v) {
        if (v == mPlayContainer) {
            if (!mIsAVPlayEvent) {
                mIsAVPlayEvent = true;

            }
            if (getPlayer() != null) {
                if (getPlayer().getPlayWhenReady() == true) {
                    getPlayer().setPlayWhenReady(false);
                    showControls();
                    if (mIsSeekbarVisible) {
                        showController();
                    }
                    setPauseMode();
                } else {
                    hideControls();
                    hideController();
                    getPlayer().setPlayWhenReady(true);
                    setPlayMode();
                }
                mListner.onVideoPlayClick(false);
            } else {
                if (mListner != null) {
                    mThumbImage.setVisibility(GONE);
                    mListner.onVideoPlayClick(true);
                }
            }

        } else if (v == mVnoteContainer) {
            if (mIsVNoteOpenedEvent) {
                mIsVNoteOpenedEvent = true;
            }
            if (getPlayer() != null) {
                if (getPlayer().getPlayWhenReady() == true) {
                    getPlayer().setPlayWhenReady(false);
                    setPauseMode();
                }

                hideControls();
                hideController();
                int vnoteMinimumPosition = mContext.getResources().getInteger(R.integer.vnotes_minimum_position);

                long dLowerLimit = getPlayer().getCurrentPosition() - vnoteMinimumPosition;
                long dUpperLimit = getPlayer().getCurrentPosition() + vnoteMinimumPosition;
                int intExistVNotesPosition = -1;
                if (mVNoteVoList != null && mVNoteVoList.size() > 0) {
                    for (int i = 0; i < mVNoteVoList.size(); i++) {
                        if (mVNoteVoList.get(i).getSeekBarProgress() >= dLowerLimit && mVNoteVoList.get(i).getSeekBarProgress() <= dUpperLimit) {
                            intExistVNotesPosition = i;
                            break;
                        }
                    }
                }
                VNotesDialog dialog = new VNotesDialog(mContext, R.style.CustomDialogTheme);
                if (intExistVNotesPosition == -1) {
                    VNotesVo vNoteVo = new VNotesVo();
                    vNoteVo.setID(Utility.getUniqueID(mUserCode, MTConstants.USER_VNOTES_ID));
                    vNoteVo.setSeekBarProgress(getPlayer().getCurrentPosition());
                    vNoteVo.setTotalDuration(getPlayer().getDuration());
                    vNoteVo.setProductContentCode(mProductContentCode);
                    vNoteVo.setIsImportant(false);
                    vNoteVo.setPosition((double) getPlayer().getCurrentPosition() / (double) getPlayer().getDuration());
                    dialog.setData(vNoteVo, mVNoteVoList, this);
                } else {
                    dialog.setData(mVNoteVoList.get(intExistVNotesPosition), mVNoteVoList, this);
                }
                dialog.show();
            } else {
                Utility.showToast(mContext, mContext.getResources().getString(R.string.vnote_can_not_add), Toast.LENGTH_SHORT, Gravity.CENTER);
            }
        } else if (v == mRevisionContainer) {
            if (getPlayer() != null) {
                if (getPlayer().getPlayWhenReady()) {
                    getPlayer().setPlayWhenReady(false);
                    setPauseMode();
                }
                hideControls();
                hideController();
            }
            mListner.onAddRevisionClick(Utility.getBoolValueOfInteger((Integer) mTvRevisionListIcon.getTag()), mTitle);
        } else if (v == mTvfullscreen) {
            if (getPlayer() != null) {
                updateResumePosition();
                if (isInFullScreenMdoe) {
                    isInFullScreenMdoe = false;
                    mListner.clickOnFullScreen(false);
                } else {
                    isInFullScreenMdoe = true;
                    mListner.clickOnFullScreen(true);
                }
            }
        } else if (v == mTvAudioIcon) {
            if (getPlayer() != null) {
                if (mIsAudioMute) {
                    getPlayer().setVolume(currentVolume);
                    mIsAudioMute = false;
                    setAudioState(mIsAudioVisible, false);
                } else {
                    getPlayer().setVolume(0.0f);
                    mIsAudioMute = true;
                    setAudioState(mIsAudioVisible, true);
                }
            }
        } else if (v == mTvNormalSpeed) {
            if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.M) {
                if (getPlayer() != null) {
                    setVideoSpeed(DEFAULT, true);
                } else {
                    Utility.showToast(mContext, mContext.getResources().getString(R.string.video_can_not_increase_speed), Toast.LENGTH_SHORT, Gravity.CENTER);
                }
            } else {
                Utility.showToast(mContext, mContext.getResources().getString(R.string.video_speed_feature_not_supported), Toast.LENGTH_SHORT, Gravity.CENTER);
            }
        } else if (v == mTvMediumSpeed) {
            if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.M) {
                if (getPlayer() != null) {
                    setVideoSpeed(MEDIUM, true);
                } else {
                    Utility.showToast(mContext, mContext.getResources().getString(R.string.video_can_not_increase_speed), Toast.LENGTH_SHORT, Gravity.CENTER);
                }
            } else {
                Utility.showToast(mContext, mContext.getResources().getString(R.string.video_speed_feature_not_supported), Toast.LENGTH_SHORT, Gravity.CENTER);
            }
        } else if (v == mTvFastSpped) {
            if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.M) {
                if (getPlayer() != null) {
                    setVideoSpeed(FAST, true);
                } else {
                    Utility.showToast(mContext, mContext.getResources().getString(R.string.video_can_not_increase_speed), Toast.LENGTH_SHORT, Gravity.CENTER);
                }
            } else {
                Utility.showToast(mContext, mContext.getResources().getString(R.string.video_speed_feature_not_supported), Toast.LENGTH_SHORT, Gravity.CENTER);
            }
        }

    }


    public void setPauseMode() {
        Utility.applyRoboTypface(mContext, mTvVNotesPlay, TypfaceUIConstants.VIDEO_NOTE_PLAY_ICON,
                mContext.getResources().getColor(R.color.play_button_color), Color.TRANSPARENT, -1);
        mTvPlayPauseText.setText(mContext.getResources().getString(R.string.play));
    }

    public void setPlayMode() {
        Utility.applyRoboTypface(mContext, mTvVNotesPlay, TypfaceUIConstants.VIDEO_NOTE_PAUSE_ICON,
                mContext.getResources().getColor(R.color.play_button_color), Color.TRANSPARENT, -1);
        mTvPlayPauseText.setText(mContext.getResources().getString(R.string.pause));
    }

    @Override
    public boolean onTouchEvent(MotionEvent ev) {
        if (this.mProgressBar.getVisibility() != VISIBLE) {
            super.onTouchEvent(ev);
            if (getPlayer() == null || ev.getActionMasked() != MotionEvent.ACTION_DOWN) {
                return false;
            }
        }
        return true;
    }

  /*  CountDownTimer mTimer = new CountDownTimer(2000, 1000) {

        @Override
        public void onTick(long millisUntilFinished) {
        }

        @Override
        public void onFinish() {
            hideControls();
            hideController();
        }
    };*/

    public void hideControls() {
        if (getResources().getBoolean(R.bool.is_debug_enabled)) {
            Log.d("SAN", "hideControls");
        }
        if (mVNotesIconContainer != null) {
            mVNotesIconContainer.setVisibility(INVISIBLE);
            mVideoSpeedContainer.setVisibility(GONE);
            mTvfullscreen.setVisibility(GONE);
            mVNoteCueContainer.setVisibility(INVISIBLE);
            if (getPlayer() != null) {
                findViewById(R.id.bottom_vnote_container).setBackgroundColor(Color.TRANSPARENT);
            }
        }
    }

    public void showControls() {
        if (getResources().getBoolean(R.bool.is_debug_enabled)) {
            Log.d("SAN", "showControls");
        }
        if (mVNotesIconContainer != null) {
            mVNotesIconContainer.setVisibility(VISIBLE);
            if (mIsFullscreenIconVisible) {
                mTvfullscreen.setVisibility(VISIBLE);
                setFullscreenVisibility(VISIBLE);
            }
            if (getPlayer() != null) {
                if (findViewById(R.id.bottom_vnote_container) != null) {
                    findViewById(R.id.bottom_vnote_container).setBackgroundColor(Color.TRANSPARENT);
                }
            }
            mVNoteCueContainer.setBackgroundColor(Color.TRANSPARENT);
            mVNoteCueContainer.setVisibility(VISIBLE);
            if (mIsSpeedContainer) {
                mVideoSpeedContainer.setVisibility(VISIBLE);
            }
           /* if (getPlayer()!= null && getPlayer().getPlayWhenReady()) {
                mTimer.start();
            }*/
        }
    }

    @Override
    public void onVNoteUpdate(ArrayList<VNotesVo> voList, VNotesVo vNoteVo, boolean isChanged, String mode) {
        if (mIsVNoteCreatedEvent) {
            if (!mode.isEmpty()) {
                mIsVNoteCreatedEvent = true;

            }
        }
        this.mVNoteVoList = voList;
        addVNotesCuePoint();
        if (mIsSeekbarVisible) {
            showController();
        }
        showControls();
        mListner.onVnoteAddUpdate(voList, vNoteVo, isChanged, mProductContentCode, mode);

    }

    public void setListener(RoboExoplayerListners listner) {
        this.mListner = listner;
    }

    @Override
    public void onTimelineChanged(Timeline timeline, Object manifest) {

    }

    @Override
    public void onTracksChanged(TrackGroupArray trackGroups, TrackSelectionArray trackSelections) {

    }

    @Override
    public void onLoadingChanged(boolean isLoading) {

    }

    @Override
    public void onPlayerStateChanged(boolean playWhenReady, int playbackState) {
        if (playWhenReady && playbackState == ExoPlayer.STATE_ENDED) {
            mListner.setVideoCompleteData(getPlayer().getCurrentPosition(), getPlayer().getDuration());
        }
        if (playbackState == ExoPlayer.STATE_READY) {
            stopLoading(playWhenReady);
        }

    }

    @Override
    public void onPlayerError(ExoPlaybackException error) {

    }

    @Override
    public void onPositionDiscontinuity() {

    }

    public void setResumeWindowAndPosition(int resumeWindow, long resumePosition, String videoSpeed) {
        this.resumeWindow = resumeWindow;
        this.resumePosition = resumePosition;
        this.mSelectedSpeed = videoSpeed;
    }

    public void setProperties(boolean isRevisionAdded, String title) {
        this.mIsRevisionAdded = isRevisionAdded;
        this.mTitle = title;
        togleButtonState(true);
        Log.d("SAN", "mIsRevisionAdded-->" + mIsRevisionAdded);
        if (mIsRevisionAdded) {
            mTvRevisionText.setText(getResources().getString(R.string.remove_revision));
            Utility.applyRoboTypface(mContext, mTvRevisionListIcon, TypfaceUIConstants.REMOVE_REVISION_ICON,
                    mContext.getResources().getColor(R.color.play_button_color), Color.TRANSPARENT, -1);
            mTvRevisionListIcon.setTag(1);
        } else {
            mTvRevisionText.setText(getResources().getString(R.string.add_revision));
            Utility.applyRoboTypface(mContext, mTvRevisionListIcon, TypfaceUIConstants.ADD_REVISION_ICON,
                    mContext.getResources().getColor(R.color.play_button_color), Color.TRANSPARENT, -1);
            mTvRevisionListIcon.setTag(0);
        }
    }

    class CustomTimerTask extends TimerTask {
        public void run() {
            mActivity.runOnUiThread(new Runnable() {
                @Override
                public void run() {
                    Animation fadeInAnimation = AnimationUtils.loadAnimation(mActivity,
                            R.anim.video_watermak_anim);
                    fadeInAnimation.setAnimationListener(new Animation.AnimationListener() {
                        @Override
                        public void onAnimationStart(Animation animation) {
                            mCustomTimer.purge();
                            setWaterMarkPosition(getRandomPosition());
                            mWaterMarkTextView.setVisibility(View.VISIBLE);
                        }

                        @Override
                        public void onAnimationRepeat(Animation animation) {
                        }

                        @Override
                        public void onAnimationEnd(Animation animation) {
                            mCustomTimer.schedule(new CustomTimerTask(), 0, getRandomDuration());
                            mWaterMarkTextView.setVisibility(View.GONE);
                        }
                    });
                    // Now Set your animation
                    mWaterMarkTextView.startAnimation(fadeInAnimation);
                }
            });
        }
    }

    private int getRandomPosition() {
        if (mPreviousPosition == mArrPositions.get(0)) {
            mPreviousPosition = mArrPositions.get(1);
        } else {
            mPreviousPosition = mArrPositions.get(0);
        }
        return mPreviousPosition;
    }

    private int getRandomDuration() {
        Collections.shuffle(mArrDurations);
        if (mPreviousDuration == mArrDurations.get(0)) {
            mPreviousDuration = mArrDurations.get(1);
        } else {
            mPreviousDuration = mArrDurations.get(0);
        }
        return mPreviousDuration;
    }

    private void setWaterMarkPosition(int rule) {
        RelativeLayout.LayoutParams params = new RelativeLayout.LayoutParams(
                RelativeLayout.LayoutParams.WRAP_CONTENT, RelativeLayout.LayoutParams.WRAP_CONTENT);
        switch (rule) {
            case 0:
                params.setMargins(10, 10, 10, 10);
                params.addRule(RelativeLayout.ALIGN_PARENT_LEFT);
                params.addRule(RelativeLayout.ALIGN_PARENT_TOP);
                break;
            case 1:
                params.setMargins(10, 10, 10, 10);
                params.addRule(RelativeLayout.ALIGN_PARENT_RIGHT);
                params.addRule(RelativeLayout.ALIGN_PARENT_TOP);
                break;
            case 2:
                params.setMargins(10, 10, 10, 10);
                params.addRule(RelativeLayout.ALIGN_PARENT_LEFT);
                params.addRule(RelativeLayout.ALIGN_PARENT_BOTTOM);
                break;
            case 3:
                params.setMargins(10, 10, 10, 10);
                params.addRule(RelativeLayout.ALIGN_PARENT_RIGHT);
                params.addRule(RelativeLayout.ALIGN_PARENT_BOTTOM);
                break;
            case 4:
                params.setMarginStart(10);
                params.addRule(RelativeLayout.ALIGN_PARENT_LEFT);
                break;
            case 5:
                params.setMarginEnd(10);
                params.addRule(RelativeLayout.ALIGN_PARENT_RIGHT);
                break;
        }
        mWaterMarkTextView.setLayoutParams(params);
    }

    public void startTimerTaskForShowingWaterMark() {
        String userName;
        userName ="Ranjith";

        if (!TextUtils.isEmpty(userName)) {
            mWaterMarkTextView.setText(userName);
        }
        mWaterMarkTextView.setTextColor(Color.parseColor("#f2f2f2"));
        if (getResources().getBoolean(R.bool.is_debug_enabled)) {
            //mWaterMarkTextView.setTextColor(Color.RED);
        }
        mTimerTask = new CustomTimerTask();
        mCustomTimer = new Timer();
        mArrDurations = new ArrayList<>(4);
        int WATERMARK_DURATION_INTERVAL_3 = 135000;
        mArrDurations.add(WATERMARK_DURATION_INTERVAL_3);
        int WATERMARK_DURATION_INTERVAL_1 = 45000;
        mArrDurations.add(WATERMARK_DURATION_INTERVAL_1);
        int WATERMARK_DURATION_INTERVAL_4 = 180000;
        mArrDurations.add(WATERMARK_DURATION_INTERVAL_4);
        int WATERMARK_DURATION_INTERVAL_2 = 90000;
        mArrDurations.add(WATERMARK_DURATION_INTERVAL_2);
        mArrPositions = new ArrayList<>(2);
        mArrPositions.add(0);
        mArrPositions.add(1);
        mCustomTimer.schedule(mTimerTask, 2000, getRandomDuration());
    }

    public void showTextMessage(String message) {
        this.mVNotesIconContainer.setVisibility(GONE);
        this.mProgressBar.setVisibility(GONE);
        this.mTvNoVideoAvailable.setText(message);
        this.mTvNoVideoAvailable.setTextColor(Color.WHITE);
        this.mTvNoVideoAvailable.setVisibility(VISIBLE);
        mVideoSpeedContainer.setVisibility(GONE);
        if (mIsFullscreenIconVisible) {
            mTvfullscreen.setVisibility(VISIBLE);
            mTvfullscreen.setEnabled(true);
            setFullscreenVisibility(VISIBLE);
        } else {
            mTvfullscreen.setVisibility(GONE);
            setFullscreenVisibility(GONE);
        }
        mVNoteCueContainer.setVisibility(INVISIBLE);
    }

    public void stopLoading(boolean isPlayVideo) {
        Log.d("SAN", "isPlayVideo-->" + isPlayVideo);
        this.mProgressBar.setVisibility(View.GONE);
        this.mPlayContainer.setVisibility(VISIBLE);
        if (mIsVNoteVisible) {
            this.mVnoteContainer.setVisibility(VISIBLE);
        }
        if (mIsRevisionVisible) {
            this.mRevisionContainer.setVisibility(VISIBLE);
        }
        this.mTvNoVideoAvailable.setVisibility(GONE);
        this.mTvNormalSpeed.setVisibility(View.VISIBLE);
        this.mTvMediumSpeed.setVisibility(View.VISIBLE);
        this.mTvFastSpped.setVisibility(View.VISIBLE);
        if (isPlayVideo) {
            this.mVNotesIconContainer.setVisibility(GONE);
            mVideoSpeedContainer.setVisibility(GONE);
            hideControls();
            hideController();
            setPlayMode();
            if (mIsFullscreenIconVisible) {
                mTvfullscreen.setVisibility(VISIBLE);
                setFullscreenVisibility(VISIBLE);
            } else {
                mTvfullscreen.setVisibility(GONE);
                setFullscreenVisibility(GONE);
            }
            mVNoteCueContainer.setVisibility(INVISIBLE);
        } else {
            this.mVNotesIconContainer.setVisibility(VISIBLE);
            if (mIsSpeedContainer) {
                mVideoSpeedContainer.setVisibility(VISIBLE);
            }
            showControls();
            if (mIsSeekbarVisible) {
                showController();
            }
            setPauseMode();
            if (mIsFullscreenIconVisible) {
                mTvfullscreen.setVisibility(VISIBLE);
                setFullscreenVisibility(VISIBLE);
            } else {
                mTvfullscreen.setVisibility(GONE);
                setFullscreenVisibility(GONE);
            }
            mVNoteCueContainer.setVisibility(VISIBLE);
        }
    }

    public String getTitle() {
        return mTitle;
    }
}
