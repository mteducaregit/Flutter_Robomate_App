package com.example.robomate.ExoPlayerInternal

import android.os.Parcel
import android.os.Parcelable


class VNotesVo : Parcelable {
    var iD: String? = null
    var noteText: String? = null
    var createdDate: String? = null
    private var mIsImportant = false
    var position = 0.0
    var productContentCode: String? = null
    var seekBarProgress = 0.0
    var totalDuration = 0.0
    var mode: String? = null
    private var mIsSynced = false

    constructor()

    fun IsImportant(): Boolean {
        return mIsImportant
    }

    fun setIsImportant(mIsImportant: Boolean) {
        this.mIsImportant = mIsImportant
    }

    override fun describeContents(): Int {
        return 0
    }

    override fun writeToParcel(dest: Parcel, flags: Int) {
        dest.writeString(iD)
        dest.writeString(noteText)
        dest.writeString(createdDate)
        dest.writeString(mIsImportant.toString())
        dest.writeDouble(position)
        dest.writeString(productContentCode)
        dest.writeDouble(seekBarProgress)
        dest.writeDouble(totalDuration)
        dest.writeString(mode)
        dest.writeString(mIsSynced.toString())
    }

    constructor(_in: Parcel) {
        iD = _in.readString()
        noteText = _in.readString()
        createdDate = _in.readString()
        mIsImportant = _in.readString().toBoolean()
        position = _in.readDouble()
        productContentCode = _in.readString()
        seekBarProgress = _in.readDouble()
        totalDuration = _in.readDouble()
        mode = _in.readString()
        mIsSynced = _in.readString().toBoolean()
    }

    fun IsSynced(): Boolean {
        return mIsSynced
    }

    fun setSynced(isSynced: Boolean) {
        mIsSynced = isSynced
    }



    companion object CREATOR : Parcelable.Creator<VNotesVo> {
        override fun createFromParcel(parcel: Parcel): VNotesVo {
            return VNotesVo(parcel)
        }

        override fun newArray(size: Int): Array<VNotesVo?> {
            return arrayOfNulls(size)
        }
    }
}
