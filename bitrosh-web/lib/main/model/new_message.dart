import 'package:bitrosh/chat/model/message.dart';

class NewMessage {
  final Message message;
  final NewMessageStatus status;

  const NewMessage(this.message, this.status);
}

enum NewMessageStatus {
  created,
  updated,
  deleted,
}
