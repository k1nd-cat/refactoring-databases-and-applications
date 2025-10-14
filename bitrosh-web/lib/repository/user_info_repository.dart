import 'dart:convert';

import 'package:bitrosh/model/pagination_info.dart';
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
    } else {
      //   TODO: Сделать орбработку ошибок
      throw Exception();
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
    } else {
    //   TODO: Сделать обработку ошибок
      throw Exception();
    }
  }

  Future<void> setWorkspace(String workspaceName) async {
    final token = await getToken();
    final response = await http.post(
      Uri.parse('$url/workspace/set-current/workspace_name=$workspaceName'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 200) {
    //   TODO: Сделать обработку ошибок сервера
      throw Exception();
    }
  }
}
