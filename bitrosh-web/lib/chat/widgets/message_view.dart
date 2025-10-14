import 'package:bitrosh/utils/localstorage_manager.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../model/user_info.dart';
import '../model/message.dart';

class MessageView extends StatefulWidget {
  final bool isPrivate;
  final Message message;
  final void Function(Message message) onRemove;
  final void Function(Message message) onEdit;
  final void Function(int messageId, String fileName) onDownloadFile;

  const MessageView({
    required this.isPrivate,
    required this.message,
    required this.onDownloadFile,
    required this.onRemove,
    required this.onEdit,
    super.key,
  });

  @override
  State<MessageView> createState() => _MessageViewState();
}

class _MessageViewState extends State<MessageView> {
  late Message _message;
  bool isHighlighted = false;
  late User2 _user;
  late bool _isMyMessage;

  @override
  void initState() {
    _message = widget.message;
    _user = getUser();
    _isMyMessage = _user.username == _message.sender.username;
    super.initState();
  }

  void _actionsHandler(MessageActions action) {
    switch (action) {
      case MessageActions.forward:
        break;
      case MessageActions.edit:
        widget.onEdit(_message);
        break;
      case MessageActions.remove:
        widget.onRemove(_message);
        break;
    }

    setState(() {
      isHighlighted = false;
    });
  }

  PopupMenuItem<MessageActions> _actionsToPopup(MessageActions action) =>
      PopupMenuItem<MessageActions>(
        value: action,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              action.toIcon(),
              color: const Color.fromRGBO(214, 214, 214, 1),
            ),
            const SizedBox(width: 12),
            Text(
              action.string(),
              style: const TextStyle(
                color: Color.fromRGBO(214, 214, 214, 1),
              ),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: PopupMenuButton<MessageActions>(
        initialValue: null,
        onSelected: (MessageActions action) => _actionsHandler(action),
        tooltip: '',
        onOpened: () => setState(() {
          isHighlighted = true;
        }),
        onCanceled: () => setState(() {
          isHighlighted = false;
        }),
        color: const Color.fromRGBO(44, 43, 48, 1),
        itemBuilder: (BuildContext context) => <PopupMenuEntry<MessageActions>>[
          _actionsToPopup(MessageActions.forward),
          if (_isMyMessage) _actionsToPopup(MessageActions.edit),
          if (_isMyMessage) _actionsToPopup(MessageActions.remove),
        ],
        child: Container(
          width: double.infinity,
          color: isHighlighted ? const Color.fromRGBO(0, 0, 0, 0.1) : null,
          child: Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment:
                !_isMyMessage ? MainAxisAlignment.start : MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (!_isMyMessage) const SizedBox(width: 10),
              Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!widget.isPrivate && !_isMyMessage)
                    Padding(
                      padding: const EdgeInsets.only(left: 7),
                      child: Text(widget.message.sender.username),
                    ),
                  Container(
                    constraints: const BoxConstraints(maxWidth: 300),
                    decoration: BoxDecoration(
                      color:
                          Color.fromRGBO(44, 43, 48, _isMyMessage ? 0.4 : 0.8),
                      borderRadius: BorderRadius.circular(17),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          spreadRadius: 2,
                          blurRadius: 5,
                          offset: const Offset(0, 3),
                        )
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 15, vertical: 10),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              if (_message.textContent != null)
                                Flexible(
                                  child: SelectableText(
                                    _message.textContent!,
                                    maxLines: null,
                                    // softWrap: true,
                                    // overflow: TextOverflow.visible,
                                    textAlign: TextAlign.start,
                                  ),
                                ),
                              if (_message.textContent != null)
                                const SizedBox(width: 15),
                              Align(
                                alignment: Alignment.bottomCenter,
                                child: Text(
                                  DateFormat.Hm().format(_message.createdAt),
                                  style: const TextStyle(fontSize: 9),
                                ),
                              ),
                            ],
                          ),
                          if (_message.fileName != null)
                            const Divider(
                              height: 14,
                              indent: 0,
                              endIndent: 0,
                              thickness: 0.5,
                              // color: Color.fromRGBO(79, 79, 81, 1),
                            ),
                          if (_message.fileName != null)
                            InkWell(
                              child: Row(
                                // mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: Text(
                                      _message.fileName!,
                                      textAlign: TextAlign.start,
                                    ),
                                  ),
                                  const Icon(
                                    Icons.file_download,
                                    color: Color.fromRGBO(242, 196, 206, 1),
                                  ),
                                ],
                              ),
                              onTap: () => widget.onDownloadFile(
                                  _message.id, _message.fileName!),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              if (_isMyMessage) const SizedBox(width: 10),
            ],
          ),
        ),
      ),
    );
  }
}

enum MessageActions {
  edit,
  remove,
  forward,
}

extension MessageActionsExtension on MessageActions {
  String string() => switch (this) {
        MessageActions.remove => 'Удалить',
        MessageActions.edit => 'Редактировать',
        MessageActions.forward => 'Переслать',
      };

  IconData toIcon() => switch (this) {
        MessageActions.remove => Icons.delete,
        MessageActions.edit => Icons.edit,
        MessageActions.forward => Icons.forward,
      };
}
