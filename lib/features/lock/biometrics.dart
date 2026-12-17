import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

/// Fingerprint or face unlock. Swapped out in tests.
abstract interface class Biometrics {
  /// The phone has a fingerprint or face set up.
  Future<bool> available();

  /// Asks for it. False if it failed, was cancelled or isn't there.
  Future<bool> check(String reason);
}

class PhoneBiometrics implements Biometrics {
  final _auth = LocalAuthentication();

  @override
  Future<bool> available() async {
    try {
      return await _auth.canCheckBiometrics &&
          (await _auth.getAvailableBiometrics()).isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> check(String reason) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: true,
      );
    } catch (_) {
      // No sensor, locked out after too many tries, or cancelled: the PIN
      // still works.
      return false;
    }
  }
}

final biometricsProvider = Provider<Biometrics>((ref) => PhoneBiometrics());
