
import 'package:encrypt/encrypt.dart';

class EncryptionService {
  final IV _iv;
  final Encrypter _encrypter;

  EncryptionService(String keyString) 
      : _iv = IV.fromLength(16), // IV must be 16 bytes for AES
        _encrypter = Encrypter(AES(Key.fromUtf8(keyString.padRight(32, ' ').substring(0, 32))));

  String encrypt(String plainText) {
    final encrypted = _encrypter.encrypt(plainText, iv: _iv);
    return encrypted.base64;
  }

  String decrypt(String encryptedText) {
    final encrypted = Encrypted.fromBase64(encryptedText);
    final decrypted = _encrypter.decrypt(encrypted, iv: _iv);
    return decrypted;
  }
}
