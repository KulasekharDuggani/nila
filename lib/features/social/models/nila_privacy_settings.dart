class NilaPrivacySettings {
  final bool discoverable;
  final bool contactDiscovery;
  final bool searchableByUsername;
  final bool allowConnectionRequests;
  final bool protectedAccount;

  const NilaPrivacySettings({
    this.discoverable = true,
    this.contactDiscovery = true,
    this.searchableByUsername = true,
    this.allowConnectionRequests = true,
    this.protectedAccount = false,
  });

  NilaPrivacySettings copyWith({
    bool? discoverable,
    bool? contactDiscovery,
    bool? searchableByUsername,
    bool? allowConnectionRequests,
    bool? protectedAccount,
  }) {
    return NilaPrivacySettings(
      discoverable: discoverable ?? this.discoverable,
      contactDiscovery:
          contactDiscovery ?? this.contactDiscovery,
      searchableByUsername:
          searchableByUsername ?? this.searchableByUsername,
      allowConnectionRequests:
          allowConnectionRequests ?? this.allowConnectionRequests,
      protectedAccount:
          protectedAccount ?? this.protectedAccount,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'discoverable': discoverable,
      'contactDiscovery': contactDiscovery,
      'searchableByUsername': searchableByUsername,
      'allowConnectionRequests': allowConnectionRequests,
      'protectedAccount': protectedAccount,
    };
  }

  factory NilaPrivacySettings.fromJson(
    Map<String, dynamic> json,
  ) {
    return NilaPrivacySettings(
      discoverable:
          json['discoverable'] as bool? ?? true,
      contactDiscovery:
          json['contactDiscovery'] as bool? ?? true,
      searchableByUsername:
          json['searchableByUsername'] as bool? ?? true,
      allowConnectionRequests:
          json['allowConnectionRequests'] as bool? ?? true,
      protectedAccount:
          json['protectedAccount'] as bool? ?? false,
    );
  }
}