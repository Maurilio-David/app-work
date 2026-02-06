import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';

abstract class AuthService {
  Future<UserModel?> signUp(
      {required String email,
      required String password,
      required String name,
      required UserRole role});
  Future<UserModel?> signIn({required String email, required String password});
  Future<void> signOut();
  Future<UserModel?> getCurrentUser();
  Stream<User?> authStateChanges();
}

class FirebaseAuthService implements AuthService {
  final FirebaseAuth _firebaseAuth;

  FirebaseAuthService({required FirebaseAuth firebaseAuth})
      : _firebaseAuth = firebaseAuth;

  @override
  Stream<User?> authStateChanges() => _firebaseAuth.authStateChanges();

  @override
  Future<UserModel?> getCurrentUser() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) return null;

      // Get user role from Firestore
      // This will be implemented together with FirestoreService
      return null;
    } catch (e) {
      throw Exception('Erro ao obter usuário atual: $e');
    }
  }

  @override
  Future<UserModel?> signIn(
      {required String email, required String password}) async {
    try {
      final userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user != null) {
        return UserModel(
          id: userCredential.user!.uid,
          name: userCredential.user!.displayName ?? '',
          email: userCredential.user!.email ?? '',
          role: UserRole.employee,
          createdAt: DateTime.now(),
          isOnline: true,
        );
      }
      return null;
    } on FirebaseAuthException catch (e) {
      throw Exception('Erro ao fazer login: ${e.message}');
    }
  }

  @override
  Future<UserModel?> signUp(
      {required String email,
      required String password,
      required String name,
      required UserRole role}) async {
    try {
      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user != null) {
        await userCredential.user!.updateDisplayName(name);

        return UserModel(
          id: userCredential.user!.uid,
          name: name,
          email: email,
          role: role,
          createdAt: DateTime.now(),
          isOnline: true,
        );
      }
      return null;
    } on FirebaseAuthException catch (e) {
      throw Exception('Erro ao criar conta: ${e.message}');
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
    } catch (e) {
      throw Exception('Erro ao fazer logout: $e');
    }
  }
}
