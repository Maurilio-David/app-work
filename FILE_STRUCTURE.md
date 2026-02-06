# 🗂️ Estrutura de Arquivos Completa

## Diretório Principal

```
task_manager_app/
├── 📄 pubspec.yaml                 # Configuração de dependências
├── 📄 .gitignore                   # Git ignore
├── 📄 .env.example                 # Variáveis de ambiente exemplo
│
├── 📁 lib/                         # Código principal
│   ├── 📄 main.dart               # Entry point
│   │
│   ├── 📁 core/                   # Núcleo da aplicação
│   │   ├── 📁 models/
│   │   │   ├── user_model.dart
│   │   │   └── task_model.dart
│   │   │
│   │   ├── 📁 services/
│   │   │   ├── auth_service.dart
│   │   │   ├── firestore_service.dart
│   │   │   ├── local_storage_service.dart
│   │   │   ├── connectivity_service.dart
│   │   │   └── sync_service.dart
│   │   │
│   │   └── 📁 constants/
│   │       └── app_constants.dart
│   │
│   └── 📁 features/                # Funcionalidades
│       ├── 📁 auth/
│       │   └── 📁 presentation/
│       │       └── auth_page.dart
│       │
│       ├── 📁 manager/
│       │   └── 📁 presentation/
│       │       ├── manager_home_page.dart
│       │       └── task_management_page.dart
│       │
│       ├── 📁 employee/
│       │   ├── employee_provider.dart
│       │   └── 📁 presentation/
│       │       └── employee_home_page.dart
│       │
│       └── 📁 tasks/
│           └── 📁 presentation/
│               └── task_detail_page.dart
│
├── 📁 test/                        # Testes (a criar)
│   ├── unit/
│   ├── widget/
│   └── integration/
│
├── 📁 assets/                      # Recursos (a criar)
│   ├── images/
│   └── icons/
│
└── 📁 docs/                        # Documentação
    ├── README.md
    ├── INDEX.md
    ├── GETTING_STARTED.md
    ├── SETUP.md
    ├── FIREBASE_SETUP.md
    ├── ARCHITECTURE.md
    ├── TASK_SYSTEM.md
    ├── EXAMPLES.md
    ├── DEVELOPMENT_GUIDE.md
    ├── TESTING_GUIDE.md
    └── PROJECT_SUMMARY.md
```

## Arquivo pubspec.yaml

```yaml
name: task_manager_app
version: 1.0.0+1

dependencies:
  flutter:
    sdk: flutter
  firebase_core: ^2.24.0
  firebase_auth: ^4.15.0
  firebase_firestore: ^4.14.0
  firebase_storage: ^11.5.0
  provider: ^6.1.0
  hive: ^2.2.3
  hive_flutter: ^1.1.0
  connectivity_plus: ^5.0.0
  image_picker: ^1.0.4
  intl: ^0.19.0
  uuid: ^4.0.0
  equatable: ^2.0.5
  logger: ^2.0.1

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.0
  build_runner: ^2.4.7
  hive_generator: ^2.0.1
```

## Arquivo .gitignore

```
# Flutter
.dart_tool/
.flutter-plugins
.flutter-plugins-dependencies
.packages
.pub-cache/
build/
.gradle/
*.jks
*.keystore
*.iml

# IDE
.vscode/
.idea/
*.swp
*.swo

# OS
.DS_Store
Thumbs.db

# Environment
.env
.env.local

# Generated
*.g.dart
*.freezed.dart

# Build
*.apk
*.ipa
*.aab

# Tests
.dart_tool/build_directory/
coverage/
```

## Modelos de Dados

### UserModel (`lib/core/models/user_model.dart`)
- Representa um usuário do sistema
- Campos: id, name, email, role, companyId, createdAt, lastSyncAt, isOnline
- Métodos: toJson(), fromJson(), copyWith()

### TaskModel (`lib/core/models/task_model.dart`)
- Representa uma tarefa
- Campos: id, title, description, status, priority, assignedEmployeeId, etc
- Métodos: toJson(), fromJson(), copyWith()

## Serviços

### AuthService (`lib/core/services/auth_service.dart`)
- Gerencia autenticação
- Métodos: signUp(), signIn(), signOut(), getCurrentUser()

### FirestoreService (`lib/core/services/firestore_service.dart`)
- Integração com Firestore
- Métodos: saveUser(), getUser(), saveTask(), getTask(), syncData()

### LocalStorageService (`lib/core/services/local_storage_service.dart`)
- Gerencia banco local com Hive
- Métodos: saveUser(), getUser(), saveTask(), getTask()

### ConnectivityService (`lib/core/services/connectivity_service.dart`)
- Monitora conexão de internet
- Propriedades: connectionStatusStream, isConnected

