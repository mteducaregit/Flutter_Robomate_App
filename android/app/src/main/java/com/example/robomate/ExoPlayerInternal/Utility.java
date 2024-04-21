package com.example.robomate.ExoPlayerInternal;

import android.animation.Animator;
import android.animation.ObjectAnimator;
import android.app.Activity;
import android.app.AlertDialog;
import android.app.Dialog;
import android.content.Context;
import android.content.DialogInterface;
import android.content.Intent;
import android.content.pm.PackageInfo;
import android.content.pm.PackageManager;
import android.content.res.ColorStateList;
import android.content.res.Configuration;
import android.graphics.Bitmap;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.graphics.drawable.StateListDrawable;
import android.media.MediaMetadataRetriever;
import android.net.Uri;
import android.net.wifi.WifiInfo;
import android.net.wifi.WifiManager;
import android.os.Build;
import android.provider.Settings;
import android.text.TextUtils;
import android.util.DisplayMetrics;
import android.util.Log;
import android.view.ActionMode;
import android.view.LayoutInflater;
import android.view.Menu;
import android.view.MenuItem;
import android.view.View;
import android.view.animation.DecelerateInterpolator;
import android.view.animation.TranslateAnimation;
import android.webkit.MimeTypeMap;
import android.webkit.WebView;
import android.widget.Button;
import android.widget.CheckBox;
import android.widget.EditText;
import android.widget.ProgressBar;
import android.widget.TextView;
import android.widget.Toast;

import com.example.robomate.ExoPlayerInternal.listners.OnAlertYesNoListner;
import com.example.robomate.R;

import org.json.JSONObject;

import java.io.BufferedInputStream;
import java.io.BufferedReader;
import java.io.BufferedWriter;
import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.FileWriter;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.net.HttpURLConnection;
import java.net.URL;
import java.net.URLConnection;
import java.security.SecureRandom;
import java.text.DateFormat;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.TimeZone;

/**
 * Created by Sandeep Y. on 9/18/2015.
 * Copyright (c) 2015 MT EDUCARE PVT. LTD. All rights reserved.
 */

public class Utility {
    public static Dialog mAlertPopUp = null;
    public static final int CIRCLE_SHAPE = 0;
    public static final int RECTANGLE_SHAPE = 1;
    public static Dialog mDialog;
    private static TextView mProgresDetailMsg;
    private static Dialog mStatDialog;
    public  static  String TEMP_COMMUNITY_TOKEN="8171a6e3-4deb-4725-8c04-4d68bff72079";
    public static GradientDrawable getRectangleBorder(int solidColor, float[] radius, int strokeWidth, int strokeColor) {
        GradientDrawable gradientDrawable = new GradientDrawable();
        gradientDrawable.setColor(solidColor);
        gradientDrawable.setShape(GradientDrawable.RECTANGLE);
        gradientDrawable.setCornerRadii(radius);
        gradientDrawable.setStroke(strokeWidth, strokeColor);
        return gradientDrawable;
    }

    public static GradientDrawable getCircularBorder(int solidColor, int strokeColor, int strokeWidth) {
        GradientDrawable gradientDrawable = new GradientDrawable();
        gradientDrawable.setColor(solidColor);
        gradientDrawable.setShape(GradientDrawable.OVAL);
        gradientDrawable.setStroke(strokeWidth, strokeColor);
        return gradientDrawable;
    }

    /**
     * @param context
     * @return true if device type is mobile otherwise false
     */
    public static boolean IsScreenTypeMobile(Context context) {
        try {
            String ua = new WebView(context).getSettings().getUserAgentString();
            return ua.contains("Mobile");
        } catch (Exception e) {
            e.printStackTrace();
            return true;
        }

    }

    public static int getDeviceHeight(Context context) {
        return context.getResources().getDisplayMetrics().heightPixels;
    }

    public static int getDeviceWidth(Context context) {
        return context.getResources().getDisplayMetrics().widthPixels;
    }


    /***********************************************************************
     * @ Purpose : This methods are used to Show Custom Toasts.
     ***********************************************************************/
    public static void showToast(Context context, String msg, int toastType, int gravity) {
        LayoutInflater inflater = (LayoutInflater) context.getSystemService(
                Context.LAYOUT_INFLATER_SERVICE);
        View layout = inflater.inflate(R.layout.toast, null);

        TextView text = (TextView) layout.findViewById(R.id.text);
        applyOpenSansTypface(context, text, context.getResources().getString(R.string.opensans_regular_2));
        text.setText(msg);

        Toast toast = new Toast(context);
        toast.setDuration(toastType);
        toast.setGravity(gravity, 0, 50);
        toast.setView(layout);
        toast.show();
    }
    /**
     * ***********************************************************************
     * Method Name : getDateTime Description : To Get the Current System Date
     * Input : Output : Date in String format (yyyy-MM-dd HH:mm:ss.SSS)
     * ***********************************************************************
     */
    public static String getDateTime() {
        Calendar cal = Calendar.getInstance(TimeZone.getTimeZone("UTC"));
        Date currentLocalTime = cal.getTime();
        SimpleDateFormat df = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss.SSS");
        df.setTimeZone(TimeZone.getTimeZone("UTC"));
        String date = df.format(currentLocalTime);
        return date;
    }

