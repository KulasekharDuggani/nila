import 'package:flutter/material.dart';

import '../../core/security/nila_auth_service.dart';
import '../../core/security/secure_storage_service.dart';
import '../home/nila_home_screen.dart';
import '../onboarding/state/onboarding_controller.dart';
import '../onboarding/welcome_screen.dart';
import 'pin_unlock_screen.dart';
import '../social/services/nila_identity_service.dart';

class SecurityGate extends StatefulWidget {
  const SecurityGate({super.key});

  @override
  State<SecurityGate> createState() => _SecurityGateState();
}

class _SecurityGateState extends State<SecurityGate> {
  final SecureStorageService secureStorage =
      SecureStorageService();

  final NilaIdentityService nilaIdentityService =
      NilaIdentityService();

  final OnboardingController controller =
      OnboardingController();

  bool? hasPin;
  bool isUnlocked = false;

  @override
  void initState() {
    super.initState();
    _checkSecurity();
  }

  Future<void> _checkSecurity() async {
    await nilaIdentityService.getOrCreateUserId();

    final nilaId = await nilaIdentityService.getOrCreateNilaId();

    debugPrint('NILA: User ID = ${await nilaIdentityService.getOrCreateUserId()}');
    debugPrint('NILA: NILA ID = $nilaId');
    
    final pinExists = await secureStorage.hasPin();

    debugPrint('NILA: PIN exists = $pinExists');

    if (!pinExists) {
      if (!mounted) {
        return;
      }

      setState(() {
        hasPin = false;
      });

      return;
    }

    final name =
        await secureStorage.getAssistantName();

    final pronunciation =
        await secureStorage.getPronunciation();

    final personality =
        await secureStorage.getPersonality();

    debugPrint(
      'NILA: stored assistant name = $name',
    );

    debugPrint(
      'NILA: stored pronunciation = $pronunciation',
    );

    debugPrint(
      'NILA: stored personality = $personality',
    );

    if (name != null &&
        pronunciation != null &&
        personality != null) {
      controller.setAssistantName(name);
      controller.setPronunciation(
        pronunciation,
      );
      controller.setPersonality(
        personality,
      );

      debugPrint(
        'NILA: configuration loaded into controller.',
      );
    } else {
      debugPrint(
        'NILA: assistant configuration is incomplete.',
      );
    }

    if (!mounted) {
      return;
    }

    setState(() {
      hasPin = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (hasPin == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (hasPin == true) {
      if (isUnlocked || NilaAuthService.instance.authenticatedThisLaunch) {
        return NilaHomeScreen(controller: controller);
      }
      return PinUnlockScreen(
        onUnlocked: () {
          if (!mounted) return;
          setState(() {
            isUnlocked = true;
          });
        },
      );
    }

    return WelcomeScreen(
      controller: controller,
    );
  }
}