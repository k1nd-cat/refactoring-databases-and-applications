import 'package:bitrosh/chat/model/message.dart';
import 'package:bitrosh/main/model/chat_preview.dart';
import 'package:bitrosh/model/participant.dart';
import 'package:equatable/equatable.dart';

abstract class ChatState extends Equatable {
  const ChatState();

  @override
  List<Object> get props => [];
}

class ChatInitial extends ChatState {}

class ChatLoading extends ChatState {}

class ChatError extends ChatState {
  final String errorMessage;

  const ChatError(this.errorMessage);

  @override
  List<Object> get props => [errorMessage];
}

class ShowMessages extends ChatState {
  final ChatPreview chatPreview;
  final List<Message> messages;
  final List<Participant> participants;

  const ShowMessages(this.chatPreview, this.messages, this.participants);

  @override
  List<Object> get props => [chatPreview, messages, participants];
}
