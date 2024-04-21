package com.example.robomate



import android.annotation.SuppressLint
import android.content.Context
import android.net.Uri
import android.view.LayoutInflater
import android.widget.FrameLayout
import com.example.robomate.ExoPlayerInternal.RoboExoplayerListners
import com.example.robomate.ExoPlayerInternal.VNotesVo
import com.google.android.exoplayer2.SimpleExoPlayer
import com.google.android.exoplayer2.SimpleExoPlayer.ExtensionRendererMode
import com.google.android.exoplayer2.ui.PlaybackControlView
import com.google.android.exoplayer2.upstream.DefaultBandwidthMeter
import io.flutter.util.ViewUtils.getActivity


class VideoViewPlayer(context: Context, creationParams: Map<String?, Any?>?) : FrameLayout(context,null),
    RoboExoplayerListners, PlaybackControlView.VisibilityListener{
    var creationParam=creationParams

    var mExoPlayerView: RoboExoPlayerView? = null
    private var BANDWIDTH_METER = DefaultBandwidthMeter()


    init {
        val inflater = context.getSystemService(Context.LAYOUT_INFLATER_SERVICE) as LayoutInflater
        val view = inflater.inflate(R.layout.activity_video_view,this)

        mExoPlayerView = view.findViewById(R.id.exoplayer_view)
        mExoPlayerView?.setListener(this)
        mExoPlayerView?.setControllerVisibilityListener(this)
        mExoPlayerView?.requestFocus()
        mExoPlayerView?.setActivity(getActivity(context))
        mExoPlayerView?.setFullscreenMode(false)
        mExoPlayerView?.stopLoading(false)


       if( creationParams?.get("isBanner")==true)
       {
           mExoPlayerView?.setIsRevisionVisible(false)
           mExoPlayerView?.setIsVnoteVisible(false)
           mExoPlayerView?.setIsSpeedContainerVisible(false)
       }
        else{
           mExoPlayerView?.setIsRevisionVisible(true)
           mExoPlayerView?.setIsVnoteVisible(true)
           mExoPlayerView?.setIsSpeedContainerVisible(true)
       }






        //    initPlayer(creationParam,false);

        /*
                val flutterView = creationParams?.get("flutterView") as? FlutterView
         initPlayer(creationParam)
                // Set up the MethodChannel
                if (flutterView != null) {
                    val methodChannel = MethodChannel(flutterView, "com.example.app/video_view_player")
                    methodChannel.setMethodCallHandler(MethodCallHandlerImpl(this))
                }*/
    }


    @SuppressLint("SuspiciousIndentation")
    private fun initPlayer(creationParams: Map<String?, Any?>?,autoStarted:Boolean) {

        val uriList = arrayOfNulls<Uri>(1)
        uriList[0] = Uri.parse(creationParams?.get("videoUrl").toString());
        val mediaDataSourceFactory =
            ((context.applicationContext as? RoboApplication)?.buildDataSourceFactory(
                true,
                BANDWIDTH_METER
            ));

        val mAuthorizationUrl =  creationParams?.get("authUrl").toString()
        val mIsHasToken:Boolean = (creationParams?.get("isHasToken")?:false) as Boolean;

        val preferExtensionDecoders = false
        @ExtensionRendererMode  val extensionRendererMode = if ((context.applicationContext as? RoboApplication)?.useExtensionRenderers() == true) (if (preferExtensionDecoders) SimpleExoPlayer.EXTENSION_RENDERER_MODE_PREFER else SimpleExoPlayer.EXTENSION_RENDERER_MODE_ON) else SimpleExoPlayer.EXTENSION_RENDERER_MODE_OFF

        mExoPlayerView?.initializePlayer(
        uriList,
        mAuthorizationUrl,
        mIsHasToken,
        extensionRendererMode,
        mediaDataSourceFactory,
        BANDWIDTH_METER,
            autoStarted
    )

    }

    override fun onAddRevisionClick(isAdded: Boolean, title: String?) {

    }

    override fun onVnoteAddUpdate(
        vo: ArrayList<VNotesVo?>?,
        noteVO: VNotesVo?,
        isChanged: Boolean,
        productContentCode: String?,
        mode: String?
    ) {
    }



    override fun sendVideoViewStatusToServer(seconds: Long) {
    }

    override fun onViewSolutionFinished() {
    }

    override fun setVideoCompleteData(currentStatus: Long, totalDuration: Long) {
    }

    override fun clickOnFullScreen(isFullScreen: Boolean) {
    }

    override fun onVideoPlayClick(isFirstTime: Boolean) {
        if(isFirstTime) {
            playOnlineVideo(isFirstTime);
        }

    }
    private fun playOnlineVideo(isFirstTime: Boolean) {
        mExoPlayerView?.visibility = VISIBLE
        mExoPlayerView?.mProgressBar?.visibility = VISIBLE
        mExoPlayerView?.mPlayContainer?.visibility = GONE
        mExoPlayerView?.mVnoteContainer?.visibility = GONE
        mExoPlayerView?.mRevisionContainer?.visibility = GONE
        mExoPlayerView?.mTvNormalSpeed?.visibility = GONE
        mExoPlayerView?.mTvMediumSpeed?.visibility = GONE
        mExoPlayerView?.mTvFastSpped?.visibility = GONE
        initPlayer(creationParam,true);

    }

    override fun onVisibilityChange(visibility: Int) {
        if (visibility == GONE) {
            mExoPlayerView?.hideControls()
            mExoPlayerView?.hideController()
        } else {
            mExoPlayerView?.showControls()
            mExoPlayerView?.showController()
        }
    }

}