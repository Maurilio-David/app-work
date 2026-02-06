import 'package:flutter/material.dart';
import '../../../core/models/task_model.dart';

class TaskManagementPage extends StatefulWidget {
  final Map<String, dynamic> employee;
  final String managerId;

  const TaskManagementPage({
    Key? key,
    required this.employee,
    required this.managerId,
  }) : super(key: key);

  @override
  State<TaskManagementPage> createState() => _TaskManagementPageState();
}

class _TaskManagementPageState extends State<TaskManagementPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<String> days = [
    'Segunda',
    'Terça',
    'Quarta',
    'Quinta',
    'Sexta',
    'Sábado',
    'Domingo'
  ];

  // Mock tasks
  final Map<String, List<Map<String, dynamic>>> tasksByDay = {
    'Segunda': [
      {
        'id': 't1',
        'title': 'Implementar API',
        'description': 'Criar endpoints para sincronização',
        'status': 'pending',
        'priority': 'high',
      },
      {
        'id': 't2',
        'title': 'Code Review',
        'description': 'Revisar pull request #123',
        'status': 'inProgress',
        'priority': 'medium',
      },
    ],
    'Terça': [],
    'Quarta': [],
    'Quinta': [],
    'Sexta': [],
    'Sábado': [],
    'Domingo': [],
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: days.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Tarefas - ${widget.employee['name']}'),
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: days.map((day) => Tab(text: day)).toList(),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: days.map((day) => _DayTasksManagementView(day: day)).toList(),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showCreateTaskDialog(context);
        },
        tooltip: 'Adicionar tarefa',
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showCreateTaskDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: _CreateTaskForm(
          employee: widget.employee,
          managerId: widget.managerId,
        ),
      ),
    );
  }
}

class _DayTasksManagementView extends StatefulWidget {
  final String day;

  const _DayTasksManagementView({required this.day});

  @override
  State<_DayTasksManagementView> createState() =>
      _DayTasksManagementViewState();
}

class _DayTasksManagementViewState extends State<_DayTasksManagementView> {
  late List<Map<String, dynamic>> tasks;

  @override
  void initState() {
    super.initState();
    // Mock data
    tasks = widget.day == 'Segunda'
        ? [
            {
              'id': 't1',
              'title': 'Implementar API',
              'description': 'Criar endpoints para sincronização',
              'status': 'pending',
              'priority': 'high',
              'rating': null,
            },
            {
              'id': 't2',
              'title': 'Code Review',
              'description': 'Revisar pull request #123',
              'status': 'inProgress',
              'priority': 'medium',
              'rating': null,
            },
          ]
        : [];
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildTaskSection('Pendente', tasks
              .where((t) => t['status'] == 'pending')
              .toList()),
          const SizedBox(height: 16),
          _buildTaskSection('Em Execução', tasks
              .where((t) => t['status'] == 'inProgress')
              .toList()),
          const SizedBox(height: 16),
          _buildTaskSection('Finalizada', tasks
              .where((t) => t['status'] == 'completed')
              .toList()),
        ],
      ),
    );
  }

  Widget _buildTaskSection(String title, List<Map<String, dynamic>> tasks) {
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
          ...tasks
              .map((task) => _ManagerTaskCard(
                    task: task,
                    onStatusChanged: (newStatus) {
                      setState(() {
                        final index = this.tasks.indexWhere(
                            (t) => t['id'] == task['id']);
                        if (index != -1) {
                          this.tasks[index]['status'] = newStatus;
                        }
                      });
                    },
                  ))
              .toList(),
      ],
    );
  }
}

class _ManagerTaskCard extends StatelessWidget {
  final Map<String, dynamic> task;
  final Function(String) onStatusChanged;

  const _ManagerTaskCard({
    required this.task,
    required this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ExpansionTile(
        title: Text(task['title']),
        subtitle: Text(task['priority']),
        leading: _getStatusIcon(task['status']),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Descrição: ${task['description']}'),
                const SizedBox(height: 16),
                if (task['status'] == 'completed')
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Avaliar Tarefa:'),
                      const SizedBox(height: 8),
                      Row(
                        children: List.generate(
                          5,
                          (index) => IconButton(
                            icon: Icon(
                              Icons.star,
                              color: index < (task['rating'] ?? 0)
                                  ? Colors.yellow[700]
                                  : Colors.grey[400],
                            ),
                            onPressed: () {
                              // Handle rating
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        decoration: InputDecoration(
                          hintText: 'Feedback',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        maxLines: 3,
                      ),
                    ],
                  )
                else
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      if (task['status'] == 'pending')
                        ElevatedButton(
                          onPressed: () {
                            onStatusChanged('inProgress');
                          },
                          child: const Text('Iniciar'),
                        ),
                      if (task['status'] == 'inProgress')
                        ElevatedButton(
                          onPressed: () {
                            onStatusChanged('completed');
                          },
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

class _CreateTaskForm extends StatefulWidget {
  final Map<String, dynamic> employee;
  final String managerId;

  const _CreateTaskForm({
    required this.employee,
    required this.managerId,
  });

  @override
  State<_CreateTaskForm> createState() => _CreateTaskFormState();
}

class _CreateTaskFormState extends State<_CreateTaskForm> {
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  TaskPriority selectedPriority = TaskPriority.medium;

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Criar Nova Tarefa',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: titleController,
                decoration: InputDecoration(
                  labelText: 'Título',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: descriptionController,
                decoration: InputDecoration(
                  labelText: 'Descrição',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<TaskPriority>(
                value: selectedPriority,
                decoration: InputDecoration(
                  labelText: 'Prioridade',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                items: TaskPriority.values
                    .map((priority) => DropdownMenuItem(
                          value: priority,
                          child: Text(priority
                              .toString()
                              .split('.')
                              .last
                              .toUpperCase()),
                        ))
                    .toList(),
                onChanged: (priority) {
                  if (priority != null) {
                    setState(() => selectedPriority = priority);
                  }
                },
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancelar'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      // Create task
                      Navigator.pop(context);
                    },
                    child: const Text('Criar'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
