import 'dart:convert';
import 'package:bitrosh/utils/constants.dart';
import 'package:http/http.dart' as http;

import '../utils/localstorage_manager.dart';
import 'model.dart';

class ApiService {
  static const String _baseUrl = url;
  static final _client = http.Client();

  static Future<Map<String, String>> _getHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // BoardColumn endpoints
  static Future<BoardColumn> getColumn(int id) async {
    final response = await _client.get(
      Uri.parse('$_baseUrl/board/column?id=$id'),
      headers: await _getHeaders(),
    );
    return _handleResponse(response, BoardColumn.fromJson);
  }

  static Future<BoardColumn> updateColumn(int id, BoardColumn column) async {
    final response = await _client.put(
      Uri.parse('$_baseUrl/board/column?id=$id'),
      headers: await _getHeaders(),
      body: json.encode(column.toUpdateJson()),
    );
    return _handleResponse(response, BoardColumn.fromJson);
  }

  static Future<BoardColumn> createColumn(Map<String, dynamic> body) async {
    final response = await _client.post(
      Uri.parse('$_baseUrl/board/column'),
      headers: await _getHeaders(),
      body: json.encode(body),
    );
    return _handleResponse(response, BoardColumn.fromJson);
  }

  static Future<void> deleteColumn(int id) async {
    final response = await _client.delete(
      Uri.parse('$_baseUrl/board/column?id=$id'),
      headers: await _getHeaders(),
    );
    _handleVoidResponse(response);
  }

  // BoardCard endpoints
  static Future<BoardCard> getCard(int id) async {
    final response = await _client.get(
      Uri.parse('$_baseUrl/board/card?id=$id'),
      headers: await _getHeaders(),
    );
    return _handleResponse(response, BoardCard.fromJson);
  }

  static Future<BoardCard> updateCard(int id, Map<String, dynamic> body) async {
    final response = await _client.put(
      Uri.parse('$_baseUrl/board/card?id=$id'),
      headers: await _getHeaders(),
      body: json.encode(body),
    );
    return _handleResponse(response, BoardCard.fromJson);
  }

  static Future<BoardCard> createCard(Map<String, dynamic> body) async {
    final response = await _client.post(
      Uri.parse('$_baseUrl/board/card'),
      headers: await _getHeaders(),
      body: json.encode(body),
    );
    return _handleResponse(response, BoardCard.fromJson);
  }

  static Future<void> deleteCard(int id) async {
    final response = await _client.delete(
      Uri.parse('$_baseUrl/board/card?id=$id'),
      headers: await _getHeaders(),
    );
    _handleVoidResponse(response);
  }

  // Lists endpoints
  static Future<List<BoardColumn>> getColumnsByWorkspace(
      String workspaceName) async {
    final response = await _client.get(
      Uri.parse('$_baseUrl/board/columns?workspace_name=$workspaceName'),
      headers: await _getHeaders(),
    );
    return _handleListResponse(response, BoardColumn.fromJson);
  }

  static Future<List<BoardCard>> getCardsByWorkspace(
      String workspaceName) async {
    final response = await _client.get(
      Uri.parse(
          '$_baseUrl/board/cards/workspace?workspace_name=$workspaceName'),
      headers: await _getHeaders(),
    );
    return _handleListResponse(response, BoardCard.fromJson);
  }

  static Future<List<BoardCard>> getCardsByColumn(int boardColumnId) async {
    final response = await _client.get(
      Uri.parse('$_baseUrl/board/cards/column?board_column_id=$boardColumnId'),
      headers: await _getHeaders(),
    );
    return _handleListResponse(response, BoardCard.fromJson);
  }

  static Future<Comment> getCommentById(int commentId) async {
    final response = await _client.get(
      Uri.parse('$_baseUrl/card-comments?card_comment_id=$commentId'),
      headers: await _getHeaders(),
    );
    return _handleResponse(response, Comment.fromJson);
  }

