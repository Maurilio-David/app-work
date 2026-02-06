# 💡 Exemplos de Uso

## Usar a Autenticação

### Fazer Login
```dart
import 'package:provider/provider.dart';
import 'package:task_manager_app/core/services/auth_service.dart';

void loginUser(BuildContext context) async {
  try {
    final authService = context.read<AuthService>();
    
    final user = await authService.signIn(
      email: 'usuario@company.com',
      password: 'senha123',
    );
    
    if (user != null) {
      print('Login bem-sucedido: ${user.name}');
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Erro: $e')),
    );
  }
}
```

### Fazer Cadastro
```dart
void registerUser(BuildContext context) async {
  try {
    final authService = context.read<AuthService>();
    
    final user = await authService.signUp(
      email: 'novo@company.com',
      password: 'senha123',
      name: 'João Silva',
      role: UserRole.employee,
    );
    
    if (user != null) {
      print('Cadastro bem-sucedido!');
    }
  } catch (e) {
    print('Erro no cadastro: $e');
  }
}
```

## Trabalhar com Tarefas

### Criar Tarefa
```dart
import 'package:uuid/uuid.dart';
import 'package:task_manager_app/core/models/task_model.dart';

Future<void> createTask(BuildContext context) async {
  final localStorage = context.read<LocalStorageService>();
  
  final newTask = TaskModel(
    id: const Uuid().v4(),
    title: 'Implementar Dashboard',
    description: 'Criar dashboard com gráficos de performance',
    assignedEmployeeId: 'emp_123',
    createdByManagerId: 'mgr_456',
    companyId: 'company_1',
    status: TaskStatus.pending,
    priority: TaskPriority.high,
    dueDate: DateTime.now().add(Duration(days: 3)),
    createdAt: DateTime.now(),
    attachmentUrls: [],
    comments: [],
    isSynced: false,
    dayOfWeek: 'Monday',
  );
  
  // Salvar localmente
  await localStorage.saveTask(newTask);
  
  // Se online, sincronizar
  final isOnline = await context.read<ConnectivityService>().isConnected;
  if (isOnline) {
    final firestore = context.read<FirestoreService>();
    await firestore.saveTask(newTask.copyWith(isSynced: true));
  }
}
```

### Atualizar Status
```dart
Future<void> updateTaskStatus(
  BuildContext context,
  String taskId,
  TaskStatus newStatus,
) async {
  final localStorage = context.read<LocalStorageService>();
  
  // Carregar tarefa
  final task = await localStorage.getTask(taskId);
  if (task == null) return;
  
  // Atualizar
  final updatedTask = task.copyWith(
    status: newStatus,
    startedAt: newStatus == TaskStatus.inProgress
        ? DateTime.now()
        : task.startedAt,
    completedAt: newStatus == TaskStatus.completed
        ? DateTime.now()
        : task.completedAt,
    isSynced: false,
  );
  
  // Salvar
  await localStorage.saveTask(updatedTask);
}
```

### Avaliar Tarefa
```dart
Future<void> rateTask(
  BuildContext context,
  String taskId,
  int rating,
  String feedback,
) async {
  final firestore = context.read<FirestoreService>();
  final localStorage = context.read<LocalStorageService>();
  
  // Atualizar
  try {
    await firestore.rateTask(taskId, rating, feedback);
    
    // Sincronizar local
    final task = await localStorage.getTask(taskId);
    if (task != null) {
      final updatedTask = task.copyWith(
        rating: rating,
        feedbackFromManager: feedback,
        status: TaskStatus.completed,
        isSynced: true,
      );
      await localStorage.saveTask(updatedTask);
    }
  } catch (e) {
    print('Erro ao avaliar: $e');
  }
}
```

## Sincronização

### Iniciar Listener de Sincronização
```dart
void setupSync(BuildContext context) {
  final syncService = context.read<SyncService>();
  
  // Inicia listener de conectividade
  syncService.startSyncListener();
}
```