    /**
     * ***********************************************************************
     * Method Name : getDateInLocalFormat Description : To Get the Date in
     * device Timezone
     * ***********************************************************************
     */
    public static String getDateInLocalFormat(String date, String outformat) {
        String result = date; // Default Value
        SimpleDateFormat outputFormat;
        if (TextUtils.isEmpty(outformat)) {
            outputFormat = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss.SSS");
            outputFormat.setTimeZone(TimeZone.getDefault());
        } else {
            outputFormat = new SimpleDateFormat(outformat);
            outputFormat.setTimeZone(TimeZone.getDefault());
        }
        SimpleDateFormat sourceFormat = new SimpleDateFormat(
                "yyyy-MM-dd HH:mm:ss.SSS");
        sourceFormat.setTimeZone(TimeZone.getTimeZone("UTC"));
        try {
            Date parsed = sourceFormat.parse(date);
            result = outputFormat.format(parsed);
        } catch (ParseException e) {
        }
        return getDateFormat(result);
    }

    public static long getTimeSpentInSecond(String StartDateTime, String EndTimeDateTime) {
        SimpleDateFormat df = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss.SSS");
        try {
            Date startDate = df.parse(StartDateTime);
            Date endTime = df.parse(EndTimeDateTime);
            long timespent = (endTime.getTime() - startDate.getTime()) / 1000;
            return timespent;
        } catch (Exception e) {
            return 0L;
        }
    }

    public static String getDateFormat(String date) {
        if (Build.VERSION.SDK_INT == Build.VERSION_CODES.LOLLIPOP) {
            date = date.replace("am", "AM").replace("pm", "PM");
            return date;
        } else {
            return date;
        }
    }

    public static final int getMonthsDifference(String strDate1, String strDate2) {
        SimpleDateFormat mFormatDDMMYYYY = new SimpleDateFormat("dd-MM-yyyy");
        Date date1 = null, date2 = null;
        try {
            date1 = mFormatDDMMYYYY.parse(strDate1);
            date2 = mFormatDDMMYYYY.parse(strDate2);
        } catch (ParseException e) {
            e.printStackTrace();
        }
        int m1 = date1.getYear() * 12 + date1.getMonth();
        int m2 = date2.getYear() * 12 + date2.getMonth();
        return m2 - m1 + 1;
    }

    public static void showYesNoAlert(final Object obj, Context context, String title, String message,
                                      final OnAlertYesNoListner listner) {
        if (mAlertPopUp != null) {
            if (mAlertPopUp.isShowing()) {
                mAlertPopUp.dismiss();
            }
            mAlertPopUp = null;
        }
        AlertDialog.Builder builder = new AlertDialog.Builder(context);
        builder.setTitle(title).setMessage(message);

        // Add the buttons
        builder.setPositiveButton(R.string.yes_button_text, new DialogInterface.OnClickListener() {
            public void onClick(DialogInterface dialog, int id) {
                if (listner != null) {
                    mAlertPopUp.dismiss();
                    listner.onPositiveButtonClick(obj);

                }
            }
        });

        builder.setNegativeButton(R.string.no_button_text, new DialogInterface.OnClickListener() {
            public void onClick(DialogInterface dialog, int id) {
                if (listner != null) {
                    mAlertPopUp.dismiss();
                    listner.onNegativeButtonClick(obj);

                }
            }
        });
        // Create the AlertDialog
        mAlertPopUp = builder.create();
        mAlertPopUp.setCancelable(false);
        mAlertPopUp.show();
    }



    /* generic method for applying custom font and adding properites.
     Currently only Textview are considered.Other Views will be added as and when needed....Sandeep*/
    public static void applyRoboTypface(Context cntx, View v, String t, int tcolor, int bgcolor, float textSize) {
        Typeface typeface = CustomTypeFace.getTypeFace(cntx, "fonts/Robo.ttf");
        if (v instanceof TextView) {
            TextView tv = (TextView) v;
            if (textSize != -1) {
                int pixel = (int) (textSize);
                tv.setTextSize(pixel);
            }
            tv.setTypeface(typeface);
            tv.setText(t);
            tv.setTextColor(tcolor);
            tv.setBackgroundColor(bgcolor);
        }
    }

    public static void applyRoboTypfaceP(Context cntx, View v, String t, int tcolor, int bgcolor, float textSize) {
        Typeface typeface = CustomTypeFace.getTypeFace(cntx, "fonts/Robo.ttf");
        if (v instanceof TextView) {
            TextView tv = (TextView) v;
            if (textSize != -1) {
                int pixel = (int) (textSize);
                tv.setTextSize(pixel);
            }
            tv.setTypeface(typeface);
            tv.setText(t);
            tv.setTextColor(tcolor);
            tv.setBackgroundColor(bgcolor);
        }
    }

    public static void setFontSizeNormal(Context context) {
        Configuration configuration = context.getResources().getConfiguration();
        configuration.fontScale = (float) 1; //0.85 small size, 1 normal size, 1,15 big etc
        DisplayMetrics metrics = new DisplayMetrics();
        ((Activity) context).getWindowManager().getDefaultDisplay().getMetrics(metrics);
        metrics.scaledDensity = configuration.fontScale * metrics.density;
        context.getResources().updateConfiguration(configuration, metrics);
    }

