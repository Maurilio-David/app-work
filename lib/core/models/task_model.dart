import 'package:equatable/equatable.dart';

enum TaskStatus { pending, inProgress, completed, rejected }

enum TaskPriority { low, medium, high, urgent }

class TaskModel extends Equatable {
  final String id;
  final String title;
  final String description;
  final String assignedEmployeeId;
  final String createdByManagerId;
  final String companyId;
  final TaskStatus status;
  final TaskPriority priority;
  final DateTime dueDate;
  final DateTime createdAt;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final int? rating; // 0-5
  final String? feedbackFromManager;
  final List<String> attachmentUrls;
  final List<String> comments;
  final int? timeSpentMinutes;
  final bool isSynced;
  final String dayOfWeek; // Monday, Tuesday, etc

  const TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.assignedEmployeeId,
    required this.createdByManagerId,
    required this.companyId,
    required this.status,
    required this.priority,
    required this.dueDate,
    required this.createdAt,
    this.startedAt,
    this.completedAt,
    this.rating,
    this.feedbackFromManager,
    required this.attachmentUrls,
    required this.comments,
    this.timeSpentMinutes,
    required this.isSynced,
    required this.dayOfWeek,
  });

  TaskModel copyWith({
    String? id,
    String? title,
    String? description,
    String? assignedEmployeeId,
    String? createdByManagerId,
    String? companyId,
    TaskStatus? status,
    TaskPriority? priority,
    DateTime? dueDate,
    DateTime? createdAt,
    DateTime? startedAt,
    DateTime? completedAt,
    int? rating,
    String? feedbackFromManager,
    List<String>? attachmentUrls,
    List<String>? comments,
    int? timeSpentMinutes,
    bool? isSynced,
    String? dayOfWeek,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      assignedEmployeeId: assignedEmployeeId ?? this.assignedEmployeeId,
      createdByManagerId: createdByManagerId ?? this.createdByManagerId,
      companyId: companyId ?? this.companyId,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      dueDate: dueDate ?? this.dueDate,
      createdAt: createdAt ?? this.createdAt,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      rating: rating ?? this.rating,
      feedbackFromManager:
          feedbackFromManager ?? this.feedbackFromManager,
      attachmentUrls: attachmentUrls ?? this.attachmentUrls,
      comments: comments ?? this.comments,
      timeSpentMinutes: timeSpentMinutes ?? this.timeSpentMinutes,
      isSynced: isSynced ?? this.isSynced,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'assignedEmployeeId': assignedEmployeeId,
      'createdByManagerId': createdByManagerId,
      'companyId': companyId,
      'status': status.toString().split('.').last,
      'priority': priority.toString().split('.').last,
      'dueDate': dueDate.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'startedAt': startedAt?.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'rating': rating,
      'feedbackFromManager': feedbackFromManager,
      'attachmentUrls': attachmentUrls,
      'comments': comments,
      'timeSpentMinutes': timeSpentMinutes,
      'isSynced': isSynced,
      'dayOfWeek': dayOfWeek,
    };
  }

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      assignedEmployeeId: json['assignedEmployeeId'] as String,
      createdByManagerId: json['createdByManagerId'] as String,
      companyId: json['companyId'] as String,
      status: _parseTaskStatus(json['status'] as String),
      priority: _parseTaskPriority(json['priority'] as String),
      dueDate: DateTime.parse(json['dueDate'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      startedAt: json['startedAt'] != null
          ? DateTime.parse(json['startedAt'] as String)
          : null,
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
      rating: json['rating'] as int?,
      feedbackFromManager: json['feedbackFromManager'] as String?,
      attachmentUrls:
          List<String>.from(json['attachmentUrls'] as List? ?? []),
      comments: List<String>.from(json['comments'] as List? ?? []),
      timeSpentMinutes: json['timeSpentMinutes'] as int?,
      isSynced: json['isSynced'] as bool? ?? false,
      dayOfWeek: json['dayOfWeek'] as String,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        assignedEmployeeId,
        createdByManagerId,
        companyId,
        status,
        priority,
        dueDate,
        createdAt,
        startedAt,
        completedAt,
        rating,
        feedbackFromManager,
        attachmentUrls,
        comments,
        timeSpentMinutes,
        isSynced,
        dayOfWeek,
      ];
}

TaskStatus _parseTaskStatus(String value) {
  switch (value) {
    case 'pending':
      return TaskStatus.pending;
    case 'inProgress':
      return TaskStatus.inProgress;
    case 'completed':
      return TaskStatus.completed;
    case 'rejected':
      return TaskStatus.rejected;
    default:
      return TaskStatus.pending;
  }
}

TaskPriority _parseTaskPriority(String value) {
  switch (value) {
    case 'low':
      return TaskPriority.low;
    case 'medium':
      return TaskPriority.medium;
    case 'high':
      return TaskPriority.high;
    case 'urgent':
      return TaskPriority.urgent;
    default:
      return TaskPriority.medium;
  }
}
