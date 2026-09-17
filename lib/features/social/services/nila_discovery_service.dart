import '../models/nila_discovery_user.dart';

class NilaDiscoveryService {

  Future<NilaDiscoveryUser?> getUserById(String userId) async {
    const users = <NilaDiscoveryUser>[
      NilaDiscoveryUser(
        userId: 'demo-user-001',
        nilaId: 'NILA-DEMO001',
        username: 'nila_demo',
        displayName: 'NILA Demo',
      ),
    ];

    for (final user in users) {
      if (user.userId == userId) {
        return user;
      }
    }

    return null;
  }

  Future<List<NilaDiscoveryUser>> searchUsers(
    String query,
  ) async {
    final normalizedQuery =
        query.trim().toLowerCase();

    if (normalizedQuery.isEmpty) {
      return [];
    }

    // Temporary local prototype user.
    // Cross-device discovery will be connected
    // to the NILA backend later.
    const users = <NilaDiscoveryUser>[
      NilaDiscoveryUser(
        userId: 'demo-user-001',
        nilaId: 'NILA-DEMO001',
        username: 'nila_demo',
        displayName: 'NILA Demo',
      ),
    ];

    return users.where((user) {
      final username =
          user.username.toLowerCase();

      final nilaId =
          user.nilaId.toLowerCase();

      return username == normalizedQuery ||
          username == normalizedQuery.replaceFirst('@', '') ||
          nilaId == normalizedQuery;
    }).toList();
  }
}