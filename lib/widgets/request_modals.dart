import 'package:flutter/material.dart';

import '../models/help_ticket.dart';
import '../theme/app_theme.dart';

Future<HelpTicket?> showBloodRequestModal(
  BuildContext context, {
  required String Function() nextTicketId,
  required bool showMalayalam,
}) {
  return showModalBottomSheet<HelpTicket>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => _BloodRequestSheet(
      nextTicketId: nextTicketId,
      showMalayalam: showMalayalam,
    ),
  );
}

Future<HelpTicket?> showFoodRequestModal(
  BuildContext context, {
  required String Function() nextTicketId,
  required bool showMalayalam,
}) {
  return showModalBottomSheet<HelpTicket>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => _FoodRequestSheet(
      nextTicketId: nextTicketId,
      showMalayalam: showMalayalam,
    ),
  );
}

Future<HelpTicket?> showDisasterSosModal(
  BuildContext context, {
  required String Function() nextTicketId,
  required bool showMalayalam,
}) {
  return showModalBottomSheet<HelpTicket>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => _DisasterSosSheet(
      nextTicketId: nextTicketId,
      showMalayalam: showMalayalam,
    ),
  );
}

class _SheetFrame extends StatelessWidget {
  const _SheetFrame({
    required this.title,
    required this.subtitle,
    required this.accentColor,
    required this.icon,
    required this.child,
    this.badgeText,
  });

  final String title;
  final String subtitle;
  final String? badgeText;
  final Color accentColor;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
          maxWidth: 640,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: accentColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: Icon(icon, color: accentColor, size: 25),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    title,
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                if (badgeText != null) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.emergencyRed,
                                      borderRadius:
                                          BorderRadius.circular(AppRadii.pill),
                                    ),
                                    child: Text(
                                      badgeText!,
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            color: Colors.white,
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              subtitle,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded),
                        tooltip: 'Close',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepperField extends StatelessWidget {
  const _StepperField({
    required this.label,
    required this.value,
    required this.unitLabel,
    required this.onChanged,
    this.max = 200,
  });

  final String label;
  final int value;
  final String unitLabel;
  final ValueChanged<int> onChanged;
  final int max;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppRadii.control),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '$value $unitLabel',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          _StepperButton(
            icon: Icons.remove_rounded,
            onPressed: value > 1
                ? () => onChanged((value - 1).clamp(1, max))
                : null,
          ),
          const SizedBox(width: 8),
          _StepperButton(
            icon: Icons.add_rounded,
            onPressed: value < max
                ? () => onChanged((value + 1).clamp(1, max))
                : null,
          ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44,
      height: 44,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          backgroundColor: AppColors.surface,
          minimumSize: const Size(44, 44),
        ),
        child: Icon(icon, size: 20),
      ),
    );
  }
}

class _BloodRequestSheet extends StatefulWidget {
  const _BloodRequestSheet({
    required this.nextTicketId,
    required this.showMalayalam,
  });

  final String Function() nextTicketId;
  final bool showMalayalam;

  @override
  State<_BloodRequestSheet> createState() => _BloodRequestSheetState();
}

class _BloodRequestSheetState extends State<_BloodRequestSheet> {
  final _formKey = GlobalKey<FormState>();
  final _hospitalController = TextEditingController();
  final _contactController = TextEditingController();
  final _noteController = TextEditingController();
  String _selectedGroup = 'O+';
  int _units = 1;

