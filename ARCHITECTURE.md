# 📖 Guia de Arquitetura - Task Manager App

## Visão Geral

O aplicativo segue padrões arquiteturais modernos de Flutter com separação de responsabilidades clara.

## Clean Architecture

```
┌─────────────────────────────────┐
│      Presentation Layer         │
│  (Screens, Pages, Widgets)      │
└────────────────┬────────────────┘
                 │
                 ▼
┌─────────────────────────────────┐
│      Domain Layer               │
│  (Entities, Use Cases)          │
└────────────────┬────────────────┘
                 │
                 ▼
┌─────────────────────────────────┐
│      Data Layer                 │
│  (Repositories, Data Sources)   │
└─────────────────────────────────┘
```

## Camadas

### 1. **Presentation Layer** (`lib/features/*/presentation`)
- Responsável pela UI
- Gerenciamento de estado com Provider
- Widgets reutilizáveis
- Pages e Screens

Estrutura:
```
features/
├── auth/presentation/
│   └── auth_page.dart
├── manager/presentation/
│   ├── manager_home_page.dart
│   └── task_management_page.dart
└── employee/presentation/
    └── employee_home_page.dart
```

### 2. **Domain Layer** (`lib/core`)
- Modelos de dados
- Interfaces/Abstrações
- Regras de negócio

Estrutura:
```
core/
├── models/
│   ├── user_model.dart
│   └── task_model.dart
├── services/ (interfaces)
└── constants/
```

### 3. **Data Layer** (`lib/core/services`)
- Implementação dos serviços
- Comunicação com Firebase
- Gerenciamento de dados locais
- Sincronização

## Padrões de Design

### Provider (State Management)
```dart
// Usar ChangeNotifier para gerenciar estado
class EmployeeProvider extends ChangeNotifier {
  void updateTask() {
    // Atualizar estado
    notifyListeners();
  }
}

// Em widgets
Consumer<EmployeeProvider>(
  builder: (context, provider, _) {
    return Text(provider.tasks.length.toString());
  },
)
```

### Repository Pattern
```dart
abstract class TaskRepository {
  Future<List<TaskModel>> getTasks();
  Future<void> createTask(TaskModel task);
}

class TaskRepositoryImpl implements TaskRepository {
  // Implementação
}
```

### Service Locator (Dependency Injection)
```dart
// Em main.dart
MultiProvider(
  providers: [
    Provider<AuthService>(create: (_) => FirebaseAuthService(...)),
    Provider<FirestoreService>(create: (_) => FirestoreServiceImpl(...)),
  ],
)
```

## Fluxo de Dados

### Criação de Tarefa (Exemplo)
```
User → Widget
   ↓
Widget calls Provider
   ↓
EmployeeProvider.createTask()
   ↓
Save to Hive (Local DB)
   ↓
Mark as isSynced=false
   ↓
If Online → Sync to Firebase
   ↓
Update UI via notifyListeners()
```

### Sincronização
```
App Start
   ↓
Check Internet Connection
   ↓
If Connected:
   ├→ Get Last Sync Time
   ├→ Fetch Updated Tasks
   ├→ Upload Unsynced Tasks
   └→ Update Local DB
   ↓
Listen for Changes
   ↓
On Reconnect → Sync Again
```

## Estrutura de Arquivos Detalhada

```
lib/
├── main.dart                    # Entry point, setup
├── core/
│   ├── constants/
│   │   └── app_constants.dart
│   ├── models/
│   │   ├── user_model.dart
│   │   └── task_model.dart
│   └── services/
│       ├── auth_service.dart
│       ├── firestore_service.dart
│       ├── local_storage_service.dart
│       ├── connectivity_service.dart
│       └── sync_service.dart
├── features/
│   ├── auth/
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   └── repositories/
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   └── usecases/
│   │   └── presentation/
│   │       ├── screens/
│   │       ├── widgets/
│   │       └── auth_page.dart
│   ├── manager/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │       ├── manager_home_page.dart
│   │       └── task_management_page.dart
│   ├── employee/
│   │   ├── data/
│   │   ├── domain/
│   │   ├── employee_provider.dart
│   │   └── presentation/
│   │       └── employee_home_page.dart
│   └── tasks/
│       ├── data/
│       ├── domain/
│       └── presentation/
└── utils/
    ├── extensions/
    ├── helpers/
    └── validators/
```

