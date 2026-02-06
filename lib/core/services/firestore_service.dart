import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/task_model.dart';

abstract class FirestoreService {
  // User operations
  Future<void> saveUser(UserModel user);
  Future<UserModel?> getUser(String userId);
  Future<List<UserModel>> getEmployeesByCompany(String companyId);
  Future<void> updateUserRating(String userId, double newRating);

  // Task operations
  Future<void> saveTask(TaskModel task);
  Future<TaskModel?> getTask(String taskId);
  Future<List<TaskModel>> getTasksByCompany(
      String companyId, String dayOfWeek);
  Future<List<TaskModel>> getTasksByEmployee(
      String employeeId, String companyId);
  Future<void> updateTaskStatus(String taskId, TaskStatus newStatus);
  Future<void> rateTask(String taskId, int rating, String feedback);
  Future<void> deleteTask(String taskId);

  // Batch operations
  Future<Map<String, dynamic>> syncData(
      String companyId, DateTime lastSyncTime);
}

class FirestoreServiceImpl implements FirestoreService {
  final FirebaseFirestore _firestore;

  FirestoreServiceImpl({required FirebaseFirestore firestore})
      : _firestore = firestore;

  static const String usersCollection = 'users';
  static const String tasksCollection = 'tasks';
  static const String companiesCollection = 'companies';

  @override
  Future<void> saveUser(UserModel user) async {
    try {
      await _firestore
          .collection(usersCollection)
          .doc(user.id)
          .set(user.toJson(), SetOptions(merge: true));
    } catch (e) {
      throw Exception('Erro ao salvar usuário: $e');
    }
  }

  @override
  Future<UserModel?> getUser(String userId) async {
    try {
      final doc =
          await _firestore.collection(usersCollection).doc(userId).get();
      if (doc.exists) {
        return UserModel.fromJson(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      throw Exception('Erro ao obter usuário: $e');
    }
  }

  @override
  Future<List<UserModel>> getEmployeesByCompany(String companyId) async {
    try {
      final querySnapshot = await _firestore
          .collection(usersCollection)
          .where('companyId', isEqualTo: companyId)
          .where('role', isEqualTo: 'employee')
          .get();

      return querySnapshot.docs
          .map((doc) => UserModel.fromJson(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Erro ao obter funcionários: $e');
    }
  }

  @override
  Future<void> updateUserRating(String userId, double newRating) async {
    try {
      await _firestore
          .collection(usersCollection)
          .doc(userId)
          .update({'averageRating': newRating});
    } catch (e) {
      throw Exception('Erro ao atualizar avaliação do usuário: $e');
    }
  }

  @override
  Future<void> saveTask(TaskModel task) async {
    try {
      await _firestore
          .collection(tasksCollection)
          .doc(task.id)
          .set(task.toJson(), SetOptions(merge: true));
    } catch (e) {
      throw Exception('Erro ao salvar tarefa: $e');
    }
  }

  @override
  Future<TaskModel?> getTask(String taskId) async {
    try {
      final doc = await _firestore.collection(tasksCollection).doc(taskId).get();
      if (doc.exists) {
        return TaskModel.fromJson(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      throw Exception('Erro ao obter tarefa: $e');
    }
  }

  @override
  Future<List<TaskModel>> getTasksByCompany(
      String companyId, String dayOfWeek) async {
    try {
      final querySnapshot = await _firestore
          .collection(tasksCollection)
          .where('companyId', isEqualTo: companyId)
          .where('dayOfWeek', isEqualTo: dayOfWeek)
          .get();

      return querySnapshot.docs
          .map((doc) => TaskModel.fromJson(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Erro ao obter tarefas: $e');
    }
  }

  @override
  Future<List<TaskModel>> getTasksByEmployee(
      String employeeId, String companyId) async {
    try {
      final querySnapshot = await _firestore
          .collection(tasksCollection)
          .where('companyId', isEqualTo: companyId)
          .where('assignedEmployeeId', isEqualTo: employeeId)
          .get();

      return querySnapshot.docs
          .map((doc) => TaskModel.fromJson(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Erro ao obter tarefas do funcionário: $e');
    }
  }

  @override
  Future<void> updateTaskStatus(String taskId, TaskStatus newStatus) async {
    try {
      final statusString = newStatus.toString().split('.').last;
      await _firestore
          .collection(tasksCollection)
          .doc(taskId)
          .update({'status': statusString});
    } catch (e) {
      throw Exception('Erro ao atualizar status da tarefa: $e');
    }
  }

  @override
  Future<void> rateTask(String taskId, int rating, String feedback) async {
    try {
      await _firestore
          .collection(tasksCollection)
          .doc(taskId)
          .update({
        'rating': rating,
        'feedbackFromManager': feedback,
        'status': 'completed',
      });
    } catch (e) {
      throw Exception('Erro ao avaliar tarefa: $e');
    }
  }

  @override
  Future<void> deleteTask(String taskId) async {
    try {
      await _firestore.collection(tasksCollection).doc(taskId).delete();
    } catch (e) {
      throw Exception('Erro ao deletar tarefa: $e');
    }
  }

  @override
  Future<Map<String, dynamic>> syncData(
      String companyId, DateTime lastSyncTime) async {
    try {
      final tasks = await _firestore
          .collection(tasksCollection)
          .where('companyId', isEqualTo: companyId)
          .where('createdAt', isGreaterThan: lastSyncTime)
          .get();

      final users = await _firestore
          .collection(usersCollection)
          .where('companyId', isEqualTo: companyId)
          .get();

      return {
        'tasks': tasks.docs.map((doc) => doc.data()).toList(),
        'users': users.docs.map((doc) => doc.data()).toList(),
      };
    } catch (e) {
      throw Exception('Erro ao sincronizar dados: $e');
    }
  }
}
