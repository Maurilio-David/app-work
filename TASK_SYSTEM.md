# 🎯 Documentação do Sistema de Tarefas

## Visão Geral

O sistema de tarefas é o núcleo do aplicativo, permitindo que gestores criem e atribuam tarefas, enquanto funcionários executam e reportam progresso.

## Estados das Tarefas

```
┌──────────────┐
│   PENDING    │ Tarefa criada, aguardando execução
└──────┬───────┘
       │ Employee inicia
       ▼
┌──────────────────┐
│   IN_PROGRESS    │ Funcionário está executando
└──────┬───────────┘
       │
       ├─→ Completa ─→ ┌──────────────┐
       │               │  COMPLETED   │ Aguardando avaliação
       │               └──────┬───────┘
       │                      │ Manager avalia
       │                      ▼
       │              ┌─────────────────┐
       │              │ RATED (0-5 ⭐)  │
       │              └─────────────────┘
       │
       └─→ Falha ──→ ┌──────────────┐
                     │  REJECTED    │ Volta para PENDING
                     └──────────────┘
```

## Campos da Tarefa

### Informações Básicas
- `id`: UUID único
- `title`: Título da tarefa
- `description`: Descrição detalhada
- `priority`: Prioridade (low/medium/high/urgent)

### Atribuição
- `createdByManagerId`: Gestor que criou
- `assignedEmployeeId`: Funcionário responsável
- `companyId`: Empresa proprietária

### Tempo
- `dueDate`: Data de vencimento
- `createdAt`: Data de criação
- `startedAt`: Quando começou
- `completedAt`: Quando finalizou

### Avaliação
- `rating`: Avaliação (0-5)
- `feedback`: Comentário do gestor
- `status`: Estado da tarefa

### Execução
- `timeSpentMinutes`: Tempo gasto
- `attachmentUrls`: Fotos/arquivos
- `comments`: Comentários

### Sincronização
- `isSynced`: Está sincronizado com Firebase?

## Fluxo de Criação de Tarefa

### 1. Gestor Cria Tarefa
```
Manager abre TaskManagementPage
    ↓
Clica no FAB "Criar Tarefa"
    ↓
Preenche formulário:
  - Título
  - Descrição
  - Prioridade
  - Data de vencimento
    ↓
Sistema cria TaskModel:
  - id = UUID()
  - status = pending
  - createdAt = now()
  - isSynced = false
    ↓
Salva em Hive
    ↓
Se online: Sincroniza com Firebase
```

### 2. Funcionário Recebe Tarefa
```
App sincroniza com Firebase
    ↓
Tarefa aparece em EmployeeHomePage
    ↓
Funcionário clica em "Ver Atividades"
    ↓
Navega para Task Details
```

## Fluxo de Execução de Tarefa

### 1. Marcar como Em Execução
```
Employee vê tarefa (status = pending)
    ↓
Clica em "Iniciar"
    ↓
Sistema atualiza:
  - status = inProgress
  - startedAt = now()
  - isSynced = false
    ↓
Salva em Hive
    ↓
Se online: Sincroniza
```

### 2. Finalizar Tarefa
```
Employee clica em "Finalizar"
    ↓
Mostra formulário:
  - Upload de fotos
  - Adicionar comentários
  - Tempo gasto (minutos)
    ↓
Sistema atualiza:
  - status = completed
  - completedAt = now()
  - timeSpentMinutes = valor
  - attachmentUrls = [...]
  - comments = [...]
  - isSynced = false
    ↓
Salva em Hive
    ↓
Se online: Sincroniza
```

## Fluxo de Avaliação

### 1. Gestor Avalia Tarefa
```
Manager vê tarefa (status = completed)
    ↓
Clica em "Avaliar"
    ↓
Mostra estrelhas (0-5)
    ↓
Manager seleciona avaliação
    ↓
Adiciona feedback (opcional)
    ↓
Sistema atualiza:
  - rating = 0..5
  - feedback = texto
  - status = completed
  - isSynced = false
    ↓
Salva em Hive
    ↓
Se online: Sincroniza
```

### 2. Manager Reprova Tarefa
```
Manager clica em "Reprovar"
    ↓
Mostra campo para motivo
    ↓
Manager digita motivo
    ↓
Sistema atualiza:
  - status = rejected
  - feedback = motivo
  - isSynced = false
    ↓
Task volta para Employee
```

