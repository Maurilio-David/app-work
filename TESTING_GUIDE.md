# 🧪 Guia de Testes

## Tipos de Testes

```
Unit Tests (80%)
     ↓
Widget Tests (10%)
     ↓
Integration Tests (10%)
```

## Unit Tests

### Teste de Modelo
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager_app/core/models/user_model.dart';

void main() {
  group('UserModel', () {
    test('Criar UserModel com dados válidos', () {
      final user = UserModel(
        id: '123',
        name: 'João Silva',
        email: 'joao@test.com',
        role: UserRole.employee,
        createdAt: DateTime(2024, 1, 1),
        isOnline: true,
      );

      expect(user.id, '123');
      expect(user.name, 'João Silva');
      expect(user.role, UserRole.employee);
    });

    test('toJson retorna mapa válido', () {
      final user = UserModel(
        id: '123',
        name: 'João',
        email: 'joao@test.com',
        role: UserRole.employee,
        createdAt: DateTime(2024, 1, 1),
        isOnline: true,
      );

      final json = user.toJson();

      expect(json['id'], '123');
      expect(json['name'], 'João');
      expect(json['role'], 'employee');
    });

    test('fromJson cria UserModel corretamente', () {
      final json = {
        'id': '123',
        'name': 'João',
        'email': 'joao@test.com',
        'role': 'employee',
        'createdAt': '2024-01-01T00:00:00.000Z',
        'isOnline': true,
      };

      final user = UserModel.fromJson(json);

      expect(user.id, '123');
      expect(user.name, 'João');
      expect(user.role, UserRole.employee);
    });

    test('copyWith atualiza campos corretamente', () {
      final user = UserModel(
        id: '123',
        name: 'João',
        email: 'joao@test.com',
        role: UserRole.employee,
        createdAt: DateTime(2024, 1, 1),
        isOnline: false,
      );

      final updated = user.copyWith(isOnline: true);

      expect(updated.isOnline, true);
      expect(updated.id, user.id); // Mantém outros campos
    });

    test('Igualdade usando Equatable', () {
      final user1 = UserModel(
        id: '123',
        name: 'João',
        email: 'joao@test.com',
        role: UserRole.employee,
        createdAt: DateTime(2024, 1, 1),
        isOnline: true,
      );

      final user2 = UserModel(
        id: '123',
        name: 'João',
        email: 'joao@test.com',
        role: UserRole.employee,
        createdAt: DateTime(2024, 1, 1),
        isOnline: true,
      );

      expect(user1, user2);
    });
  });
}
```

### Teste de Service
```dart
void main() {
  group('LocalStorageService', () {
    late HiveLocalStorageService service;

    setUpAll(() async {
      // Inicializar Hive para testes
      service = HiveLocalStorageService();
      await service.init();
    });

    test('Salvar e recuperar usuário', () async {
      final user = UserModel(
        id: 'test-user-1',
        name: 'Teste',
        email: 'test@test.com',
        role: UserRole.employee,
        createdAt: DateTime.now(),
        isOnline: true,
      );

      await service.saveUser(user);
      final retrieved = await service.getUser('test-user-1');

      expect(retrieved, user);
    });

    test('Retornar null ao buscar usuário inexistente', () async {
      final result = await service.getUser('inexistente');
      expect(result, null);
    });

    test('Listar todos os usuários', () async {
      final user1 = UserModel(
        id: 'user-1',
        name: 'User 1',
        email: 'user1@test.com',
        role: UserRole.employee,
        createdAt: DateTime.now(),
        isOnline: true,
      );

      final user2 = UserModel(
        id: 'user-2',
        name: 'User 2',
        email: 'user2@test.com',
        role: UserRole.manager,
        createdAt: DateTime.now(),
        isOnline: false,
      );

      await service.saveUser(user1);
      await service.saveUser(user2);

      final users = await service.getAllUsers();

      expect(users.length, greaterThanOrEqualTo(2));
      expect(users.any((u) => u.id == 'user-1'), true);
      expect(users.any((u) => u.id == 'user-2'), true);
    });

    test('Deletar usuário', () async {
      final user = UserModel(
        id: 'delete-test',
        name: 'Delete Me',
        email: 'delete@test.com',
        role: UserRole.employee,
        createdAt: DateTime.now(),
        isOnline: true,
      );

      await service.saveUser(user);
      await service.deleteUser('delete-test');

      final retrieved = await service.getUser('delete-test');
      expect(retrieved, null);
    });
  });
}
```

## Widget Tests

### Teste de Login Page
```dart
void main() {
  group('AuthPage Widget Tests', () {
    testWidgets('Formulário de login é exibido inicialmente',
        (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());

      expect(find.byType(TextField), findsWidgets);
      expect(find.text('Entrar'), findsOneWidget);
      expect(find.text('Não tem conta? Criar'), findsOneWidget);
    });

    testWidgets('Alternar entre login e signup', (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());

      // Início - modo login
      expect(find.text('Entrar'), findsOneWidget);

      // Clica em "Não tem conta? Criar"
      await tester.tap(find.text('Não tem conta? Criar'));
      await tester.pumpAndSettle();

      // Agora em modo signup
      expect(find.text('Criar Conta'), findsOneWidget);
      expect(find.byType(DropdownButtonFormField), findsOneWidget);
    });

    testWidgets('Validação de campos vazios', (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());

      // Clica em entrar sem preencher
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      // Deve mostrar erro
      expect(find.byType(SnackBar), findsWidgets);
    });

    testWidgets('Preenchimento de formulário', (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());

      // Preencher email
      await tester.enterText(
        find.byType(TextField).first,
        'test@test.com',
      );

      // Preencher senha
      await tester.enterText(
        find.byType(TextField).last,
        'password123',
      );

      // Verificar que os textos foram inseridos
      expect(find.text('test@test.com'), findsOneWidget);
      expect(find.text('password123'), findsOneWidget);
    });
  });
}
```

### Teste de Lista de Tarefas
```dart
testWidgets('TaskList exibe tarefas corretamente',
    (WidgetTester tester) async {
  final tasks = [
    TaskModel(
      id: '1',
      title: 'Tarefa 1',
      description: 'Descrição 1',
      assignedEmployeeId: 'emp1',
      createdByManagerId: 'mgr1',
      companyId: 'comp1',
      status: TaskStatus.pending,
      priority: TaskPriority.high,
      dueDate: DateTime.now(),
      createdAt: DateTime.now(),
      attachmentUrls: [],
      comments: [],
      isSynced: true,
      dayOfWeek: 'Monday',
    ),
  ];

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<LocalStorageService>(
          create: (_) => MockLocalStorageService(),
        ),
      ],
      child: MaterialApp(
        home: const ManagerHomePage(
          currentUser: UserModel(
            id: 'mgr1',
            name: 'Manager',
            email: 'mgr@test.com',
            role: UserRole.manager,
            createdAt: DateTime.now(),
            isOnline: true,
          ),
        ),
      ),
    ),
  );

  expect(find.text('Tarefa 1'), findsOneWidget);
  expect(find.byIcon(Icons.pending_actions), findsOneWidget);
});
```

## Integration Tests

### Teste Completo de Fluxo
```dart
void main() {
  group('Integration Tests', () {
    testWidgets('Fluxo completo: Login → Criar Tarefa → Sincronizar',
        (WidgetTester tester) async {
      // 1. Iniciar app
      await tester.pumpWidget(const MyApp());

      // 2. Fazer login
      await tester.enterText(
        find.byType(TextField).first,
        'manager@test.com',
      );
      await tester.enterText(
        find.byType(TextField).last,
        'password123',
      );
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      // 3. Esperar por navegação
      expect(find.byType(ManagerHomePage), findsOneWidget);

      // 4. Clicar em funcionário
      await tester.tap(find.byType(Container).first);
      await tester.pumpAndSettle();

      // 5. Criar tarefa
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      // Preencher formulário
      await tester.enterText(find.byType(TextField).first, 'Nova Tarefa');
      await tester.tap(find.text('Criar'));
      await tester.pumpAndSettle();

      // 6. Verificar sincronização
      await Future.delayed(Duration(seconds: 2));
      expect(find.byType(SnackBar), findsWidgets);
    });
  });
}
```

## Mocks

### Mock Service
```dart
class MockAuthService implements AuthService {
  @override
  Future<UserModel?> signUp({
    required String email,
    required String password,
    required String name,
    required UserRole role,
  }) async {
    return UserModel(
      id: 'test-id',
      name: name,
      email: email,
      role: role,
      createdAt: DateTime.now(),
      isOnline: true,
    );
  }

  @override
  Future<UserModel?> signIn({
    required String email,
    required String password,
  }) async {
    return UserModel(
      id: 'test-id',
      name: 'Test User',
      email: email,
      role: UserRole.employee,
      createdAt: DateTime.now(),
      isOnline: true,
    );
  }

  @override
  Future<void> signOut() async {}

  @override
  Future<UserModel?> getCurrentUser() async => null;

  @override
  Stream<User?> authStateChanges() => Stream.empty();
}
```

## Executar Testes

```bash
# Todos os testes
flutter test

# Testes específicos
flutter test test/unit/models/user_model_test.dart

# Com coverage
flutter test --coverage

# Watch mode
flutter test --watch
```

## Coverage

```bash
# Gerar relatório de coverage
flutter test --coverage

# Visualizar em HTML
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html
```

---

Testes garantem app de qualidade e confiável!
