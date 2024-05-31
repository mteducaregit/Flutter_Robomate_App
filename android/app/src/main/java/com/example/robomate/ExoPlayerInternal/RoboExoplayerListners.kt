package com.example.robomate.ExoPlayerInternal

/**
 * Created by Sandeep Y. on 4/7/2016.
 * Copyright (c) 2016 MT Educare Pvt Ltd. All rights reserved.
 */
interface RoboExoplayerListners {
    fun onAddRevisionClick(isAdded: Boolean, title: String?)
    fun onVnoteAddUpdate(
        vo: ArrayList<VNotesVo?>?,
        noteVO: VNotesVo?,
        isChanged: Boolean,
        productContentCode: String?,
        mode: String?
    )

    fun sendVideoViewStatusToServer(seconds: Long)
    fun onViewSolutionFinished()
    fun setVideoCompleteData(currentStatus: Long, totalDuration: Long)
    fun clickOnFullScreen(isFullScreen: Boolean)
    fun onVideoPlayClick(isFirstTime: Boolean)
}
