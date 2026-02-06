import 'package:hive_flutter/hive_flutter.dart';
import '../models/user_model.dart';
import '../models/task_model.dart';

abstract class LocalStorageService {
  // User operations
  Future<void> saveUser(UserModel user);
  Future<UserModel?> getUser(String userId);
  Future<List<UserModel>> getAllUsers();
  Future<void> deleteUser(String userId);

  // Task operations
  Future<void> saveTask(TaskModel task);
  Future<TaskModel?> getTask(String taskId);
  Future<List<TaskModel>> getAllTasks();
  Future<List<TaskModel>> getTasksByEmployee(String employeeId);
  Future<List<TaskModel>> getTasksByDayOfWeek(String dayOfWeek);
  Future<void> deleteTask(String taskId);

  // Sync tracking
  Future<DateTime?> getLastSyncTime();
  Future<void> setLastSyncTime(DateTime time);
  Future<void> markTaskAsUnsync(String taskId);
  Future<List<TaskModel>> getUnsyncedTasks();
}

class HiveLocalStorageService implements LocalStorageService {
  static const String usersBoxName = 'users';
  static const String tasksBoxName = 'tasks';
  static const String syncBoxName = 'sync_info';

  late Box<Map> usersBox;
  late Box<Map> tasksBox;
  late Box<dynamic> syncBox;

  Future<void> init() async {
    await Hive.initFlutter();
    usersBox = await Hive.openBox<Map>(usersBoxName);
    tasksBox = await Hive.openBox<Map>(tasksBoxName);
    syncBox = await Hive.openBox(syncBoxName);
  }

  @override
  Future<void> saveUser(UserModel user) async {
    try {
      await usersBox.put(user.id, user.toJson()
          as Map<dynamic, dynamic>); // ignore: unnecessary_cast
    } catch (e) {
      throw Exception('Erro ao salvar usuário localmente: $e');
    }
  }

  @override
  Future<UserModel?> getUser(String userId) async {
    try {
      final userMap = usersBox.get(userId);
      if (userMap != null) {
        final jsonMap = Map<String, dynamic>.from(
            userMap as Map<dynamic, dynamic>); // ignore: unnecessary_cast
        return UserModel.fromJson(jsonMap);
      }
      return null;
    } catch (e) {
      throw Exception('Erro ao obter usuário localmente: $e');
    }
  }

  @override
  Future<List<UserModel>> getAllUsers() async {
    try {
      final users = <UserModel>[];
      for (final value in usersBox.values) {
        final jsonMap = Map<String, dynamic>.from(
            value as Map<dynamic, dynamic>); // ignore: unnecessary_cast
        users.add(UserModel.fromJson(jsonMap));
      }
      return users;
    } catch (e) {
      throw Exception('Erro ao obter todos os usuários: $e');
    }
  }

  @override
  Future<void> deleteUser(String userId) async {
    try {
      await usersBox.delete(userId);
    } catch (e) {
      throw Exception('Erro ao deletar usuário localmente: $e');
    }
  }

  @override
  Future<void> saveTask(TaskModel task) async {
    try {
      await tasksBox.put(task.id, task.toJson()
          as Map<dynamic, dynamic>); // ignore: unnecessary_cast
    } catch (e) {
      throw Exception('Erro ao salvar tarefa localmente: $e');
    }
  }

  @override
  Future<TaskModel?> getTask(String taskId) async {
    try {
      final taskMap = tasksBox.get(taskId);
      if (taskMap != null) {
        final jsonMap = Map<String, dynamic>.from(
            taskMap as Map<dynamic, dynamic>); // ignore: unnecessary_cast
        return TaskModel.fromJson(jsonMap);
      }
      return null;
    } catch (e) {
      throw Exception('Erro ao obter tarefa localmente: $e');
    }
  }

  @override
  Future<List<TaskModel>> getAllTasks() async {
    try {
      final tasks = <TaskModel>[];
      for (final value in tasksBox.values) {
        final jsonMap = Map<String, dynamic>.from(
            value as Map<dynamic, dynamic>); // ignore: unnecessary_cast
        tasks.add(TaskModel.fromJson(jsonMap));
      }
      return tasks;
    } catch (e) {
      throw Exception('Erro ao obter todas as tarefas: $e');
    }
  }

  @override
  Future<List<TaskModel>> getTasksByEmployee(String employeeId) async {
    try {
      final tasks = <TaskModel>[];
      for (final value in tasksBox.values) {
        final jsonMap = Map<String, dynamic>.from(
            value as Map<dynamic, dynamic>); // ignore: unnecessary_cast
        final task = TaskModel.fromJson(jsonMap);
        if (task.assignedEmployeeId == employeeId) {
          tasks.add(task);
        }
      }
      return tasks;
    } catch (e) {
      throw Exception('Erro ao obter tarefas do funcionário: $e');
    }
  }

  @override
  Future<List<TaskModel>> getTasksByDayOfWeek(String dayOfWeek) async {
    try {
      final tasks = <TaskModel>[];
      for (final value in tasksBox.values) {
        final jsonMap = Map<String, dynamic>.from(
            value as Map<dynamic, dynamic>); // ignore: unnecessary_cast
        final task = TaskModel.fromJson(jsonMap);
        if (task.dayOfWeek == dayOfWeek) {
          tasks.add(task);
        }
      }
      return tasks;
    } catch (e) {
      throw Exception('Erro ao obter tarefas por dia da semana: $e');
    }
  }

  @override
  Future<void> deleteTask(String taskId) async {
    try {
      await tasksBox.delete(taskId);
    } catch (e) {
      throw Exception('Erro ao deletar tarefa localmente: $e');
    }
  }

  @override
  Future<DateTime?> getLastSyncTime() async {
    try {
      final lastSync = syncBox.get('lastSyncTime');
      if (lastSync != null) {
        return DateTime.parse(lastSync as String);
      }
      return null;
    } catch (e) {
      throw Exception('Erro ao obter hora última sincronização: $e');
    }
  }

  @override
  Future<void> setLastSyncTime(DateTime time) async {
    try {
      await syncBox.put('lastSyncTime', time.toIso8601String());
    } catch (e) {
      throw Exception('Erro ao definir hora da sincronização: $e');
    }
  }

  @override
  Future<void> markTaskAsUnsync(String taskId) async {
    try {
      final task = await getTask(taskId);
      if (task != null) {
        final unsyncedTask = task.copyWith(isSynced: false);
        await saveTask(unsyncedTask);
      }
    } catch (e) {
      throw Exception('Erro ao marcar tarefa como não sincronizada: $e');
    }
  }

  @override
  Future<List<TaskModel>> getUnsyncedTasks() async {
    try {
      final tasks = <TaskModel>[];
      for (final value in tasksBox.values) {
        final jsonMap = Map<String, dynamic>.from(
            value as Map<dynamic, dynamic>); // ignore: unnecessary_cast
        final task = TaskModel.fromJson(jsonMap);
        if (!task.isSynced) {
          tasks.add(task);
        }
      }
      return tasks;
    } catch (e) {
      throw Exception('Erro ao obter tarefas não sincronizadas: $e');
    }
  }
}
