import 'dart:convert';

import 'package:bitrosh/exceptions/auth_exceptions.dart';
import 'package:bitrosh/model/pagination_info.dart';
import 'package:bitrosh/model/participant.dart';
import 'package:bitrosh/utils/localstorage_manager.dart';
import 'package:http/http.dart' as http;

import '../model/user_info.dart';
import '../utils/constants.dart';

class UserInfoRepository {
  Future<UserInfo> getUserInfo() async {
    final token = await getToken();
    final response = await http.get(
      Uri.parse('$url/user/info/me'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      return UserInfo.fromJson(data);
    } else if (response.statusCode == 401) {
      throw Exception('Ошибка авторизации. Пожалуйста, войдите снова.');
    } else {
      try {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final message = data['message'] as String? ?? 'Ошибка при получении информации о пользователе';
        throw Exception(message);
      } catch (e) {
        if (e is Exception && !e.toString().contains('Ошибка')) {
          throw Exception('Ошибка при получении информации о пользователе (${response.statusCode})');
        }
        rethrow;
      }
    }
  }

  Future<(PaginationInfo, List<Workspace>)> getUserWorkspaces({
    int page = 0,
    int size = 10000,
  }) async {
    final token = await getToken();
    final response = await http.get(
      Uri.parse('$url/workspace/get-all?page=$page&size=$size'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      final paginationInfo = PaginationInfo(data['totalElements'], data['totalPages']);
      final jsonWorkspaces = data['content'] as List;
      final workspaces = jsonWorkspaces.map((json) => Workspace.fromJson(json)).toList();
      return (paginationInfo, workspaces);
    } else if (response.statusCode == 401) {
      throw Exception('Ошибка авторизации. Пожалуйста, войдите снова.');
    } else {
      try {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final message = data['message'] as String? ?? 'Ошибка при получении списка рабочих пространств';
        throw Exception(message);
      } catch (e) {
        if (e is Exception && !e.toString().contains('Ошибка')) {
          throw Exception('Ошибка при получении списка рабочих пространств (${response.statusCode})');
        }
        rethrow;
      }
    }
  }

  Future<void> setWorkspace(String workspaceName) async {
    final token = await getToken();
    final response = await http.post(
      Uri.parse('$url/workspace/set-current?workspace_name=$workspaceName'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return;
    } else if (response.statusCode == 400) {
      try {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final message = data['message'] as String? ?? 'Ошибка выбора рабочего пространства';
        throw Exception(message);
      } catch (e) {
        if (e is Exception && e.toString().contains('Ошибка')) rethrow;
        throw Exception('Ошибка выбора рабочего пространства');
      }
    } else if (response.statusCode == 401) {
      throw Exception('Ошибка авторизации');
    } else if (response.statusCode == 404) {
      try {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final message = data['message'] as String? ?? 'Рабочее пространство не найдено';
        throw Exception(message);
      } catch (e) {
        if (e is Exception && e.toString().contains('не найдено')) rethrow;
        throw Exception('Рабочее пространство не найдено');
      }
    } else {
      try {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final message = data['message'] as String? ?? 'Ошибка сервера при выборе рабочего пространства';
        throw Exception(message);
      } catch (e) {
        throw Exception('Ошибка сервера при выборе рабочего пространства (${response.statusCode})');
      }
    }
  }

  Future<Workspace> createWorkspace(String name, String title) async {
    final token = await getToken();
    final response = await http.post(
      Uri.parse('$url/workspace/create'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'name': name,
        'title': title,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      return Workspace.fromJson(data);
    } else if (response.statusCode == 400) {
      try {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final message = data['message'] as String? ?? 'Ошибка создания рабочего пространства';
        throw Exception(message);
      } catch (e) {
        if (e is Exception && !e.toString().contains('Ошибка')) {
          throw Exception('Ошибка создания рабочего пространства');
        }
        rethrow;
      }
    } else if (response.statusCode == 401) {
      throw AuthException('Ошибка авторизации');
    } else {
      try {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final message = data['message'] as String? ?? 'Ошибка создания рабочего пространства';
        throw ServerException(message);
      } catch (e) {
        if (e is ServerException) rethrow;
        throw ServerException('Ошибка создания рабочего пространства (${response.statusCode})');
      }
    }
  }

  Future<(PaginationInfo, List<Participant>)> getWorkspaceUsers(
    String workspaceName, {
    int page = 0,
    int size = 10000,
  }) async {
    final token = await getToken();
    final response = await http.get(
      Uri.parse('$url/user/info/list/$workspaceName?page=$page&size=$size'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      final paginationInfo = PaginationInfo(data['totalElements'], data['totalPages']);
      final jsonUsers = data['content'] as List;
      final users = jsonUsers.map((json) => Participant.fromJson(json)).toList();
      return (paginationInfo, users);
    } else if (response.statusCode == 401) {
      throw AuthException('Ошибка авторизации');
    } else {
      try {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final message = data['message'] as String? ?? 'Ошибка получения списка пользователей';
        throw ServerException(message);
      } catch (e) {
        if (e is ServerException) rethrow;
        throw ServerException('Ошибка получения списка пользователей (${response.statusCode})');
      }
    }
  }

  Future<void> inviteUserToWorkspace(
    String workspaceName,
    String username,
    String role,
  ) async {
    final token = await getToken();
    final response = await http.post(
      Uri.parse('$url/workspace/invite?workspace_name=$workspaceName&username=$username&role=$role'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return;
    } else if (response.statusCode == 400) {
      try {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final message = data['message'] as String? ?? 'Ошибка приглашения пользователя';
        throw Exception(message);
      } catch (e) {
        if (e is Exception && e.toString().contains('Ошибка')) rethrow;
        throw Exception('Ошибка приглашения пользователя');
      }
    } else if (response.statusCode == 401) {
      throw AuthException('Ошибка авторизации');
    } else {
      try {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final message = data['message'] as String? ?? 'Ошибка сервера при приглашении пользователя';
        throw ServerException(message);
      } catch (e) {
        if (e is ServerException) rethrow;
        throw ServerException('Ошибка сервера при приглашении пользователя (${response.statusCode})');
      }
    }
  }

  Future<void> updateWorkspaceUserRole(
    String workspaceName,
    String username,
    String role,
  ) async {
    final token = await getToken();
    final response = await http.patch(
      Uri.parse('$url/workspace/update-user-role?workspace_name=$workspaceName&username=$username&role=$role'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return;
    } else if (response.statusCode == 400) {
      try {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final message = data['message'] as String? ?? 'Ошибка обновления роли пользователя';
        throw Exception(message);
      } catch (e) {
        if (e is Exception && e.toString().contains('Ошибка')) rethrow;
        throw Exception('Ошибка обновления роли пользователя');
      }
    } else if (response.statusCode == 401) {
      throw AuthException('Ошибка авторизации');
    } else {
      try {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final message = data['message'] as String? ?? 'Ошибка сервера при обновлении роли пользователя';
        throw ServerException(message);
      } catch (e) {
        if (e is ServerException) rethrow;
        throw ServerException('Ошибка сервера при обновлении роли пользователя (${response.statusCode})');
      }
    }
  }

  Future<void> removeUserFromWorkspace(
    String workspaceName,
    String username,
  ) async {
    final token = await getToken();
    final response = await http.delete(
      Uri.parse('$url/workspace/remove-user?workspace_name=$workspaceName&username=$username'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return;
    } else if (response.statusCode == 400) {
      try {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final message = data['message'] as String? ?? 'Ошибка удаления пользователя';
        throw Exception(message);
      } catch (e) {
        if (e is Exception && e.toString().contains('Ошибка')) rethrow;
        throw Exception('Ошибка удаления пользователя');
      }
    } else if (response.statusCode == 401) {
      throw AuthException('Ошибка авторизации');
    } else {
      try {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final message = data['message'] as String? ?? 'Ошибка сервера при удалении пользователя';
        throw ServerException(message);
      } catch (e) {
        if (e is ServerException) rethrow;
        throw ServerException('Ошибка сервера при удалении пользователя (${response.statusCode})');
      }
    }
  }
}
