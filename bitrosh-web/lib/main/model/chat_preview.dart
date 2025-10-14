// ignore_for_file: constant_identifier_names
// ignore_for_file: non_constant_identifier_names

import 'package:bitrosh/model/participant.dart';
import 'package:bitrosh/utils/localstorage_manager.dart';

import '../../model/user_info.dart';

class ChatPreview implements Comparable<ChatPreview> {
  int id;
  ChatType type;
  String title;
  String createdBy;
  DateTime createdAt;
  String? lastMessageText;
  DateTime? lastMessageTime;
  int? lastMessageSenderId;
  List<Folder> folders;
  List<Participant> participants;

  ChatPreview({
    required this.id,
    required this.type,
    required this.title,
    required this.createdBy,
    required this.createdAt,
    required this.lastMessageText,
    required this.lastMessageTime,
    required this.lastMessageSenderId,
    required this.folders,
    required this.participants,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.toJson(),
      'title': title,
      'createdBy': createdBy,
      'createdAt': createdAt.toIso8601String(),
      'lastMessageText': lastMessageText,
      'lastMessageTime': lastMessageTime?.toIso8601String(),
      'lastMessageSenderId': lastMessageSenderId,
      'folders': folders.map((folder) => folder.toJson()).toList(),
      'participants':
          participants.map((participant) => participant.toJson()).toList(),
    };
  }

  factory ChatPreview.fromJson(Map<String, dynamic> json) {
    final participants = (json['participants'] as List<dynamic>)
        .map((participantJson) =>
            Participant.fromJson(participantJson as Map<String, dynamic>))
        .toList();
    final type = ChatTypeExtension.fromJson(json['type'] as String);
    final user = getUser();
    return ChatPreview(
      id: json['id'] as int,
      type: ChatTypeExtension.fromJson(json['type'] as String),
      title: json['title'] != null
          ? json['title'] as String
          : participants
              .firstWhere((participant) => participant.id != user.id)
              // .firstWhere((participant) => participant.id != User().id)
              .username,
      createdBy: json['createdBy'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      lastMessageText: json['lastMessageText'] != null
          ? json['lastMessageText'] as String
          : null,
      lastMessageTime: json['lastMessageTime'] != null
          ? DateTime.parse(json['lastMessageTime'] as String)
          : null,
      lastMessageSenderId: json['lastMessageSenderId'] != null
          ? json['lastMessageSenderId'] as int
          : null,
      folders: json['folders'] != null ? (json['folders'] as List<dynamic>)
          .map((folderJson) =>
              Folder.fromJson(folderJson as Map<String, dynamic>))
          .toList() : [],
      participants: participants,
    );
  }

  @override
  int compareTo(ChatPreview other) {
    // TODO: Переделать сортировку таким образом, чтобы время отправления сообщения также сравнивалось с датой создания чата
    int lastMessageTimeComparison = (lastMessageTime == null ? 1 : 0) -
        (other.lastMessageTime == null ? 1 : 0);
    if (lastMessageTimeComparison != 0) return lastMessageTimeComparison;

    int createdAtComparison = createdAt.compareTo(other.createdAt);
    if (createdAtComparison != 0) return createdAtComparison;

    return title.compareTo(other.title);
  }

  ChatPreview copyWith({
    required String lastMessageText,
    required DateTime lastMessageTime,
    required int lastMessageSenderId,
  }) =>
      ChatPreview(
        id: id,
        type: type,
        title: title,
        createdBy: createdBy,
        createdAt: createdAt,
        lastMessageSenderId: lastMessageSenderId,
        lastMessageText: lastMessageText,
        lastMessageTime: lastMessageTime,
        folders: folders,
        participants: participants,
      );
}

class Folder {
  int? id;
  String name;

  Folder({
    required this.id,
    required this.name,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }

  factory Folder.fromJson(Map<String, dynamic> json) {
    return Folder(
      id: json['id'] as int,
      name: json['name'] as String,
    );
  }
}

enum ChatType {
  PRIVATE,
  GROUP,
  CHANNEL,
}

extension ChatTypeExtension on ChatType {
  static ChatType fromJson(String json) =>
      ChatType.values.firstWhere((chatType) => chatType.name == json);

  String toJson() => name;

  String string() => switch (this) {
        ChatType.GROUP => 'Групповой',
        ChatType.PRIVATE => 'Личный',
        ChatType.CHANNEL => 'Группа',
      };
}
