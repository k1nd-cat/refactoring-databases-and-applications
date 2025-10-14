import 'package:bitrosh/model/roles.dart';

class Participant {
  int id;
  String username;
  Role? role;
  Permissions? workspaceRole;
  Permissions? chatRole;

  Participant({
    required this.id,
    required this.username,
    required this.role,
    this.workspaceRole,
    this.chatRole,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'role': role?.toJson(),
      'workspaceRole': workspaceRole?.toJson(),
      'chatRole': chatRole?.toJson(),
    };
  }

  factory Participant.fromJson(Map<String, dynamic> map) {
    return Participant(
      id: map['id'] as int,
      username: map['username'] as String,
      role: map['role'] != null ? RoleExtension.fromJson(map['role']) : null,
      workspaceRole: map['workspaceRole'] != null
          ? PermissionsExtension.fromJson(map['workspaceRole'])
          : null,
      chatRole: map['chatRole'] != null
          ? PermissionsExtension.fromJson(map['chatRole'])
          : null,
    );
  }
}
