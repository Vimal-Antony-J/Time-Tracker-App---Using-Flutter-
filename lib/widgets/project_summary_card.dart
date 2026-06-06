// lib/widgets/project_summary_card.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/time_entry.dart';
import '../providers/time_entry_provider.dart';

/// Displays a collapsible card for a single project, listing its time entries.
/// Satisfies user stories 1, 4, and 5.
class ProjectSummaryCard extends StatefulWidget {
  final String projectName;
  final String projectColor;
  final double totalHours;
  final List<TimeEntry> entries;
  final TimeEntryProvider provider;

  const ProjectSummaryCard({
    super.key,
    required this.projectName,
    required this.projectColor,
    required this.totalHours,
    required this.entries,
    required this.provider,
  });

  @override
  State<ProjectSummaryCard> createState() => _ProjectSummaryCardState();
}

class _ProjectSummaryCardState extends State<ProjectSummaryCard> {
  bool _expanded = true;

  Color get _color {
    final hex = widget.projectColor.replaceAll('#', '');
    return Color(int.parse('FF$hex', radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 3))
        ],
      ),
      child: Column(
        children: [
          // ── Project header ──────────────────────────────────────────────
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 4,
                    height: 40,
                    decoration: BoxDecoration(
                      color: _color,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.projectName,
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${widget.totalHours.toStringAsFixed(1)}h total · '
                          '${widget.entries.length} entr${widget.entries.length == 1 ? "y" : "ies"}',
                          style: TextStyle(
                              fontSize: 12, color: Colors.grey.shade500),
                        ),
                      ],
                    ),
                  ),
                  // Progress indicator
                  _HoursRing(hours: widget.totalHours, color: _color),
                  const SizedBox(width: 8),
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: Colors.grey.shade400,
                  ),
                ],
              ),
            ),
          ),

          // ── Entries list ────────────────────────────────────────────────
          if (_expanded) ...[
            const Divider(height: 1, indent: 16, endIndent: 16),
            ...widget.entries.map(
              (entry) => _EntryRow(
                entry: entry,
                provider: widget.provider,
                accentColor: _color,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Hours ring ────────────────────────────────────────────────────────────────

class _HoursRing extends StatelessWidget {
  final double hours;
  final Color color;
  const _HoursRing({required this.hours, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withOpacity(0.1),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              hours.toStringAsFixed(1),
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: color),
            ),
            Text('hrs',
                style: TextStyle(fontSize: 8, color: color.withOpacity(0.7))),
          ],
        ),
      ),
    );
  }
}

// ── Entry row ─────────────────────────────────────────────────────────────────

class _EntryRow extends StatelessWidget {
  final TimeEntry entry;
  final TimeEntryProvider provider;
  final Color accentColor;

  const _EntryRow({
    required this.entry,
    required this.provider,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final task = provider.taskById(entry.taskId);
    final dateStr = DateFormat('MMM d, yyyy').format(entry.date);

    return Dismissible(
      key: Key(entry.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: const BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      confirmDismiss: (_) => _confirmDelete(context),
      onDismissed: (_) => provider.deleteEntry(entry.id),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            // Duration badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: accentColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                entry.durationLabel,
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: accentColor),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task?.name ?? 'Unknown Task',
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Row(
                    children: [
                      Icon(Icons.calendar_today_outlined,
                          size: 10, color: Colors.grey.shade400),
                      const SizedBox(width: 3),
                      Text(dateStr,
                          style: TextStyle(
                              fontSize: 11, color: Colors.grey.shade400)),
                      if (entry.notes.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Icon(Icons.notes,
                            size: 10, color: Colors.grey.shade400),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            entry.notes,
                            style: TextStyle(
                                fontSize: 11, color: Colors.grey.shade400),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            // Delete icon button (in addition to swipe)
            IconButton(
              icon: const Icon(Icons.delete_outline,
                  size: 18, color: Colors.redAccent),
              onPressed: () async {
                if (await _confirmDelete(context)) {
                  provider.deleteEntry(entry.id);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<bool> _confirmDelete(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Delete Entry?'),
            content: const Text('This time entry will be permanently removed.'),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel')),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white),
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Delete'),
              ),
            ],
          ),
        ) ??
        false;
  }
}