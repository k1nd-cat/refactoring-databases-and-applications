// ignore_for_file: constant_identifier_names
// ignore_for_file: non_constant_identifier_names

enum Permissions {
  ADMIN,
  USER_RW,
  USER_RO,
}

extension PermissionsExtension on Permissions {
  static Permissions fromJson(String json) =>
      Permissions.values.firstWhere((chatType) => chatType.name == json);

  String toJson() => name;

  String string() => switch (this) {
        Permissions.ADMIN => 'Полный доступ',
        Permissions.USER_RO => 'Только для чтения',
        Permissions.USER_RW => 'Чтение и запись',
      };
}

enum Role {
  USER,
  ADMIN,
}

extension RoleExtension on Role {
  static Role fromJson(String json) =>
      Role.values.firstWhere((chatType) => chatType.name == json);

  String toJson() => name;

  String string() => switch (this) {
        Role.ADMIN => 'Администратор',
        Role.USER => 'Пользователь',
      };
}

enum ChatRole {
  ADMIN,
  USER_RW,
  USER_RO,
}

extension ChatRoleExtension on ChatRole {
  static ChatRole fromJson(String json) =>
      ChatRole.values.firstWhere((chatType) => chatType.name == json);

  String toJson() => name;

  String string() => switch (this) {
        ChatRole.ADMIN => 'Полный доступ',
        ChatRole.USER_RO => 'Только для чтения',
        ChatRole.USER_RW => 'Чтение и запись',
      };
}
