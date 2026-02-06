# Task Manager App - Configuração do Firebase

## Pré-requisitos
- Flutter SDK 3.0 ou superior
- Firebase Project
- Android Studio / Xcode

## Setup do Firebase

### 1. Criar Projeto Firebase
- Acesse [Firebase Console](https://console.firebase.google.com)
- Crie um novo projeto chamado "TaskManagerApp"
- Habilite os seguintes serviços:
  - Authentication (Email/Password)
  - Firestore Database
  - Cloud Storage

### 2. Configurar Android
```bash
flutterfire configure --project=task-manager-app
```

### 3. Configurar iOS
```bash
cd ios
pod install
cd ..
```

## Instalação de Dependências

```bash
flutter pub get
flutter pub get build_runner
flutter pub run build_runner build
```

## Rodando o App

```bash
# Debug
flutter run

# Release
flutter run --release
```

## Estrutura de Dados - Firestore

### Collection: users
```json
{
  "id": "user_id",
  "name": "John Doe",
  "email": "john@company.com",
  "role": "manager|employee",
  "companyId": "company_id",
  "createdAt": "2024-02-06T10:00:00Z",
  "lastSyncAt": "2024-02-06T10:00:00Z",
  "isOnline": true,
  "averageRating": 4.5
}
```

### Collection: tasks
```json
{
  "id": "task_id",
  "title": "Task Title",
  "description": "Task Description",
  "assignedEmployeeId": "employee_id",
  "createdByManagerId": "manager_id",
  "companyId": "company_id",
  "status": "pending|inProgress|completed|rejected",
  "priority": "low|medium|high|urgent",
  "dueDate": "2024-02-06T10:00:00Z",
  "createdAt": "2024-02-06T10:00:00Z",
  "startedAt": "2024-02-06T10:00:00Z",
  "completedAt": "2024-02-06T10:00:00Z",
  "rating": 5,
  "feedbackFromManager": "Great work!",
  "attachmentUrls": ["url1", "url2"],
  "comments": ["Comment 1", "Comment 2"],
  "timeSpentMinutes": 120,
  "isSynced": true,
  "dayOfWeek": "Monday"
}
```

## Regras de Segurança Firestore

```firestore
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth.uid == userId;
    }
    
    match /tasks/{taskId} {
      allow read: if request.auth.uid != null;
      allow write: if request.auth.uid != null;
    }
  }
}
```

## Offline First Strategy

O app salva todos os dados localmente usando Hive e sincroniza com Firebase quando conectado à internet.

### Fluxo de Sincronização:
1. Usuário trabalha offline - dados salvos localmente
2. App detecta conexão com internet
3. Tasks não sincronizadas são enviadas ao Firebase
4. Dados do Firebase são baixados para o local
5. Timestamp de sincronização é atualizado

## Features Implementadas

### Gestor
- ✅ Ver lista de funcionários
- ✅ Clicar em funcionário para ver suas tarefas
- ✅ Visualizar tarefas por dia da semana (7 abas)
- ✅ Criar nuevas tarefas
- ✅ Acompanhar status (pendente, em execução, finalizada)
- ✅ Avaliar tarefas finalizadas (0-5 estrelas)
- ✅ Reprovar tarefas (volta para pendente)

### Funcionário
- ✅ Ver média de pontuação
- ✅ Ver classificação em relação aos outros
- ✅ Ver botão "Ver atividades"
- ✅ Visualizar tarefas atribuídas
- ✅ Marcar como "em execução"
- ✅ Finalizar tarefas
- ✅ Anexar fotos
- ✅ Adicionar comentários
- ✅ Registrar tempo gasto

### Geral
- ✅ Autenticação Firebase (Email/Password)
- ✅ Offline-First com Hive
- ✅ Sincronização automática com Firebase
- ✅ Interface responsiva

## Próximos Passos

1. Implementar upload de imagens para Cloud Storage
2. Adicionar notificações push para novas tarefas
3. Implementar gráficos de desempenho
4. Adicionar filtros e buscas avançadas
5. Implementar sistema de comentários en tempo real
6. Adicionar widget de tarefas na home do Android

