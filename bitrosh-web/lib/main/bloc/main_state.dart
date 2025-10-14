import 'package:bitrosh/chat/bloc/chat_bloc.dart';
import 'package:bitrosh/main/model/chat_preview.dart';
import 'package:equatable/equatable.dart';

import '../../model/user_info.dart';
import '../../repository/participants_repository.dart';
import '../model/new_message.dart';

abstract class MainState extends Equatable {
  const MainState();

  @override
  List<Object> get props => [];
}

class MainInitial extends MainState {}

class MainLoading extends MainState {}

class MainError extends MainState {
  final String message;

  const MainError(this.message);

  @override
  List<Object> get props => [message];
}

class MainAuthError extends MainState {}

class MainChatPreviews extends MainState {
  final List<ChatPreview> chatPreviews;
  final ChatPreview? openChatPreview;
  final ChatBloc? chatBloc;
  final User2 user;

  const MainChatPreviews(
      this.chatPreviews, this.openChatPreview, this.chatBloc, this.user);

  @override
  List<Object> get props => [
        chatPreviews,
        if (openChatPreview != null) openChatPreview!,
        if (chatBloc != null) chatBloc!,
        user,
      ];
}

class SendNewMessage2Chat extends MainState {
  final NewMessage newMessage;

  const SendNewMessage2Chat(this.newMessage);

  @override
  List<Object> get props => [newMessage];
}
