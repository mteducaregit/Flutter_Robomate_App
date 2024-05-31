package com.example.robomate;

import android.content.Context;
import android.graphics.Typeface;
import android.util.AttributeSet;

import com.example.robomate.ExoPlayerInternal.CustomTypeFace;

public class OpenSansTextView extends androidx.appcompat.widget.AppCompatTextView {

    public OpenSansTextView(Context context, AttributeSet attrs) {
        super(context, attrs);
        Typeface typeface = CustomTypeFace.getTypeFace(context, context.getString(R.string.opensans_regular_2));
        this.setTypeface(typeface);
    }
}
