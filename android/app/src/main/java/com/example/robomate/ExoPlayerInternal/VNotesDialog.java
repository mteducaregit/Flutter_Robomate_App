package com.example.robomate.ExoPlayerInternal;

import android.app.Dialog;
import android.content.Context;
import android.graphics.Color;
import android.graphics.drawable.ColorDrawable;
import android.text.TextUtils;
import android.view.View;
import android.view.Window;
import android.view.WindowManager;
import android.widget.Button;
import android.widget.EditText;
import android.widget.RelativeLayout;
import android.widget.TextView;

import com.example.robomate.ExoPlayerInternal.listners.OnAlertYesNoListner;
import com.example.robomate.R;

import java.util.ArrayList;

public class VNotesDialog extends Dialog implements View.OnClickListener {
    private Context mContext;

    TextView mTvStarIcon, mTvDeleteIcon, mTvNoteTitle, mTvVNoteCreatedTime;
    Button mBtnCancel, mBtnAdd;
    EditText mEdtNote;
    VNotesVo mVNotesVo;
    UpdateListner mListner;
    ArrayList<VNotesVo> mVNotesList;
    RelativeLayout mNoteHeader;

    public VNotesDialog(Context context, int theme) {
        super(context, theme);
        this.mContext = context;
        requestWindowFeature(Window.FEATURE_NO_TITLE);
        setContentView(R.layout.vnotes_add);
        getWindow().setBackgroundDrawable(new ColorDrawable(Color.TRANSPARENT));
        getWindow().setSoftInputMode(WindowManager.LayoutParams.SOFT_INPUT_ADJUST_RESIZE);
        setCancelable(true);
        initView();
    }

    public interface UpdateListner {
        void onVNoteUpdate(ArrayList<VNotesVo> voList, VNotesVo noteVO, boolean isChanged, String mode);
    }

    private void initView() {
        mTvStarIcon = findViewById(R.id.StarIcon);
        mTvDeleteIcon = findViewById(R.id.deleteIcon);
        Utility.applyRoboTypface(mContext, mTvStarIcon, "ă", Color.RED, Color.TRANSPARENT, -1);
        Utility.applyRoboTypface(mContext, mTvDeleteIcon, "Ù", Color.BLACK, Color.TRANSPARENT, -1);
        mBtnAdd = findViewById(R.id.add_VNote);
        mBtnCancel = findViewById(R.id.cancel_button);
        Utility.setSelectorRoundedCorner(mContext, mBtnAdd, 1, R.color.transparent_bg, R.color.vnote_header,
                R.color.black, R.color.vnote_header, 5);
        Utility.setSelectorRoundedCorner(mContext, mBtnCancel, 1, R.color.transparent_bg, R.color.offline_pressed_color,
                R.color.offline_color, R.color.offline_color, 5);
        mEdtNote = findViewById(R.id.vnote);
        Utility.disabledCopyPastEditText(mEdtNote, mContext);
        mNoteHeader = findViewById(R.id.vnoteheader);
        mTvNoteTitle = findViewById(R.id.vnoteImpText);
        mTvVNoteCreatedTime = findViewById(R.id.vnoteCreateTime);
        setListner();
        Utility.applyOpenSansTypface(mContext, mEdtNote, mContext.getString(R.string.opensans_regular_2));
        Utility.applyOpenSansTypface(mContext, mBtnAdd, mContext.getString(R.string.opensans_regular_2));
        Utility.applyOpenSansTypface(mContext, mBtnCancel, mContext.getString(R.string.opensans_regular_2));
        Utility.applyOpenSansTypface(mContext, mTvNoteTitle, mContext.getString(R.string.opensans_regular_2));
        Utility.applyOpenSansTypface(mContext, mTvVNoteCreatedTime, mContext.getString(R.string.opensans_regular_2));
    }

    public void setData(VNotesVo vo, ArrayList<VNotesVo> voList, UpdateListner listner) {
        this.mVNotesList = voList;
        this.mListner = listner;
        this.mVNotesVo = vo;
        if (!TextUtils.isEmpty(mVNotesVo.getNoteText())) {
            mEdtNote.setText(mVNotesVo.getNoteText());
            mEdtNote.setSelection(mEdtNote.getText().length());
            mTvDeleteIcon.setEnabled(true);
            mBtnAdd.setText("Update Note");
        } else {
            mTvDeleteIcon.setEnabled(false);
            mTvDeleteIcon.setAlpha(.5f);
        }
        setImportantNote();
    }

