import 'package:flutter/material.dart';

import '../../../app/theme/nila_colors.dart';
import '../../../app/theme/nila_spacing.dart';
import '../../../app/theme/nila_text_style.dart';
import '../models/nila_circle.dart';
import '../models/nila_connection.dart';
import '../services/nila_circle_service.dart';
import '../services/nila_connection_service.dart';
import 'nila_circle_details_screen.dart';

class NilaCirclesScreen extends StatefulWidget {
  const NilaCirclesScreen({super.key});

  @override
  State<NilaCirclesScreen> createState() =>
      _NilaCirclesScreenState();
}

class _NilaCirclesScreenState
    extends State<NilaCirclesScreen> {
  final NilaCircleService _circleService =
      NilaCircleService();

  final NilaConnectionService _connectionService =
      NilaConnectionService();

  List<NilaCircle> _circles = [];
  List<NilaConnection> _connections = [];

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final circles = await _circleService.getCircles();
    final connections =
        await _connectionService.getConnections();

    if (!mounted) {
      return;
    }

    setState(() {
      _circles = circles;
      _connections = connections;
      _isLoading = false;
    });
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

  List<NilaConnection> get _connectionsWithoutCircle {
    final circleConnectionIds =
        _circles.map((circle) => circle.connectionId).toSet();

    return _acceptedConnections
        .where(
          (connection) =>
              !circleConnectionIds.contains(connection.id),
        )
        .toList();
  }

  Future<void> _startCircle(
    NilaConnection connection,
  ) async {
    final nameController = TextEditingController();

    final name = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: NilaColors.surfaceElevated,
          title:  Text(
            'Start a Circle',
            style: NilaTextStyles.sectionTitle,
          ),
          content: TextField(
            controller: nameController,
            autofocus: true,
            style:  TextStyle(
              color: NilaColors.textPrimary,
            ),
            decoration: const InputDecoration(
              labelText: 'Circle name',
              hintText: 'Example: Brothers',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  nameController.text.trim(),
                );
              },
              child: const Text('Start'),
            ),
          ],
        );
      },
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      nameController.dispose();
    });

    if (name == null || name.trim().isEmpty) {
      return;
    }

    await _circleService.createCircle(
      connection: connection,
      name: name.trim(),
    );

    await _loadData();
  }

  Future<void> _deleteCircle(
    NilaCircle circle,
  ) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: NilaColors.surfaceElevated,
          title:  Text(
            'Delete Circle?',
            style: NilaTextStyles.sectionTitle,
          ),
          content: Text(
            'This will remove "${circle.name}" from your Circles.',
            style: NilaTextStyles.body,
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true) {
      return;
    }

    await _circleService.deleteCircle(circle.id);

    await _loadData();
  }

  String _connectionPersonId(
    NilaConnection connection,
  ) {
    return connection.recipientUserId;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NilaColors.background,
      appBar: AppBar(
        title: const Text('Circles'),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView(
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
                   Text(
                    'Keep your NILA connections alive.',
                    style: NilaTextStyles.body,
                  ),

                  const SizedBox(
                    height: NilaSpacing.lg,
                  ),

                  if (_circles.isEmpty)
                    const _EmptyCirclesState(),

                  if (_circles.isNotEmpty) ...[
                    const _SectionHeader(
                      icon: Icons.local_fire_department_outlined,
                      title: 'My Circles',
                    ),

                    const SizedBox(
                      height: NilaSpacing.sm,
                    ),

                    ..._circles.map(
                      (circle) => _CircleCard(
                        circle: circle,
                        service: _circleService,
                        onDelete: () =>
                            _deleteCircle(circle),
                      ),
                    ),
                  ],

                  if (_connectionsWithoutCircle.isNotEmpty) ...[
                    const SizedBox(
                      height: NilaSpacing.xl,
                    ),

                    const _SectionHeader(
                      icon: Icons.add_circle_outline,
                      title: 'Start a Circle',
                    ),

                    const SizedBox(
                      height: NilaSpacing.sm,
                    ),

                     Text(
                      'Choose an accepted connection to start '
                      'a daily Circle.',
                      style: NilaTextStyles.caption,
                    ),

                    const SizedBox(
                      height: NilaSpacing.sm,
                    ),

                    ..._connectionsWithoutCircle.map(
                      (connection) => _ConnectionStartCard(
                        connection: connection,
                        personId:
                            _connectionPersonId(connection),
                        onStart: () =>
                            _startCircle(connection),
                      ),
                    ),
                  ],

                  if (_acceptedConnections.isEmpty)
                    const _NoConnectionsState(),
                ],
              ),
            ),
      floatingActionButton:
          _connectionsWithoutCircle.isEmpty
              ? null
              : FloatingActionButton.extended(
                  onPressed: () {
                    _showConnectionPicker();
                  },
                  icon: const Icon(
                    Icons.local_fire_department_outlined,
                  ),
                  label: const Text('Start Circle'),
                ),
    );
  }

  Future<void> _showConnectionPicker() async {
    if (_connectionsWithoutCircle.isEmpty) {
      return;
    }

    final connection =
        await showModalBottomSheet<NilaConnection>(
      context: context,
      backgroundColor: NilaColors.surfaceElevated,
      builder: (context) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(
              NilaSpacing.md,
            ),
            children: [
               Text(
                'Choose a connection',
                style: NilaTextStyles.sectionTitle,
              ),

              const SizedBox(
                height: NilaSpacing.md,
              ),

              ..._connectionsWithoutCircle.map(
                (connection) {
                  return ListTile(
                    leading: const CircleAvatar(
                      child: Icon(
                        Icons.person_outline,
                      ),
                    ),
                    title: Text(
                      _connectionPersonId(connection),
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16,
                    ),
                    onTap: () {
                      Navigator.pop(
                        context,
                        connection,
                      );
                    },
                  );
                },
              ),
            ],
          ),
        );
      },
    );

    if (connection == null || !mounted) {
      return;
    }

    await _startCircle(connection);
  }
}