  @override
  void dispose() {
    _hospitalController.dispose();
    _contactController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final hospital = _hospitalController.text.trim();
    final contact = _contactController.text.trim();
    final note = _noteController.text.trim();

    Navigator.of(context).pop(
      HelpTicket(
        id: widget.nextTicketId(),
        type: RequestType.blood,
        title: '$_selectedGroup Blood Needed — $_units ${_units == 1 ? 'Unit' : 'Units'}',
        location: hospital,
        distanceKm: 0.4,
        timeAgo: 'Just now',
        status: TicketStatus.pending,
        isUrgent: true,
        bloodGroup: _selectedGroup,
        unitsNeeded: _units,
        contactNumber: contact,
        note: note.isEmpty
            ? 'Urgent request submitted via Prathyasha helpline. Please report to hospital blood bank.'
            : note,
        createdByUser: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return _SheetFrame(
      title: 'Request Blood',
      subtitle: widget.showMalayalam
          ? 'രക്തം ആവശ്യമാണ് · No login required'
          : 'Alerts verified donors & nearby squads immediately · No login',
      accentColor: AppColors.emergencyRed,
      icon: Icons.bloodtype_rounded,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Select Blood Group',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kBloodGroups.map((group) {
                final selected = _selectedGroup == group;
                return ChoiceChip(
                  label: SizedBox(
                    width: 40,
                    child: Center(child: Text(group)),
                  ),
                  selected: selected,
                  showCheckmark: false,
                  selectedColor: AppColors.emergencyRed,
                  backgroundColor: AppColors.surface,
                  side: BorderSide(
                    color: selected
                        ? AppColors.emergencyRed
                        : AppColors.border,
                    width: selected ? 1.5 : 1,
                  ),
                  labelStyle: theme.textTheme.labelLarge?.copyWith(
                    color: selected ? Colors.white : AppColors.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                  onSelected: (_) => setState(() => _selectedGroup = group),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _hospitalController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Hospital Name & Ward',
                hintText: 'e.g. Medical College Kozhikode, Casualty',
                prefixIcon: Icon(Icons.local_hospital_outlined),
              ),
              validator: (v) => (v == null || v.trim().length < 3)
                  ? 'Please enter the hospital name'
                  : null,
            ),
            const SizedBox(height: 12),
            _StepperField(
              label: 'Units Needed',
              value: _units,
              unitLabel: _units == 1 ? 'Unit' : 'Units',
              max: 12,
              onChanged: (val) => setState(() => _units = val),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _contactController,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Bystander Contact Number',
                hintText: '+91 98470 XXXXX',
                prefixIcon: Icon(Icons.call_outlined),
              ),
              validator: (v) => (v == null || v.trim().length < 7)
                  ? 'Please enter a reachable phone number'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _noteController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Urgent Note (Optional)',
                hintText: 'e.g. Platelets / ICU Bed 4 / before 5 PM',
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _submit,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.emergencyRed,
                minimumSize: const Size.fromHeight(52),
              ),
              icon: const Icon(Icons.campaign_rounded),
              label: Text('Broadcast $_selectedGroup Blood Alert'),
            ),
          ],
        ),
      ),
    );
  }
}

class _FoodRequestSheet extends StatefulWidget {
  const _FoodRequestSheet({
    required this.nextTicketId,
    required this.showMalayalam,
  });

  final String Function() nextTicketId;
  final bool showMalayalam;

  @override
  State<_FoodRequestSheet> createState() => _FoodRequestSheetState();
}

class _FoodRequestSheetState extends State<_FoodRequestSheet> {
  final _formKey = GlobalKey<FormState>();
  final _locationController = TextEditingController();
  final _noteController = TextEditingController();
  int _headcount = 5;

