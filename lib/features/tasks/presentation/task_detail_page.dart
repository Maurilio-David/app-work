import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/models/task_model.dart';

class TaskDetailPage extends StatefulWidget {
  final TaskModel task;
  final bool isManager;

  const TaskDetailPage({
    Key? key,
    required this.task,
    required this.isManager,
  }) : super(key: key);

  @override
  State<TaskDetailPage> createState() => _TaskDetailPageState();
}

class _TaskDetailPageState extends State<TaskDetailPage> {
  late TextEditingController _commentController;
  late TextEditingController _timeController;
  final ImagePicker _imagePicker = ImagePicker();
  List<XFile>? _selectedImages;
  int _selectedRating = 0;
  late TextEditingController _feedbackController;

  @override
  void initState() {
    super.initState();
    _commentController = TextEditingController();
    _timeController = TextEditingController(
      text: widget.task.timeSpentMinutes?.toString() ?? '',
    );
    _feedbackController = TextEditingController(
      text: widget.task.feedbackFromManager ?? '',
    );
    _selectedRating = widget.task.rating ?? 0;
  }

  @override
  void dispose() {
    _commentController.dispose();
    _timeController.dispose();
    _feedbackController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    try {
      final images = await _imagePicker.pickMultiImage();
      setState(() => _selectedImages = images);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao selecionar imagens: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes da Tarefa'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTaskHeader(),
            const SizedBox(height: 24),
            _buildTaskInfo(),
            const SizedBox(height: 24),
            if (widget.isManager && widget.task.status == TaskStatus.completed)
              _buildRatingSection(),
            if (!widget.isManager && widget.task.status != TaskStatus.completed)
              _buildExecutionSection(),
            if (widget.task.rating != null && widget.isManager)
              _buildRatingResult(),
            const SizedBox(height: 16),
            _buildCommentsSection(),
            const SizedBox(height: 16),
            if (_selectedImages != null && _selectedImages!.isNotEmpty)
              _buildImagePreview(),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _getStatusColor(widget.task.status).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _getStatusColor(widget.task.status),
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  widget.task.title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Chip(
                label: Text(_getStatusLabel(widget.task.status)),
                backgroundColor: _getStatusColor(widget.task.status),
                labelStyle: const TextStyle(color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            widget.task.description,
            style: TextStyle(fontSize: 14, color: Colors.grey[700]),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Informações',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        _buildInfoRow('Prioridade', _getPriorityLabel(widget.task.priority)),
        _buildInfoRow('Vencimento', _formatDate(widget.task.dueDate)),
        if (widget.task.startedAt != null)
          _buildInfoRow('Iniciada em', _formatDate(widget.task.startedAt!)),
        if (widget.task.completedAt != null)
          _buildInfoRow('Finalizada em', _formatDate(widget.task.completedAt!)),
        if (widget.task.timeSpentMinutes != null)
          _buildInfoRow(
            'Tempo gasto',
            '${widget.task.timeSpentMinutes} minutos',
          ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          Text(value, style: TextStyle(color: Colors.grey[600])),
        ],
      ),
    );
  }

  Widget _buildRatingSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Avaliar Tarefa',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Row(
          children: List.generate(5, (index) {
            return IconButton(
              icon: Icon(
                Icons.star,
                size: 32,
                color: index < _selectedRating
                    ? Colors.yellow[700]
                    : Colors.grey[400],
              ),
              onPressed: () => setState(() => _selectedRating = index + 1),
            );
          }),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _feedbackController,
          decoration: InputDecoration(
            hintText: 'Adicione seu feedback',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            prefixIcon: const Icon(Icons.comment),
          ),
          maxLines: 3,
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
              ),
              onPressed: () {
                // Aprovar e salvar avaliação
              },
              child: const Text('Aprovar'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              onPressed: () {
                // Reprovar
              },
              child: const Text('Reprovar'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildExecutionSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Executar Tarefa',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _timeController,
          decoration: InputDecoration(
            hintText: 'Tempo gasto (minutos)',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            prefixIcon: const Icon(Icons.timer),
          ),
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 16),
        if (widget.task.status != TaskStatus.pending)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Anexar Evidências'),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: _pickImages,
                icon: const Icon(Icons.image),
                label: const Text('Selecionar Fotos'),
              ),
              if (_selectedImages != null && _selectedImages!.isNotEmpty)
                Text(
                  '${_selectedImages!.length} foto(s) selecionada(s)',
                  style: TextStyle(color: Colors.grey[600]),
                ),
            ],
          ),
        const SizedBox(height: 16),
        if (widget.task.status == TaskStatus.inProgress)
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: () {
              // Finalizar tarefa
            },
            child: const Text('Finalizar Tarefa'),
          ),
        if (widget.task.status == TaskStatus.pending)
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: () {
              // Iniciar tarefa
            },
            child: const Text('Iniciar Tarefa'),
          ),
      ],
    );
  }

  Widget _buildRatingResult() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.green),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Avaliação Final',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Row(
            children: List.generate(5, (index) {
              return Icon(
                Icons.star,
                color: index < (widget.task.rating ?? 0)
                    ? Colors.yellow[700]
                    : Colors.grey[400],
              );
            }),
          ),
          if (widget.task.feedbackFromManager != null) ...[
            const SizedBox(height: 8),
            Text(
              'Feedback: ${widget.task.feedbackFromManager}',
              style: TextStyle(color: Colors.grey[700]),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCommentsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Comentários',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        if (widget.task.comments.isEmpty)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text('Nenhum comentário ainda'),
          )
        else
          ...widget.task.comments
              .map((comment) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(comment),
                  ))
              .toList(),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _commentController,
                decoration: InputDecoration(
                  hintText: 'Adicionar comentário...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.send),
              onPressed: () {
                if (_commentController.text.isNotEmpty) {
                  // Adicionar comentário
                  _commentController.clear();
                }
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildImagePreview() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Anexos',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          itemCount: _selectedImages!.length,
          itemBuilder: (context, index) {
            return Image.file(
              width: 100,
              height: 100,
              fit: BoxFit.cover,
            );
          },
        ),
      ],
    );
  }

  String _getStatusLabel(TaskStatus status) {
    switch (status) {
      case TaskStatus.pending:
        return 'Pendente';
      case TaskStatus.inProgress:
        return 'Em Execução';
      case TaskStatus.completed:
        return 'Finalizada';
      case TaskStatus.rejected:
        return 'Reprovada';
    }
  }

  Color _getStatusColor(TaskStatus status) {
    switch (status) {
      case TaskStatus.pending:
        return Colors.orange;
      case TaskStatus.inProgress:
        return Colors.blue;
      case TaskStatus.completed:
        return Colors.green;
      case TaskStatus.rejected:
        return Colors.red;
    }
  }

  String _getPriorityLabel(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.low:
        return 'Baixa';
      case TaskPriority.medium:
        return 'Média';
      case TaskPriority.high:
        return 'Alta';
      case TaskPriority.urgent:
        return 'Urgente';
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}
