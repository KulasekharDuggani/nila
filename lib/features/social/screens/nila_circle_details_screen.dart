import 'package:flutter/material.dart';

import '../../../app/theme/nila_colors.dart';
import '../../../app/theme/nila_spacing.dart';
import '../../../app/theme/nila_text_style.dart';
import '../models/nila_circle.dart';
import '../services/nila_circle_service.dart';

class NilaCircleDetailsScreen extends StatefulWidget {
  final NilaCircle circle;

  const NilaCircleDetailsScreen({
    super.key,
    required this.circle,
  });

  @override
  State<NilaCircleDetailsScreen> createState() =>
      _NilaCircleDetailsScreenState();
}

class _NilaCircleDetailsScreenState
    extends State<NilaCircleDetailsScreen> {
  final NilaCircleService _circleService =
      NilaCircleService();

  late NilaCircle _circle;

  @override
  void initState() {
    super.initState();
    _circle = widget.circle;
  }

  int get _currentDays {
    return _circleService.getCurrentCircleDays(_circle);
  }

  int get _longestDays {
    return _circleService.getLongestCircleDays(_circle);
  }

  bool get _isActiveToday {
    final now = DateTime.now();

    final today =
        '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';

    return _circle.activeDates.contains(today);
  }

  Future<void> _sendPulse() async {
    if (_isActiveToday) {
      return;
    }

    final updatedCircle =
        await _circleService.recordPulse(_circle.id);

    if (!mounted || updatedCircle == null) {
      return;
    }

    setState(() {
      _circle = updatedCircle;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pulse sent for today.'),
      ),
    );
  }

  Future<void> _refreshCircle() async {
    final updatedCircle =
        await _circleService.getCircleById(_circle.id);

    if (!mounted || updatedCircle == null) {
      return;
    }

    setState(() {
      _circle = updatedCircle;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NilaColors.background,
      appBar: AppBar(
        title: Text(_circle.name),
      ),
      body: RefreshIndicator(
        onRefresh: _refreshCircle,
        child: ListView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          padding: const EdgeInsets.fromLTRB(
            NilaSpacing.md,
            NilaSpacing.md,
            NilaSpacing.md,
            NilaSpacing.xl,
          ),
          children: [
            _CircleHeader(
              circle: _circle,
              currentDays: _currentDays,
              longestDays: _longestDays,
            ),

            const SizedBox(
              height: NilaSpacing.lg,
            ),

            _TodayCard(
              isActiveToday: _isActiveToday,
              onSendPulse: _sendPulse,
            ),

            const SizedBox(
              height: NilaSpacing.xl,
            ),

            const _SectionHeader(
              icon: Icons.history_outlined,
              title: 'Activity',
            ),

            const SizedBox(
              height: NilaSpacing.sm,
            ),

            _ActivityCard(
              circle: _circle,
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleHeader extends StatelessWidget {
  final NilaCircle circle;
  final int currentDays;
  final int longestDays;

  const _CircleHeader({
    required this.circle,
    required this.currentDays,
    required this.longestDays,
  });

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
        border: Border.all(
          color: NilaColors.primaryBlue.withValues(
            alpha: 0.12,
          ),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: NilaColors.primaryBlue.withValues(
                alpha: 0.14,
              ),
              shape: BoxShape.circle,
            ),
            child:  Icon(
              Icons.local_fire_department_rounded,
              size: 38,
              color: NilaColors.blueSoft,
            ),
          ),

          const SizedBox(
            height: NilaSpacing.md,
          ),

          Text(
            circle.name,
            textAlign: TextAlign.center,
            style: NilaTextStyles.greeting,
          ),

          const SizedBox(
            height: NilaSpacing.lg,
          ),

          Text(
            '$currentDays',
            style:  TextStyle(
              fontSize: 42,
              fontWeight: FontWeight.w700,
              color: NilaColors.textPrimary,
            ),
          ),

           Text(
            'days connected',
            style: NilaTextStyles.body,
          ),

          const SizedBox(
            height: NilaSpacing.md,
          ),

          Text(
            'Longest: $longestDays days',
            style: NilaTextStyles.caption,
          ),
        ],
      ),
    );
  }
}

class _TodayCard extends StatelessWidget {
  final bool isActiveToday;
  final VoidCallback onSendPulse;

  const _TodayCard({
    required this.isActiveToday,
    required this.onSendPulse,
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: (isActiveToday
                          ? NilaColors.safetyGreen
                          : NilaColors.primaryBlue)
                      .withValues(
                    alpha: 0.14,
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isActiveToday
                      ? Icons.check_rounded
                      : Icons.bolt_outlined,
                  color: isActiveToday
                      ? NilaColors.safetyGreen
                      : NilaColors.blueSoft,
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
                      'Today',
                      style:
                          NilaTextStyles.sectionTitle,
                    ),
                    const SizedBox(
                      height: NilaSpacing.xs,
                    ),
                    Text(
                      isActiveToday
                          ? 'Pulse recorded for today.'
                          : 'No Pulse recorded yet.',
                      style:
                          NilaTextStyles.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(
            height: NilaSpacing.md,
          ),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed:
                  isActiveToday ? null : onSendPulse,
              icon: Icon(
                isActiveToday
                    ? Icons.check_rounded
                    : Icons.bolt_rounded,
              ),
              label: Text(
                isActiveToday
                    ? 'Pulse Sent Today'
                    : 'Send Pulse',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  final NilaCircle circle;

  const _ActivityCard({
    required this.circle,
  });

  @override
  Widget build(BuildContext context) {
    if (circle.activeDates.isEmpty) {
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
        child:  Text(
          'Your Circle activity will appear here.',
          style: NilaTextStyles.caption,
        ),
      );
    }

    final dates = List<String>.from(
      circle.activeDates,
    )..sort((a, b) => b.compareTo(a));

    return Container(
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
        children: dates.take(10).map(
          (date) {
            return ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(
                horizontal: NilaSpacing.sm,
              ),
              leading:  Icon(
                Icons.local_fire_department_outlined,
                color: NilaColors.blueSoft,
              ),
              title: Text(
                _formatDate(date),
                style: NilaTextStyles.body,
              ),
              trailing:  Icon(
                Icons.check_circle_outline,
                color: NilaColors.safetyGreen,
              ),
            );
          },
        ).toList(),
      ),
    );
  }

  String _formatDate(String date) {
    final parts = date.split('-');

    if (parts.length != 3) {
      return date;
    }

    return '${parts[2]}/${parts[1]}/${parts[0]}';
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