// Модель рабочего пространства
// class Workspace {
//   final String name;
//   final String title;
//
//   Workspace({required this.name, required this.title});
//
//   factory Workspace.fromJson(Map<String, dynamic> json) {
//     return Workspace(
//       name: json['name'],
//       title: json['title'],
//     );
//   }
// }

// Модель колонки
import 'package:bitrosh/model/participant.dart';
import 'package:bitrosh/utils/localstorage_manager.dart';

import '../model/user_info.dart';

class BoardColumn {
  final int id;
  final Workspace workspace;
  final String title;
  final int level;
  final String color;
  final int cardCount;

  BoardColumn({
    required this.id,
    required this.workspace,
    required this.title,
    required this.level,
    required this.color,
    required this.cardCount,
  });

  factory BoardColumn.fromJson(Map<String, dynamic> json) {
    return BoardColumn(
      id: json['id'],
      workspace: Workspace.fromJson(json['workspace']),
      title: json['title'],
      level: json['level'],
      color: json['color'],
      cardCount: json['cardCount'],
    );
  }

  Map<String, dynamic> toUpdateJson() => {
    'workspaceName': workspace.name,
    'title': title,
    'level': level,
    'color': color,
  };
}

// Модель пользователя
class User {
  final int id;
  final String username;
  final String role;

  User({required this.id, required this.username, required this.role});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      username: json['username'],
      role: json['role'],
    );
  }
}

// Модель карточки
class BoardCard {
  final int id;
  final BoardColumn boardColumn;
  final Participant createdBy;
  final Participant? executor;
  final String title;
  final String content;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime deadline;

  BoardCard({
    required this.id,
    required this.boardColumn,
    required this.createdBy,
    required this.executor,
    required this.title,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
    required this.deadline,
  });

  factory BoardCard.fromJson(Map<String, dynamic> json) {
    return BoardCard(
      id: json['id'],
      boardColumn: BoardColumn.fromJson(json['boardColumn']),
      createdBy: Participant.fromJson(json['createdBy']),
      executor: json['executor'] != null ? Participant.fromJson(json['executor']) : null,
      title: json['title'],
      content: json['content'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      deadline: DateTime.parse(json['deadline']),
    );
  }

  Map<String, dynamic> toUpdateJson() => {
    'boardColumnId': boardColumn.id,
    'executorId': executor?.id,
    'title': title,
    'content': content,
    'deadline': deadline.toIso8601String(),
  };
}

extension BoardCardExtensions on BoardCard {
  BoardCard copyWith({
    int? id,
    BoardColumn? boardColumn,
    Participant? createdBy,
    Participant? executor,
    String? title,
    String? content,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deadline,
  }) {
    return BoardCard(
      id: id ?? this.id,
      boardColumn: boardColumn ?? this.boardColumn,
      createdBy: createdBy ?? this.createdBy,
      executor: executor ?? this.executor,
      title: title ?? this.title,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deadline: deadline ?? this.deadline,
    );
  }
}

class Comment {
  final int id;
  final Participant user;
  final BoardCard card;
  final String content;
  final int? replyToCommentId;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Comment({
    required this.id,
    required this.user,
    required this.card,
    required this.content,
    required this.replyToCommentId,
    required this.createdAt,
    this.updatedAt,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'] as int,
      user: Participant.fromJson(json['user']),
      card: BoardCard.fromJson(json['card']),
      content: json['content'] as String,
      replyToCommentId: json['replyToCommentId'] as int?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }
}
