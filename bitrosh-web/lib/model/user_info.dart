import 'roles.dart';

class Workspace {
  String name;
  String title;
  DateTime? createdAt;
  Permissions? role;

  Workspace.create({
    required this.name,
    required this.title,
    this.createdAt,
    required this.role,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'title': title,
      'createdAt': createdAt?.toIso8601String(),
      'role': role?.toJson(),
    };
  }

  factory Workspace.fromJson(Map<String, dynamic> json) {
    final workspace = Workspace.create(
      name: json['name'] as String,
      title: json['title'] as String,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      role: json['role'] != null ? json['role'] as Permissions : null,
    );

    return workspace;
  }

  @override
  String toString() {
    return '''
    name: $name
    title: $title
    createdAt: $createdAt
    role: ${role?.name}
    ''';
  }
}

class UserInfo {
  int userId;
  String username;
  Role role;
  Workspace? currentWorkspace;

  UserInfo({
    required this.userId,
    required this.username,
    required this.role,
    this.currentWorkspace,
  });

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'username': username,
      'role': role.toJson(),
      'currentWorkspace': currentWorkspace?.toJson(),
    };
  }

  factory UserInfo.fromJson(Map<String, dynamic> json) {
    return UserInfo(
      userId: json['userId'] as int,
      username: json['username'] as String,
      role: RoleExtension.fromJson(json['role']),
      currentWorkspace: json['currentWorkspace'] != null
          ? Workspace.fromJson(json['currentWorkspace'])
          : null,
    );
  }
}

class User {
  int id;
  String username;
  Role role;
  Workspace? currentWorkspace;

  User({
    required this.id,
    required this.username,
    required this.role,
    required this.currentWorkspace,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'role': role.toJson(),
      'currentWorkspace': currentWorkspace?.toJson(),
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      username: json['username'] as String,
      role: RoleExtension.fromJson(json['role']),
      currentWorkspace: json['currentWorkspace'] != null
          ? Workspace.fromJson(json['currentWorkspace'])
          : null,
    );
  }

  factory User.fromUserInfo(UserInfo info) => User(
        id: info.userId,
        username: info.username,
        role: info.role,
        currentWorkspace: info.currentWorkspace,
      );
}
