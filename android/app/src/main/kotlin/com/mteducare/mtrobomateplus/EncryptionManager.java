package com.mteducare.mtrobomateplus;

import android.content.Context;

import org.jetbrains.annotations.NotNull;

import java.io.File;
import java.io.RandomAccessFile;
import java.util.UUID;

import javax.crypto.Cipher;
import javax.crypto.spec.IvParameterSpec;
import javax.crypto.spec.SecretKeySpec;


/**
 * Created by Sandeep Y. on 31/7/2017.
 * Copyright (c) 2017 MT EDUCARE PVT. LTD. All rights reserved.
 */
public class EncryptionManager {
    public static final int ENCRYPTION_BYTE_SIZE = 512;
    public static final int LIGHT_ENCRYPTION_SIZE = 128;
    public static final int STRONG_ENCRYPTION_SIZE = 512;

    /**
     * Used to Encrypt only the first portion of byte array supplied specified
     * by ENCRYPTION_BYTE_SIZE
     *
     * @param data byte array of complete file
     * @param key  Secret key
     */
    public static byte[] encryptHeader(byte[] data, String key, String strIV) throws Exception {
        byte[] header = new byte[ENCRYPTION_BYTE_SIZE];
        System.arraycopy(data, 0, header, 0, ENCRYPTION_BYTE_SIZE);
        byte[] body = new byte[data.length - ENCRYPTION_BYTE_SIZE];
        System.arraycopy(data, ENCRYPTION_BYTE_SIZE, body, 0, body.length);
        byte[] encrypted = encrypt(header, key, strIV);
        byte[] tempArray = new byte[encrypted.length + body.length];
        System.arraycopy(encrypted, 0, tempArray, 0, encrypted.length);
        System.arraycopy(body, 0, tempArray, encrypted.length, body.length);
        byte[] startByte = toBytes(encrypted.length);
        byte[] encryptedArray = new byte[tempArray.length + startByte.length];
        System.arraycopy(startByte, 0, encryptedArray, 0, startByte.length);
        System.arraycopy(tempArray, 0, encryptedArray, startByte.length, tempArray.length);
        return encryptedArray;
    }

    /**
     * Used to Encrypt the byte array supplied
     *
     * @param data byte array of complete file
     * @param key  Secret key
     */
    public static byte[] encrypt(byte[] data, String key, String strIV) throws Exception {
        key = keyPadding(key);
        strIV = keyPadding(strIV);
        SecretKeySpec skeySpec = new SecretKeySpec(key.getBytes(), "AES");
        byte[] iv = strIV.getBytes();
        IvParameterSpec ivspec = new IvParameterSpec(iv);
        Cipher cipher = Cipher.getInstance("AES/CBC/PKCS7Padding");
        cipher.init(Cipher.ENCRYPT_MODE, skeySpec, ivspec);
        byte[] encrypted = cipher.doFinal(data);
        return encrypted;
    }

    public static String getHexString(byte[] b) throws Exception {
        String result = "";
        for (int i = 0; i < b.length; i++) {
            result += Integer.toString((b[i] & 0xff) + 0x100, 16).substring(1);
        }
        return result;
    }

    public static File decryptHeader(Context context, String path, String key, String strIV) throws Exception {

        String rand = UUID.randomUUID().toString();
        rand = rand.replace("-", "");

        File outputDir = context.getCacheDir(); // context being the Activity pointer
        File mediaFile = File.createTempFile(rand, "dat", outputDir);

        if (mediaFile.exists()) {
            mediaFile.delete();
        }
        mediaFile.createNewFile();
        RandomAccessFile rfile = new RandomAccessFile(path, "r");
        RandomAccessFile wfile = new RandomAccessFile(mediaFile, "rw");
        try {
            mediaFile.deleteOnExit();
            byte[] startByte = new byte[4];
            rfile.read(startByte, 0, startByte.length);
            int headerSize = byteArrayToInt(startByte, 0);
            byte[] header = new byte[headerSize];
            rfile.seek(startByte.length);
            rfile.read(header, 0, headerSize);
            System.gc();
            byte[] decrypted = decrypt(header, key, strIV);
            System.gc();
            byte[] body = new byte[(int) (rfile.length() - (headerSize + startByte.length))];
            rfile.seek(headerSize + startByte.length);
            rfile.read(body, 0, body.length);
            System.gc();
            wfile.write(decrypted);
            wfile.write(body);
            decrypted = null;
            body = null;
            System.gc();
            rfile.close();
            wfile.close();
        } catch (Exception e) {
            rfile.close();
            wfile.close();
            throw e;
        }
        return mediaFile;
    }

    /**
     * Used to Decrypt the byte array supplied
     *
     * @param data byte array of complete file
     * @param key  Secret key
     */
    public static byte[] decrypt(byte[] data, String key, String striv) throws Exception {
        key = keyPadding(key);
        striv = keyPadding(striv);
        SecretKeySpec skeySpec = new SecretKeySpec(key.getBytes(), "AES");
        byte[] iv = striv.getBytes();
        IvParameterSpec ivspec = new IvParameterSpec(iv);
        Cipher cipher = Cipher.getInstance("AES/CBC/PKCS7Padding");
        cipher.init(Cipher.DECRYPT_MODE, skeySpec, ivspec);
        byte[] decrypted = cipher.doFinal(data);
        return decrypted;
    }

    /**
     * Used to Convert int to byte
     *
     * @param i integer to convert
     */
    private static byte[] toBytes(int i) {
        byte[] result = new byte[4];
        result[0] = (byte) (i >> 24);
        result[1] = (byte) (i >> 16);
        result[2] = (byte) (i >> 8);
        result[3] = (byte) (i);
        return result;
    }

    /**
     * Used to Convert byte to int
     *
     * @param b      byte array to convert to int
     * @param offset offset for byte array
     */
    public static int byteArrayToInt(byte[] b, int offset) {
        int value = 0;
        for (int i = 0; i < 4; i++) {
            int shift = (4 - 1 - i) * 8;
            value += (b[i + offset] & 0x000000FF) << shift;
        }
        return value;
    }

    public static String keyPadding(String isbnandfilename) {
        StringBuilder sb = new StringBuilder(isbnandfilename);
        if (sb.length() < 16) {
            while (sb.length() < 16) {
                sb.append("0");
            }
            return sb.toString();
        } else {
            return sb.substring(0, 16);
        }
    }

}
