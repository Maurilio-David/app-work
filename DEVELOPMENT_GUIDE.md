# 🛠️ Guia de Desenvolvimento

## Boas Práticas

### 1. State Management
```dart
// ✅ BOM: Usar Provider
class MyProvider extends ChangeNotifier {
  void updateState() {
    // lógica
    notifyListeners();
  }
}

// ❌ EVITAR: setState em StatefulWidget para estado complexo
class MyWidget extends StatefulWidget {
  // Não use para lógica complexa
}
```

### 2. Error Handling
```dart
// ✅ BOM: Sempre tratar erros
try {
  await service.getData();
} catch (e, stackTrace) {
  logger.e('Erro', error: e, stackTrace: stackTrace);
  rethrow;
}

// ❌ EVITAR: Ignorar erros
try {
  await service.getData();
} catch (e) {
  // Silenciar
}
```

### 3. Modelos de Dados
```dart
// ✅ BOM: Usar Equatable
class UserModel extends Equatable {
  final String id;
  
  @override
  List<Object?> get props => [id];
}

// ❌ EVITAR: Comparação de referência
if (user1 == user2) {} // Pode não funcionar
```

### 4. Async Operations
```dart
// ✅ BOM: Usar async/await
Future<void> loadData() async {
  try {
    final data = await repository.getData();
    setState(() => _data = data);
  } catch (e) {
    print('Erro: $e');
  }
}

// ❌ EVITAR: Callbacks profundos
repository.getData().then((data) {
  repository.processData(data).then((result) {
    // Muitos níveis
  });
});
```

### 5. Widgets
```dart
// ✅ BOM: Separar widgets grandes
class HomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: HomeHeader(),
      // ...
    );
  }
}

class HomeHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Código do header
  }
}

// ❌ EVITAR: Tudo em um widget
class HomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // 500 linhas de código
        ],
      ),
    );
  }
}
```

### 6. Constantes
```dart
// ✅ BOM: Centralizar constantes
class AppConstants {
  static const String apiBaseUrl = 'https://api.example.com';
  static const Duration syncInterval = Duration(minutes: 5);
}

// ❌ EVITAR: Hardcoding
final url = 'https://api.example.com';
await Future.delayed(Duration(minutes: 5));
```

### 7. Naming Convention
```dart
// ✅ BOM: Nomes descritivos
class UserAuthenticationProvider {}
Future<List<TaskModel>> getHighPriorityTasks() {}

// ❌ EVITAR: Nomes genéricos
class Provider {}
Future<List<dynamic>> getData() {}
```

### 8. Code Organization
```dart
// ✅ BOM: Imports organizados
import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import '../models/user_model.dart';

// ❌ EVITAR: Imports desorganizados
import '../models/user_model.dart';
import 'package:provider/provider.dart';
import 'package:flutter/material.dart';
```

## Padrões de Código

### Padrão de Tela
```dart
class MyPage extends StatefulWidget {
  const MyPage({Key? key}) : super(key: key);

  @override
  State<MyPage> createState() => _MyPageState();
}

class _MyPageState extends State<MyPage> {
  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    // Inicializar dados
  }

  @override
  void dispose() {
    // Limpar recursos
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Minha Página')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    return const Center(child: Text('Conteúdo'));
  }
}
```

### Padrão de Provider
```dart
class MyProvider extends ChangeNotifier {
  // State
  List<Item> _items = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Item> get items => _items;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Methods
  Future<void> loadItems() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _items = await _repository.getItems();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
```

### Padrão de Service
```dart
abstract class MyService {
  Future<List<Item>> getItems();
  Future<void> saveItem(Item item);
}

class MyServiceImpl implements MyService {
  final Repository _repository;

  MyServiceImpl({required Repository repository})
      : _repository = repository;

  @override
  Future<List<Item>> getItems() async {
    try {
      return await _repository.getItems();
    } catch (e) {
      throw Exception('Erro ao buscar itens: $e');
    }
  }

  @override
  Future<void> saveItem(Item item) async {
    try {
      await _repository.saveItem(item);
    } catch (e) {
      throw Exception('Erro ao salvar item: $e');
    }
  }
}
```

## Testing

### Unit Test
```dart
void main() {
  group('UserModel', () {
    test('toJson retorna map com dados corretos', () {
      final user = UserModel(
        id: '123',
        name: 'João',
        email: 'joao@test.com',
        role: UserRole.employee,
        createdAt: DateTime(2024, 1, 1),
        isOnline: true,
      );

      expect(user.toJson()['name'], 'João');
      expect(user.toJson()['role'], 'employee');
    });
  });
}
```

### Widget Test
```dart
void main() {
  testWidgets('AuthPage mostra formulário de login', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.byType(TextField), findsWidgets);
    expect(find.byType(ElevatedButton), findsOneWidget);
  });
}
```

## Performance

### 1. Lazy Loading
```dart
// ✅ BOM: Carregar dados sob demanda
ListView.builder(
  itemCount: items.length,
  itemBuilder: (context, index) {
    return ItemTile(item: items[index]);
  },
)

// ❌ EVITAR: Carregar tudo antecipadamente
ListView(
  children: items.map((item) => ItemTile(item: item)).toList(),
)
```

### 2. Caching
```dart
// ✅ BOM: Usar cache local
Future<List<Item>> getItems() async {
  if (_cachedItems != null) {
    return _cachedItems!;
  }
  _cachedItems = await repository.getItems();
  return _cachedItems!;
}
```

### 3. Image Handling
```dart
// ✅ BOM: Usar image_picker e comprimir
final picker = ImagePicker();
final image = await picker.pickImage(source: ImageSource.gallery);

if (image != null) {
  final compressed = await compressImage(image.path);
  // Upload comprimida
}
```

## Debugging

### Logger
```dart
final logger = Logger();

logger.d('Debug info');
logger.i('Info message');
logger.w('Warning');
logger.e('Error', error: e, stackTrace: stackTrace);
```

### DevTools
```bash
# Iniciar DevTools
devtools start

# Abrir em browser - conectar app
```

## Git Workflow

```bash
# Feature branch
git checkout -b feature/nova-tela

# Commit com mensagens claras
git commit -m 'feat: adicionar tela de tarefas'

# Push e PR
git push origin feature/nova-tela
```

## Tipos de Commit
- `feat`: nova feature
- `fix`: correção de bug
- `docs`: documentação
- `style`: formatação
- `refactor`: refatoração
- `test`: testes
- `chore`: tarefas

## Checklist de PR

- [ ] Código segue as convenções
- [ ] Testes escritos/ajustados
- [ ] Documentação atualizada
- [ ] Sem erros de linting
- [ ] Build passa

## Performance Metrics

### Benchmark
```dart
void main() {
  final stopwatch = Stopwatch()..start();
  
  // Operação
  
  stopwatch.stop();
  print('Tempo: ${stopwatch.elapsedMilliseconds}ms');
}
```

## Segurança

- ✅ Nunca hardcode senhas
- ✅ Validar inputs
- ✅ Sanitizar dados
- ✅ Usar HTTPS
- ✅ Proteger dados sensíveis

---

Seguir estas práticas garante código de qualidade e manutenível!
