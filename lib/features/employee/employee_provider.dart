import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/models/user_model.dart';
import '../../core/models/task_model.dart';
import '../../core/services/local_storage_service.dart';
import '../../core/services/firestore_service.dart';

class EmployeeProvider extends ChangeNotifier {
  final LocalStorageService localStorageService;
  final FirestoreService firestoreService;

  EmployeeProvider({
    required this.localStorageService,
    required this.firestoreService,
  });

  List<TaskModel> _employeeTasks = [];
  List<UserModel> _allEmployees = [];
  double _averageRating = 0.0;
  bool _isLoading = false;
  String? _error;

  List<TaskModel> get employeeTasks => _employeeTasks;
  List<UserModel> get allEmployees => _allEmployees;
  double get averageRating => _averageRating;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadEmployeeTasks(String employeeId, String companyId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _employeeTasks =
          await localStorageService.getTasksByEmployee(employeeId);
      if (_employeeTasks.isEmpty) {
        _employeeTasks =
            await firestoreService.getTasksByEmployee(employeeId, companyId);
      }
      _calculateAverageRating();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadAllEmployees(String companyId) async {
    try {
      _allEmployees =
          await firestoreService.getEmployeesByCompany(companyId);
      _allEmployees.sort((a, b) => b.toString().compareTo(a.toString()));
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> updateTaskStatus(
      String taskId, TaskStatus status, int? timeSpentMinutes) async {
    try {
      final taskIndex =
          _employeeTasks.indexWhere((task) => task.id == taskId);
      if (taskIndex != -1) {
        final updatedTask = _employeeTasks[taskIndex].copyWith(
          status: status,
          timeSpentMinutes: timeSpentMinutes,
          isSynced: false,
        );

        _employeeTasks[taskIndex] = updatedTask;
        await localStorageService.saveTask(updatedTask);

        if (status == TaskStatus.completed) {
          await firestoreService.updateTaskStatus(taskId, status);
        }

        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  void _calculateAverageRating() {
    final completedTasks =
        _employeeTasks.where((task) => task.rating != null).toList();
    if (completedTasks.isEmpty) {
      _averageRating = 0.0;
    } else {
      final totalRating =
          completedTasks.fold<int>(0, (sum, task) => sum + (task.rating ?? 0));
      _averageRating = totalRating / completedTasks.length;
    }
  }

  int getEmployeeRanking(String employeeId) {
    final sortedByRating = [..._allEmployees]
        .where((emp) => emp.role == UserRole.employee)
        .toList();
    sortedByRating.sort((a, b) => b.toString().compareTo(a.toString()));

    return sortedByRating.indexWhere((emp) => emp.id == employeeId) + 1;
  }
}