  static Future<Comment> updateCardComments(Comment comment) async {
    final response = await _client.put(
      Uri.parse('$_baseUrl/card-comments?card_comment_id=${comment.id}'),
      headers: await _getHeaders(),
      body: jsonEncode({
        'cardId': comment.card.id,
        'content': comment.content,
        'replyToCommentId': comment.replyToCommentId,
      }),
    );

    return _handleResponse(response, Comment.fromJson);
  }

  static Future<Comment> createCommentToCard(
      int cardId, String content, int? replyToCommentId) async {
    final response = await _client.post(
      Uri.parse('$_baseUrl/card-comments'),
      headers: await _getHeaders(),
      body: jsonEncode({
        'cardId': cardId,
        'content': content,
        'replyToCommentId': replyToCommentId,
      }),
    );

    return _handleResponse(response, Comment.fromJson);
  }

  static Future<void> deleteCommentToCard(int commentId) async {
    final response = await _client.delete(
      Uri.parse('$_baseUrl/card-comments?card_comment_id=$commentId'),
      headers: await _getHeaders(),
    );
    _handleVoidResponse(response);
  }

  static Future<List<Comment>> getCommentsListForCard(int cardId) async {
    final response = await _client.get(
      Uri.parse('$_baseUrl/card-comments/list?card_id=$cardId'),
      headers: await _getHeaders(),
    );
    return _handleListResponse(response, Comment.fromJson);
  }

  // Helpers
  static T _handleResponse<T>(
      http.Response response, T Function(Map<String, dynamic>) fromJson) {
    if (response.statusCode == 200) {
      return fromJson(json.decode(utf8.decode(response.bodyBytes)));
    } else {
      throw HttpException(
        'Request failed with status: ${response.statusCode}. ${utf8.decode(response.bodyBytes)}',
        statusCode: response.statusCode,
      );
    }
  }

  static List<T> _handleListResponse<T>(
    http.Response response,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (response.statusCode == 200) {
      final decodedBody = utf8.decode(response.bodyBytes);
      return (json.decode(decodedBody) as List)
          .map((item) => fromJson(item))
          .toList();
    } else {
      throw HttpException(
        'Request failed with status: ${response.statusCode}. ${response.body}',
        statusCode: response.statusCode,
      );
    }
  }

  static void _handleVoidResponse(http.Response response) {
    if (response.statusCode != 200) {
      throw HttpException(
        'Request failed with status: ${response.statusCode}. ${response.body}',
        statusCode: response.statusCode,
      );
    }
  }
}

class HttpException implements Exception {
  final String message;
  final int statusCode;

  HttpException(this.message, {required this.statusCode});

  @override
  String toString() => 'HTTP $statusCode: $message';
}

// Пример использования с текущим пользователем
Future<void> exampleUsage() async {
  try {
    final currentUser = getUser();
    final workspaceName = currentUser.currentWorkspace?.name ?? 'default';

    // Создание колонки
    final newColumn = await ApiService.createColumn({
      'workspaceName': workspaceName,
      'title': 'Новая колонка',
      'level': 0,
      'color': '#FF0000',
    });

    // Создание карточки
    final newCard = await ApiService.createCard({
      'boardColumnId': newColumn.id,
      'executorId': currentUser.id,
      'title': 'Моя задача',
      'content': 'Описание задачи',
      'deadline': DateTime.now().add(Duration(days: 7)).toIso8601String(),
    });

    // Получение списка колонок
    final columns = await ApiService.getColumnsByWorkspace(workspaceName);

    // Перемещение карточки
    await ApiService.updateCard(newCard.id, {
      'boardColumnId': columns.last.id,
      'executorId': newCard.executor?.id,
      'title': newCard.title,
      'content': newCard.content,
      'deadline': newCard.deadline.toIso8601String(),
    });
  } catch (e) {
    print('Ошибка: $e');
  }
}
