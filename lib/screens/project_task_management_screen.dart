// lib/screens/project_task_management_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/project.dart';
import '../models/task.dart';
import '../providers/time_entry_provider.dart';

/// [ProjectTaskManagementScreen] is a Flutter widget that serves as the main
/// screen for managing projects and tasks within the application.
///
/// Satisfies user story 6: Manage projects and tasks in app settings.
class ProjectTaskManagementScreen extends StatelessWidget {
  const ProjectTaskManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F6FA),
        appBar: AppBar(
          backgroundColor: const Color(0xFF4361EE),
          foregroundColor: Colors.white,
          title: const Text('Manage',
              style: TextStyle(fontWeight: FontWeight.w700)),
          elevation: 0,
          bottom: const TabBar(
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white60,
            tabs: [
              Tab(icon: Icon(Icons.folder_outlined), text: 'Projects'),
              Tab(icon: Icon(Icons.task_alt_outlined), text: 'Tasks'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _ProjectsTab(),
            _TasksTab(),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Projects Tab
// ══════════════════════════════════════════════════════════════════════════════

class _ProjectsTab extends StatelessWidget {
  const _ProjectsTab();

  // Preset color swatches for projects
  static const _colorOptions = [
    '#4361EE', '#7B2D8B', '#E63946', '#2ECC71',
    '#F39C12', '#1ABC9C', '#E74C3C', '#3498DB',
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TimeEntryProvider>();
    final projects = provider.projects;

    return Column(
      children: [
        Expanded(
          child: projects.isEmpty
              ? _emptyHint('No projects yet', Icons.folder_off_outlined)
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  itemCount: projects.length,
                  itemBuilder: (context, i) =>
                      _ProjectTile(project: projects[i]),
                ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: () => _showAddDialog(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4361EE),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.add),
              label: const Text('Add Project',
                  style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ),
        ),
      ],
    );
  }

  void _showAddDialog(BuildContext context) {
    final nameController = TextEditingController();
    String selectedColor = _colorOptions[0];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('New Project',
              style: TextStyle(fontWeight: FontWeight.w700)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Project name',
                  border: OutlineInputBorder(),
                ),
                autofocus: true,
              ),
              const SizedBox(height: 16),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Color',
                    style: TextStyle(fontWeight: FontWeight.w600)),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: _colorOptions.map((hex) {
                  final color = _hexColor(hex);
                  return GestureDetector(
                    onTap: () =>
                        setDialogState(() => selectedColor = hex),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: selectedColor == hex
                            ? Border.all(color: Colors.black, width: 2.5)
                            : null,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4361EE),
                  foregroundColor: Colors.white),
              onPressed: () {
                final name = nameController.text.trim();
                if (name.isEmpty) return;
                context.read<TimeEntryProvider>().addProject(Project(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      name: name,
                      color: selectedColor,
                    ));
                Navigator.pop(ctx);
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProjectTile extends StatelessWidget {
  final Project project;
  const _ProjectTile({required this.project});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<TimeEntryProvider>();
    final color = _hexColor(project.color);
    final totalHours = provider.totalHoursForProject(project.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 2))
        ],
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.15),
          child: Icon(Icons.folder, color: color),
        ),
        title: Text(project.name,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(
          '${totalHours.toStringAsFixed(1)}h logged · '
          '${provider.tasksForProject(project.id).length} tasks',
          style: const TextStyle(fontSize: 12),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.red),
          onPressed: () => _confirmDelete(context, provider),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, TimeEntryProvider provider) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Project?'),
        content: Text(
            'This will also delete all tasks and time entries for "${project.name}".'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () {
              provider.deleteProject(project.id);
              Navigator.pop(context);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Tasks Tab
// ══════════════════════════════════════════════════════════════════════════════

class _TasksTab extends StatefulWidget {
  const _TasksTab();

  @override
  State<_TasksTab> createState() => _TasksTabState();
}

class _TasksTabState extends State<_TasksTab> {
  Project? _filterProject;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TimeEntryProvider>();
    final projects = provider.projects;

    final tasks = _filterProject == null
        ? provider.tasks
        : provider.tasksForProject(_filterProject!.id);

    return Column(
      children: [
        // Project filter
        if (projects.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: DropdownButtonFormField<Project?>(
              value: _filterProject,
              decoration: InputDecoration(
                labelText: 'Filter by project',
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10)),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: [
                const DropdownMenuItem(value: null, child: Text('All projects')),
                ...projects.map(
                    (p) => DropdownMenuItem(value: p, child: Text(p.name))),
              ],
              onChanged: (p) => setState(() => _filterProject = p),
            ),
          ),
        Expanded(
          child: tasks.isEmpty
              ? _emptyHint('No tasks yet', Icons.assignment_outlined)
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  itemCount: tasks.length,
                  itemBuilder: (context, i) => _TaskTile(task: tasks[i]),
                ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: projects.isEmpty
                  ? null
                  : () => _showAddDialog(context, provider, projects),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4361EE),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.add),
              label: Text(
                projects.isEmpty ? 'Add a project first' : 'Add Task',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showAddDialog(
      BuildContext context, TimeEntryProvider provider, List<Project> projects) {
    final nameController = TextEditingController();
    Project? selectedProject = _filterProject ?? projects.first;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('New Task',
              style: TextStyle(fontWeight: FontWeight.w700)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Task name',
                  border: OutlineInputBorder(),
                ),
                autofocus: true,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<Project>(
                value: selectedProject,
                decoration: const InputDecoration(
                  labelText: 'Project',
                  border: OutlineInputBorder(),
                ),
                items: projects
                    .map((p) =>
                        DropdownMenuItem(value: p, child: Text(p.name)))
                    .toList(),
                onChanged: (p) => setDialogState(() => selectedProject = p),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4361EE),
                  foregroundColor: Colors.white),
              onPressed: () {
                final name = nameController.text.trim();
                if (name.isEmpty || selectedProject == null) return;
                provider.addTask(Task(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  name: name,
                  projectId: selectedProject!.id,
                ));
                Navigator.pop(ctx);
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskTile extends StatelessWidget {
  final Task task;
  const _TaskTile({required this.task});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<TimeEntryProvider>();
    final project = provider.projectById(task.projectId);
    final color = _hexColor(project?.color ?? '#4361EE');

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 2))
        ],
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.15),
          child: Icon(Icons.check_circle_outline, color: color, size: 20),
        ),
        title: Text(task.name,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(project?.name ?? 'Unknown project',
            style: const TextStyle(fontSize: 12)),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.red),
          onPressed: () => _confirmDelete(context, provider),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, TimeEntryProvider provider) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Task?'),
        content: Text(
            'This will also delete all time entries for "${task.name}".'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () {
              provider.deleteTask(task.id);
              Navigator.pop(context);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

// ── Shared utilities ──────────────────────────────────────────────────────────

Color _hexColor(String hex) {
  final h = hex.replaceAll('#', '');
  return Color(int.parse('FF$h', radix: 16));
}

Widget _emptyHint(String text, IconData icon) {
  return Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 60, color: Colors.grey.shade300),
        const SizedBox(height: 12),
        Text(text,
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade500)),
      ],
    ),
  );
}