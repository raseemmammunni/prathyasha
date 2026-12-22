import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../models/help_ticket.dart';
import '../models/organization.dart';
import '../models/squad.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/status_pill.dart';
import '../widgets/ticket_card.dart';
import '../widgets/volunteer_id_card_sheet.dart';

enum _SquadView { activeTickets, squadRoster }

class SquadScreen extends StatefulWidget {
  const SquadScreen({
    super.key,
    required this.profile,
    required this.activeTickets,
    required this.roster,
    required this.showMalayalam,
    required this.onToggleDuty,
    required this.onCompleteTicket,
    this.onMarkEnRoute,
    this.onEditRegistration,
    this.onPhotoUpdated,
    this.onOpenOrgPortal,
  });

  final VolunteerProfile profile;
  final List<HelpTicket> activeTickets;
  final List<SquadMember> roster;
  final bool showMalayalam;
  final VoidCallback onToggleDuty;
  final ValueChanged<HelpTicket> onCompleteTicket;
  final ValueChanged<HelpTicket>? onMarkEnRoute;
  final VoidCallback? onEditRegistration;
  final ValueChanged<Uint8List>? onPhotoUpdated;
  final VoidCallback? onOpenOrgPortal;

  @override
  State<SquadScreen> createState() => _SquadScreenState();
}

