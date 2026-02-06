# ⚙️ Setup e Instalação - Task Manager App

## Pré-requisitos

- **Flutter SDK**: 3.0.0 ou superior
- **Dart SDK**: 3.0.0 ou superior  
- **Android Studio** ou **Xcode** (para emuladores)
- **Node.js** (para Firebase CLI)
- **npm** ou **yarn**

Verifique a instalação:
```bash
flutter --version
dart --version
```

## 🚀 Instalação Rápida

### 1. Clonar o Projeto
```bash
git clone <seu-repositorio>
cd task_manager_app
```

### 2. Instalar Dependências Flutter
```bash
flutter pub get
```

### 3. Configurar Firebase
```bash
# Instalar Firebase CLI
npm install -g firebase-tools

# Fazer login
firebase login

# Configurar FlutterFire
flutterfire configure --project=seu-projeto-firebase
```

### 4. Rodar Build Runner
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 5. Executar App
```bash
# Debug
flutter run

# Release
flutter run --release
```

## 📱 Plataformas

### Android
```bash
# Configuração automática
flutterfire configure

# Build APK
flutter build apk

# Build App Bundle
flutter build appbundle
```

### iOS
```bash
# Instalar pods
cd ios
pod install
cd ..

# Build IPA
flutter build ios
```

## 🔐 Configuração Firebase

### Passo 1: Criar Projeto Firebase
1. Acesse [Firebase Console](https://console.firebase.google.com)
2. Clique em "Criar Projeto"
3. Nome: `task-manager-app`
4. Aceite os termos

### Passo 2: Habilitar Serviços
- **Authentication**: Email/Password
- **Firestore**: Database
- **Cloud Storage**: Storage
- **Cloud Messaging**: Notifications (opcional)

### Passo 3: Baixar google-services.json (Android)
```
Firebase Console → Projeto → Configurações → Configuração do Android
```
Copie para: `android/app/google-services.json`

### Passo 4: Baixar GoogleService-Info.plist (iOS)
```
Firebase Console → Projeto → Configurações → Configuração do iOS  
```
Copie para: `ios/Runner/GoogleService-Info.plist`

### Passo 5: Regras de Segurança Firestore
Acesse Firestore → Regras:

```firestore
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Usuários
    match /users/{userId} {
      allow read, write: if request.auth.uid == userId;
    }
    
    // Tarefas
    match /tasks/{taskId} {
      allow read, write: if request.auth.uid != null;
    }
  }
}
```

## 🗄️ Hive Database

O Hive é inicializado automaticamente em `main.dart`. Os dados são salvos em:
- **Android**: `/data/data/com.example.task_manager_app/`
- **iOS**: `/Library/Application Support/com.example.task_manager_app/`

Para limpar dados locais:
```bash
# Desenvolvedor - remover todos os dados Hive
# No app, chamar: await Hive.deleteBoxFromDisk('box_name');
```

## 📝 Variáveis de Ambiente

Criar arquivo `.env`:
```
FIREBASE_PROJECT_ID=seu-projeto
FIREBASE_API_KEY=sua-api-key
```

## ✅ Checklist Pré-Produção

- [ ] Firebase configurado corretamente
- [ ] Regras de segurança Firestore ativas
- [ ] Authentication habilitado
- [ ] Cloud Storage configurado
- [ ] Variáveis de ambiente definidas
- [ ] Build runner executado
- [ ] Testes passando
- [ ] Assets compilados
- [ ] Versão do app atualizada

## 🐛 Troubleshooting

### Erro: "FirebaseCore is not linked"
```bash
flutter clean
flutter pub get
flutter run
```

### Erro: "Hive not initialized"
```bash
flutter pub run build_runner build --delete-conflicting-outputs
flutter clean
flutter run
```

### Erro: "Asset not found"
```bash
# Verificar pubspec.yaml
flutter/assets:
  - assets/images/
  - assets/icons/

# Depois
flutter run
```

### Erro: "Permissions denied"
```bash
# Android
# Verificar AndroidManifest.xml

# iOS
# Verificar Info.plist
```

## 💾 Backup e Restauração

### Backup de Dados Locais
```dart
final box = Hive.box('tasks');
final backup = Map.from(box.toMap());
// Salvar 'backup' em arquivo seguro
```

### Restauração
```dart
final box = Hive.box('tasks');
await box.putAll(backup);
```

## 🔄 Atualizar Dependências

```bash
# Verificar atualizações
flutter pub outdated

# Atualizar tudo
flutter pub upgrade

# Atualizar específica
flutter pub upgrade provider
```

## 📊 Monitorar Performance

```bash
# Debug performance  
flutter run --profile

# Release performance
flutter run --release

# DevTools
devtools start
```

## ✨ Próximos Passos

1. ✅ Setup completo
2. ✅ Firebase configurado
3. ✅ App rodando localmente
4. 📋 Testar autenticação
5. 📋 Testar offline/online
6. 📋 Deploy

---

Para assistência, verifique [FIREBASE_SETUP.md](./FIREBASE_SETUP.md)
