import 'package:flutter/material.dart';

import '../models/help_ticket.dart';
import '../theme/app_theme.dart';

class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    required this.foregroundColor,
    required this.backgroundColor,
    this.borderColor,
    this.icon,
    this.dense = false,
  });

  factory StatusPill.forTicket(HelpTicket ticket) {
    switch (ticket.status) {
      case TicketStatus.pending:
        final isOpenFood = ticket.type == RequestType.food;
        return StatusPill(
          label: 'PENDING',
          icon: Icons.schedule_rounded,
          foregroundColor: isOpenFood
              ? AppColors.amberDark
              : AppColors.emergencyRedDark,
          backgroundColor: isOpenFood
              ? AppColors.amberSoft
              : AppColors.emergencyRedSoft,
          borderColor: isOpenFood
              ? AppColors.amberBorder
              : AppColors.emergencyRedBorder,
        );
      case TicketStatus.claimed:
        return StatusPill(
          label: ticket.status.pillText(ticket.claimedBySquad),
          icon: Icons.shield_outlined,
          foregroundColor: AppColors.navy,
          backgroundColor: AppColors.navySoft,
          borderColor: AppColors.navyBorder,
        );
      case TicketStatus.enRoute:
        return StatusPill(
          label: ticket.status.pillText(ticket.claimedBySquad),
          icon: Icons.local_shipping_outlined,
          foregroundColor: Colors.white,
          backgroundColor: AppColors.navy,
          borderColor: AppColors.navy,
        );
      case TicketStatus.completed:
        return const StatusPill(
          label: 'COMPLETED',
          icon: Icons.check_circle_rounded,
          foregroundColor: AppColors.green,
          backgroundColor: AppColors.greenSoft,
          borderColor: AppColors.greenBorder,
        );
    }
  }

  factory StatusPill.verified(String label) {
    return StatusPill(
      label: label,
      icon: Icons.verified_rounded,
      foregroundColor: AppColors.green,
      backgroundColor: AppColors.greenSoft,
      borderColor: AppColors.greenBorder,
    );
  }

  factory StatusPill.urgent(String label) {
    return StatusPill(
      label: label,
      icon: Icons.priority_high_rounded,
      foregroundColor: Colors.white,
      backgroundColor: AppColors.emergencyRed,
      borderColor: AppColors.emergencyRed,
      dense: true,
    );
  }

  final String label;
  final Color foregroundColor;
  final Color backgroundColor;
  final Color? borderColor;
  final IconData? icon;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 8 : 9,
        vertical: dense ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(
          color: borderColor ?? foregroundColor.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: dense ? 11.5 : 13, color: foregroundColor),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: foregroundColor,
                fontSize: dense ? 9.5 : 10.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.45,
                height: 1.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SkillChip extends StatelessWidget {
  const SkillChip({super.key, required this.label});

  final String label;

  IconData _iconForSkill(String skill) {
    final lower = skill.toLowerCase();
    if (lower.contains('bike') || lower.contains('rider')) {
      return Icons.two_wheeler_rounded;
    }
    if (lower.contains('4x4')) return Icons.directions_car_filled_rounded;
    if (lower.contains('swim')) return Icons.pool_rounded;
    if (lower.contains('first aid') || lower.contains('nurs')) {
      return Icons.medical_services_outlined;
    }
    if (lower.contains('blood')) return Icons.bloodtype_outlined;
    if (lower.contains('food')) return Icons.restaurant_outlined;
    if (lower.contains('rope')) return Icons.terrain_rounded;
    if (lower.contains('radio')) return Icons.settings_input_antenna_rounded;
    if (lower.contains('lifting')) return Icons.fitness_center_rounded;
    if (lower.contains('electr')) return Icons.bolt_rounded;
    return Icons.check_circle_outline_rounded;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _iconForSkill(label),
            size: 13,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: 4.5),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 11.5,
            ),
          ),
        ],
      ),
    );
  }
}