class _SquadScreenState extends State<SquadScreen> {
  _SquadView _selectedView = _SquadView.activeTickets;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profile = widget.profile;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        // Volunteer Profile Header Card
        AppCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.navy,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    clipBehavior: Clip.antiAlias,
                    alignment: Alignment.center,
                    child: profile.photoBytes != null &&
                            profile.photoBytes!.isNotEmpty
                        ? Image.memory(
                            profile.photoBytes!,
                            fit: BoxFit.cover,
                            width: 56,
                            height: 56,
                          )
                        : Text(
                            profile.initials,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                profile.name,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            if (profile.isVerified) ...[
                              const SizedBox(width: 6),
                              const Icon(
                                Icons.verified_rounded,
                                size: 19,
                                color: AppColors.green,
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${profile.squadName} • ${profile.role}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                            fontSize: 12.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${profile.baseLocation} · ID ${profile.memberId}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  if (profile.approvalStatus ==
                      VolunteerApprovalStatus.approved)
                    StatusPill.verified('VERIFIED VOLUNTEER')
                  else
                    StatusPill(
                      label: profile.approvalStatus.badgeLabel,
                      icon: profile.approvalStatus ==
                              VolunteerApprovalStatus.rejected
                          ? Icons.cancel_rounded
                          : Icons.schedule_rounded,
                      foregroundColor: profile.approvalStatus ==
                              VolunteerApprovalStatus.rejected
                          ? AppColors.emergencyRedDark
                          : AppColors.amberDark,
                      backgroundColor: profile.approvalStatus ==
                              VolunteerApprovalStatus.rejected
                          ? AppColors.emergencyRedSoft
                          : AppColors.amberSoft,
                      borderColor: profile.approvalStatus ==
                              VolunteerApprovalStatus.rejected
                          ? AppColors.emergencyRedBorder
                          : AppColors.amberBorder,
                    ),
                  const Spacer(),
                  InkWell(
                    onTap: widget.onToggleDuty,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: profile.onDuty
                            ? AppColors.greenSoft
                            : AppColors.surfaceMuted,
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                        border: Border.all(
                          color: profile.onDuty
                              ? AppColors.greenBorder
                              : AppColors.border,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: profile.onDuty
                                  ? AppColors.green
                                  : AppColors.textMuted,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            profile.onDuty ? 'ON DUTY' : 'OFF DUTY',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: profile.onDuty
                                  ? AppColors.green
                                  : AppColors.textSecondary,
                              fontSize: 10.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              if (profile.approvalStatus ==
                  VolunteerApprovalStatus.pendingOrg) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.amberSoft,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.amberBorder),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.verified_user_outlined,
                        size: 17,
                        color: AppColors.amberDark,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Awaiting consent & verification from ${profile.squadName}\'s authorized authority in the Organization Portal.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.amberDark,
                            fontWeight: FontWeight.w600,
                            fontSize: 11.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: profile.skills.map((s) => SkillChip(label: s)).toList(),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => showVolunteerIdCardSheet(
                        context,
                        profile: profile,
                        onPhotoUpdated: widget.onPhotoUpdated,
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.navy,
                        minimumSize: const Size(0, 42),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      icon: const Icon(Icons.qr_code_2_rounded, size: 18),
                      label: const Text('Digital ID Card'),
                    ),
                  ),
                  if (widget.onEditRegistration != null) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: widget.onEditRegistration,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 42),
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                        icon: const Icon(Icons.edit_outlined, size: 17),
                        label: const Text('Edit Profile'),
                      ),
                    ),
                  ],
                ],
              ),
              if (widget.onOpenOrgPortal != null) ...[
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: widget.onOpenOrgPortal,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 42),
                      foregroundColor: AppColors.navy,
                      side: const BorderSide(color: AppColors.navyBorder),
                    ),
                    icon: const Icon(Icons.apartment_rounded, size: 18),
                    label: const Text('Organization Portal & Certificates'),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 3 Compact Impact Stat Cards
        Row(
          children: [
            Expanded(
              child: _StatCard(
                value: '${profile.requestsFulfilled}',
                label: 'Requests\nFulfilled',
                accentColor: AppColors.navy,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatCard(
                value: '${profile.mealsServed}',
                label: 'Meals\nServed',
                accentColor: AppColors.amber,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatCard(
                value: '${profile.bloodUnits}',
                label: 'Blood\nUnits',
                accentColor: AppColors.emergencyRed,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Segmented switch
        SegmentedButton<_SquadView>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment<_SquadView>(
              value: _SquadView.activeTickets,
              icon: const Icon(Icons.assignment_turned_in_outlined, size: 18),
              label: Text(
                'My Active Tickets (${widget.activeTickets.length})',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            ButtonSegment<_SquadView>(
              value: _SquadView.squadRoster,
              icon: const Icon(Icons.groups_outlined, size: 18),
              label: Text(
                'Squad Roster (${widget.roster.length})',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
          selected: {_selectedView},
          style: ButtonStyle(
            backgroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return AppColors.navy;
              }
              return AppColors.surface;
            }),
            foregroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return Colors.white;
              }
              return AppColors.textSecondary;
            }),
            side: const WidgetStatePropertyAll(
              BorderSide(color: AppColors.border),
            ),
            shape: WidgetStatePropertyAll(
              RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadii.control),
              ),
            ),
            padding: const WidgetStatePropertyAll(
              EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            ),
            textStyle: WidgetStatePropertyAll(
              theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 12.5,
              ),
            ),
          ),
          onSelectionChanged: (selection) =>
              setState(() => _selectedView = selection.first),
        ),
        const SizedBox(height: 16),

        if (_selectedView == _SquadView.activeTickets) ...[
          if (widget.activeTickets.isEmpty)
            AppCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Icon(
                    Icons.task_alt_rounded,
                    color: AppColors.green,
                    size: 36,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'All caught up!',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tap Claim Ticket on any pending request in Dispatch to assign it to your squad.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            )
          else
            for (var i = 0; i < widget.activeTickets.length; i++) ...[
              TicketCard(
                ticket: widget.activeTickets[i],
                showCompleteButton: true,
                onMarkEnRoute: widget.onMarkEnRoute != null &&
                        widget.activeTickets[i].status == TicketStatus.claimed
                    ? () => widget.onMarkEnRoute!(widget.activeTickets[i])
                    : null,
                onComplete: () =>
                    widget.onCompleteTicket(widget.activeTickets[i]),
              ),
              if (i < widget.activeTickets.length - 1)
                const SizedBox(height: 12),
            ],
        ] else ...[
          for (var i = 0; i < widget.roster.length; i++) ...[
            _RosterMemberCard(member: widget.roster[i]),
            if (i < widget.roster.length - 1) const SizedBox(height: 10),
          ],
        ],
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.value,
    required this.label,
    required this.accentColor,
  });

  final String value;
  final String label;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: accentColor,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
              fontSize: 11.5,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}

class _RosterMemberCard extends StatelessWidget {
  const _RosterMemberCard({required this.member});

  final SquadMember member;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.navySoft,
            child: Text(
              member.initials,
              style: theme.textTheme.labelLarge?.copyWith(
                color: AppColors.navy,
                fontWeight: FontWeight.w800,
              ),
            ),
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
                        member.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (member.isVerified) ...[
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.verified_rounded,
                        size: 15,
                        color: AppColors.green,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${member.role} · ${member.zone}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    ...member.skills.map((s) => SkillChip(label: s)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              StatusPill(
                label: member.isAvailable ? 'ACTIVE' : 'ON SHIFT',
                foregroundColor: member.isAvailable
                    ? AppColors.green
                    : AppColors.textSecondary,
                backgroundColor: member.isAvailable
                    ? AppColors.greenSoft
                    : AppColors.surfaceMuted,
                borderColor: member.isAvailable
                    ? AppColors.greenBorder
                    : AppColors.border,
                dense: true,
              ),
              const SizedBox(height: 8),
              Text(
                '${member.missionsCount} missions',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
