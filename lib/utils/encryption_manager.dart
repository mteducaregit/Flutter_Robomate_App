import 'dart:convert';
import 'dart:typed_data';
import 'package:pointycastle/export.dart';
import 'package:pointycastle/paddings/pkcs7.dart';

class EncryptionManager {
  static final EncryptionManager instance = EncryptionManager();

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
}
