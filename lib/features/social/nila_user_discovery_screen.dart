import 'package:flutter/material.dart';

import '../../app/theme/nila_colors.dart';
import '../../app/theme/nila_spacing.dart';
import '../../app/theme/nila_text_style.dart';
import 'models/nila_connection.dart';
import 'models/nila_discovery_user.dart';
import 'services/nila_connection_service.dart';
import 'services/nila_discovery_service.dart';
import 'services/nila_identity_service.dart';

class NilaUserDiscoveryScreen extends StatefulWidget {
  const NilaUserDiscoveryScreen({super.key});

  @override
  State<NilaUserDiscoveryScreen> createState() =>
      _NilaUserDiscoveryScreenState();
}

class _NilaUserDiscoveryScreenState
    extends State<NilaUserDiscoveryScreen> {
  final NilaDiscoveryService _service =
      NilaDiscoveryService();

  final NilaConnectionService _connectionService =
      NilaConnectionService();

  final TextEditingController _searchController =
      TextEditingController();

  List<NilaDiscoveryUser> _results = [];
  bool _isSearching = false;

  Future<void> _sendConnectionRequest(
    NilaDiscoveryUser user,
  ) async {
    final identityService =
        NilaIdentityService();

    final myUserId =
        await identityService.getOrCreateUserId();

    final request =
        await _connectionService.sendRequest(
      requesterUserId: myUserId,
      recipientUserId: user.userId,
    );

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          request == null
              ? 'Connection request already exists'
              : 'Connection request sent',
        ),
      ),
    );
  }

  Future<void> _searchUsers(String query) async {
    final trimmedQuery = query.trim();

    if (trimmedQuery.isEmpty) {
      setState(() {
        _results = [];
        _isSearching = false;
      });
      return;
    }

    setState(() {
      _isSearching = true;
    });

    final results =
        await _service.searchUsers(trimmedQuery);

    if (!mounted) {
      return;
    }

    setState(() {
      _results = results;
      _isSearching = false;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NilaColors.background,
      appBar: AppBar(
        title: const Text('Find People'),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(
          NilaSpacing.md,
          NilaSpacing.md,
          NilaSpacing.md,
          100,
        ),
        children: [
          const Text(
            'Find someone on NILA using their username or NILA ID.',
            style: NilaTextStyles.body,
          ),

          const SizedBox(
            height: NilaSpacing.md,
          ),

          TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onSubmitted: _searchUsers,
            onChanged: _searchUsers,
            decoration: InputDecoration(
              hintText: '@username or NILA ID',
              prefixIcon: const Icon(
                Icons.search,
              ),
              suffixIcon:
                  _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _searchController.clear();
                            _searchUsers('');
                          },
                          icon: const Icon(
                            Icons.clear,
                          ),
                        ),
            ),
          ),

          const SizedBox(
            height: NilaSpacing.lg,
          ),

          if (_isSearching)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(
                  NilaSpacing.lg,
                ),
                child: CircularProgressIndicator(),
              ),
            )
          else if (_results.isEmpty)
            const _DiscoveryEmptyState()
          else
            ..._results.map(
              (user) => _UserResultCard(
                key: ValueKey(user.userId),
                user: user,
                connectionService:
                    _connectionService,
                onConnect: () =>
                    _sendConnectionRequest(user),
              ),
            ),
        ],
      ),
    );
  }
}

class _UserResultCard extends StatefulWidget {
  final NilaDiscoveryUser user;
  final NilaConnectionService connectionService;

  final Future<void> Function() onConnect;

  const _UserResultCard({
    super.key,
    required this.user,
    required this.connectionService,
    required this.onConnect,
  });

  @override
  State<_UserResultCard> createState() =>
      _UserResultCardState();
}

class _UserResultCardState
    extends State<_UserResultCard> {
  NilaConnectionStatus? _status;
  String? _connectionId;

  bool _isLoading = true;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  Future<void> _loadStatus() async {
    final identityService =
        NilaIdentityService();

    final myUserId =
        await identityService.getOrCreateUserId();

    final connections =
        await widget.connectionService
            .getConnections();

    NilaConnectionStatus? status;
    String? connectionId;

    for (final connection in connections) {
      final samePair =
          (connection.requesterUserId ==
                      myUserId &&
                  connection.recipientUserId ==
                      widget.user.userId) ||
              (connection.requesterUserId ==
                      widget.user.userId &&
                  connection.recipientUserId ==
                      myUserId);

      if (samePair) {
        status = connection.status;
        connectionId = connection.id;
        break;
      }
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _status = status;
      _connectionId = connectionId;
      _isLoading = false;
    });
  }

  Future<void> _connect() async {
    setState(() {
      _isProcessing = true;
    });

    await widget.onConnect();

    await _loadStatus();

    if (!mounted) {
      return;
    }

    setState(() {
      _isProcessing = false;
    });
  }

  Future<void> _withdrawRequest() async {
    final connectionId = _connectionId;

    if (connectionId == null) {
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    await widget.connectionService
        .withdrawRequest(connectionId);

    if (!mounted) {
      return;
    }

    setState(() {
      _status = null;
      _connectionId = null;
      _isProcessing = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Connection request withdrawn',
        ),
      ),
    );
  }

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
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: NilaColors.surfaceElevated,
              borderRadius:
                  BorderRadius.circular(24),
            ),
            child: const Icon(
              Icons.person_outline,
              color: NilaColors.blueSoft,
            ),
          ),

          const SizedBox(
            width: NilaSpacing.md,
          ),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  widget.user.displayName,
                  style:
                      NilaTextStyles.sectionTitle,
                ),

                const SizedBox(
                  height: NilaSpacing.xs,
                ),

                Text(
                  '@${widget.user.username}',
                  style: NilaTextStyles.body,
                ),

                const SizedBox(
                  height: NilaSpacing.xs,
                ),

                Text(
                  widget.user.nilaId,
                  style: NilaTextStyles.caption,
                ),
              ],
            ),
          ),

          const SizedBox(
            width: NilaSpacing.sm,
          ),

          if (_isLoading || _isProcessing)
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
              ),
            )
          else if (
              _status ==
                  NilaConnectionStatus.accepted)
            const Text(
              'Connected',
              style: NilaTextStyles.caption,
            )
          else if (
              _status ==
                  NilaConnectionStatus.pending)
            TextButton(
              onPressed: _withdrawRequest,
              child: const Text(
                'Withdraw',
              ),
            )
          else if (
              _status ==
                  NilaConnectionStatus.blocked)
            const Text(
              'Blocked',
              style: NilaTextStyles.caption,
            )
          else
            OutlinedButton(
              onPressed: _connect,
              child: const Text(
                'Connect',
              ),
            ),
        ],
      ),
    );
  }
}

class _DiscoveryEmptyState
    extends StatelessWidget {
  const _DiscoveryEmptyState();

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
          const Icon(
            Icons.person_search_outlined,
            size: 42,
            color: NilaColors.textMuted,
          ),

          const SizedBox(
            height: NilaSpacing.md,
          ),

          const Text(
            'Search for a NILA user',
            textAlign: TextAlign.center,
            style:
                NilaTextStyles.sectionTitle,
          ),

          const SizedBox(
            height: NilaSpacing.sm,
          ),

          const Text(
            'Enter a username or NILA ID to find someone.',
            textAlign: TextAlign.center,
            style: NilaTextStyles.caption,
          ),
        ],
      ),
    );
  }
}