    public static void applyOpenSansTypface(Context cntx, View v, String typefaceType) {
        Typeface typeface = CustomTypeFace.getTypeFace(cntx, typefaceType);
        if (v instanceof TextView) {
            TextView tv = (TextView) v;
            tv.setTypeface(typeface);
        } else if (v instanceof EditText) {
            EditText tv = (EditText) v;
            tv.setTypeface(typeface);

        } else if (v instanceof Button) {
            Button tv = (Button) v;
            tv.setTypeface(typeface);

        } else if (v instanceof CheckBox) {
            CheckBox chk = (CheckBox) v;
            chk.setTypeface(typeface);

        }
    }


    public static void setSelector(Context context, View v, int Stroke, int PrimarySolidColor,
                                   int PressedSolidColor, int PrimaryBorderColor, int PressedBOrderColor) {
        StateListDrawable states = new StateListDrawable();
        states.addState(new int[]{android.R.attr.state_pressed}, getRectangleBorder(context.getResources()
                        .getColor(PressedSolidColor), new float[]{0, 0, 0, 0, 0, 0, 0, 0}, Stroke,
                context.getResources().getColor(PressedBOrderColor)));
        states.addState(new int[]{}, getRectangleBorder(context.getResources().getColor(
                PrimarySolidColor), new float[]{0, 0, 0, 0, 0, 0, 0, 0}, Stroke,
                context.getResources().getColor(PrimaryBorderColor)));
        v.setBackgroundDrawable(states);

    /*   if (v instanceof TextView){
            ((TextView) v).setTextColor(new ColorStateList(
                    new int[][]{new int[]{android.R.attr.state_pressed},
                            new int[0]
                    }, new int[]{
                    Color.rgb(255, 128, 192),
                    Color.WHITE,
            }
            ));
        }
        if (v instanceof Button) {
            ((Button) v).setTextColor(new ColorStateList(
                    new int[][]{new int[]{android.R.attr.state_pressed},
                            new int[0]
                    }, new int[]{
                    Color.rgb(255, 128, 192),
                    Color.WHITE,
            }
            ));
        }*/

    }

    public static void setSelectorRoundedCorner(Context context, View v, int Stroke, int PrimarySolidColor,
                                                int PressedSolidColor, int PrimaryBorderColor, int PressedBOrderColor,
                                                int radius) {
        StateListDrawable states = new StateListDrawable();

        states.addState(new int[]{android.R.attr.state_pressed}, getRectangleBorder(context.getResources()
                        .getColor(PressedSolidColor), new float[]{radius, radius, radius, radius, radius, radius, radius, radius}, Stroke,
                context.getResources().getColor(PressedBOrderColor)));
        states.addState(new int[]{}, getRectangleBorder(context.getResources().getColor(
                PrimarySolidColor), new float[]{radius, radius, radius, radius, radius, radius, radius, radius}, Stroke,
                context.getResources().getColor(PrimaryBorderColor)));
        v.setBackgroundDrawable(states);

    }

    public static String getDeviceID(Context context) {
        String uuid = Settings.Secure.getString(context.getContentResolver(),
                Settings.Secure.ANDROID_ID);
        return uuid;
    }


    public static String getDevicetModel() {
        String model = Build.MODEL;
        return model;
    }


    public static String getManufacturer() {
        String manufacturer = Build.MANUFACTURER;
        return manufacturer;
    }

    public static String getSerialNumber() {
        String serial = Build.SERIAL;
        return serial;
    }

    public static String getOSVersion() {
        String osversion = Build.VERSION.RELEASE;
        return osversion;
    }


    public static String getDeviceName() {
        String manufacturer = Build.MANUFACTURER;
        String model = Build.MODEL;
        if (model.startsWith(manufacturer)) {
            return capitalize(model);
        }
        return capitalize(manufacturer) + " " + model;
    }

    private static String capitalize(String str) {
        if (TextUtils.isEmpty(str)) {
            return str;
        }
        char[] arr = str.toCharArray();
        boolean capitalizeNext = true;
        String phrase = "";
        for (char c : arr) {
            if (capitalizeNext && Character.isLetter(c)) {
                phrase += Character.toUpperCase(c);
                capitalizeNext = false;
                continue;
            } else if (Character.isWhitespace(c)) {
                capitalizeNext = true;
            }
            phrase += c;
        }
        return phrase;
    }


    public static String getAppVersion(Context context) {
        String currentVersion = "";
        PackageManager pm = context.getPackageManager();
        PackageInfo pInfo = null;

        try {
            pInfo = pm.getPackageInfo(context.getPackageName(), 0);

        } catch (PackageManager.NameNotFoundException e1) {
            e1.printStackTrace();
        }
        currentVersion = pInfo.versionName;
        return currentVersion;
    }

    public static String getAppVersionCode(Context context) {
        String currentVersionCode = "";
        PackageManager pm = context.getPackageManager();
        PackageInfo pInfo = null;

        try {
            pInfo = pm.getPackageInfo(context.getPackageName(), 0);

        } catch (PackageManager.NameNotFoundException e1) {
            e1.printStackTrace();
        }
        currentVersionCode = "" + pInfo.versionCode;
        return currentVersionCode;
    }

