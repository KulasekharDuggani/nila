import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../models/nila_referral.dart';

class NilaReferralService {
  static const String _referralKey =
      'nila_referral';

  static const String _referralBaseUrl =
      'https://nila.app/r/';

  final Uuid _uuid = const Uuid();

  Future<NilaReferral> getOrCreateReferral() async {
    final prefs =
        await SharedPreferences.getInstance();

    final raw =
        prefs.getString(_referralKey);

    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded =
            jsonDecode(raw);

        return NilaReferral.fromJson(
          Map<String, dynamic>.from(decoded),
        );
      } catch (_) {
        // Generate a new referral if
        // stored data is invalid.
      }
    }

    final referralCode =
        _generateReferralCode();

    final referral =
        NilaReferral(
      referralCode: referralCode,
      referralLink:
          '$_referralBaseUrl$referralCode',
      createdAt: DateTime.now(),
    );

    await prefs.setString(
      _referralKey,
      jsonEncode(
        referral.toJson(),
      ),
    );

    return referral;
  }

  String _generateReferralCode() {
    final raw =
        _uuid.v4()
            .replaceAll('-', '')
            .toUpperCase();

    return 'NILA-${raw.substring(0, 10)}';
  }
}