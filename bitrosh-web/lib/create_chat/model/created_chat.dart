import 'package:bitrosh/main/model/chat_preview.dart';

class CreateChatStatus {
  const CreateChatStatus();
}

class CreateChatOk extends CreateChatStatus {
  final CreatedChat chat;

  const CreateChatOk(this.chat);
}

class CreateChatCancel extends CreateChatStatus {}

class CreateChatError extends CreateChatStatus {
  final String errorMessage;

  const CreateChatError(this.errorMessage);
}

class CreatedChat {
  String? title;
  ChatType type;
  List<int>? participantsId;

  CreatedChat(this.type);
}