### Sincronizar Manualmente
```dart
Future<void> syncNow(BuildContext context) async {
  final syncService = context.read<SyncService>();
  final logger = context.read<Logger>();
  
  try {
    logger.i('Iniciando sincronização manual...');
    await syncService.syncWithFirestore('company_1');
    logger.i('Sincronização concluída!');
  } catch (e) {
    logger.e('Erro na sincronização: $e');
  }
}
```

### Obter Tarefas Não Sincronizadas
```dart
Future<void> checkPendingSync(BuildContext context) async {
  final localStorage = context.read<LocalStorageService>();
  
  final unsyncedTasks = await localStorage.getUnsyncedTasks();
  
  if (unsyncedTasks.isEmpty) {
    print('Tudo sincronizado!');
  } else {
    print('${unsyncedTasks.length} tarefas pendentes de sincronização');
  }
}
```

## Usar Provider para Estado

### Consumir Estado
```dart
class MyWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<EmployeeProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const CircularProgressIndicator();
        }
        
        if (provider.error != null) {
          return Text('Erro: ${provider.error}');
        }
        
        return ListView.builder(
          itemCount: provider.employeeTasks.length,
          itemBuilder: (context, index) {
            final task = provider.employeeTasks[index];
            return Text(task.title);
          },
        );
      },
    );
  }
}
```

### Selecionar Apenas Parte do Estado
```dart
class TaskCountWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Selector<EmployeeProvider, int>(
      selector: (_, provider) => provider.employeeTasks.length,
      builder: (context, taskCount, _) {
        return Text('Você tem $taskCount tarefas');
      },
    );
  }
}
```

## Tratamento de Erros

### Try-Catch Básico
```dart
Future<void> safeTaskCreation(BuildContext context) async {
  try {
    await createTask(context);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tarefa criada com sucesso!')),
      );
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro: $e')),
      );
    }
  }
}
```

### Com Logger
```dart
Future<void> operationWithLogging(BuildContext context) async {
  final logger = context.read<Logger>();
  
  try {
    logger.i('Iniciando operação...');
    // Operação
    logger.i('Operação concluída!');
  } catch (e, s) {
    logger.e('Erro na operação', error: e, stackTrace: s);
    rethrow;
  }
}
```

## Validação de Dados

### Validar Email
```dart
bool isValidEmail(String email) {
  final regex = RegExp(r'^[^@]+@[^@]+\.[^@]+$');
  return regex.hasMatch(email);
}
```

### Validar Senha
```dart
bool isStrongPassword(String password) {
  return password.length >= 6 &&
      password.contains(RegExp(r'[A-Z]')) &&
      password.contains(RegExp(r'[0-9]'));
}
```

### Validar Formulário
```dart
class TaskFormValidator {
  static String? validateTitle(String? value) {
    if (value == null || value.isEmpty) {
      return 'Título é obrigatório';
    }
    if (value.length < 3) {
      return 'Título deve ter pelo menos 3 caracteres';
    }
    return null;
  }
  
  static String? validateDescription(String? value) {
    if (value == null || value.isEmpty) {
      return 'Descrição é obrigatória';
    }
    return null;
  }
}
```

## Usar em Widget
```dart
class CreateTaskForm extends StatefulWidget {
  @override
  State<CreateTaskForm> createState() => _CreateTaskFormState();
}

class _CreateTaskFormState extends State<CreateTaskForm> {
  final _formKey = GlobalKey<FormState>();
  final titleController = TextEditingController();
  final descController = TextEditingController();
  
  @override
  void dispose() {
    titleController.dispose();
    descController.dispose();
    super.dispose();
  }
  
  void _submit() {
    if (_formKey.currentState!.validate()) {
      // Formulário válido
      _createTask();
    }
  }
  
  Future<void> _createTask() async {
    // Implementação
  }
  
  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          TextFormField(
            controller: titleController,
            validator: TaskFormValidator.validateTitle,
            decoration: const InputDecoration(labelText: 'Título'),
          ),
          TextFormField(
            controller: descController,
            validator: TaskFormValidator.validateDescription,
            decoration: const InputDecoration(labelText: 'Descrição'),
          ),
          ElevatedButton(
            onPressed: _submit,
            child: const Text('Criar'),
          ),
        ],
      ),
    );
  }
}
```

---

Estes são exemplos práticos de como usar o aplicativo!
