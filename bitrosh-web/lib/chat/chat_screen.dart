import 'package:bitrosh/chat/bloc/chat_event.dart';
import 'package:bitrosh/chat/bloc/chat_state.dart';
import 'package:bitrosh/chat/widgets/chat_app_bar.dart';
import 'package:bitrosh/chat/widgets/chat_menu_dialog.dart';
import 'package:bitrosh/chat/widgets/message_input.dart';
import 'package:bitrosh/chat/widgets/message_view.dart';
import 'package:bitrosh/main/model/chat_preview.dart';
import 'package:bitrosh/model/participant.dart';
import 'package:bitrosh/model/roles.dart';
import 'package:bitrosh/utils/localstorage_manager.dart';
import 'package:bitrosh/widgets/styled_loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../model/user_info.dart';
import 'bloc/chat_bloc.dart';
import 'model/message.dart';

class ChatScreen extends StatefulWidget {
  final VoidCallback onLeaveChat;

  const ChatScreen({
    required this.onLeaveChat,
    super.key,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late String _title;
  late int? _participantsCount;
  late final Participant _me;
  late final ChatType _chatType;
  Message? _messageToEdit;

  @override
  void initState() {
    super.initState();
    final chatPreview = context.read<ChatBloc>().chatPreview;
    _title = chatPreview.title;
    _chatType = chatPreview.type;
    _participantsCount = chatPreview.type != ChatType.PRIVATE
        ? chatPreview.participants.length
        : null;
    context.read<ChatBloc>().add(LoadDataEvent());
    final user = getUser();
    _me = chatPreview.participants.firstWhere((p) => p.id == user.id);
  }

  Future<void> _openMenuDialog(
      BuildContext currentContext, List<Participant> participants) async {
    await showDialog(
      context: currentContext,
      builder: (BuildContext context) => ChatMenuDialog(
        title: _title,
        myRole: _me.chatRole ?? Permissions.ADMIN,
        myId: _me.id,
        chatType: _chatType,
        participants: participants,
        onChangeTitle: (String title) {
          currentContext.read<ChatBloc>().add(RenameChatEvent(title));
        },
        onAddParticipant: (String username) {
          currentContext.read<ChatBloc>().add(AddUserEvent(username));
        },
        onDeleteParticipant: (int id) {
          currentContext.read<ChatBloc>().add(DeleteUserEvent(id));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color.fromRGBO(79, 79, 81, 1),
      child: BlocListener<ChatBloc, ChatState>(
        listener: (context, state) {},
        child: BlocBuilder<ChatBloc, ChatState>(
          builder: (context, state) {
            return Column(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (state is ShowMessages)
                  ChatAppBar(
                    title: state.chatPreview.title,
                    participantsCount:
                        state.chatPreview.type != ChatType.PRIVATE
                            ? state.participants.length
                            : null,
                    isMenu: _me.chatRole != Permissions.USER_RO &&
                        _chatType != ChatType.PRIVATE,
                    onPressedBack: widget.onLeaveChat,
                    onOpenMenu: () =>
                        _openMenuDialog(context, state.participants),
                  ),
                if (state is ChatLoading)
                  const Expanded(
                    child: StyledLoading(),
                  ),
                const SizedBox(height: 10),
                if (state is ShowMessages)
                  Expanded(
                    child: ListView.builder(
                      key: const ValueKey('chat_messages'),
                      reverse: true,
                      itemCount: state.messages.length,
                      itemBuilder: (context, index) {
                        final message = state.messages[index];
                        return MessageView(
                          key: ObjectKey(message),
                          isPrivate: _participantsCount == null,
                          message: message,
                          onDownloadFile: (int messageId, String fileName) =>
                              context
                                  .read<ChatBloc>()
                                  .add(DownloadFileEvent(messageId, fileName)),
                          onEdit: (Message message) => setState(() {
                            _messageToEdit = message;
                          }),
                          onRemove: (Message message) => context
                              .read<ChatBloc>()
                              .add(RemoveMessageEvent(message)),
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 10),
                if (_me.chatRole != Permissions.USER_RO)
                  MessageInput(
                    message: _messageToEdit,
                    onSendMessage: (textContent, file, fileName) {
                      context
                          .read<ChatBloc>()
                          .add(SendMessageEvent(textContent, file, fileName));
                    },
                    onEditMessage: (Message message) {
                      context.read<ChatBloc>().add(EditMessageEvent(message));
                      setState(() {
                        _messageToEdit = null;
                      });
                    },
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
