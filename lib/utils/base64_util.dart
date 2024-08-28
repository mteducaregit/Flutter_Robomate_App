import 'dart:convert';
import 'dart:typed_data';

import 'package:encrypt/encrypt.dart';

import '../helpers/app_logger.dart';

class Base64Utils {
  // encode a String to Base64
  static String encodeString(String data) {
    return base64Encode(utf8.encode(data));
  }

  //decode a Base64 string back to a normal String
  static String decodeString(String base64Data) {
    return utf8.decode(base64Decode(base64Data));
  }

  // encode a byte array (Uint8List) to Base64
  static String encodeBytes(Uint8List byteData) {
    return base64Encode(byteData);
  }

  // decode a Base64 string back to a byte array (Uint8List)
  static Uint8List decodeBytes(String base64Data) {
    return base64Decode(base64Data);
  }

  // decode a Base64 String to a byte array ( URL )
  static Future<Uint8List?> decodeBase64Image(String base64String) async {
    try {
      // Print the Base64 string to verify it's correct
      AppLogger.debug(tag: "k.Base64 String", message:  base64String);
      // Remove any potential whitespace or line breaks
      base64String = base64String.replaceAll(RegExp(r'\s+'), '');

      // Ensure the string length is a multiple of 4 by adding necessary padding
      while (base64String.length % 4 != 0) {
        base64String += '=';
      }

      // Decode the Base64 string to a byte array
      Uint8List decodedData = base64Decode(base64String);
      // Print the decoded byte array to ensure it's not null
      AppLogger.debug(tag: "k.Decoded byte array:", message:  decodedData);

      return decodedData;
    } catch (e) {
      AppLogger.debug(tag: "k.Error decoding Base64 string", message: e);
      return null;
    }
  }


  // todo:
  static String? encryption(String datas, String? strIV, String? key) {
    if (datas == null || strIV == null || key == null) return null;
 var data ="";
    try {
      // Decode the base64-encoded data
      data=datas;
    //  data=datas.replaceAll(RegExp(r'\s+'), '');
    /*  while (data.length % 4 != 0) {
        data += '=';
      }*/

      // Decode the base64-encoded data
      final byteResponse = base64.decode(data);

      // Decrypt the data
      final keyBytes = Key.fromUtf8(keyPadding(key));
      final ivBytes = IV.fromUtf8(keyPadding(strIV));
    //  IV.allZerosOfLength(16);

      final encrypter = Encrypter(AES(keyBytes, mode: AESMode.cbc));

      final decryptedBytes = encrypter.decryptBytes(
        Encrypted(byteResponse),
        iv: ivBytes,
      );

      // Convert decrypted bytes to a string
      final strDecResponse = utf8.decode(decryptedBytes, allowMalformed: true);

      return strDecResponse;
    } catch (e) {
      print("Error during encryption: $e");
      return null;
    }
  }

  static Future<String?> callDartEncryption(String url,  String iv,String key) async {
    AppLogger.debug(tag: "linn.64.url", message: url);
    try {
      // Encrypt the URL (or any other string) using Dart code
      final encryptedData = encryption(url, iv, key);

      if (encryptedData != null) {
        // Return the encrypted data as a Uint8List
        return encryptedData;

          //Uint8List.fromList(utf8.encode(encryptedData));
      }
    } catch (e) {
      AppLogger.log("Error in callDartEncryption: -->" + e.toString());
    }
    return null;
  }

  static Future<Uint8List?> callUrlBase64(String url) async {
    AppLogger.debug(tag: "linn.64.url", message: url);
    try {
      // Encode the URL to Base64
      final encodedUrl = base64.encode(utf8.encode(url));

      // Return the encoded URL as a Uint8List
      return Uint8List.fromList(utf8.encode(encodedUrl));
    } catch (e) {
      AppLogger.log("Error in callUrlBase64: -->" + e.toString());
    }
    return null;
  }
  static String keyPadding(String isbnAndFilename) {
    StringBuffer sb = StringBuffer(isbnAndFilename);
    if (sb.length < 16) {
      while (sb.length < 16) {
        sb.write('0');
      }
      return sb.toString();
    } else {
      return sb.toString().substring(0, 16);
    }
  }

}
