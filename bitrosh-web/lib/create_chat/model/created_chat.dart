import 'package:bitrosh/main/model/chat_preview.dart';
import 'package:equatable/equatable.dart';

class CreateChatStatus extends Equatable {
  const CreateChatStatus();

  @override
  List<Object> get props => [];
}

class CreateChatOk extends CreateChatStatus {
  final CreatedChat chat;

  const CreateChatOk(this.chat);

  @override
  List<Object> get props => [chat];
}

class CreateChatCancel extends CreateChatStatus {}

class CreateChatError extends CreateChatStatus {
  final String errorMessage;

  const CreateChatError(this.errorMessage);

  @override
  List<Object> get props => [errorMessage];
}

class CreatedChat {
  String? title;
  ChatType type;
  List<int>? participantsId;

  CreatedChat(this.type);
}
