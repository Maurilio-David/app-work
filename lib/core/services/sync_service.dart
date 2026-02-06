import 'dart:async';
import 'package:logger/logger.dart';
import 'local_storage_service.dart';
import 'firestore_service.dart';
import 'connectivity_service.dart';
import '../models/task_model.dart';
import '../models/user_model.dart';

class SyncService {
  final LocalStorageService localStorageService;
  final FirestoreService firestoreService;
  final ConnectivityService connectivityService;
  final Logger logger;

  SyncService({
    required this.localStorageService,
    required this.firestoreService,
    required this.connectivityService,
    required this.logger,
  });

  late StreamSubscription<bool> _connectionSubscription;
  Timer? _periodicSyncTimer;

  void startSyncListener() {
    // Listen to connectivity changes
    _connectionSubscription =
        connectivityService.connectionStatusStream.listen((isConnected) {
      if (isConnected) {
        logger.i('Internet conectado - iniciando sincronização');
        _performSync();
      } else {
        logger.i('Internet desconectado - modo offline');
      }
    });

    // Periodic sync every 5 minutes when connected
    _periodicSyncTimer = Timer.periodic(Duration(minutes: 5), (_) async {
      final isConnected = await connectivityService.isConnected;
      if (isConnected) {
        logger.i('Sincronização periódica');
        await _performSync();
      }
    });
  }

  Future<void> _performSync() async {
    try {
      // Get unsynced tasks
      final unsyncedTasks = await localStorageService.getUnsyncedTasks();

      // Upload unsynced tasks to Firebase
      for (final task in unsyncedTasks) {
        try {
          await firestoreService.saveTask(task.copyWith(isSynced: true));
          await localStorageService.saveTask(task.copyWith(isSynced: true));
          logger.i('Tarefa sincronizada: ${task.id}');
        } catch (e) {
          logger.e('Erro ao sincronizar tarefa ${task.id}: $e');
        }
      }

      // Update last sync time
      await localStorageService.setLastSyncTime(DateTime.now());
      logger.i('Sincronização completa');
    } catch (e) {
      logger.e('Erro durante sincronização: $e');
    }
  }

  Future<void> syncWithFirestore(String companyId) async {
    try {
      final lastSyncTime =
          await localStorageService.getLastSyncTime() ??
          DateTime.now().subtract(Duration(days: 30));

      final syncedData =
          await firestoreService.syncData(companyId, lastSyncTime);

      // Update local storage with synced tasks
      if (syncedData['tasks'] != null) {
        for (final taskJson in syncedData['tasks'] as List) {
          final task = TaskModel.fromJson(taskJson as Map<String, dynamic>);
          await localStorageService.saveTask(task.copyWith(isSynced: true));
        }
      }

      // Update local storage with synced users
      if (syncedData['users'] != null) {
        for (final userJson in syncedData['users'] as List) {
          final user = UserModel.fromJson(userJson as Map<String, dynamic>);
          await localStorageService.saveUser(user);
        }
      }

      await localStorageService.setLastSyncTime(DateTime.now());
      logger.i('Sincronização com Firestore completa');
    } catch (e) {
      logger.e('Erro ao sincronizar com Firestore: $e');
      rethrow;
    }
  }

  void dispose() {
    _connectionSubscription.cancel();
    _periodicSyncTimer?.cancel();
  }
}