class _CircleCard extends StatelessWidget {
  final NilaCircle circle;
  final NilaCircleService service;
  final VoidCallback onDelete;

  const _CircleCard({
    required this.circle,
    required this.service,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final currentDays =
        service.getCurrentCircleDays(circle);

    final longestDays =
        service.getLongestCircleDays(circle);

    final isActiveToday =
        circle.activeDates.contains(
      _todayKey(),
    );

    return Container(
      margin: const EdgeInsets.only(
        bottom: NilaSpacing.sm,
      ),
      child: Material(
        color: NilaColors.surface,
        borderRadius: BorderRadius.circular(
          NilaSpacing.cardRadius,
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(
            NilaSpacing.cardRadius,
          ),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    NilaCircleDetailsScreen(
                  circle: circle,
                ),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(
              NilaSpacing.md,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(
                NilaSpacing.cardRadius,
              ),
              border: Border.all(
                color: NilaColors.primaryBlue.withValues(
                  alpha: 0.12,
                ),
              ),
            ),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color:
                            NilaColors.primaryBlue.withValues(
                          alpha: 0.14,
                        ),
                        borderRadius:
                            BorderRadius.circular(15),
                      ),
                      child:  Icon(
                        Icons
                            .local_fire_department_rounded,
                        color: NilaColors.blueSoft,
                      ),
                    ),

                    const SizedBox(
                      width: NilaSpacing.md,
                    ),

                    Expanded(
                      child: Text(
                        circle.name,
                        style:
                            NilaTextStyles.sectionTitle,
                      ),
                    ),

                    PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'delete') {
                          onDelete();
                        }
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(
                          value: 'delete',
                          child: Text(
                            'Delete Circle',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(
                  height: NilaSpacing.md,
                ),

                Row(
                  children: [
                     Icon(
                      Icons
                          .local_fire_department_rounded,
                      color: NilaColors.blueSoft,
                      size: 20,
                    ),

                    const SizedBox(
                      width: NilaSpacing.xs,
                    ),

                    Text(
                      '$currentDays days',
                      style:
                          NilaTextStyles.sectionTitle,
                    ),

                    const Spacer(),

                    Text(
                      isActiveToday
                          ? 'Today ✓'
                          : 'Today pending',
                      style:
                          NilaTextStyles.caption.copyWith(
                        color: isActiveToday
                            ? NilaColors.safetyGreen
                            : NilaColors.textSecondary,
                      ),
                    ),
                  ],
                ),

                const SizedBox(
                  height: NilaSpacing.sm,
                ),

                Text(
                  'Longest: $longestDays days',
                  style: NilaTextStyles.caption,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _todayKey() {
    final now = DateTime.now();

    final year =
        now.year.toString().padLeft(4, '0');
    final month =
        now.month.toString().padLeft(2, '0');
    final day =
        now.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }
}

class _ConnectionStartCard extends StatelessWidget {
  final NilaConnection connection;
  final String personId;
  final VoidCallback onStart;

  const _ConnectionStartCard({
    required this.connection,
    required this.personId,
    required this.onStart,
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
              personId,
              style: NilaTextStyles.body,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),

          ElevatedButton(
            onPressed: onStart,
            child: const Text('Start'),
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

class _EmptyCirclesState extends StatelessWidget {
  const _EmptyCirclesState();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(
        NilaSpacing.xl,
      ),
      decoration: BoxDecoration(
        color: NilaColors.surface,
        borderRadius: BorderRadius.circular(
          NilaSpacing.cardRadius,
        ),
      ),
      child:  Column(
        children: [
          Icon(
            Icons.local_fire_department_outlined,
            size: 52,
            color: NilaColors.textMuted,
          ),
          SizedBox(
            height: NilaSpacing.md,
          ),
          Text(
            'No Circles yet',
            textAlign: TextAlign.center,
            style: NilaTextStyles.sectionTitle,
          ),
          SizedBox(
            height: NilaSpacing.sm,
          ),
          Text(
            'Start a Circle with someone you are '
            'connected with on NILA.',
            textAlign: TextAlign.center,
            style: NilaTextStyles.caption,
          ),
        ],
      ),
    );
  }
}

class _NoConnectionsState extends StatelessWidget {
  const _NoConnectionsState();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(
        top: NilaSpacing.lg,
      ),
      padding: const EdgeInsets.all(
        NilaSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: NilaColors.surface,
        borderRadius: BorderRadius.circular(
          NilaSpacing.cardRadius,
        ),
      ),
      child:  Column(
        children: [
          Icon(
            Icons.people_outline,
            size: 44,
            color: NilaColors.textMuted,
          ),
          SizedBox(
            height: NilaSpacing.md,
          ),
          Text(
            'No accepted connections',
            textAlign: TextAlign.center,
            style: NilaTextStyles.sectionTitle,
          ),
          SizedBox(
            height: NilaSpacing.sm,
          ),
          Text(
            'Accept a NILA connection first, then '
            'you can start a Circle.',
            textAlign: TextAlign.center,
            style: NilaTextStyles.caption,
          ),
        ],
      ),
    );
  }
}