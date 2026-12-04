import 'package:flutter/material.dart';

import '../../app/theme/nila_colors.dart';
import '../../app/theme/nila_spacing.dart';
import '../../app/theme/nila_text_style.dart';
import 'models/nila_connection.dart';
import 'services/nila_connection_service.dart';
import 'nila_user_discovery_screen.dart';
import 'screens/nila_circles_screen.dart';

class NilaConnectionsScreen extends StatefulWidget {
  const NilaConnectionsScreen({super.key});

  @override
  State<NilaConnectionsScreen> createState() =>
      _NilaConnectionsScreenState();
}

class _NilaConnectionsScreenState
    extends State<NilaConnectionsScreen> {
  final NilaConnectionService _service =
      NilaConnectionService();

  List<NilaConnection> _connections = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadConnections();
  }

  Future<void> _loadConnections() async {
    final connections =
        await _service.getConnections();

    if (!mounted) {
      return;
    }

    setState(() {
      _connections = connections;
      _isLoading = false;
    });
  }

  List<NilaConnection> get _pendingRequests {
    return _connections
        .where(
          (connection) =>
              connection.status ==
              NilaConnectionStatus.pending,
        )
        .toList();
  }

  List<NilaConnection> get _acceptedConnections {
    return _connections
        .where(
          (connection) =>
              connection.status ==
              NilaConnectionStatus.accepted,
        )
        .toList();
  }

  Future<void> _updateStatus(
    String connectionId,
    NilaConnectionStatus status,
  ) async {
    await _service.updateStatus(
      connectionId: connectionId,
      status: status,
    );

    await _loadConnections();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NilaColors.background,
      appBar: AppBar(
        title: const Text('Connections'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const NilaCirclesScreen(),
                ),
              );
            },
            tooltip: 'Circles',
            icon: const Icon(
              Icons.circle_outlined,
            ),
          ),

          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      const NilaUserDiscoveryScreen(),
                ),
              ).then((_) {
                _loadConnections();
              });
            },
            tooltip: 'Find People',
            icon: const Icon(
              Icons.person_search_outlined,
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : ListView(
              physics: const BouncingScrollPhysics(
                parent:
                    AlwaysScrollableScrollPhysics(),
              ),
              padding: const EdgeInsets.fromLTRB(
                NilaSpacing.md,
                NilaSpacing.md,
                NilaSpacing.md,
                100,
              ),
              children: [
                 Text(
                  'People you connect with on NILA.',
                  style: NilaTextStyles.body,
                ),

                const SizedBox(
                  height: NilaSpacing.lg,
                ),

                const _SectionHeader(
                  icon:
                      Icons.person_add_alt_1_outlined,
                  title: 'Connection Requests',
                ),

                const SizedBox(
                  height: NilaSpacing.sm,
                ),

                if (_pendingRequests.isEmpty)
                  const _EmptyState(
                    icon:
                        Icons.mark_email_unread_outlined,
                    title:
                        'No pending requests',
                    subtitle:
                        'Connection requests you receive '
                        'will appear here.',
                  )
                else
                  ..._pendingRequests.map(
                    (connection) => _RequestCard(
                      connection: connection,
                      onAccept: () =>
                          _updateStatus(
                        connection.id,
                        NilaConnectionStatus.accepted,
                      ),
                      onDecline: () =>
                          _updateStatus(
                        connection.id,
                        NilaConnectionStatus.declined,
                      ),
                    ),
                  ),

                const SizedBox(
                  height: NilaSpacing.xl,
                ),

                const _SectionHeader(
                  icon: Icons.people_outline,
                  title: 'My Connections',
                ),

                const SizedBox(
                  height: NilaSpacing.sm,
                ),

                if (_acceptedConnections.isEmpty)
                  const _EmptyState(
                    icon: Icons.people_outline,
                    title: 'No connections yet',
                    subtitle:
                        'Your accepted NILA connections '
                        'will appear here.',
                  )
                else
                  ..._acceptedConnections.map(
                    (connection) =>
                        _ConnectionCard(
                      connection: connection,
                      onBlock: () =>
                          _updateStatus(
                        connection.id,
                        NilaConnectionStatus.blocked,
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SectionHeader({
    required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          color: NilaColors.blueSoft,
          size: 22,
        ),
        const SizedBox(
          width: NilaSpacing.sm,
        ),
        Text(
          title,
          style: NilaTextStyles.sectionTitle,
        ),
      ],
    );
  }
}

class _RequestCard extends StatelessWidget {
  final NilaConnection connection;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  const _RequestCard({
    required this.connection,
    required this.onAccept,
    required this.onDecline,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(
        bottom: NilaSpacing.sm,
      ),
      padding: const EdgeInsets.all(
        NilaSpacing.md,
      ),
      decoration: BoxDecoration(
        color: NilaColors.surface,
        borderRadius: BorderRadius.circular(
          NilaSpacing.cardRadius,
        ),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
           Text(
            'Connection request',
            style: NilaTextStyles.sectionTitle,
          ),

          const SizedBox(
            height: NilaSpacing.xs,
          ),

          Text(
            'From: ${connection.requesterUserId}',
            style: NilaTextStyles.caption,
          ),

          const SizedBox(
            height: NilaSpacing.md,
          ),

          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onDecline,
                  child: const Text('Decline'),
                ),
              ),

              const SizedBox(
                width: NilaSpacing.sm,
              ),

              Expanded(
                child: ElevatedButton(
                  onPressed: onAccept,
                  child: const Text('Accept'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ConnectionCard extends StatelessWidget {
  final NilaConnection connection;
  final VoidCallback onBlock;

  const _ConnectionCard({
    required this.connection,
    required this.onBlock,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(
        bottom: NilaSpacing.sm,
      ),
      padding: const EdgeInsets.all(
        NilaSpacing.md,
      ),
      decoration: BoxDecoration(
        color: NilaColors.surface,
        borderRadius: BorderRadius.circular(
          NilaSpacing.cardRadius,
        ),
      ),
      child: Row(
        children: [
           Icon(
            Icons.person_outline,
            color: NilaColors.blueSoft,
          ),

          const SizedBox(
            width: NilaSpacing.md,
          ),

          Expanded(
            child: Text(
              connection.recipientUserId,
              style: NilaTextStyles.body,
            ),
          ),

          IconButton(
            onPressed: onBlock,
            tooltip: 'Block',
            icon: const Icon(
              Icons.block_outlined,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(
        NilaSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: NilaColors.surface,
        borderRadius: BorderRadius.circular(
          NilaSpacing.cardRadius,
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 42,
            color: NilaColors.textMuted,
          ),

          const SizedBox(
            height: NilaSpacing.md,
          ),

          Text(
            title,
            textAlign: TextAlign.center,
            style: NilaTextStyles.sectionTitle,
          ),

          const SizedBox(
            height: NilaSpacing.sm,
          ),

          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: NilaTextStyles.caption,
          ),
        ],
      ),
    );
  }
}