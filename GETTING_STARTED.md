# 🎉 Task Manager App - Flutter

Bem-vindo ao **Task Manager App**, um aplicativo completo de gerenciamento de tarefas empresariais desenvolvido com Flutter!

## 🚀 Comece Aqui

### 1️⃣ Setup Rápido (5 minutos)
```bash
# 1. Instalar dependências
flutter pub get

# 2. Configurar Firebase
flutterfire configure --project=seu-projeto-firebase

# 3. Rodar o app
flutter run
```

### 2️⃣ Próximos Passos
- Leia [SETUP.md](./SETUP.md) para instruções detalhadas
- Veja [FIREBASE_SETUP.md](./FIREBASE_SETUP.md) para configurar backend
- Consulte [INDEX.md](./INDEX.md) para navegar pela documentação

## 📚 Documentação Principal

| 📖 Documento | 📝 Descrição |
|------------|-----------|
| **[README.md](./README.md)** | Visão geral completa |
| **[INDEX.md](./INDEX.md)** | Índice navegável |
| **[SETUP.md](./SETUP.md)** | Guia de instalação |
| **[ARCHITECTURE.md](./ARCHITECTURE.md)** | Arquitetura do projeto |
| **[TASK_SYSTEM.md](./TASK_SYSTEM.md)** | Sistema de tarefas |
| **[EXAMPLES.md](./EXAMPLES.md)** | Exemplos de código |
| **[DEVELOPMENT_GUIDE.md](./DEVELOPMENT_GUIDE.md)** | Boas práticas |
| **[TESTING_GUIDE.md](./TESTING_GUIDE.md)** | Guia de testes |
| **[PROJECT_SUMMARY.md](./PROJECT_SUMMARY.md)** | Sumário do projeto |

## 🎯 O que Você Consegue Fazer

### 👔 Como Gestor
- 📋 Gerenciar funcionários
- ✅ Criar e atribuir tarefas
- ⭐ Avaliar desempenho (0-5 estrelas)
- 📊 Acompanhar progresso
- ❌ Reprovar tarefas

### 👨‍💼 Como Funcionário
- 📝 Ver tarefas atribuídas
- ⚡ Marcar como em execução
- ✔️ Finalizar e reportar
- 📸 Anexar fotos/evidências
- 💬 Comentar tarefas

### 🔄 Geral
- 📱 Funciona completamente offline
- 🔁 Sincroniza automaticamente online
- 🔐 Autenticação segura
- 📊 Ranking de funcionários
- 💾 Dados salvos localmente

## 📦 O Que Está Incluído

### ✅ Código Pronto
- 10+ arquivos Dart
- 1500+ linhas de código
- Todas as telas principais
- Serviços completos

### ✅ Documentação Completa
- 9 documentos
- Exemplos de uso
- Boas práticas
- Guias de testes

### ✅ Configuração
- pubspec.yaml completo
- Firebase pronto
- Local storage (Hive)
- State management (Provider)

## 🛠️ Stack Técnico

```
Frontend:      Flutter 3.0+
Backend:       Firebase
                ├── Authentication
                ├── Firestore
                └── Cloud Storage

Local Storage: Hive
State Mgmt:    Provider
Networking:    Connectivity Plus
Logging:       Logger
```

## 📊 Estrutura do Projeto

```
lib/
├── main.dart                 Entry point
├── core/
│   ├── models/              UserModel, TaskModel
│   ├── services/            Auth, Firestore, Storage
│   └── constants/           App constants
├── features/
│   ├── auth/                Login/Register
│   ├── manager/             Manager screens
│   ├── employee/            Employee screens
│   └── tasks/               Task details
└── utils/                   Helper functions

docs/
├── README.md                Overview
├── INDEX.md                 Navigation
├── SETUP.md                 Installation
├── ARCHITECTURE.md          Architecture
├── TASK_SYSTEM.md           Task system
├── EXAMPLES.md              Code examples
├── DEVELOPMENT_GUIDE.md     Best practices
├── TESTING_GUIDE.md         Testing
└── PROJECT_SUMMARY.md       Summary
```

## 🔥 Features Principais

### Off-First ✅
- Salva tudo localmente no Hive
- Sincroniza quando conectado a internet
- Trabalha 100% offline

