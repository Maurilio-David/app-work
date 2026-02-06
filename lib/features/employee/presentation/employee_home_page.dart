import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/models/user_model.dart';
import '../../../core/models/task_model.dart';

class EmployeeHomePage extends StatefulWidget {
  final UserModel currentUser;

  const EmployeeHomePage({
    Key? key,
    required this.currentUser,
  }) : super(key: key);

  @override
  State<EmployeeHomePage> createState() => _EmployeeHomePageState();
}

class _EmployeeHomePageState extends State<EmployeeHomePage> {
  late final PageController _pageController;
  int _currentPageIndex = 0;

  final List<String> days = [
    'Segunda',
    'Terça',
    'Quarta',
    'Quinta',
    'Sexta',
    'Sábado',
    'Domingo'
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Minhas Tarefas'),
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Avaliação: 4.5',
                    style: TextStyle(fontSize: 12),
                  ),
                  Row(
                    children: List.generate(
                      5,
                      (index) => Icon(
                        Icons.star,
                        color:
                            index < 4 ? Colors.yellow[700] : Colors.grey[400],
                        size: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Day tabs
          Container(
            height: 60,
            color: Colors.blue[50],
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: days.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () {
                    _pageController.animateToPage(
                      index,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  },
                  child: Container(
                    width: 80,
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: _currentPageIndex == index
                              ? Colors.blue
                              : Colors.transparent,
                          width: 3,
                        ),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        days[index],
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: _currentPageIndex == index
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: _currentPageIndex == index
                              ? Colors.blue
                              : Colors.grey,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          // Tasks for selected day
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() => _currentPageIndex = index);
              },
              children: days.map((day) => _DayTasksView(day: day)).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _DayTasksView extends StatelessWidget {
  final String day;

  const _DayTasksView({required this.day});

  @override
  Widget build(BuildContext context) {
    // Mock tasks for demonstration
    final tasks = [
      _MockTask(
        id: '1',
        title: 'Implementar login',
        status: 'pending',
        priority: 'high',
      ),
      _MockTask(
        id: '2',
        title: 'Testes unitários',
        status: 'inProgress',
        priority: 'medium',
      ),
      _MockTask(
        id: '3',
        title: 'Documentação',
        status: 'completed',
        priority: 'low',
      ),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildTaskSection('Pendente', tasks
              .where((t) => t.status == 'pending')
              .toList()),
          const SizedBox(height: 16),
          _buildTaskSection('Em Execução', tasks
              .where((t) => t.status == 'inProgress')
              .toList()),
          const SizedBox(height: 16),
          _buildTaskSection('Finalizada', tasks
              .where((t) => t.status == 'completed')
              .toList()),
        ],
      ),
    );
  }

  Widget _buildTaskSection(String title, List<_MockTask> tasks) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        if (tasks.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text('Nenhuma tarefa neste período'),
          )
        else
          ...tasks.map((task) => _TaskCard(task: task)).toList(),
      ],
    );
  }
}

class _TaskCard extends StatelessWidget {
  final _MockTask task;

  const _TaskCard({required this.task});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ExpansionTile(
        title: Text(task.title),
        subtitle: Text(task.priority),
        leading: _getStatusIcon(task.status),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Descrição da tarefa detalhada'),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    if (task.status == 'pending')
                      ElevatedButton(
                        onPressed: () {},
                        child: const Text('Iniciar'),
                      ),
                    if (task.status == 'inProgress')
                      ElevatedButton(
                        onPressed: () {},
                        child: const Text('Finalizar'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _getStatusIcon(String status) {
    IconData icon;
    Color color;

    switch (status) {
      case 'pending':
        icon = Icons.pending_actions;
        color = Colors.orange;
        break;
      case 'inProgress':
        icon = Icons.play_circle;
        color = Colors.blue;
        break;
      case 'completed':
        icon = Icons.check_circle;
        color = Colors.green;
        break;
      default:
        icon = Icons.help;
        color = Colors.grey;
    }

    return Icon(icon, color: color);
  }
}

class _MockTask {
  final String id;
  final String title;
  final String status;
  final String priority;

  _MockTask({
    required this.id,
    required this.title,
    required this.status,
    required this.priority,
  });
}