## Cálculo de Performance

### Média de Avaliação
```dart
List<TaskModel> completedTasks = tasks
  .where((t) => t.status == 'completed' && t.rating != null)
  .toList();

double average = completedTasks.isEmpty
  ? 0.0
  : completedTasks.fold(0, (sum, t) => sum + t.rating) / completedTasks.length;
```

### Ranking de Funcionários
```dart
List<UserModel> employees = allEmployees;
employees.sort((a, b) => b.averageRating.compareTo(a.averageRating));

int ranking = employees.indexWhere((e) => e.id == employeeId) + 1;
```

## Sincronização de Tarefas

### Quando Sincronizar
- ✅ Após criar tarefa
- ✅ Após atualizar status
- ✅ Após avaliação
- ✅ A cada 5 minutos (se há mudanças)
- ✅ Ao conectar à internet

### Processo de Sincronização
```
1. Get Unsynced Tasks
   - Query Hive: where isSynced == false

2. Para cada tarefa não sincronizada:
   - Enviar para Firebase
   - Atualizar isSynced = true
   - Salvar em Hive

3. Get Updated Tasks from Firebase
   - Query: tasks modificados após lastSyncTime

4. Atualizar Local:
   - Merge com dados locais
   - Manter dados mais recentes

5. Update Timestamps:
   - lastSyncTime = now()
   - Salvar em Hive
```

## Resolução de Conflitos

Se uma tarefa foi modificada offline e online:
```dart
TaskModel localTask = await localStorage.getTask(id);
TaskModel remoteTask = await firestore.getTask(id);

// Use o mais recente
TaskModel merged = localTask.createdAt.isAfter(remoteTask.createdAt)
  ? localTask
  : remoteTask;

await localStorage.saveTask(merged);
await firestore.saveTask(merged);
```

## Filtragem e Busca

### Por Dia da Semana
```dart
List<TaskModel> tasks = await storage.getTasksByDayOfWeek('Monday');
```

### Por Status
```dart
List<TaskModel> pending = tasks
  .where((t) => t.status == TaskStatus.pending)
  .toList();
```

### Por Funcionário
```dart
List<TaskModel> employeeTasks = await storage
  .getTasksByEmployee(employeeId);
```

### Por Data
```dart
List<TaskModel> overdue = tasks
  .where((t) => t.dueDate.isBefore(DateTime.now()))
  .toList();
```

## Notificações de Tarefas

### Tipos de Notificações
- ✅ Nova tarefa atribuída (ao funcionário)
- ✅ Tarefa vencida (ao gestor)
- ✅ Tarefa finalizada (ao gestor)
- ✅ Tarefa reprovada (ao funcionário)

### Implementação (Futura)
```dart
// Usar Firebase Cloud Messaging
Future<void> sendNotification({
  required String userId,
  required String title,
  required String body,
  required String taskId,
}) async {
  // Implementação FCM
}
```

## Upload de Imagens

### Processo
```
1. Employee seleciona imagem
2. Compressed com qualidade 80%
3. Upload para Firebase Storage
4. Get Download URL
5. Salvar URL na Task
6. Sincronizar com Firebase
```

### Estrutura de Storage
```
gs://projeto.appspot.com/
  tasks/
    {taskId}/
      image1.jpg
      image2.jpg
      ...
```

## Recuperação de Erros

### Se sincronização falhar
```dart
try {
  await firestore.saveTask(task);
  task = task.copyWith(isSynced: true);
} catch (e) {
  // Manter isSynced = false
  logger.e('Sync failed: $e');
  rethrow; // Tentar novamente depois
}
```

### Retry Policy
```dart
Future<void> retrySync() async {
  const maxRetries = 3;
  Duration delay = Duration(seconds: 1);
  
  for (int i = 0; i < maxRetries; i++) {
    try {
      await _performSync();
      return;
    } catch (e) {
      if (i < maxRetries - 1) {
        await Future.delayed(delay);
        delay *= 2; // Exponential backoff
      } else {
        rethrow;
      }
    }
  }
}
```

---

Sistema robusto e com tratamento de erros implementado.
