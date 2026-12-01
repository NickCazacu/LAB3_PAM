import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/appointment_details.dart';
import 'section_header.dart';

/// Horizontal list of selectable chips (working hours, dates).
class SlotSelector extends StatelessWidget {
  const SlotSelector({
    super.key,
    required this.group,
    required this.selectedId,
    required this.onSelected,
  });

  final SlotGroup group;
  final String? selectedId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: group.title,
          trailing: group.showAll
              ? const Text(
                  'See all',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                )
              : null,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final slot in group.slots)
              ChoiceChip(
                label: Text(slot.label),
                selected: slot.id == selectedId,
                onSelected: (_) => onSelected(slot.id),
                showCheckmark: false,
                selectedColor: AppColors.primary,
                backgroundColor: AppColors.surface,
                side: BorderSide(
                  color: slot.id == selectedId
                      ? AppColors.primary
                      : AppColors.border,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 10,
                ),
                labelStyle: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: slot.id == selectedId
                      ? Colors.white
                      : AppColors.textPrimary,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