### Dois Perfis ✅
- Gestor: Cria e avalia tarefas
- Funcionário: Executa tarefas e reporta

### Sistema de Avaliação ✅
- Tarefas avaliadas de 0-5 estrelas
- Média automática
- Ranking de funcionários

### Segurança ✅
- Autenticação Firebase
- Validação de dados
- Isolamento por empresa

## 🚀 Como Começar em 3 Passos

### Passo 1: Clonar e Instalar
```bash
cd task_manager_app
flutter pub get
```

### Passo 2: Configurar Firebase
```bash
flutterfire configure --project=seu-projeto
```

### Passo 3: Rodar
```bash
flutter run
```

## 📱 Credenciais de Teste

### Manager Account
```
Email:    manager@company.com
Senha:    manager123
Perfil:   Gestor
```

### Employee Account
```
Email:    employee@company.com
Senha:    employee123
Perfil:   Funcionário
```

*Note: Registre suas próprias contas via app*

## 🧪 Testes

```bash
# Rodar todos os testes
flutter test

# Teste específico
flutter test test/unit/models/user_model_test.dart

# Com coverage
flutter test --coverage
```

## 🐛 Dúvidas Comuns

**P: Como faço offline-first funcionar?**
R: O app usa Hive para salvar localmente. Veja [TASK_SYSTEM.md](./TASK_SYSTEM.md#sincronização-de-tarefas)

**P: Como configuro o Firebase?**
R: Siga [FIREBASE_SETUP.md](./FIREBASE_SETUP.md) passo a passo

**P: Posso usar sem Firebase?**
R: Não, Firebase é obrigatório. Você pode usar emulador local.

**P: Como controlar que perfil o usuário tem?**
R: Na autenticação, selecione o perfil (Gestor ou Funcionário)

## 📞 Suporte Rápido

| Problema | Solução |
|----------|---------|
| Firebase não conecta | Ver [SETUP.md - Troubleshooting](./SETUP.md#troubleshooting) |
| Hive não inicializa | Rodar `flutter pub run build_runner build` |
| Assets não aparecem | Verificar pubspec.yaml |
| Erro de Estado | Ver [DEVELOPMENT_GUIDE.md](./DEVELOPMENT_GUIDE.md) |

## 📚 Documentação Relacionada

- 📖 [Índice Completo](./INDEX.md)
- 🏗️ [Arquitetura](./ARCHITECTURE.md)
- 💻 [Desenvolvimento](./DEVELOPMENT_GUIDE.md)
- 📝 [Exemplos](./EXAMPLES.md)
- 🧪 [Testes](./TESTING_GUIDE.md)

## 🎓 O Que Você Vai Aprender

✅ Arquitetura Clean em Flutter
✅ Firebase Integration
✅ Offline-First Architecture
✅ State Management com Provider
✅ Local Storage com Hive
✅ Sincronização em tempo real
✅ Boas práticas Flutter
✅ Testes automatizados

## 🚀 Roadmap

- ✅ MVP Completo
- 📋 Notificações Push
- 📊 Gráficos e Relatórios
- 🌙 Modo Dark
- 🌍 Internacionalização
- 📲 Widgets Home
- 🔐 Biometria

## 💡 Dicas

1. **Leia a documentação** - Economia de tempo!
2. **Use o Inspector** - DevTools é seu amigo
3. **Ative os logs** - Logger ajuda no debug
4. **Teste offline** - Desligou WiFi e testou?
5. **Revise a arquitetura** - Antes de codificar

## 📄 Licença

MIT License - Veja LICENSE para detalhes

## 👨‍💻 Desenvolvimento

### Contribuir
1. Fork o projeto
2. Crie uma branch (feature/nova-coisa)
3. Commit e Push
4. Abra um PR

### Standards
- ✅ Flutter best practices
- ✅ Dart style guide
- ✅ Clean code
- ✅ Documentação

## ✨ Créditos

Desenvolvido com ❤️ usando Flutter e Firebase

---

## 🎯 Próximo Passo?

👉 **[Leia SETUP.md para começar!](./SETUP.md)**

---

**Última Atualização**: Fevereiro 2024
**Versão**: 1.0.0
**Status**: ✅ Pronto para Uso

Bora começar? 🚀
