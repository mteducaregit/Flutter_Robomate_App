/**
 *
 */
package com.example.robomate.ExoPlayerInternal;

import android.content.Context;
import android.util.AttributeSet;
import android.view.GestureDetector;
import android.view.MotionEvent;
import android.widget.VideoView;

import com.example.robomate.ExoPlayerInternal.listners.VplayerListeners;

import java.util.ArrayList;



public class VideoPlayer extends VideoView {
    private ArrayList<VplayerListeners> listeners;

    /**
     * @param context
     */
    public VideoPlayer(Context context) {
        super(context);
        init();
    }

    /**
     * @param context
     * @param attrs
     */
    public VideoPlayer(Context context, AttributeSet attrs) {
        super(context, attrs);
        init();
    }

    private void init() {
        listeners = new ArrayList<VplayerListeners>();
    }

    /**
     * @param context
     * @param attrs
     * @param defStyle
     */
    public VideoPlayer(Context context, AttributeSet attrs, int defStyle) {
        super(context, attrs, defStyle);
        init();
    }

    public void addTapListener(VplayerListeners l) {
        listeners.add(l);
    }

    public void removeTapListener(VplayerListeners l) {
        listeners.remove(l);
    }

    public void clearAllTapListeners() {
        listeners.clear();
    }

    private GestureDetector.SimpleOnGestureListener gestureListener = new GestureDetector.SimpleOnGestureListener() {
        @Override
        public boolean onSingleTapUp(MotionEvent event) {
            for (VplayerListeners l : listeners) {
                l.singleTapListener(event);
            }
            return true;
        }

        ;

        @Override
        public boolean onDoubleTap(MotionEvent e) {
            return true;
        }
    };

    @Override
    public boolean onTouchEvent(MotionEvent event) {
        if (event.getAction() == MotionEvent.ACTION_DOWN) {
            gestureListener.onSingleTapUp(event);
        }
        return super.onTouchEvent(event);
    }

    @Override
    public void invalidate() {
        super.invalidate();
    }

}
