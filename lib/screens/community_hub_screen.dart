import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/community_hub.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/status_pill.dart';

enum _SuppliesTab { willingToGive, request }

/// Dedicated Relief Supplies section with two clear tabs:
/// 1. "Willing to Give" — community offers & pledge/submit supply donations
/// 2. "Request" — camp & citizen supply requests with live progress & request form
class CommunityHubScreen extends StatefulWidget {
  const CommunityHubScreen({
    super.key,
    required this.supplies,
    required this.offers,
    required this.onPledgeSupply,
    required this.onAddOffer,
    required this.onAddSupplyRequest,
    required this.defaultLocation,
  });

  final List<CampSupplyNeed> supplies;
  final List<SupplyOffer> offers;
  final ValueChanged<CampSupplyNeed> onPledgeSupply;
  final ValueChanged<SupplyOffer> onAddOffer;
  final ValueChanged<CampSupplyNeed> onAddSupplyRequest;
  final String defaultLocation;

  @override
  State<CommunityHubScreen> createState() => _CommunityHubScreenState();
}

class _CommunityHubScreenState extends State<CommunityHubScreen> {
  _SuppliesTab _tab = _SuppliesTab.willingToGive;

  void _openOfferSheet() {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final itemCtrl = TextEditingController();
    final qtyCtrl = TextEditingController();
    final locationCtrl = TextEditingController(text: widget.defaultLocation);
    final phoneCtrl = TextEditingController();
    final noteCtrl = TextEditingController();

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
        child: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Offer Relief Supplies',
                  style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'List items you are willing to donate or deliver to nearby relief camps.',
                  style: Theme.of(ctx).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Your Name / Group',
                    hintText: 'e.g. Suresh & Family',
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Enter your name' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: itemCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Supply Item(s)',
                    hintText: 'e.g. Drinking water, rice, blankets',
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Enter item name' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: qtyCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Quantity',
                    hintText: 'e.g. 10 Cans / 15 Kits',
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Enter quantity' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: locationCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Pickup Area / Town',
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Contact Phone',
                    hintText: '+91 98470 00000',
                  ),
                  validator: (v) => (v == null || v.trim().length < 7)
                      ? 'Enter valid contact number'
                      : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: noteCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Note (Optional)',
                    hintText: 'Available for pickup or delivery timing',
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () {
                    if (!formKey.currentState!.validate()) return;
                    widget.onAddOffer(
                      SupplyOffer(
                        id: 'OFR-${DateTime.now().millisecondsSinceEpoch % 10000}',
                        donorName: nameCtrl.text.trim(),
                        itemName: itemCtrl.text.trim(),
                        quantityLabel: qtyCtrl.text.trim(),
                        locationLabel: locationCtrl.text.trim().isEmpty
                            ? widget.defaultLocation
                            : locationCtrl.text.trim(),
                        contactPhone: phoneCtrl.text.trim(),
                        note: noteCtrl.text.trim().isEmpty
                            ? 'Ready for coordination with verified relief units.'
                            : noteCtrl.text.trim(),
                        timestamp: DateFormat('h:mm a').format(DateTime.now()),
                      ),
                    );
                    Navigator.of(ctx).pop();
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.green,
                    minimumSize: const Size.fromHeight(48),
                  ),
                  icon: const Icon(Icons.volunteer_activism_rounded),
                  label: const Text('Post Supply Offer'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openRequestSheet() {
    final formKey = GlobalKey<FormState>();
    final campCtrl = TextEditingController(text: widget.defaultLocation);
    final itemCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '20');
    final unitCtrl = TextEditingController(text: 'Packs');
    var urgent = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            14,
            20,
            MediaQuery.viewInsetsOf(ctx).bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Request Relief Supplies',
                    style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Submit items needed at your relief camp, ward, or home.',
                    style: Theme.of(ctx).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: itemCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Item Needed',
                      hintText: 'e.g. Mosquito nets, baby formula, ORS',
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Enter needed item'
                        : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: campCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Camp / Location Name',
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Enter camp or area'
                        : null,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: qtyCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Quantity Needed',
                          ),
                          validator: (v) {
                            final parsed = int.tryParse(v?.trim() ?? '');
                            if (parsed == null || parsed <= 0) {
                              return 'Valid qty';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: unitCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Unit Label',
                            hintText: 'Packs / Cans / Sets',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: urgent,
                    activeThumbColor: AppColors.amber,
                    title: const Text('Mark as Urgent Priority'),
                    onChanged: (v) => setSheetState(() => urgent = v),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () {
                      if (!formKey.currentState!.validate()) return;
                      widget.onAddSupplyRequest(
                        CampSupplyNeed(
                          id: 'SUP-${DateTime.now().millisecondsSinceEpoch % 10000}',
                          campName: campCtrl.text.trim(),
                          itemName: itemCtrl.text.trim(),
                          unitLabel: unitCtrl.text.trim().isEmpty
                              ? 'Units'
                              : unitCtrl.text.trim(),
                          neededQty: int.parse(qtyCtrl.text.trim()),
                          pledgedQty: 0,
                          priorityUrgent: urgent,
                        ),
                      );
                      Navigator.of(ctx).pop();
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.amber,
                      minimumSize: const Size.fromHeight(48),
                    ),
                    icon: const Icon(Icons.add_box_rounded),
                    label: const Text('Submit Supply Request'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Relief Supplies')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<_SuppliesTab>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment<_SuppliesTab>(
                        value: _SuppliesTab.willingToGive,
                        icon: const Icon(
                          Icons.volunteer_activism_outlined,
                          size: 17,
                        ),
                        label: Text('Willing to Give (${widget.offers.length})'),
                      ),
                      ButtonSegment<_SuppliesTab>(
                        value: _SuppliesTab.request,
                        icon: const Icon(Icons.inventory_2_outlined, size: 17),
                        label: Text('Request (${widget.supplies.length})'),
                      ),
                    ],
                    selected: {_tab},
                    onSelectionChanged: (s) => setState(() => _tab = s.first),
                  ),
                ),
              ),
              Expanded(
                child: _tab == _SuppliesTab.willingToGive
                    ? _buildWillingToGiveTab(theme)
                    : _buildRequestTab(theme),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWillingToGiveTab(ThemeData theme) {
    return ListView(
      key: const ValueKey('supplies_give'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _openOfferSheet,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.green,
              minimumSize: const Size.fromHeight(48),
            ),
            icon: const Icon(Icons.add_rounded),
            label: const Text('I Am Willing to Give Supplies'),
          ),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < widget.offers.length; i++) ...[
          AppCard(
            borderColor: AppColors.greenBorder,
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.offers[i].itemName,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.navy,
                        ),
                      ),
                    ),
                    StatusPill.verified(widget.offers[i].quantityLabel),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${widget.offers[i].donorName} · ${widget.offers[i].locationLabel}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.green,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.offers[i].note,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.phone_outlined,
                      size: 14,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      widget.offers[i].contactPhone,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      widget.offers[i].timestamp,
                      style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (i < widget.offers.length - 1) const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _buildRequestTab(ThemeData theme) {
    return ListView(
      key: const ValueKey('supplies_request'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _openRequestSheet,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.amber,
              minimumSize: const Size.fromHeight(48),
            ),
            icon: const Icon(Icons.add_box_outlined),
            label: const Text('Submit a Supply Request'),
          ),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < widget.supplies.length; i++) ...[
          Builder(
            builder: (context) {
              final item = widget.supplies[i];
              final stocked = item.status == CampSupplyStatus.stocked;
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
                            style: theme.textTheme.titleSmall?.copyWith(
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
                    Text(item.campName, style: theme.textTheme.bodySmall),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                      child: LinearProgressIndicator(
                        value: item.ratio,
                        minHeight: 7,
                        backgroundColor: AppColors.surfaceMuted,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          stocked ? AppColors.green : AppColors.navy,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Text(
                          '${item.pledgedQty} / ${item.neededQty} ${item.unitLabel}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        if (!stocked)
                          FilledButton.tonalIcon(
                            onPressed: () => widget.onPledgeSupply(item),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 38),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                            ),
                            icon: const Icon(Icons.add_rounded, size: 17),
                            label: const Text('Pledge +5'),
                          ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
          if (i < widget.supplies.length - 1) const SizedBox(height: 10),
        ],
      ],
    );
  }
}
