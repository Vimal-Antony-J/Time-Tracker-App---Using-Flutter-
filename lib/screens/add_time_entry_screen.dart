// lib/screens/add_time_entry_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/project.dart';
import '../models/task.dart';
import '../models/time_entry.dart';
import '../providers/time_entry_provider.dart';

/// [AddTimeEntryScreen] is a Flutter widget representing the screen for adding
/// new time entries to the application.
///
/// Satisfies user stories:
///  2. Add a time tracking entry with project, task, total time, date, notes.
///  3. Entries saved locally to persist across sessions.
class AddTimeEntryScreen extends StatefulWidget {
  const AddTimeEntryScreen({super.key});

  @override
  State<AddTimeEntryScreen> createState() => _AddTimeEntryScreenState();
}

class _AddTimeEntryScreenState extends State<AddTimeEntryScreen> {
  final _formKey = GlobalKey<FormState>();

  // Form field controllers
  final _notesController = TextEditingController();

  Project? _selectedProject;
  Task? _selectedTask;
  DateTime _selectedDate = DateTime.now();
  int _hours = 0;
  int _minutes = 30;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TimeEntryProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF4361EE),
        foregroundColor: Colors.white,
        title: const Text('Log Time',
            style: TextStyle(fontWeight: FontWeight.w700)),
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _SectionLabel('Project & Task'),
            _buildProjectDropdown(provider),
            const SizedBox(height: 12),
            _buildTaskDropdown(provider),
            const SizedBox(height: 20),
            _SectionLabel('Duration'),
            _buildDurationPicker(),
            const SizedBox(height: 20),
            _SectionLabel('Date'),
            _buildDatePicker(context),
            const SizedBox(height: 20),
            _SectionLabel('Notes (optional)'),
            _buildNotesField(),
            const SizedBox(height: 32),
            _buildSaveButton(provider),
          ],
        ),
      ),
    );
  }

  

  Widget _buildProjectDropdown(TimeEntryProvider provider) {
    return _Card(
      child: DropdownButtonFormField<Project>(
        value: _selectedProject,
        decoration: const InputDecoration(
          labelText: 'Project',
          border: InputBorder.none,
          prefixIcon: Icon(Icons.folder_outlined, color: Color(0xFF4361EE)),
        ),
        items: provider.projects
            .map((p) => DropdownMenuItem(value: p, child: Text(p.name)))
            .toList(),
        validator: (v) => v == null ? 'Please select a project' : null,
        onChanged: (project) {
          setState(() {
            _selectedProject = project;
            _selectedTask = null; 
          });
        },
        hint: const Text('Select project'),
      ),
    );
  }

  // ── Task dropdown ─────────────────────────────────────────────────────────

  Widget _buildTaskDropdown(TimeEntryProvider provider) {
    final availableTasks = _selectedProject == null
        ? <Task>[]
        : provider.tasksForProject(_selectedProject!.id);

    return _Card(
      child: DropdownButtonFormField<Task>(
        value: _selectedTask,
        decoration: const InputDecoration(
          labelText: 'Task',
          border: InputBorder.none,
          prefixIcon: Icon(Icons.task_alt_outlined, color: Color(0xFF4361EE)),
        ),
        items: availableTasks
            .map((t) => DropdownMenuItem(value: t, child: Text(t.name)))
            .toList(),
        validator: (v) => v == null ? 'Please select a task' : null,
        onChanged: _selectedProject == null
            ? null
            : (task) => setState(() => _selectedTask = task),
        hint: Text(_selectedProject == null
            ? 'Select project first'
            : availableTasks.isEmpty
                ? 'No tasks for this project'
                : 'Select task'),
      ),
    );
  }

  // ── Duration picker ───────────────────────────────────────────────────────

  Widget _buildDurationPicker() {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.timer_outlined, color: Color(0xFF4361EE)),
              const SizedBox(width: 12),
              Text(
                _formatDuration(),
                style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF4361EE)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Hours: $_hours',
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600)),
                    Slider(
                      value: _hours.toDouble(),
                      min: 0,
                      max: 23,
                      divisions: 23,
                      activeColor: const Color(0xFF4361EE),
                      onChanged: (v) => setState(() => _hours = v.round()),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Minutes: $_minutes',
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600)),
                    Slider(
                      value: _minutes.toDouble(),
                      min: 0,
                      max: 55,
                      divisions: 11, // steps of 5
                      activeColor: const Color(0xFF4361EE),
                      onChanged: (v) =>
                          setState(() => _minutes = (v / 5).round() * 5),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDuration() {
    if (_hours > 0 && _minutes > 0) return '${_hours}h ${_minutes}m';
    if (_hours > 0) return '${_hours}h';
    if (_minutes > 0) return '${_minutes}m';
    return '0m';
  }

  // ── Date picker ───────────────────────────────────────────────────────────

  Widget _buildDatePicker(BuildContext context) {
    return _Card(
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.calendar_today_outlined,
            color: Color(0xFF4361EE)),
        title: Text(DateFormat('EEEE, MMM d, yyyy').format(_selectedDate)),
        trailing: const Icon(Icons.chevron_right),
        onTap: () async {
          final picked = await showDatePicker(
            context: context,
            initialDate: _selectedDate,
            firstDate: DateTime(2020),
            lastDate: DateTime.now(),
            builder: (context, child) => Theme(
              data: Theme.of(context).copyWith(
                colorScheme: const ColorScheme.light(
                  primary: Color(0xFF4361EE),
                ),
              ),
              child: child!,
            ),
          );
          if (picked != null) setState(() => _selectedDate = picked);
        },
      ),
    );
  }

  // ── Notes field ───────────────────────────────────────────────────────────

  Widget _buildNotesField() {
    return _Card(
      child: TextFormField(
        controller: _notesController,
        maxLines: 3,
        decoration: const InputDecoration(
          hintText: 'What did you work on?',
          border: InputBorder.none,
          prefixIcon: Padding(
            padding: EdgeInsets.only(bottom: 42),
            child: Icon(Icons.notes_outlined, color: Color(0xFF4361EE)),
          ),
        ),
      ),
    );
  }

  // ── Save button ───────────────────────────────────────────────────────────

  Widget _buildSaveButton(TimeEntryProvider provider) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: () => _save(provider),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF4361EE),
          foregroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 2,
        ),
        child: const Text('Save Entry',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      ),
    );
  }

  void _save(TimeEntryProvider provider) {
    if (!_formKey.currentState!.validate()) return;

    if (_hours == 0 && _minutes == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a duration greater than 0')),
      );
      return;
    }

    final totalHours = _hours + (_minutes / 60.0);

    final entry = TimeEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      projectId: _selectedProject!.id,
      taskId: _selectedTask!.id,
      totalHours: totalHours,
      date: _selectedDate,
      notes: _notesController.text.trim(),
    );

    provider.addEntry(entry);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Time entry saved!'),
        backgroundColor: Color(0xFF2ECC71),
      ),
    );

    Navigator.pop(context);
  }
}

// ── Shared helpers ────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
          color: Color(0xFF9097A5),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: child,
    );
  }
}