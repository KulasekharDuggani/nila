class NilaReferral {
  final String referralCode;
  final String referralLink;
  final DateTime createdAt;

  const NilaReferral({
    required this.referralCode,
    required this.referralLink,
    required this.createdAt,
  });

  NilaReferral copyWith({
    String? referralCode,
    String? referralLink,
    DateTime? createdAt,
  }) {
    return NilaReferral(
      referralCode: referralCode ?? this.referralCode,
      referralLink: referralLink ?? this.referralLink,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'referralCode': referralCode,
      'referralLink': referralLink,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory NilaReferral.fromJson(
    Map<String, dynamic> json,
  ) {
    return NilaReferral(
      referralCode: json['referralCode'] as String,
      referralLink: json['referralLink'] as String,
      createdAt: DateTime.parse(
        json['createdAt'] as String,
      ),
    );
  }
}