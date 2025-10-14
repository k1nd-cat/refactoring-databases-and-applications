
import 'dart:typed_data';

import '../../model/participant.dart';

class Message {
  int id;
  int chatId;
  Participant sender;
  String? textContent;
  String? fileName;
  DateTime createdAt;
  DateTime updatedAt;
  bool isRead;

  Message({
    required this.id,
    required this.chatId,
    required this.sender,
    required this.textContent,
    required this.fileName,
    required this.createdAt,
    required this.updatedAt,
    required this.isRead,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'chatId': chatId,
      'sender': sender.toJson(),
      'textContent': textContent,
      'fileName': fileName,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isRead': isRead,
    };
  }

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'] as int,
      chatId: json['chatId'] as int,
      sender: Participant.fromJson(json['sender']),
      textContent:
          json['textContent'] != null ? json['textContent'] as String : null,
      fileName: json['fileName'] != null ? json['fileName'] as String : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      isRead: json['isRead'] as bool,
    );
  }
}

class MessageToSend {
  final int chatId;
  final String? textContent;
  final Uint8List? file;
  final String? fileName;

  const MessageToSend({
    required this.chatId,
    required this.textContent,
    required this.file,
    required this.fileName,
  });
}
