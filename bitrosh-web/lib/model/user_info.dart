import 'roles.dart';

// TODO: Решить проблему перезагрузки страницы: закинуть пользователя в localstorage и не использовать синглтон,
// т.к. при обновлении страницы происходит ошибка
@Deprecated('Использовать User2, который в дальнейшем переименовать на User')
class User {
  static User? _user;

  late int id;
  late String username;
  late Role role;
  late Workspace? currentWorkspace;

  factory User() {
    _user ??= User._();
    return _user!;
  }

  User._() {
    _user = this;
  }

  void fromUserInfo(UserInfo info) {
    _user!.id = info.userId;
    _user!.username = info.username;
    _user!.role = info.role;
    _user!.currentWorkspace = info.currentWorkspace;
  }

  @override
  String toString() {
    return '''
id: $id
username: $username
role: ${role.name}
  workspace:
${currentWorkspace.toString()}
''';
  }
}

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

class User2 {
  int id;
  String username;
  Role role;
  Workspace? currentWorkspace;

  User2({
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

  factory User2.fromJson(Map<String, dynamic> json) {
    return User2(
      id: json['id'] as int,
      username: json['username'] as String,
      role: RoleExtension.fromJson(json['role']),
      currentWorkspace: json['currentWorkspace'] != null
          ? Workspace.fromJson(json['currentWorkspace'])
          : null,
    );
  }

  factory User2.fromUserInfo(UserInfo info) => User2(
        id: info.userId,
        username: info.username,
        role: info.role,
        currentWorkspace: info.currentWorkspace,
      );
}
