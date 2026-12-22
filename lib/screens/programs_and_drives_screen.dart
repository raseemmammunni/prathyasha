import 'package:flutter/material.dart';

import '../models/volunteer_opportunity.dart';
import '../theme/app_theme.dart';
import 'discover_screen.dart';
import 'programs_screen.dart';

enum _ProgramsSection { programs, drives }

/// Combined Programs & Drives tab for Volunteer Mode that reuses the existing
/// ProgramsScreen (including the reserved Youth Brigade Pothichoru card) and
/// DiscoverScreen (opportunities feed with category chips & Join toggle).
class ProgramsAndDrivesScreen extends StatefulWidget {
  const ProgramsAndDrivesScreen({
    super.key,
    required this.opportunities,
    required this.showMalayalam,
    required this.onToggleJoin,
  });

  final List<VolunteerOpportunity> opportunities;
  final bool showMalayalam;
  final ValueChanged<VolunteerOpportunity> onToggleJoin;

  @override
  State<ProgramsAndDrivesScreen> createState() =>
      _ProgramsAndDrivesScreenState();
}

class _ProgramsAndDrivesScreenState extends State<ProgramsAndDrivesScreen> {
  _ProgramsSection _section = _ProgramsSection.programs;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<_ProgramsSection>(
              showSelectedIcon: false,
              segments: [
                const ButtonSegment<_ProgramsSection>(
                  value: _ProgramsSection.programs,
                  icon: Icon(Icons.verified_outlined, size: 17),
                  label: Text('Programs'),
                ),
                ButtonSegment<_ProgramsSection>(
                  value: _ProgramsSection.drives,
                  icon: const Icon(Icons.explore_outlined, size: 17),
                  label: Text(
                    'Volunteer Drives (${widget.opportunities.length})',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
              selected: {_section},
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
                textStyle: WidgetStatePropertyAll(
                  theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                  ),
                ),
              ),
              onSelectionChanged: (selection) =>
                  setState(() => _section = selection.first),
            ),
          ),
        ),
        Expanded(
          child: IndexedStack(
            index: _section == _ProgramsSection.programs ? 0 : 1,
            children: [
              ProgramsScreen(showMalayalam: widget.showMalayalam),
              DiscoverScreen(
                opportunities: widget.opportunities,
                showMalayalam: widget.showMalayalam,
                onToggleJoin: widget.onToggleJoin,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