    public static String getAppPackageName(Context context) {
        String strPackageName = "";
        PackageManager pm = context.getPackageManager();
        PackageInfo pInfo = null;

        try {
            pInfo = pm.getPackageInfo(context.getPackageName(), 0);

        } catch (PackageManager.NameNotFoundException e1) {
            e1.printStackTrace();
        }
        strPackageName = pInfo.packageName;
        return strPackageName;
    }


    public static String getDeviceWifiMacAddress(Context context) {
        String macAddress = "";
        try {
            WifiManager wifiManager = (WifiManager) context.getSystemService(
                    Context.WIFI_SERVICE);
            WifiInfo wInfo = wifiManager.getConnectionInfo();
            macAddress = wInfo.getMacAddress();
            if (TextUtils.isEmpty(macAddress)) {
                macAddress = "";
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return macAddress;
    }



    public static String getSelectedOptionInABC(int value) {
        String strOption = "";
        switch (value) {
            case 1:
                strOption = "A";
                break;
            case 2:
                strOption = "B";
                break;
            case 3:
                strOption = "C";
                break;
            case 4:
                strOption = "D";
                break;
            case 5:
                strOption = "E";
                break;
            case 6:
                strOption = "F";
                break;
            case 7:
                strOption = "G";
                break;
            case 8:
                strOption = "H";
                break;
            case 9:
                strOption = "I";
                break;
            case 10:
                strOption = "J";
                break;
        }
        return strOption;
    }

    public static String getSelectedOptionInPQR(int value) {
        String strOption = "";
        switch (value) {
            case 1:
                strOption = "P";
                break;
            case 2:
                strOption = "Q";
                break;
            case 3:
                strOption = "R";
                break;
            case 4:
                strOption = "S";
                break;
            case 5:
                strOption = "T";
                break;
            case 6:
                strOption = "U";
                break;
            case 7:
                strOption = "V";
                break;
            case 8:
                strOption = "W";
                break;
            case 9:
                strOption = "X";
                break;
            case 10:
                strOption = "Y";
                break;
        }
        return strOption;
    }

    public static String getBooleanSelectedOption(int value) {
        String strOption = "";
        switch (value) {
            case 1:
                strOption = "True";
                break;
            case 0:
                strOption = "False";
                break;
        }
        return strOption;
    }

    public static boolean getBoolValueOfInteger(int value) {
        return value == 1 ? true : false;
    }


    // int 0 = present,-1 = past, 1 = future date
    public static int compareDate(String referenceDDMMYYYY) {
        Calendar c = Calendar.getInstance();
        Date today = c.getTime();
        SimpleDateFormat mFormatYYYYMMDD = new SimpleDateFormat("yyyy-MM-dd", Locale.ENGLISH);
        String strtoday = mFormatYYYYMMDD.format(today);
        try {
            return mFormatYYYYMMDD.parse(referenceDDMMYYYY).compareTo(mFormatYYYYMMDD.parse(strtoday));
        } catch (ParseException e) {
            e.printStackTrace();
        }
        return 0;
    }

    public static boolean checkCurrentTimeInBetweenTwoDate(String startTime, String EndTime) {
        SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd HH:mm", Locale.ENGLISH);
        Date min = null, max = null, today = null;
        Calendar c = Calendar.getInstance();

        try {
            today = dateFormat.parse(dateFormat.format(c.getTime()));
            c.setTime(dateFormat.parse(startTime));
            min = c.getTime();
            c.setTime(dateFormat.parse(EndTime));
            max = c.getTime();
        } catch (ParseException e) {
            e.printStackTrace();
        }
        return today.after(min) && today.before(max);
    }

    public static boolean isTimeOver(String EndTime) {
        SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd HH:mm", Locale.ENGLISH);
        Date max = null, today = null;
        Calendar c = Calendar.getInstance();

        try {
            today = dateFormat.parse(dateFormat.format(c.getTime()));
            c.setTime(dateFormat.parse(EndTime));
            max = c.getTime();
        } catch (ParseException e) {
            e.printStackTrace();
        }
        return today.after(max);
    }

    public static long getDateDiff(String strRefDate) {
        SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd HH:mm", Locale.ENGLISH);
        Calendar c = Calendar.getInstance();
        Date today = null, refDate = null;
        try {
            today = dateFormat.parse(dateFormat.format(c.getTime()));
            c.setTime(dateFormat.parse(strRefDate));
            refDate = c.getTime();
        } catch (ParseException e) {
            e.printStackTrace();
        }
        long timeOne = today.getTime();
        long timeTwo = refDate.getTime();
        long oneDay = 1000 * 60 * 60 * 24;
        long delta = (timeTwo - timeOne) / oneDay;

        if (delta > 0) {
            return delta;
        } else {
            delta *= -1;
            return delta;
        }
    }

    public static long getDateDiff(String strOneDate, String strTwoDate, String formator) {
        SimpleDateFormat dateFormat = new SimpleDateFormat(formator, Locale.ENGLISH);
        Calendar c = Calendar.getInstance();
        Date dtOne = null, dtTwo = null;
        try {
            c.setTime(dateFormat.parse(strOneDate));
            dtOne = c.getTime();
            c.setTime(dateFormat.parse(strTwoDate));
            dtTwo = c.getTime();
        } catch (ParseException e) {
            e.printStackTrace();
        }
        long timeOne = dtOne.getTime();
        long timeTwo = dtTwo.getTime();
        long oneDay = 1000 * 60 * 60 * 24;
        long delta = (timeTwo - timeOne) / oneDay;
        return delta;
    }

    public static long getDateTimeDiff(String strOneDate, String strTwoDate, String formator) {
        SimpleDateFormat dateFormat = new SimpleDateFormat(formator, Locale.ENGLISH);
        Calendar c = Calendar.getInstance();
        Date dtOne = null, dtTwo = null;
        try {
            c.setTime(dateFormat.parse(strOneDate));
            dtOne = c.getTime();
            c.setTime(dateFormat.parse(strTwoDate));
            dtTwo = c.getTime();
        } catch (ParseException e) {
            e.printStackTrace();
        }
        long timeOne = dtOne.getTime();
        long timeTwo = dtTwo.getTime();
        long delta = timeTwo - timeOne;
        return delta;
    }

    public static List<String> getDates(String strDateFrom, String strDateTo) {
        ArrayList<String> dates = new ArrayList<>();
        DateFormat df1 = new SimpleDateFormat("yyyy-MM-dd");

        Date date1 = null;
        Date date2 = null;

        try {
            date1 = df1.parse(strDateFrom);
            date2 = df1.parse(strDateTo);
        } catch (ParseException e) {
            e.printStackTrace();
        }

        Calendar cal1 = Calendar.getInstance();
        cal1.setTime(date1);


        Calendar cal2 = Calendar.getInstance();
        cal2.setTime(date2);

        while (!cal1.after(cal2)) {
            dates.add(df1.format(cal1.getTime()));
            cal1.add(Calendar.DATE, 1);
        }
        return dates;
    }


    public static String getUniqueID(String userCode, String option) {
        return option + "-" + userCode + "-" + new Date().getTime();
    }

    public static String getUniqueQuestionIDs(String userCode, String option, String questionCode) {
        return questionCode + "-" + option + "-" + userCode + "-" + new Date().getTime();
    }

    public static String getCurrentDateTime() {
        final SimpleDateFormat formatYYYYMMDD = new SimpleDateFormat("yyyy-MM-dd HH:mm");
        return formatYYYYMMDD.format(new Date());
    }

    public static String saveBitmap(Bitmap saveBitmap, String path, String fileName) {
        ByteArrayOutputStream bytes = new ByteArrayOutputStream();
        saveBitmap.compress(Bitmap.CompressFormat.JPEG, 100, bytes);
        FileOutputStream fo = null;


        try {
            if (createDirIfNotExists(path)) {
                File file = new File(path + File.separator + fileName);
                file.createNewFile();
                fo = new FileOutputStream(file);
                fo.write(bytes.toByteArray());
                fo.close();
                return file.getAbsolutePath();
            }
            return "";
        } catch (Exception e) {
            e.printStackTrace();
            return "";
        }
    }

    public static boolean createDirIfNotExists(String path) {
        boolean ret = true;
        File file = new File(path);
        if (!file.exists()) {
            if (!file.mkdirs()) {
                ret = false;
            }
        }
        return ret;
    }

    public static int getDurationInSec(String data) {
        int duration = 0;
        try {
            String[] tokens = data.split(":");
            int hours = Integer.parseInt(tokens[0]);
            int minutes = Integer.parseInt(tokens[1]);
            int seconds = Integer.parseInt(tokens[2]);
            duration = 3600 * hours + 60 * minutes + seconds;

        } catch (Exception e) {
        }
        return duration;
    }

    public static long getDurationInMilliSec(String data) {
        long duration = 0;
        if (!TextUtils.isEmpty(data)) {
            try {
                String[] tokens = data.split(":");
                int secondsToMs = Integer.parseInt(tokens[2]) * 1000;
                int minutesToMs = Integer.parseInt(tokens[1]) * 60000;
                int hoursToMs = Integer.parseInt(tokens[0]) * 3600000;
                duration = secondsToMs + minutesToMs + hoursToMs;

            } catch (Exception e) {
            }
        }
        return duration;

    }

    public static String downloadFile(String stUrl, String destnUrl) {
        String str = "fail";
        try {
            String strUrl = stUrl;
            URL url = new URL(strUrl);
            URLConnection conection = url.openConnection();
            conection.connect();
            String path = destnUrl;//Environment.getExternalStorageDirectory() + File.separator+"temp"+File.separator;
            if (createDirIfNotExists(path)) {
                String fileName = strUrl.substring(strUrl.lastIndexOf("/") + 1);
                File outputFile = new File(new File(path), fileName);
                FileOutputStream fos = new FileOutputStream(outputFile);
                InputStream input = new BufferedInputStream(url.openStream(), 8192);
                byte[] buffer = new byte[1024];
                int len1 = 0;
                while ((len1 = input.read(buffer)) != -1) {
                    fos.write(buffer, 0, len1);
                }
                // flushing output
                fos.flush();

                fos.close();
                input.close();
                str = path + fileName;
            }
        } catch (IOException e) {
            e.printStackTrace();
        }
        return str;
    }

    public static String downloadFile(String stUrl, String fileName, String destnUrl, String authKey) {
        String str = "fail";
        try {
            URL url = new URL(stUrl);
            URLConnection conection = url.openConnection();
            if (!authKey.isEmpty()) {
                conection.setRequestProperty("Authorization", "Bearer " + authKey);
            }
            conection.connect();
            String path = destnUrl;//Environment.getExternalStorageDirectory() + File.separator+"temp"+File.separator;
            if (createDirIfNotExists(path)) {
                File outputFile = new File(new File(path), fileName);
                if (outputFile.exists()) {
                    outputFile.delete();
                }
                outputFile.createNewFile();
                FileOutputStream fos = new FileOutputStream(outputFile);
                InputStream input = new BufferedInputStream(url.openStream(), 8192);
                byte[] buffer = new byte[1024];
                int len1 = 0;
                while ((len1 = input.read(buffer)) != -1) {
                    fos.write(buffer, 0, len1);
                }
                // flushing output
                fos.flush();

                fos.close();
                input.close();
                str = path + fileName;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return str;
    }

    public static String downloadBinary(String stUrl, String fileName, String destnUrl) {
        String str = "fail";
        FileOutputStream fos = null;
        InputStream input = null;
        try {
            URL url = new URL(stUrl);
            HttpURLConnection conection = (HttpURLConnection) url.openConnection();
            conection.connect();
            if (createDirIfNotExists(destnUrl)) {
                File outputFile = new File(new File(destnUrl), fileName);
                if (outputFile.exists()) {
                    outputFile.delete();
                }
                outputFile.createNewFile();
                fos = new FileOutputStream(outputFile);
                input = new BufferedInputStream(conection.getInputStream(), 8192);
                byte[] buffer = new byte[1024];
                int len1 = 0;
                while ((len1 = input.read(buffer)) != -1) {
                    fos.write(buffer, 0, len1);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            // flushing output
            try {
                if (fos != null) {
                    fos.flush();
                    fos.close();
                }
                if (input != null) {
                    input.close();
                }
            } catch (IOException e) {
                e.printStackTrace();
            }
            str = destnUrl + fileName;
        }
        return str;
    }


    public static boolean deleteDir(File dir) {
        if (dir.isDirectory()) {
            String[] children = dir.list();
            for (int i = 0; i < children.length; i++) {
                deleteDir(new File(dir, children[i]));
            }
            return dir.delete();
        } else {
            if (dir.exists()) {
                if (dir.delete()) {
                    Log.d("SAN", "file Deleted :" + dir.getAbsolutePath());
                    return true;
                } else {
                    Log.d("SAN", "file note Deleted :" + dir.getAbsolutePath());
                    return false;
                }
            }
            return false;
        }
        // The directory is now empty so delete it

    }

    public static boolean copyFileFromSourceToDestn(String sPath, String dPath, boolean isDeleteSourceDir) {
        try {
            FileInputStream fis = new FileInputStream(new File(sPath));
            File dir = new File(dPath);
            if (!dir.exists()) {
                dir.mkdirs();
            }
            File outfile = new File(dPath);
            outfile.delete();
            if (!outfile.exists()) {
                outfile.createNewFile();
            }
            FileOutputStream fos = new FileOutputStream(outfile);
            byte[] block = new byte[1000];
            int i;
            while ((i = fis.read(block)) != -1) {
                fos.write(block, 0, i);
            }
            fos.close();
            if (isDeleteSourceDir) {
                deleteDir(new File(sPath));
            }
            return true;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public static boolean copyBitmapToDestn(Bitmap bmp, String dPath) {
        File videoFile = new File(dPath);
        if (videoFile.exists()) {
            return true;
        } else {
            FileOutputStream out = null;
            try {
                out = new FileOutputStream(dPath);
                bmp.compress(Bitmap.CompressFormat.PNG, 100, out); // bmp is your Bitmap instance
                // PNG is a lossless format, the compression factor (100) is ignored
                return true;
            } catch (Exception e) {
                e.printStackTrace();
                return false;
            } finally {
                try {
                    if (out != null) {
                        out.close();
                    }
                } catch (IOException e) {
                    e.printStackTrace();
                    return false;
                }
            }
        }
    }

    public static Bitmap retriveVideoFrameFromVideo(String videoPath) throws Throwable {
        Bitmap bitmap = null;
        MediaMetadataRetriever mediaMetadataRetriever = null;
        try {
            mediaMetadataRetriever = new MediaMetadataRetriever();
            if (Build.VERSION.SDK_INT >= 14)
                mediaMetadataRetriever.setDataSource(videoPath, new HashMap<String, String>());
            else
                mediaMetadataRetriever.setDataSource(videoPath);
            //   mediaMetadataRetriever.setDataSource(videoPath);
            bitmap = mediaMetadataRetriever.getFrameAtTime();
        } catch (Exception e) {
            e.printStackTrace();
            throw new Throwable("Exception in retriveVideoFrameFromVideo(String videoPath)" + e.getMessage());

        } finally {
            if (mediaMetadataRetriever != null) {
                mediaMetadataRetriever.release();
            }
        }
        return bitmap;
    }

    public static boolean createTestHtmlFile(Context context, String data, String fileName) {
        boolean isSuccess = true;
        String filePath = context.getExternalFilesDir(null) + File.separator + "TEST" + File.separator
                + fileName;
        try {
            BufferedWriter writer;
            if (createDirIfNotExists(filePath)) {
                File testfile = new File(filePath);
                if (testfile.exists()) {
                    testfile.delete();
                }
                testfile.createNewFile();
                writer = new BufferedWriter(new FileWriter(testfile, true));
                writer.append(data);
                writer.close();
            }
        } catch (Exception ex) {
            ex.printStackTrace();
            isSuccess = false;
        }
        return isSuccess;
    }

    public static boolean saveFileDestination(String data, String fileName, boolean isDeleteExistingAndWrite) {
        boolean isSuccess = true;
        try {
            BufferedWriter writer;
            if (createDirIfNotExists(fileName)) {
                File testfile = new File(fileName);
                if (isDeleteExistingAndWrite) {
                    if (testfile.exists()) {
                        testfile.delete();
                    }
                    testfile.createNewFile();
                    writer = new BufferedWriter(new FileWriter(testfile, true));
                    writer.append(data);
                    writer.close();
                }

            }
        } catch (Exception ex) {
            ex.printStackTrace();
            isSuccess = false;
        }
        return isSuccess;
    }







    public static boolean checkKeyExists(Object obj, String key) {
        if (obj instanceof JSONObject && ((JSONObject) obj).has(key)) {
            return true;
        }
        return false;
    }


    static final String AB = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz";
    static SecureRandom rnd = new SecureRandom();


    public static boolean isExternalStorageDocument(Uri uri) {
        return "com.android.externalstorage.documents".equals(uri.getAuthority());
    }

    public static boolean isDownloadsDocument(Uri uri) {
        return "com.android.providers.downloads.documents".equals(uri.getAuthority());
    }

    public static boolean isMediaDocument(Uri uri) {
        return "com.android.providers.media.documents".equals(uri.getAuthority());
    }

    public static String getJsonDataFromFile(Context context, String filename) {
        StringBuilder buf = new StringBuilder();
        InputStream json = null;
        try {
            json = context.getAssets().open(filename);
            BufferedReader in =
                    new BufferedReader(new InputStreamReader(json, "UTF-8"));
            String str;

            while ((str = in.readLine()) != null) {
                buf.append(str);
            }
            in.close();
        } catch (IOException e) {
            e.printStackTrace();
        }
        return buf.toString();
    }



    public static boolean isDeviceDateDiffer(Date startDate, Date endDate) {
        boolean isDiffer = false;
        //milliseconds
        long different = endDate.getTime() - startDate.getTime();

        System.out.println("startDate : " + startDate);
        System.out.println("endDate : " + endDate);
        System.out.println("different : " + different);

        long secondsInMilli = 1000;
        long minutesInMilli = secondsInMilli * 60;
        long hoursInMilli = minutesInMilli * 60;
        long daysInMilli = hoursInMilli * 24;

        long elapsedDays = different / daysInMilli;
        different = different % daysInMilli;

        long elapsedHours = different / hoursInMilli;
        different = different % hoursInMilli;

        long elapsedMinutes = different / minutesInMilli;
        different = different % minutesInMilli;

        long elapsedSeconds = different / secondsInMilli;

       /* mTvTestTimeMessage.setVisibility(View.VISIBLE);
        mTvTestTimeMessage.setText(String.format( "%d days, %d hours, %d minutes, %d seconds%n",
                elapsedDays,
                Math.abs(elapsedHours), Math.abs(elapsedMinutes), Math.abs(elapsedSeconds)));*/
        if (elapsedDays > 0 || Math.abs(elapsedHours) > 2) {
            isDiffer = true;
        }

        return isDiffer;

    }



    public static String getFormatedQuestionNum(int num) {
        String strValue = String.format("%03d", num);
        return strValue;
    }


    public static void setProgressMessage(final String message) {
        try {
            if (mDialog != null && mDialog.isShowing()) {
                if (mProgresDetailMsg != null) {
                    mProgresDetailMsg.setText(message);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }


    public static void dismissDialog() {
        try {
            if (mDialog != null && mDialog.isShowing()) {
                mDialog.dismiss();
            }
            mDialog = null;
            mProgresDetailMsg = null;
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    // slide the view from below itself to the current position
    public static void slideUp(View view) {
        view.setVisibility(View.VISIBLE);
        TranslateAnimation animate = new TranslateAnimation(
                0,                 // fromXDelta
                0,                 // toXDelta
                view.getHeight(),  // fromYDelta
                0);                // toYDelta
        animate.setDuration(500);
        animate.setFillAfter(true);
        view.startAnimation(animate);
    }

    // slide the view from its current position to below itself
    public static void slideDown(View view) {
        TranslateAnimation animate = new TranslateAnimation(
                0,                 // fromXDelta
                0,                 // toXDelta
                0,                 // fromYDelta
                view.getHeight()); // toYDelta
        animate.setDuration(500);
        animate.setFillAfter(true);
        view.startAnimation(animate);
    }

    public static String formatSeconds(int timeInSeconds) {
        int secondsLeft = timeInSeconds % 3600 % 60;
        int minutes = (int) Math.floor(timeInSeconds % 3600 / 60);
        int hours = (int) Math.floor(timeInSeconds / 3600);

        String HH = hours < 10 ? "0" + String.valueOf(hours) : String.valueOf(hours);
        String MM = minutes < 10 ? "0" + String.valueOf(minutes) : String.valueOf(minutes);
        String SS = secondsLeft < 10 ? "0" + String.valueOf(secondsLeft) : String.valueOf(secondsLeft);

        return HH + ":" + MM + ":" + SS;
    }

    public static void openFile(String path, Context context) {
        File file = new File(path);
        MimeTypeMap map = MimeTypeMap.getSingleton();
        String ext = MimeTypeMap.getFileExtensionFromUrl(file.getName());
        String type = map.getMimeTypeFromExtension(ext);
        if (ext.equalsIgnoreCase("png")) {
            type = "image/jpeg";
        } else {
            if (type == null)
                type = "*/*";
        }
        Intent intent = new Intent(Intent.ACTION_VIEW);
        intent.setFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP | Intent.FLAG_ACTIVITY_NEW_TASK);
        Uri data = Uri.fromFile(file);
        intent.setDataAndType(data, type);
        intent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
        context.startActivity(intent);
    }

    public static void setProgressAnimate(ProgressBar pb, int progressTo, final TextView progressTextView, final Float tvProgressText) {
        int multiplyFactur = 100;
        pb.setMax(100 * multiplyFactur);
        ObjectAnimator animation = ObjectAnimator.ofInt(pb, "progress", pb.getProgress(), progressTo * multiplyFactur);
        if (progressTextView != null) {
            progressTextView.setVisibility(View.INVISIBLE);
            progressTextView.setText("" + tvProgressText + "%");
        }
        animation.addListener(new Animator.AnimatorListener() {
            @Override
            public void onAnimationStart(Animator animator) {

            }

            @Override
            public void onAnimationEnd(Animator animator) {
                if (progressTextView != null) {
                    progressTextView.setVisibility(View.VISIBLE);
                    progressTextView.setText("" + tvProgressText + "%");
                }
            }

            @Override
            public void onAnimationCancel(Animator animator) {

            }

            @Override
            public void onAnimationRepeat(Animator animator) {

            }
        });
        animation.setDuration(750);
        animation.setInterpolator(new DecelerateInterpolator());
        animation.start();
    }

    public static void setPerformanceProgressAnimate(ProgressBar pb, int progressTo, final TextView progressTextView, final int tvProgressText) {
        int multiplyFactur = 100;
        pb.setMax(100 * multiplyFactur);
        ObjectAnimator animation = ObjectAnimator.ofInt(pb, "progress", pb.getProgress(), progressTo * multiplyFactur);
        if (progressTextView != null) {
            progressTextView.setVisibility(View.INVISIBLE);
            if (tvProgressText == -1) {
                progressTextView.setText("NA");
            } else {
                progressTextView.setText("" + tvProgressText + "%");
            }

        }
        animation.addListener(new Animator.AnimatorListener() {
            @Override
            public void onAnimationStart(Animator animator) {

            }

            @Override
            public void onAnimationEnd(Animator animator) {
                if (progressTextView != null) {
                    progressTextView.setVisibility(View.VISIBLE);
                    if (tvProgressText == -1) {
                        progressTextView.setText("NA");
                    } else {
                        progressTextView.setText("" + tvProgressText + "%");
                    }
                }
            }

            @Override
            public void onAnimationCancel(Animator animator) {

            }

            @Override
            public void onAnimationRepeat(Animator animator) {

            }
        });
        animation.setDuration(750);
        animation.setInterpolator(new DecelerateInterpolator());
        animation.start();
    }

    public static void disabledCopyPastEditText(EditText editText, Context cntx) {
        if (!cntx.getResources().getBoolean(R.bool.is_copy_paste_enabled)) {
            editText.setCustomSelectionActionModeCallback(new ActionMode.Callback() {

                public boolean onPrepareActionMode(ActionMode mode, Menu menu) {
                    return false;
                }

                public void onDestroyActionMode(ActionMode mode) {
                }

                public boolean onCreateActionMode(ActionMode mode, Menu menu) {
                    return false;
                }

                public boolean onActionItemClicked(ActionMode mode, MenuItem item) {
                    return false;
                }
            });

            editText.setOnLongClickListener(new View.OnLongClickListener() {
                @Override
                public boolean onLongClick(View v) {
                    return true;
                }
            });
            editText.setLongClickable(false);
        }
    }


    public static ColorStateList selectorText(Context context, int normal, int pressed) {
        ColorStateList colorStates = new ColorStateList(
                new int[][]{
                        new int[]{android.R.attr.state_pressed},
                        new int[]{android.R.attr.state_checked},
                        new int[]{}
                },
                new int[]{
                        pressed,
                        pressed,
                        normal});
        return colorStates;
    }


    private static String applySymbolFont() {
        String strReturn = "";
 /*       int currentapiVersion = android.os.Build.VERSION.SDK_INT;
        if (currentapiVersion >= Build.VERSION_CODES.KITKAT) {*/
        strReturn = "@font-face {font-family:\"symbol\";" +
                "src: url(\"file:///android_asset/fonts/symbol.ttf\");}\n";
        strReturn = strReturn + "@font-face {font-family:\"Renfrew\";" +
                "src:url(\"file:///android_asset/fonts/RENFREWN.ttf\");}\n";
        strReturn = strReturn + "@font-face {font-family:\"Rupee Foradian\";" +
                "src: url(\"file:///android_asset/fonts/Rupee_Foradian_0.ttf\");}";
        //}
        return strReturn;
    }

public static  enum  EnumLikeDislike
{
    LIKE,
    DISLIKE,
    REMOVE_LIKE,
    REMOVE_DISLIKE,
    PROFILE,
    REPORT,
}
}
