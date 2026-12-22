import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/community_hub.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/status_pill.dart';

enum _CommunityTab { supplies, safetyCheckIn }

class CommunityHubScreen extends StatefulWidget {
  const CommunityHubScreen({
    super.key,
    required this.supplies,
    required this.checkIns,
    required this.onPledgeSupply,
    required this.onPostCheckIn,
    required this.defaultLocation,
  });

  final List<CampSupplyNeed> supplies;
  final List<SafetyCheckIn> checkIns;
  final ValueChanged<CampSupplyNeed> onPledgeSupply;
  final ValueChanged<SafetyCheckIn> onPostCheckIn;
  final String defaultLocation;

  @override
  State<CommunityHubScreen> createState() => _CommunityHubScreenState();
}

class _CommunityHubScreenState extends State<CommunityHubScreen> {
  _CommunityTab _tab = _CommunityTab.supplies;

  void _openCheckInSheet() {
    final nameController = TextEditingController();
    final locationController = TextEditingController(
      text: widget.defaultLocation,
    );
    final noteController = TextEditingController(
      text: 'Safe indoors and reachable by phone.',
    );

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          14,
          20,
          MediaQuery.viewInsetsOf(ctx).bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Mark Myself Safe',
              style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Full Name / Family Name',
                hintText: 'e.g. Meera & Family',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: locationController,
              decoration: const InputDecoration(
                labelText: 'Current Area / Camp',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: noteController,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Note'),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () {
                final name = nameController.text.trim();
                if (name.isEmpty) return;
                widget.onPostCheckIn(
                  SafetyCheckIn(
                    id: 'CHK-${DateTime.now().millisecondsSinceEpoch % 10000}',
                    personName: name,
                    locationLabel: locationController.text.trim().isEmpty
                        ? widget.defaultLocation
                        : locationController.text.trim(),
                    note: noteController.text.trim(),
                    timestamp: DateFormat('h:mm a').format(DateTime.now()),
                  ),
                );
                Navigator.of(ctx).pop();
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.green,
                minimumSize: const Size.fromHeight(48),
              ),
              icon: const Icon(Icons.verified_user_rounded),
              label: const Text('Post "I Am Safe" Update'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Relief Supplies & Safety')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<_CommunityTab>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment<_CommunityTab>(
                        value: _CommunityTab.supplies,
                        icon: const Icon(Icons.inventory_2_outlined, size: 17),
                        label: Text('Camp Supplies (${widget.supplies.length})'),
                      ),
                      ButtonSegment<_CommunityTab>(
                        value: _CommunityTab.safetyCheckIn,
                        icon: const Icon(Icons.favorite_outline, size: 17),
                        label: Text('I Am Safe (${widget.checkIns.length})'),
                      ),
                    ],
                    selected: {_tab},
                    onSelectionChanged: (s) => setState(() => _tab = s.first),
                  ),
                ),
              ),
              Expanded(
                child: _tab == _CommunityTab.supplies
                    ? ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        itemCount: widget.supplies.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, i) {
                          final item = widget.supplies[i];
                          final stocked =
                              item.status == CampSupplyStatus.stocked;
                          return AppCard(
                            borderColor: stocked
                                ? AppColors.greenBorder
                                : item.priorityUrgent
                                    ? AppColors.amberBorder
                                    : AppColors.border,
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        item.itemName,
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                              fontSize: 14.5,
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                    ),
                                    StatusPill(
                                      label: stocked
                                          ? 'STOCKED'
                                          : '${item.remaining} ${item.unitLabel} NEEDED',
                                      foregroundColor: stocked
                                          ? AppColors.green
                                          : item.priorityUrgent
                                              ? AppColors.amberDark
                                              : AppColors.navy,
                                      backgroundColor: stocked
                                          ? AppColors.greenSoft
                                          : item.priorityUrgent
                                              ? AppColors.amberSoft
                                              : AppColors.navySoft,
                                      borderColor: stocked
                                          ? AppColors.greenBorder
                                          : item.priorityUrgent
                                              ? AppColors.amberBorder
                                              : AppColors.navyBorder,
                                      dense: true,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  item.campName,
                                  style: theme.textTheme.bodySmall,
                                ),
                                const SizedBox(height: 10),
                                ClipRRect(
                                  borderRadius:
                                      BorderRadius.circular(AppRadii.pill),
                                  child: LinearProgressIndicator(
                                    value: item.ratio,
                                    minHeight: 7,
                                    backgroundColor: AppColors.surfaceMuted,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      stocked
                                          ? AppColors.green
                                          : AppColors.navy,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Text(
                                      '${item.pledgedQty} / ${item.neededQty} ${item.unitLabel}',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    const Spacer(),
                                    if (!stocked)
                                      FilledButton.tonalIcon(
                                        onPressed: () =>
                                            widget.onPledgeSupply(item),
                                        style: FilledButton.styleFrom(
                                          minimumSize: const Size(0, 38),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                          ),
                                        ),
                                        icon: const Icon(
                                          Icons.add_rounded,
                                          size: 17,
                                        ),
                                        label: const Text('Pledge +5'),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: _openCheckInSheet,
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.green,
                                minimumSize: const Size.fromHeight(48),
                              ),
                              icon: const Icon(Icons.verified_user_rounded),
                              label: const Text('Mark Myself Safe'),
                            ),
                          ),
                          const SizedBox(height: 12),
                          for (var i = 0; i < widget.checkIns.length; i++) ...[
                            AppCard(
                              borderColor: AppColors.greenBorder,
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const CircleAvatar(
                                    radius: 20,
                                    backgroundColor: AppColors.greenSoft,
                                    child: Icon(
                                      Icons.check_rounded,
                                      color: AppColors.green,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                widget.checkIns[i].personName,
                                                style: theme
                                                    .textTheme.titleSmall
                                                    ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.w800,
                                                    ),
                                              ),
                                            ),
                                            Text(
                                              widget.checkIns[i].timestamp,
                                              style: theme.textTheme.bodySmall
                                                  ?.copyWith(fontSize: 11),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          widget.checkIns[i].locationLabel,
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                                color: AppColors.green,
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          widget.checkIns[i].note,
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                                color: AppColors.textPrimary,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (i < widget.checkIns.length - 1)
                              const SizedBox(height: 10),
                          ],
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
