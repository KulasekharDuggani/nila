import 'package:flutter/material.dart';

import '../../app/theme/nila_colors.dart';
import '../../app/theme/nila_spacing.dart';
import '../../app/theme/nila_text_style.dart';
import '../security/memories/memory_details_screen.dart';
import '../security/memories/models/memory.dart';

class MemoryNotificationsScreen extends StatelessWidget {
  final List<Memory> memories;

  const MemoryNotificationsScreen({
    super.key,
    required this.memories,
  });

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  int _yearsAgo(DateTime date) {
    final now = DateTime.now();
    var years = now.year - date.year;
    final anniversary = DateTime(now.year, date.month, date.day);
    if (anniversary.isAfter(DateTime(now.year, now.month, now.day))) {
      years -= 1;
    }
    return years;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NilaColors.background,
      appBar: AppBar(
        title: const Text('Notifications'),
      ),
      body: memories.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(NilaSpacing.xl),
                child: Text(
                  'No memory anniversaries today.',
                  style: NilaTextStyles.body,
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(NilaSpacing.lg),
              itemCount: memories.length,
              separatorBuilder: (_, _) => const SizedBox(height: NilaSpacing.sm),
              itemBuilder: (_, index) {
                final memory = memories[index];
                final years = _yearsAgo(memory.createdAt);
                return InkWell(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => MemoryDetailsScreen(memory: memory),
                    ),
                  ),
                  borderRadius: BorderRadius.circular(NilaSpacing.cardRadius),
                  child: Container(
                    padding: const EdgeInsets.all(NilaSpacing.md),
                    decoration: BoxDecoration(
                      color: NilaColors.surface,
                      borderRadius: BorderRadius.circular(NilaSpacing.cardRadius),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          years <= 0 ? 'Memory from today' : '$years year${years == 1 ? '' : 's'} ago today',
                          style: const TextStyle(
                            color: NilaColors.primaryBlue,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: NilaSpacing.xs),
                        Text(memory.title, style: NilaTextStyles.body),
                        const SizedBox(height: NilaSpacing.xs),
                        Text(memory.description, style: NilaTextStyles.caption, maxLines: 2, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: NilaSpacing.sm),
                        Text('Created on ${_formatDate(memory.createdAt)}', style: NilaTextStyles.caption),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
