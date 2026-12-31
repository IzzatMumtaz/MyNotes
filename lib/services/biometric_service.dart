import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';

class AuthResult {
  const AuthResult({required this.success, this.message});

  final bool success;
  final String? message;
}

class BiometricService {
  BiometricService._internal();

  static final BiometricService instance = BiometricService._internal();

  final LocalAuthentication _auth = LocalAuthentication();

  Future<bool> isDeviceSupported() async {
    try {
      return await _auth.isDeviceSupported();
    } on PlatformException {
      return false;
    } on LocalAuthException {
      return false;
    }
  }

  Future<bool> canCheckBiometrics() async {
    try {
      return await _auth.canCheckBiometrics;
    } on PlatformException {
      return false;
    } on LocalAuthException {
      return false;
    }
  }

  Future<bool> canAuthenticate() async {
    try {
      final bool supported = await _auth.isDeviceSupported();
      final bool canCheck = await _auth.canCheckBiometrics;
      return supported || canCheck;
    } on PlatformException {
      return false;
    } on LocalAuthException {
      return false;
    }
  }

  Future<AuthResult> authenticate({
    bool biometricOnly = false,
    String reason = 'Verifikasi identitas untuk membuka MyNotes',
  }) async {
    try {
      final bool didAuthenticate = await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: biometricOnly,
        sensitiveTransaction: true,
        persistAcrossBackgrounding: true,
        authMessages: const <AuthMessages>[
          AndroidAuthMessages(
            signInTitle: 'Buka MyNotes',
            signInHint: 'Sentuh sensor sidik jari atau pindai wajah',
            cancelButton: 'Batal',
          ),
        ],
      );

      if (didAuthenticate) {
        return const AuthResult(success: true);
      }
      return const AuthResult(
        success: false,
        message: 'Autentikasi gagal. Silakan coba lagi.',
      );
    } on LocalAuthException catch (e) {
      return AuthResult(success: false, message: _mapLocalAuthError(e));
    } on PlatformException catch (e) {
      return AuthResult(
        success: false,
        message: e.message ?? 'Autentikasi tidak dapat dilakukan saat ini.',
      );
    }
  }

  String _mapLocalAuthError(LocalAuthException e) {
    switch (e.code) {
      case LocalAuthExceptionCode.noBiometricHardware:
      case LocalAuthExceptionCode.biometricHardwareTemporarilyUnavailable:
        return 'Perangkat tidak mendukung sensor biometrik.';
      case LocalAuthExceptionCode.noBiometricsEnrolled:
        return 'Belum ada data biometrik yang terdaftar di perangkat ini.';
      case LocalAuthExceptionCode.noCredentialsSet:
        return 'Atur kunci layar (PIN/pola/biometrik) di pengaturan perangkat terlebih dahulu.';
      case LocalAuthExceptionCode.temporaryLockout:
      case LocalAuthExceptionCode.biometricLockout:
        return 'Terlalu banyak percobaan gagal. Gunakan PIN / Pola Perangkat.';
      case LocalAuthExceptionCode.userCanceled:
      case LocalAuthExceptionCode.systemCanceled:
      case LocalAuthExceptionCode.timeout:
        return 'Autentikasi dibatalkan. Sentuh untuk mencoba lagi.';
      default:
        return e.description ?? 'Autentikasi gagal. Silakan coba lagi.';
    }
  }
}