  @override
  void dispose() {
    _locationController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final location = _locationController.text.trim();
    final note = _noteController.text.trim();

    Navigator.of(context).pop(
      HelpTicket(
        id: widget.nextTicketId(),
        type: RequestType.food,
        title: 'Food Help Needed — $_headcount People',
        location: location,
        distanceKm: 0.3,
        timeAgo: 'Just now',
        status: TicketStatus.pending,
        isUrgent: false,
        headcount: _headcount,
        note: note.isEmpty
            ? 'Open food request — any nearby squad or volunteer can claim and deliver.'
            : note,
        createdByUser: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return _SheetFrame(
      title: 'Request Food',
      subtitle: widget.showMalayalam
          ? 'ഭക്ഷണ സഹായം · Open to any nearby squad or volunteer'
          : 'Open request — any nearby squad or volunteer can fulfill',
      accentColor: AppColors.amber,
      icon: Icons.restaurant_rounded,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.amberSoft,
                borderRadius: BorderRadius.circular(AppRadii.control),
                border: Border.all(color: AppColors.amberBorder),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 18,
                    color: AppColors.amberDark,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'For hospital bystander Pothichoru drives, check the Programs tab. Requests here are open to all nearby volunteers.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.amberDark,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _locationController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Location / Landmark',
                hintText: 'e.g. Kondotty Bus Stand / Calicut Beach',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
              validator: (v) => (v == null || v.trim().length < 3)
                  ? 'Please enter the delivery location'
                  : null,
            ),
            const SizedBox(height: 12),
            _StepperField(
              label: 'People Needing Meals',
              value: _headcount,
              unitLabel: _headcount == 1 ? 'Person' : 'People',
              max: 250,
              onChanged: (val) => setState(() => _headcount = val),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _noteController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Note (Optional)',
                hintText: 'Dietary needs, children present, drinking water, landmark...',
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _submit,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.amber,
                minimumSize: const Size.fromHeight(52),
              ),
              icon: const Icon(Icons.send_rounded),
              label: const Text('Post Open Food Request'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DisasterSosSheet extends StatefulWidget {
  const _DisasterSosSheet({
    required this.nextTicketId,
    required this.showMalayalam,
  });

  final String Function() nextTicketId;
  final bool showMalayalam;

  @override
  State<_DisasterSosSheet> createState() => _DisasterSosSheetState();
}

class _DisasterSosSheetState extends State<_DisasterSosSheet> {
  final _formKey = GlobalKey<FormState>();
  final _locationController = TextEditingController();
  final _noteController = TextEditingController();
  final _contactController = TextEditingController();
  String _selectedType = kDisasterTypes.first;
  int _headcount = 4;

  @override
  void dispose() {
    _locationController.dispose();
    _noteController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final location = _locationController.text.trim();
    final note = _noteController.text.trim();
    final contact = _contactController.text.trim();

    Navigator.of(context).pop(
      HelpTicket(
        id: widget.nextTicketId(),
        type: RequestType.disaster,
        title: '$_selectedType Rescue SOS',
        location: location,
        distanceKm: 0.5,
        timeAgo: 'Just now',
        status: TicketStatus.pending,
        isUrgent: true,
        emergencyType: _selectedType,
        headcount: _headcount,
        contactNumber: contact.isEmpty ? null : contact,
        note: note.isEmpty
            ? 'Immediate rescue response requested via Disaster SOS.'
            : note,
        createdByUser: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return _SheetFrame(
      title: 'Disaster Rescue SOS',
      subtitle: widget.showMalayalam
          ? 'ദുരന്ത രക്ഷാപ്രവർത്തനം · High-priority dispatch'
          : 'Flood, landslide, or stranded emergency · No login required',
      badgeText: 'SOS',
      accentColor: AppColors.navy,
      icon: Icons.sos_rounded,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Emergency Type',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kDisasterTypes.map((type) {
                final selected = _selectedType == type;
                return ChoiceChip(
                  label: Text(type),
                  selected: selected,
                  showCheckmark: false,
                  selectedColor: AppColors.navy,
                  backgroundColor: AppColors.surface,
                  side: BorderSide(
                    color: selected ? AppColors.navy : AppColors.border,
                    width: selected ? 1.5 : 1,
                  ),
                  labelStyle: theme.textTheme.labelMedium?.copyWith(
                    color: selected ? Colors.white : AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                  onSelected: (_) => setState(() => _selectedType = type),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            _StepperField(
              label: 'People Stranded / Affected',
              value: _headcount,
              unitLabel: _headcount == 1 ? 'Person' : 'People',
              max: 150,
              onChanged: (val) => setState(() => _headcount = val),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _locationController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Exact Location / Ward / Landmark',
                hintText: 'e.g. Meppadi Ward 7, near culvert bridge',
                prefixIcon: Icon(Icons.my_location_rounded),
              ),
              validator: (v) => (v == null || v.trim().length < 3)
                  ? 'Please enter the emergency location'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _contactController,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Callback Number (Optional)',
                hintText: '+91 94460 XXXXX',
                prefixIcon: Icon(Icons.call_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _noteController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Urgent Note',
                hintText: 'Water level, injured/elderly persons, road access status...',
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _submit,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.navy,
                minimumSize: const Size.fromHeight(52),
              ),
              icon: const Icon(Icons.emergency_share_rounded),
              label: const Text('Dispatch Disaster SOS Alert'),
            ),
          ],
        ),
      ),
    );
  }
}
