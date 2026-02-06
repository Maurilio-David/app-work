import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'core/services/auth_service.dart';
import 'core/services/firestore_service.dart';
import 'core/services/local_storage_service.dart';
import 'core/services/connectivity_service.dart';
import 'core/services/sync_service.dart';
import 'features/auth/presentation/auth_page.dart';
import 'features/manager/presentation/manager_home_page.dart';
import 'features/employee/presentation/employee_home_page.dart';
import 'core/models/user_model.dart';
import 'package:logger/logger.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp();
  
  // Initialize local storage
  final localStorageService = HiveLocalStorageService();
  await localStorageService.init();

  runApp(MyApp(localStorageService: localStorageService));
}

class MyApp extends StatelessWidget {
  final HiveLocalStorageService localStorageService;

  const MyApp({Key? key, required this.localStorageService}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Services
        Provider<AuthService>(
          create: (_) => FirebaseAuthService(
            firebaseAuth: FirebaseAuth.instance,
          ),
        ),
        Provider<FirestoreService>(
          create: (_) => FirestoreServiceImpl(
            firestore: FirebaseFirestore.instance,
          ),
        ),
        Provider<LocalStorageService>(
          create: (_) => localStorageService,
        ),
        Provider<ConnectivityService>(
          create: (_) => ConnectivityServiceImpl(
            connectivity: Connectivity(),
          ),
        ),
        ProxyProvider4<LocalStorageService, FirestoreService,
            ConnectivityService, Logger, SyncService>(
          create: (context) => SyncService(
            localStorageService:
                context.read<LocalStorageService>(),
            firestoreService: context.read<FirestoreService>(),
            connectivityService: context.read<ConnectivityService>(),
            logger: Logger(),
          ),
          update: (context, localStorage, firestore, connectivity, logger,
                  syncService) =>
              syncService,
        ),
        Provider<Logger>(
          create: (_) => Logger(),
        ),
      ],
      child: MaterialApp(
        title: 'Task Manager',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
        ),
        home: const AppWrapper(),
      ),
    );
  }
}

class AppWrapper extends StatefulWidget {
  const AppWrapper({Key? key}) : super(key: key);

  @override
  State<AppWrapper> createState() => _AppWrapperState();
}

class _AppWrapperState extends State<AppWrapper> {
  UserModel? currentUser;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkAuthState();
  }

  Future<void> _checkAuthState() async {
    try {
      final authService = context.read<AuthService>();
      final user = await authService.getCurrentUser();

      setState(() {
        currentUser = user;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (currentUser == null) {
      return const AuthPage();
    }

    return StreamBuilder<User?>(
      stream: context.read<AuthService>().authStateChanges(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const AuthPage();
        }

        // Route based on user role
        if (currentUser!.role == UserRole.manager) {
          return ManagerHomePage(currentUser: currentUser!);
        } else {
          return EmployeeHomePage(currentUser: currentUser!);
        }
      },
    );
  }
}
