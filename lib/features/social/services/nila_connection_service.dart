import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../models/nila_connection.dart';

class NilaConnectionService {
  static const String _connectionsKey = 'nila_connections';

  final Uuid _uuid = const Uuid();

  Future<List<NilaConnection>> getConnections() async {
    final prefs = await SharedPreferences.getInstance();

    final raw = prefs.getString(_connectionsKey);

    if (raw == null || raw.isEmpty) {
      return [];
    }

    try {
      final decoded = jsonDecode(raw);

      if (decoded is List) {
        return decoded
            .map(
              (item) => NilaConnection.fromJson(
                Map<String, dynamic>.from(item as Map),
              ),
            )
            .toList();
      }
    } catch (_) {
      // Return an empty list if stored data is invalid.
    }

    return [];
  }

  Future<void> _saveConnections(
    List<NilaConnection> connections,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _connectionsKey,
      jsonEncode(
        connections
            .map((connection) => connection.toJson())
            .toList(),
      ),
    );
  }

  Future<NilaConnection?> sendRequest({
    required String requesterUserId,
    required String recipientUserId,
  }) async {
    final connections = await getConnections();

    final existing = connections.where((connection) {
      final samePair =
          (connection.requesterUserId == requesterUserId &&
                  connection.recipientUserId == recipientUserId) ||
              (connection.requesterUserId == recipientUserId &&
                  connection.recipientUserId == requesterUserId);

      return samePair &&
          connection.status != NilaConnectionStatus.declined;
    }).toList();

    if (existing.isNotEmpty) {
      return null;
    }

    final now = DateTime.now();

    final connection = NilaConnection(
      id: _uuid.v4(),
      requesterUserId: requesterUserId,
      recipientUserId: recipientUserId,
      status: NilaConnectionStatus.pending,
      createdAt: now,
      modifiedAt: now,
    );

    connections.add(connection);

    await _saveConnections(connections);

    return connection;
  }

  Future<void> withdrawRequest(
    String connectionId,
  ) async {
    final connections = await getConnections();

    connections.removeWhere(
      (connection) => connection.id == connectionId,
    );

    await _saveConnections(connections);
  }

  Future<void> updateStatus({
    required String connectionId,
    required NilaConnectionStatus status,
  }) async {
    final connections = await getConnections();

    final index = connections.indexWhere(
      (connection) => connection.id == connectionId,
    );

    if (index == -1) {
      return;
    }

    connections[index] = connections[index].copyWith(
      status: status,
      modifiedAt: DateTime.now(),
    );

    await _saveConnections(connections);
  }

  Future<void> acceptRequest(
    String connectionId,
  ) async {
    await updateStatus(
      connectionId: connectionId,
      status: NilaConnectionStatus.accepted,
    );
  }

  Future<void> declineRequest(
    String connectionId,
  ) async {
    await updateStatus(
      connectionId: connectionId,
      status: NilaConnectionStatus.declined,
    );
  }

  Future<void> blockConnection(
    String connectionId,
  ) async {
    await updateStatus(
      connectionId: connectionId,
      status: NilaConnectionStatus.blocked,
    );
  }

  /// Removes a specific connection completely.
  Future<void> removeConnection(
    String connectionId,
  ) async {
    final connections = await getConnections();

    connections.removeWhere(
      (connection) => connection.id == connectionId,
    );

    await _saveConnections(connections);
  }

  /// Removes every connection between two users.
  Future<void> removeConnectionBetweenUsers({
    required String userIdA,
    required String userIdB,
  }) async {
    final connections = await getConnections();

    connections.removeWhere(
      (connection) {
        final samePair =
            (connection.requesterUserId == userIdA &&
                    connection.recipientUserId == userIdB) ||
                (connection.requesterUserId == userIdB &&
                    connection.recipientUserId == userIdA);

        return samePair;
      },
    );

    await _saveConnections(connections);
  }

  Future<void> clearConnections() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_connectionsKey);
  }
}