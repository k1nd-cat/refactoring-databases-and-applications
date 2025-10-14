import 'package:bitrosh/main/model/chat_preview.dart';
import 'package:bitrosh/model/participant.dart';

class ChatWithUser {
  final Participant participant;
  final ChatPreview chatPreview;

  const ChatWithUser({
    required this.chatPreview,
    required this.participant,
  });

  Map<String, dynamic> toJson() {
    return {
      'participant': participant,
      'chatPreview': chatPreview,
    };
  }

  factory ChatWithUser.fromJson(Map<String, dynamic> json) {
    return ChatWithUser(
      participant: Participant.fromJson(json['user']),
      chatPreview: ChatPreview.fromJson(json['chat']),
    );
  }
}
