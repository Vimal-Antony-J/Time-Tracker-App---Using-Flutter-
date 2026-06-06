// lib/providers/time_entry_provider.dart

import 'dart:convert';
import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/project.dart';
import '../models/task.dart';
import '../models/time_entry.dart';

/// [TimeEntryProvider] manages the complete state of the time-tracking app.
/// It extends [ChangeNotifier] so widgets can listen and rebuild on updates.
/// All data is persisted via SharedPreferences automatically on every mutation.
class TimeEntryProvider extends ChangeNotifier {
  static const _kProjects = 'tt_projects';
  static const _kTasks = 'tt_tasks';
  static const _kEntries = 'tt_entries';

  List<Project> _projects = [];
  List<Task> _tasks = [];
  List<TimeEntry> _entries = [];
  bool _initialized = false;
  late SharedPreferences _prefs;

  List<Project> get projects => List.unmodifiable(_projects);
  List<Task> get tasks => List.unmodifiable(_tasks);
  List<TimeEntry> get entries => List.unmodifiable(_entries);
  bool get initialized => _initialized;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _loadFromStorage();
    _initialized = true;
    notifyListeners();
  }

  void _loadFromStorage() {
    final rawProjects = _prefs.getString(_kProjects);
    if (rawProjects != null) {
      final list = jsonDecode(rawProjects) as List<dynamic>;
      _projects = list.map((e) => Project.fromJson(e as Map<String, dynamic>)).toList();
    }

    final rawTasks = _prefs.getString(_kTasks);
    if (rawTasks != null) {
      final list = jsonDecode(rawTasks) as List<dynamic>;
      _tasks = list.map((e) => Task.fromJson(e as Map<String, dynamic>)).toList();
    }

    final rawEntries = _prefs.getString(_kEntries);
    if (rawEntries != null) {
      final list = jsonDecode(rawEntries) as List<dynamic>;
      _entries = list.map((e) => TimeEntry.fromJson(e as Map<String, dynamic>)).toList();
    }
  }

  void _saveProjects() => _prefs.setString(_kProjects, jsonEncode(_projects.map((p) => p.toJson()).toList()));
  void _saveTasks() => _prefs.setString(_kTasks, jsonEncode(_tasks.map((t) => t.toJson()).toList()));
  void _saveEntries() => _prefs.setString(_kEntries, jsonEncode(_entries.map((e) => e.toJson()).toList()));

  
  void addProject(Project project) {
    _projects.add(project);
    _saveProjects();
    notifyListeners();
  }

  void updateProject(Project updated) {
    final idx = _projects.indexWhere((p) => p.id == updated.id);
    if (idx == -1) return;
    _projects[idx] = updated;
    _saveProjects();
    notifyListeners();
  }

  void deleteProject(String projectId) {
    _projects.removeWhere((p) => p.id == projectId);
    _tasks.removeWhere((t) => t.projectId == projectId);
    _entries.removeWhere((e) => e.projectId == projectId);
    _saveProjects();
    _saveTasks();
    _saveEntries();
    notifyListeners();
  }

  Project? projectById(String id) => _projects.firstWhereOrNull((p) => p.id == id);


  void addTask(Task task) {
    _tasks.add(task);
    _saveTasks();
    notifyListeners();
  }

  void deleteTask(String taskId) {
    _tasks.removeWhere((t) => t.id == taskId);
    _entries.removeWhere((e) => e.taskId == taskId);
    _saveTasks();
    _saveEntries();
    notifyListeners();
  }

  List<Task> tasksForProject(String projectId) =>
      _tasks.where((t) => t.projectId == projectId).toList();

  Task? taskById(String id) => _tasks.firstWhereOrNull((t) => t.id == id);



  void addEntry(TimeEntry entry) {
    _entries.add(entry);
    _saveEntries();
    notifyListeners();
  }

  void deleteEntry(String entryId) {
    _entries.removeWhere((e) => e.id == entryId);
    _saveEntries();
    notifyListeners();
  }

 

  Map<String, List<TimeEntry>> get entriesByProject =>
      groupBy(_entries, (TimeEntry e) => e.projectId);

  double totalHoursForProject(String projectId) => _entries
      .where((e) => e.projectId == projectId)
      .fold(0.0, (sum, e) => sum + e.totalHours);

  double get grandTotalHours => _entries.fold(0.0, (sum, e) => sum + e.totalHours);
}