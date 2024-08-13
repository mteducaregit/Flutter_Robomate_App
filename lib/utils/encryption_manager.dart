import 'dart:convert';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';

class EncryptionManager {
  static final EncryptionManager instance = EncryptionManager();

  Uint8List? decodeBase64(String base64String) {
    try {
      String normalizedBase64 = base64.normalize(base64String);
      return base64Decode(normalizedBase64);
    } catch (e) {
      print('Base64 decoding failed: $e');
      return null;
    }
  }
  Uint8List encrypt(Uint8List data, String key, String strIV) {
    key = keyPadding(key);
    strIV = keyPadding(strIV);
    final keyBytes = Uint8List.fromList(utf8.encode(key));
    final iv = Uint8List.fromList(utf8.encode(strIV));
    final cipher = CBCBlockCipher(AESFastEngine())
      ..init(true, ParametersWithIV(KeyParameter(keyBytes), iv));

    PaddedBlockCipherImpl paddedCipher =
        PaddedBlockCipherImpl(PKCS7Padding(), cipher);
    Uint8List encrypted = paddedCipher.process(data);
    return encrypted;
  }

  Uint8List decrypt(Uint8List data, String key, String striv) {
    key = keyPadding(key);
    striv = keyPadding(striv);

    final keyBytes = Uint8List.fromList(utf8.encode(key));
    final iv = Uint8List.fromList(utf8.encode(striv));

    final skeySpec = KeyParameter(keyBytes);

    final cipher = CBCBlockCipher(AESFastEngine());
    cipher.init(
      false, // false for decryption
      ParametersWithIV(skeySpec, iv),
    );

    return cipher.process(data);

/*    key = keyPadding(key);
    striv = keyPadding(striv);

    var skeySpec = SecretKey(utf8.encode(key));
    var iv = utf8.encode(striv);
    var ivspec = IV(iv);

    var cipher = Encrypter(AES(skeySpec, mode: AESMode.cbc));

    return cipher.decrypt(data, iv: ivspec);*/
  }

  String keyPadding(String key) {
    if (key.length < 16) {
      while (key.length < 16) {
        key += '0';
      }
      return key;
    } else {
      return key.substring(0, 16);
    }
  }

  String encodeString(String strplain) {
    String escapedString = "";
    try {
      escapedString = Uri.encodeFull(strplain);
    } catch (e) {
      // Handle exception if needed
    }
    return escapedString;
  }
}
