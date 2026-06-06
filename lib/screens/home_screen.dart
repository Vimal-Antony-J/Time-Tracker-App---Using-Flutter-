// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/time_entry.dart';
import '../providers/time_entry_provider.dart';
import '../widgets/project_summary_card.dart';
import 'add_time_entry_screen.dart';
import 'project_task_management_screen.dart';

/// [HomeScreen] is the main landing screen of the Time Tracker app.
///
/// It satisfies user stories:
///  1. View a list of time spent on different tasks.
///  4. Group time by projects.
///  5. Delete a time entry.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: _buildAppBar(context),
      body: Consumer<TimeEntryProvider>(
        builder: (context, provider, _) {
          if (!provider.initialized) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.entries.isEmpty) {
            return _EmptyState();
          }

          return _EntryList(provider: provider);
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddTimeEntryScreen()),
        ),
        backgroundColor: const Color(0xFF4361EE),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Log Time'),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: const Color(0xFF4361EE),
      foregroundColor: Colors.white,
      elevation: 0,
      title: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'TimeTracker',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
          Text(
            'Track what matters',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w300),
          ),
        ],
      ),
      actions: [
        IconButton(
          tooltip: 'Manage Projects & Tasks',
          icon: const Icon(Icons.settings_outlined),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => const ProjectTaskManagementScreen()),
          ),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(48),
        child: Consumer<TimeEntryProvider>(
          builder: (context, provider, _) => Container(
            color: const Color(0xFF3451D1),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _StatChip(
                  label: 'Total hours',
                  value: provider.grandTotalHours.toStringAsFixed(1),
                ),
                _StatChip(
                  label: 'Entries',
                  value: provider.entries.length.toString(),
                ),
                _StatChip(
                  label: 'Projects',
                  value: provider.projects.length.toString(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}



class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  const _StatChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800)),
        Text(label,
            style: const TextStyle(
                color: Colors.white70, fontSize: 11, letterSpacing: 0.3)),
      ],
    );
  }
}


class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.timer_outlined, size: 72, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            'No time entries yet',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade600),
          ),
          const SizedBox(height: 6),
          Text(
            'Tap + Log Time to start tracking',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade400),
          ),
        ],
      ),
    );
  }
}



class _EntryList extends StatelessWidget {
  final TimeEntryProvider provider;
  const _EntryList({required this.provider});

  @override
  Widget build(BuildContext context) {
    final grouped = provider.entriesByProject;
    final projectIds = grouped.keys.toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
      children: [
        ...projectIds.map((pid) {
          final project = provider.projectById(pid);
          final entries = grouped[pid]!
            ..sort((a, b) => b.date.compareTo(a.date));
          final totalHours = provider.totalHoursForProject(pid);

          return ProjectSummaryCard(
            projectName: project?.name ?? 'Unknown Project',
            projectColor: project?.color ?? '#4361EE',
            totalHours: totalHours,
            entries: entries,
            provider: provider,
          );
        }),
      ],
    );
  }
}