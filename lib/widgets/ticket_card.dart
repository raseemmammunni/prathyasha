import 'package:flutter/material.dart';

import '../models/help_ticket.dart';
import '../services/emergency_actions.dart';
import '../theme/app_theme.dart';
import 'app_card.dart';
import 'status_pill.dart';

class TicketCard extends StatelessWidget {
  const TicketCard({
    super.key,
    required this.ticket,
    this.onRespond,
    this.onMarkEnRoute,
    this.onComplete,
    this.showCompleteButton = false,
    this.respondLabel = 'Respond',
  });

  final HelpTicket ticket;
  final VoidCallback? onRespond;
  final VoidCallback? onMarkEnRoute;
  final VoidCallback? onComplete;
  final bool showCompleteButton;
  final String respondLabel;

  Color get _typeAccent => switch (ticket.type) {
    RequestType.blood => AppColors.emergencyRed,
    RequestType.food => AppColors.amber,
    RequestType.disaster => AppColors.navy,
  };

  Color get _typeSoft => switch (ticket.type) {
    RequestType.blood => AppColors.emergencyRedSoft,
    RequestType.food => AppColors.amberSoft,
    RequestType.disaster => AppColors.navySoft,
  };

  IconData get _typeIcon => switch (ticket.type) {
    RequestType.blood => Icons.bloodtype_rounded,
    RequestType.food => Icons.restaurant_rounded,
    RequestType.disaster => Icons.warning_amber_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCompleted = ticket.status == TicketStatus.completed;
    final isClaimed = ticket.status == TicketStatus.claimed;
    final isEnRoute = ticket.status == TicketStatus.enRoute;

    final borderColor = isCompleted
        ? AppColors.greenBorder
        : isEnRoute
            ? AppColors.navyBorder
            : ticket.isUrgent && ticket.status == TicketStatus.pending
                ? AppColors.emergencyRedBorder
                : AppColors.border;

    final canRespond = ticket.status == TicketStatus.pending && onRespond != null;
    final canMarkEnRoute = showCompleteButton && isClaimed && onMarkEnRoute != null;
    final canComplete =
        showCompleteButton && (isClaimed || isEnRoute) && onComplete != null;

    return AppCard(
      borderColor: borderColor,
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    StatusPill.forTicket(ticket),
                    if (ticket.isUrgent && !isCompleted)
                      StatusPill.urgent('URGENT'),
                    if (ticket.createdByUser)
                      const StatusPill(
                        label: 'YOUR REQUEST',
                        foregroundColor: AppColors.navy,
                        backgroundColor: AppColors.navySoft,
                        borderColor: AppColors.navyBorder,
                        dense: true,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                ticket.id,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: isCompleted ? AppColors.greenSoft : _typeSoft,
                  borderRadius: BorderRadius.circular(11),
                ),
                alignment: Alignment.center,
                child: ticket.bloodGroup != null
                    ? Text(
                        ticket.bloodGroup!,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: isCompleted ? AppColors.green : _typeAccent,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      )
                    : Icon(
                        _typeIcon,
                        color: isCompleted ? AppColors.green : _typeAccent,
                        size: 22,
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ticket.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            ticket.location,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            ticket.note,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontSize: 13.2,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _MetaBadge(
                icon: Icons.near_me_outlined,
                label: ticket.distanceLabel,
              ),
              _MetaBadge(
                icon: Icons.access_time_rounded,
                label: ticket.timeAgo,
              ),
              if (ticket.unitsNeeded != null)
                _MetaBadge(
                  icon: Icons.water_drop_outlined,
                  label:
                      '${ticket.unitsNeeded} ${ticket.unitsNeeded == 1 ? 'Unit' : 'Units'}',
                ),
              if (ticket.headcount != null)
                _MetaBadge(
                  icon: Icons.groups_2_outlined,
                  label: '${ticket.headcount} People',
                ),
              if (ticket.emergencyType != null)
                _MetaBadge(
                  icon: Icons.crisis_alert_rounded,
                  label: ticket.emergencyType!,
                ),
              if (ticket.contactNumber != null &&
                  ticket.contactNumber!.isNotEmpty)
                _MetaBadge(
                  icon: Icons.call_outlined,
                  label: ticket.contactNumber!,
                  highlight: true,
                  onTap: () => EmergencyActions.callNumber(
                    context,
                    number: ticket.contactNumber!,
                    label: ticket.id,
                  ),
                ),
            ],
          ),
          if (canRespond || canMarkEnRoute || canComplete) ...[
            const SizedBox(height: 14),
            const Divider(),
            const SizedBox(height: 12),
            if (canRespond)
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onRespond,
                  style: FilledButton.styleFrom(
                    backgroundColor: _typeAccent,
                    minimumSize: const Size(0, 44),
                  ),
                  icon: const Icon(Icons.volunteer_activism_rounded, size: 18),
                  label: Text(respondLabel),
                ),
              )
            else if (canMarkEnRoute)
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: onMarkEnRoute,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.navy,
                        minimumSize: const Size(0, 44),
                      ),
                      icon: const Icon(Icons.directions_run_rounded, size: 18),
                      label: const Text('En Route'),
                    ),
                  ),
                  if (canComplete) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onComplete,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.green,
                          side: const BorderSide(
                            color: AppColors.greenBorder,
                            width: 1.2,
                          ),
                          minimumSize: const Size(0, 44),
                        ),
                        icon: const Icon(Icons.task_alt_rounded, size: 18),
                        label: const Text('Complete'),
                      ),
                    ),
                  ],
                ],
              )
            else if (canComplete)
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onComplete,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.green,
                    minimumSize: const Size(0, 44),
                  ),
                  icon: const Icon(Icons.task_alt_rounded, size: 18),
                  label: const Text('Mark Completed'),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _MetaBadge extends StatelessWidget {
  const _MetaBadge({
    required this.icon,
    required this.label,
    this.onTap,
    this.highlight = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: highlight ? AppColors.navySoft : AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(8),
        border: highlight ? Border.all(color: AppColors.navyBorder) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 13,
            color: highlight ? AppColors.navy : AppColors.textMuted,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: highlight ? AppColors.navy : AppColors.textPrimary,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return content;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: content,
    );
  }
}
