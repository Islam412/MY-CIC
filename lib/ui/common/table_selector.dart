import 'package:flutter/material.dart';

import '../../core/system_tables.dart';
import '../../core/theme.dart';
import '../../core/translations.dart';
import 'widgets.dart';

/// Reusable grouped picker for system tables/modules. Used when creating a
/// permission group, editing a user's access, or creating a new account.
class SystemTableSelector extends StatelessWidget {
  final Set<String> selected;
  final ValueChanged<Set<String>> onChanged;
  final Color? accent;
  final bool showBulkActions;
  final bool showSystemSection;
  final String emptyHint;

  const SystemTableSelector({
    super.key,
    required this.selected,
    required this.onChanged,
    this.accent,
    this.showBulkActions = true,
    this.showSystemSection = true,
    this.emptyHint = '',
  });

  @override
  Widget build(BuildContext context) {
    final color = accent ?? context.primary;
    final sections = SystemTableSection.values
        .where((s) => showSystemSection || s != SystemTableSection.system)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showBulkActions)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              children: [
                Expanded(
                  child: AppText(
                    selected.isEmpty ? 'لم يتم تحديد جداول' : '${selected.length} جدول/وحدة محددة',
                    style: const TextStyle(fontSize: 11, color: AppColors.muted, fontWeight: FontWeight.w600),
                  ),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    minimumSize: const Size(0, 30),
                  ),
                  onPressed: () => onChanged({...Tables.ids(SystemTable.values)}),
                  child: const AppText('تحديد الكل', style: TextStyle(fontSize: 10.5)),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    minimumSize: const Size(0, 30),
                  ),
                  onPressed: selected.isEmpty ? null : () => onChanged(<String>{}),
                  child: const AppText('مسح', style: TextStyle(fontSize: 10.5)),
                ),
              ],
            ),
          ),
        if (selected.isEmpty && emptyHint.trim().isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: AppText(emptyHint, style: const TextStyle(fontSize: 10.5, color: AppColors.muted, height: 1.45)),
          ),
        for (final section in sections) _section(context, section, color),
      ],
    );
  }

  Widget _section(BuildContext context, SystemTableSection section, Color color) {
    final items = Tables.grouped(section);
    if (items.isEmpty) return const SizedBox.shrink();
    final allSelected = items.every((t) => selected.contains(t.name));
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: Row(
              children: [
                Icon(section.icon, size: 15, color: color),
                const SizedBox(width: 6),
                Expanded(
                  child: AppText(section.label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: color)),
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () {
                    final next = {...selected};
                    if (allSelected) {
                      for (final table in items) {
                        next.remove(table.name);
                      }
                    } else {
                      for (final table in items) {
                        next.add(table.name);
                      }
                    }
                    onChanged(next);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    child: AppText(
                      allSelected ? 'إلغاء القسم' : 'تحديد القسم',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: items.map((table) {
              final isSelected = selected.contains(table.name);
              return Tooltip(
                message: '${table.route}\n${table.storageLabel}',
                child: FilterChip(
                  selected: isSelected,
                  showCheckmark: true,
                  checkmarkColor: color,
                  selectedColor: color.withValues(alpha: 0.14),
                  backgroundColor: context.isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF4F7FC),
                  side: BorderSide(color: isSelected ? color.withValues(alpha: 0.35) : context.borderColor),
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  avatar: Icon(table.icon, size: 15, color: isSelected ? color : AppColors.muted),
                  label: AppText(
                    table.label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                      color: isSelected ? color : context.onSurfaceColor,
                    ),
                  ),
                  onSelected: (value) {
                    final next = {...selected};
                    if (value) {
                      next.add(table.name);
                    } else {
                      next.remove(table.name);
                    }
                    onChanged(next);
                  },
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

/// Small read-only summary chips for a list of table ids.
class SystemTableChips extends StatelessWidget {
  final List<String> tableIds;
  final Color color;
  final int maxVisible;

  const SystemTableChips({
    super.key,
    required this.tableIds,
    this.color = AppColors.blue,
    this.maxVisible = 6,
  });

  @override
  Widget build(BuildContext context) {
    final tables = Tables.fromIds(tableIds);
    if (tables.isEmpty) return const SizedBox.shrink();
    final visible = tables.take(maxVisible).toList();
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final table in visible) StatusChip(table.label, color),
        if (tables.length > maxVisible) StatusChip('+${tables.length - maxVisible} أخرى', AppColors.muted),
      ],
    );
  }
}