    private void setListner() {
        mBtnAdd.setOnClickListener(this);
        mBtnCancel.setOnClickListener(this);
        mTvDeleteIcon.setOnClickListener(this);
        mTvStarIcon.setOnClickListener(this);
    }


    @Override
    public void onClick(View v) {
        if (v == mBtnAdd) {
            if (mEdtNote.getText().toString().trim().isEmpty()) {

            } else {
                if (TextUtils.isEmpty(mVNotesVo.getNoteText())) {
                    mVNotesVo.setCreatedDate(Utility.getCurrentDateTime());
                    mVNotesVo.setNoteText(mEdtNote.getText().toString().trim());
                    mVNotesList.add(mVNotesVo);
                    dismiss();
                    mVNotesVo.setMode("add");
                    mListner.onVNoteUpdate(mVNotesList, mVNotesVo, true, "add");
                } else {
                    mVNotesVo.setCreatedDate(Utility.getCurrentDateTime());
                    mVNotesVo.setNoteText(mEdtNote.getText().toString().trim());
                    for (VNotesVo vo : mVNotesList) {
                        if (vo.getPosition() == mVNotesVo.getPosition()) {
                            vo.setCreatedDate(mVNotesVo.getCreatedDate());
                            dismiss();
                            mVNotesVo.setMode("upd");
                            mListner.onVNoteUpdate(mVNotesList, mVNotesVo, true, "upd");
                            break;
                        }
                    }
                }
            }
        } else if (v == mBtnCancel) {
            dismiss();
            mListner.onVNoteUpdate(mVNotesList, mVNotesVo, false, "");
        } else if (v == mTvStarIcon) {
            if (mVNotesVo.IsImportant()) {
                mVNotesVo.setIsImportant(false);
            } else {
                mVNotesVo.setIsImportant(true);
            }
            setImportantNote();
        } else if (v == mTvDeleteIcon) {
            for (final VNotesVo vo : mVNotesList) {
                if (vo.getPosition() == mVNotesVo.getPosition()) {
                    Utility.showYesNoAlert(mTvDeleteIcon, mContext, mContext.getResources().getString(R.string.al_remove_title),
                            mContext.getResources().getString(R.string.al_remove_vnote),
                            new OnAlertYesNoListner() {
                                @Override
                                public void onPositiveButtonClick(Object obj) {
                                    mVNotesList.remove(vo);
                                    dismiss();
                                    mVNotesVo.setMode("del");
                                    mListner.onVNoteUpdate(mVNotesList, mVNotesVo, true, "del");
                                }

                                @Override
                                public void onNegativeButtonClick(Object obj) {

                                }
                            });

                    break;
                }
            }
        }
    }

    private void setImportantNote() {
        if (mVNotesVo.IsImportant()) {
            mNoteHeader.setBackgroundColor(Color.parseColor("#de5c57"));
            mTvStarIcon.setTextColor(Color.parseColor("#f9f17d"));
            mTvNoteTitle.setTextColor(Color.parseColor("#f9f17d"));
            mTvVNoteCreatedTime.setTextColor(Color.parseColor("#f9f17d"));
            mTvNoteTitle.setText("Mark as Normal");
        } else {
            mNoteHeader.setBackgroundColor(Color.parseColor("#f9f17d"));
            mTvStarIcon.setTextColor(Color.parseColor("#de5c57"));
            mTvNoteTitle.setTextColor(Color.parseColor("#de5c57"));
            mTvVNoteCreatedTime.setTextColor(Color.parseColor("#de5c57"));
            mTvNoteTitle.setText("Mark as Important");
        }
        if (mVNotesVo.getSeekBarProgress() > 0) {
            long elapsed = Math.round(mVNotesVo.getSeekBarProgress() / 1000.f);
            long s = elapsed % 60;
            long m = (elapsed / 60) % 60;
            long h = (elapsed / (60 * 60)) % 24;
            if (h > 0)
                mTvVNoteCreatedTime.setText(String.format("%d:%02d:%02d", h, m, s));
            else
                mTvVNoteCreatedTime.setText(String.format("%02d:%02d", m, s));
        }
    }
}
