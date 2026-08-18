import 'package:local_auth/local_auth.dart';
import 'package:flutter/services.dart';

class BiometricAuthService {
  final LocalAuthentication _auth = LocalAuthentication();

  Future<bool> canCheckBiometrics() async {
    try {
      return await _auth.canCheckBiometrics || await _auth.isDeviceSupported();
    } on PlatformException catch (e) {
      print('Error checking biometrics: $e');
      return false;
    }
  }

  Future<bool> authenticate() async {
    final bool canAuthenticateWithBiometrics = await canCheckBiometrics();
    if (!canAuthenticateWithBiometrics) {
      return false;
    }

    try {
      return await _auth.authenticate(
        localizedReason: 'Please authenticate to cast your vote securely',
        biometricOnly: true,
        persistAcrossBackgrounding: true,
      );
    } on PlatformException catch (e) {
      print('Error during authentication: $e');
      return false;
    } catch (e) {
      print('Error during authentication: $e');
      return false;
    }
  }
}