## Modelos de Dados

### UserModel
```dart
class UserModel extends Equatable {
  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String? companyId;
  final DateTime createdAt;
  final DateTime? lastSyncAt;
  final bool isOnline;
  
  // Métodos
  UserModel copyWith({...});
  Map<String, dynamic> toJson();
  factory UserModel.fromJson(Map<String, dynamic> json);
}
```

### TaskModel
```dart
class TaskModel extends Equatable {
  final String id;
  final String title;
  final String description;
  final String assignedEmployeeId;
  final TaskStatus status;
  final TaskPriority priority;
  final int? rating; // 0-5
  // ... mais campos
}
```

## Serviços Principais

### AuthService
```dart
abstract class AuthService {
  Future<UserModel?> signUp({...});
  Future<UserModel?> signIn({...});
  Future<void> signOut();
  Stream<User?> authStateChanges();
}
```

### FirestoreService
```dart
abstract class FirestoreService {
  Future<void> saveUser(UserModel user);
  Future<List<TaskModel>> getTasksByCompany(...);
  Future<void> updateTaskStatus(...);
  Future<Map<String, dynamic>> syncData(...);
}
```

### LocalStorageService
```dart
abstract class LocalStorageService {
  Future<void> saveTask(TaskModel task);
  Future<List<TaskModel>> getAllTasks();
  Future<DateTime?> getLastSyncTime();
  Future<List<TaskModel>> getUnsyncedTasks();
}
```

### SyncService
```dart
class SyncService {
  void startSyncListener();
  Future<void> _performSync();
  Future<void> syncWithFirestore(String companyId);
  void dispose();
}
```

## Fluxos de Navegação

### Autenticado
```
AuthPage
  ├→ Sign Up
  └→ Sign In
     ↓
  Role = Manager?
  ├→ SIM: ManagerHomePage
  └→ NÃO: EmployeeHomePage
```

### Manager Navigation
```
ManagerHomePage (Lista de Funcionários)
  ↓
Select Employee
  ↓
TaskManagementPage (7 abas por dia)
  ├→ View Tasks
  ├→ Create Task
  ├→ Update Status
  └→ Rate Task
```

### Employee Navigation
```
EmployeeHomePage
  ├→ View Rating
  ├→ View Ranking
  └→ View Activities
     ↓
   ActivityPage (7 abas por dia)
   ├→ Update Status
   ├→ Add Comments
   └→ Upload Photos
```

## Estado Global vs Local

### Global (Provider/Riverpod)
- Autenticação
- Sincronização
- Conectividade
- Dados empresariais

### Local (setState)
- UI state
- Validações de formulários
- Estados temporários

## Performance Considerations

1. **Pagination**: Carregar dados em chunks
2. **Caching**: Usar Hive para cache local
3. **Lazy Loading**: Carregar dados sob demanda
4. **Image Compression**: Comprimir antes de upload
5. **Build Optimization**: Usar const onde possível

## Testing Strategy

```dart
// Unit Tests
test('UserModel.toJson', () {
  final user = UserModel(...);
  expect(user.toJson(), {....});
});

// Widget Tests
testWidgets('AuthPage shows login form', (tester) async {
  await tester.pumpWidget(MyApp());
  expect(find.byType(TextField), findsOneWidget);
});

// Integration Tests
testWidgets('Complete auth flow', (tester) async {
  // Test signup, login, navigation
});
```

## Segurança

- ✅ Senhas gerenciadas por Firebase Auth
- ✅ Tokens seguros no Firebase
- ✅ Regras Firestore impedem acesso não autorizado
- ✅ Validação client-side
- ✅ Sanitização de inputs

## Próximas Melhorias Arquiteturais

1. Implementar completo Repository Pattern
2. Usar Riverpod ao invés de Provider (mais type-safe)
3. BLoC pattern para estados complexos
4. Separar Data Layer completamente
5. Adicionar testes automatizados
6. CI/CD Pipeline

---

Arquitetura criada para ser escalável, mantível e testável.
