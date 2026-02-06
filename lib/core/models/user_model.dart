import 'package:equatable/equatable.dart';

enum UserRole { manager, employee }

class UserModel extends Equatable {
  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String? companyId;
  final DateTime createdAt;
  final DateTime? lastSyncAt;
  final bool isOnline;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.companyId,
    required this.createdAt,
    this.lastSyncAt,
    required this.isOnline,
  });

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    UserRole? role,
    String? companyId,
    DateTime? createdAt,
    DateTime? lastSyncAt,
    bool? isOnline,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      companyId: companyId ?? this.companyId,
      createdAt: createdAt ?? this.createdAt,
      lastSyncAt: lastSyncAt ?? this.lastSyncAt,
      isOnline: isOnline ?? this.isOnline,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role.toString().split('.').last,
      'companyId': companyId,
      'createdAt': createdAt.toIso8601String(),
      'lastSyncAt': lastSyncAt?.toIso8601String(),
      'isOnline': isOnline,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      role: (json['role'] as String).contains('manager')
          ? UserRole.manager
          : UserRole.employee,
      companyId: json['companyId'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      lastSyncAt: json['lastSyncAt'] != null
          ? DateTime.parse(json['lastSyncAt'] as String)
          : null,
      isOnline: json['isOnline'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        role,
        companyId,
        createdAt,
        lastSyncAt,
        isOnline,
      ];
}
