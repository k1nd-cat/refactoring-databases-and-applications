import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:bitrosh/chat/providers/chat_provider.dart';
import 'package:bitrosh/chat/widgets/chat_app_bar.dart';
import 'package:bitrosh/chat/widgets/chat_menu_dialog.dart';
import 'package:bitrosh/chat/widgets/message_input.dart';
import 'package:bitrosh/chat/widgets/message_view.dart';
import 'package:bitrosh/main/model/chat_preview.dart';
import 'package:bitrosh/model/participant.dart';
import 'package:bitrosh/model/roles.dart';
import 'package:bitrosh/utils/localstorage_manager.dart';
import 'package:bitrosh/widgets/styled_loading.dart';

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
    final chatProvider = context.read<ChatProvider>();
    final chatPreview = chatProvider.chatPreview;
    _title = chatPreview.title;
    _chatType = chatPreview.type;
    _participantsCount = chatPreview.type != ChatType.PRIVATE
        ? chatPreview.participants.length
        : null;
    
    // Defer loadData() to next frame to avoid _dirty assertion error
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        chatProvider.loadData();
      }
    });
    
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
          currentContext.read<ChatProvider>().renameChat(title);
        },
        onAddParticipant: (String username) {
          currentContext.read<ChatProvider>().addUser(username);
        },
        onDeleteParticipant: (int id) {
          currentContext.read<ChatProvider>().deleteUser(id);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color.fromRGBO(45, 45, 50, 1),
      child: Consumer<ChatProvider>(
        builder: (context, chatProvider, child) {
          return Column(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (chatProvider.state == ChatViewState.loaded)
                ChatAppBar(
                  title: chatProvider.currentChatPreview.title,
                  participantsCount:
                      chatProvider.currentChatPreview.type != ChatType.PRIVATE
                          ? chatProvider.participants.length
                          : null,
                  isMenu: _me.chatRole != Permissions.USER_RO &&
                      _chatType != ChatType.PRIVATE,
                  onPressedBack: widget.onLeaveChat,
                  onOpenMenu: () =>
                      _openMenuDialog(context, chatProvider.participants),
                ),
              if (chatProvider.state == ChatViewState.loading)
                const Expanded(
                  child: StyledLoading(),
                ),
              const SizedBox(height: 10),
              if (chatProvider.state == ChatViewState.loaded)
                Expanded(
                  child: ListView.builder(
                    key: const ValueKey('chat_messages'),
                    reverse: true,
                    itemCount: chatProvider.messages.length,
                    itemBuilder: (context, index) {
                      final message = chatProvider.messages[index];
                      return MessageView(
                        key: ObjectKey(message),
                        isPrivate: _participantsCount == null,
                        message: message,
                        onDownloadFile: (int messageId, String fileName) =>
                            chatProvider.downloadFile(messageId, fileName),
                        onEdit: (Message message) => setState(() {
                          _messageToEdit = message;
                        }),
                        onRemove: (Message message) =>
                            chatProvider.removeMessage(message),
                      );
                    },
                  ),
                ),
              const SizedBox(height: 10),
              if (_me.chatRole != Permissions.USER_RO)
                MessageInput(
                  message: _messageToEdit,
                  onSendMessage: (textContent, file, fileName) {
                    chatProvider.sendMessage(textContent, file, fileName);
                  },
                  onEditMessage: (Message message) {
                    chatProvider.editMessage(message);
                    setState(() {
                      _messageToEdit = null;
                    });
                  },
                ),
            ],
          );
        },
      ),
    );
  }
}
