import 'package:bitrosh/main/model/chat_preview.dart';
import 'package:bitrosh/model/participant.dart';
import 'package:bitrosh/widgets/participant_view.dart';
import 'package:flutter/material.dart';

import '../../model/roles.dart';
import '../../widgets/auth_text_field.dart';

class ChatMenuDialog extends StatefulWidget {
  final String title;
  final Permissions myRole;
  final int myId;
  final ChatType chatType;
  final List<Participant> participants;
  final void Function(String title) onChangeTitle;
  final void Function(String username) onAddParticipant;
  final void Function(int id) onDeleteParticipant;

  const ChatMenuDialog({
    required this.myRole,
    required this.myId,
    required this.title,
    required this.chatType,
    required this.participants,
    required this.onChangeTitle,
    required this.onAddParticipant,
    required this.onDeleteParticipant,
    super.key,
  });

  @override
  State<ChatMenuDialog> createState() => _ChatMenuDialogState();
}

class _ChatMenuDialogState extends State<ChatMenuDialog> {
  late final TextEditingController _titleController;
  late final TextEditingController _usernameController;
  var _isChangedTitle = false;
  var _isUsername = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _titleController.text = widget.title;
    _titleController.addListener(_titleListener);
    _usernameController = TextEditingController();
    _usernameController.addListener(_usernameListener);
  }

  @override
  void dispose() {
    _titleController.removeListener(_titleListener);
    _titleController.dispose();
    _usernameController.removeListener(_usernameListener);
    _usernameController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant ChatMenuDialog oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.title != widget.title) {
      setState(() {
        _titleController.text = widget.title;
      });
    }
  }

  void _titleListener() {
    if (_titleController.text.trim().isEmpty ||
        _titleController.text == widget.title) {
      setState(() {
        _isChangedTitle = false;
      });
      return;
    }
    setState(() {
      _isChangedTitle = true;
    });
  }

  void _usernameListener() {
    if (_usernameController.text.trim().length < 4) {
      setState(() {
        _isUsername = false;
      });
      return;
    }
    setState(() {
      _isUsername = true;
    });
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(
          'Настройки ${widget.chatType == ChatType.CHANNEL ? 'Канала' : 'Группового чата'}',
        ),
        content: Container(
          width: 500,
          height: 600,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
            child: ListView(
              children: [
                if (widget.myRole == Permissions.ADMIN)
                  AuthTextField(
                    controller: _titleController,
                    labelText: 'Название чата',
                  ),
                if (widget.myRole == Permissions.ADMIN && _isChangedTitle)
                  const SizedBox(height: 10),
                if (widget.myRole == Permissions.ADMIN && _isChangedTitle)
                  ElevatedButton(
                    onPressed: () =>
                        widget.onChangeTitle(_titleController.text),
                    child: const Text('Изменить название чата'),
                  ),
                if (widget.myRole == Permissions.ADMIN)
                  const SizedBox(height: 10),
                if (widget.myRole == Permissions.ADMIN)
                  AuthTextField(
                    controller: _usernameController,
                    labelText: 'Добавить участника',
                  ),
                if (widget.myRole == Permissions.ADMIN && _isUsername)
                  const SizedBox(height: 10),
                if (widget.myRole == Permissions.ADMIN && _isUsername)
                  ElevatedButton(
                    onPressed: () {
                      widget.onAddParticipant(_usernameController.text);
                      setState(() {
                        _usernameController.text = '';
                      });
                    },
                    child: Text('Добавить ${_usernameController.text}'),
                  ),
                if (widget.myRole == Permissions.ADMIN)
                  const SizedBox(height: 10),
                for (var participant in widget.participants) ...[
                  const SizedBox(height: 10),
                  ParticipantView(
                    participant: participant,
                    action: participant.id != widget.myId &&
                            widget.myRole == Permissions.ADMIN
                        ? IconButton(
                            onPressed: () =>
                                widget.onDeleteParticipant(participant.id),
                            icon: Icon(
                              Icons.delete_forever_rounded,
                              color: Colors.deepOrangeAccent.withOpacity(0.4),
                            ),
                          )
                        : null,
                  ),
                ],
              ],
            ),
          ),
        ),
      );
}