### SyncService (`lib/core/services/sync_service.dart`)
- Gerencia sincronização offline-first
- Métodos: startSyncListener(), _performSync(), syncWithFirestore()

## Telas (Features)

### AuthPage (`lib/features/auth/presentation/auth_page.dart`)
- Tela de login/registro
- Estados: isLogin (true = login, false = register)
- Campos: email, password, name, role

### ManagerHomePage (`lib/features/manager/presentation/manager_home_page.dart`)
- Home do gestor
- Exibe lista de funcionários
- Navegação para TaskManagementPage

### TaskManagementPage (`lib/features/manager/presentation/task_management_page.dart`)
- Gerenciamento de tarefas por funcionário
- 7 abas (dias da semana)
- Criar, editar, avaliar tarefas

### EmployeeHomePage (`lib/features/employee/presentation/employee_home_page.dart`)
- Home do funcionário
- Exibe média de avaliação
- Visualizar tarefas atribuídas

### TaskDetailPage (`lib/features/tasks/presentation/task_detail_page.dart`)
- Detalhes completos da tarefa
- Upload de imagens
- Comentários
- Avaliação (para gestores)

## Estrutura de Dados Firebase

### Collection: users
```json
{
  "id": "uid",
  "name": "Nome",
  "email": "email@test.com",
  "role": "manager|employee",
  "companyId": "id",
  "createdAt": "timestamp",
  "lastSyncAt": "timestamp",
  "isOnline": true,
  "averageRating": 4.5
}
```

### Collection: tasks
```json
{
  "id": "uuid",
  "title": "Título",
  "description": "Descrição",
  "assignedEmployeeId": "id",
  "createdByManagerId": "id",
  "companyId": "id",
  "status": "pending|inProgress|completed|rejected",
  "priority": "low|medium|high|urgent",
  "dueDate": "timestamp",
  "createdAt": "timestamp",
  "startedAt": "timestamp",
  "completedAt": "timestamp",
  "rating": 5,
  "feedbackFromManager": "texto",
  "attachmentUrls": ["url1", "url2"],
  "comments": ["comentário1"],
  "timeSpentMinutes": 120,
  "isSynced": true,
  "dayOfWeek": "Monday"
}
```

## Padrões de Código

### ChangeNotifier (Provider)
```dart
class MyProvider extends ChangeNotifier {
  List<Item> _items = [];
  
  List<Item> get items => _items;
  
  void updateItems() {
    // lógica
    notifyListeners();
  }
}
```

### Serviço
```dart
abstract class MyService {
  Future<void> doSomething();
}

class MyServiceImpl implements MyService {
  @override
  Future<void> doSomething() async {
    // implementação
  }
}
```

### Widget
```dart
class MyPage extends StatefulWidget {
  @override
  State<MyPage> createState() => _MyPageState();
}

class _MyPageState extends State<MyPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Título')),
      body: const Text('Conteúdo'),
    );
  }
}
```

## Dependências e Versões

| Dependência | Versão | Uso |
|-------------|--------|-----|
| flutter | 3.0+ | Framework |
| firebase_core | ^2.24.0 | Firebase |
| firebase_auth | ^4.15.0 | Autenticação |
| firebase_firestore | ^4.14.0 | Database |
| firebase_storage | ^11.5.0 | Storage |
| provider | ^6.1.0 | State Mgmt |
| hive | ^2.2.3 | Local DB |
| hive_flutter | ^1.1.0 | Flutter Hive |
| connectivity_plus | ^5.0.0 | Network |
| image_picker | ^1.0.4 | Imagens |
| intl | ^0.19.0 | i18n |
| uuid | ^4.0.0 | IDs |
| equatable | ^2.0.5 | Igualdade |
| logger | ^2.0.1 | Logging |

## Configuração de Build

### Android (em desenvolvimento)
- minSdkVersion: 21
- targetSdkVersion: 34

### iOS (em desenvolvimento)
- minVersion: 12.0

## Variáveis de Ambiente (.env)

```
FIREBASE_PROJECT_ID=seu-projeto
FIREBASE_API_KEY=sua-chave
APP_NAME=Task Manager
APP_VERSION=1.0.0
ENVIRONMENT=development
```

## Scripts e Comandos

```bash
# Instalar dependências
flutter pub get

# Atualizar dependências
flutter pub upgrade

# Build runner (para Hive)
flutter pub run build_runner build

# Rodar app
flutter run

# Build release
flutter build apk
flutter build ios

# Rodar testes
flutter test

# Gerar coverage
flutter test --coverage
```

---

Esta estrutura foi otimizada para:
- ✅ Fácil manutenção
- ✅ Escalabilidade
- ✅ Testes
- ✅ Documentação

Navegue pelo [INDEX.md](./INDEX.md) para mais documentação!
