import 'package:bitrosh/exceptions/file_size_exception.dart';
import 'package:bitrosh/widgets/error_dialog.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../model/message.dart';

/*
* TODO:
*  Добавить логику для создания голосований и задач
*/
class MessageInput extends StatefulWidget {
  final Message? message;
  final void Function(String? textContent, Uint8List? file, String? fileName)
      onSendMessage;
  final void Function(Message message) onEditMessage;

  const MessageInput({
    this.message,
    required this.onSendMessage,
    required this.onEditMessage,
    super.key,
  });

  @override
  State<MessageInput> createState() => _MessageInputState();
}

class _MessageInputState extends State<MessageInput> {
  late final TextEditingController _messageController;
  late final HardwareKeyboard _hardwareKeyboard;
  AttachmentType? selectedAttachment;
  String? _errorMessage;
  String? _attachmentName;
  String? _fileName;
  Uint8List? _fileBytes;
  late Message? _message;

  @override
  void initState() {
    super.initState();
    _messageController = TextEditingController();
    _messageController.addListener(_onValueChange);
    _hardwareKeyboard = HardwareKeyboard.instance;
    _hardwareKeyboard.addHandler(_keyboardHandler);
    _message = widget.message;
    if (_message != null) {
      _messageController.text = _message!.textContent ?? '';
    }
  }

  @override
  void didUpdateWidget(covariant MessageInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.message != oldWidget.message) {
      setState(() {
        _message = widget.message;
        if (_message != null) {
          _messageController.text = _message!.textContent ?? '';
        }
      });
    }
  }

  @override
  void dispose() {
    _messageController.removeListener(_onValueChange);
    _messageController.dispose();
    _hardwareKeyboard.removeHandler(_keyboardHandler);
    super.dispose();
  }

  bool _keyboardHandler(KeyEvent event) {
    if (event is KeyDownEvent && event.logicalKey == LogicalKeyboardKey.enter) {
      if (_hardwareKeyboard.isShiftPressed ||
          _hardwareKeyboard.isControlPressed ||
          _hardwareKeyboard.isMetaPressed) {
        _addNewLine();
      } else {
        _onSendMessage();
      }
      return true;
    }
    return false;
  }

  void _onValueChange() => setState(() {});

  void _onSendMessage() {
    if (_message == null && _messageController.text.trim().isEmpty && _fileBytes == null) {
      return;
    }
    if (_message != null && _messageController.text.trim().isEmpty && _message!.fileName == null) {
      return;
    }
    if (_message == null) {
      widget.onSendMessage(_messageController.text, _fileBytes, _fileName);
    } else if (_message != null) {
      _message!.textContent = _messageController.text;
      widget.onEditMessage(_message!);
    }
    setState(() {
      _messageController.text = '';
      _fileName = null;
      _fileBytes = null;
      _attachmentName = null;
      selectedAttachment = null;
    });
  }

  Future<void> _pickFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles();
      if (result == null) {
        setState(() {
          selectedAttachment = null;
        });
      }
      if (result != null) {
        PlatformFile file = result.files.first;
        if (file.size > 2 * 1024 * 1024 * 1024) {
          throw FileSizeException();
        }

        final Uint8List? fileBytes = file.bytes;
        if (fileBytes != null) {
          setState(() {
            _fileBytes = fileBytes;
            _fileName = file.name;
            _attachmentName = file.name;
          });
        } else {
          throw Exception();
        }
      }
    } on FileSizeException catch (e) {
      setState(() {
        _errorMessage = 'Максимальный размер файла: 2гб';
        selectedAttachment = null;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Не удалось загрузить файл';
        selectedAttachment = null;
      });
    }
  }

  void _addNewLine() {
    final text = _messageController.text;
    final selection = _messageController.selection;
    final newText = text.replaceRange(selection.start, selection.end, '\n');

    setState(() {
      _messageController.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: selection.start + 1),
      );
    });
  }

  void _onCancelEdit() {
    setState(() {
      _message = null;
      _messageController.text = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color.fromRGBO(44, 43, 48, 1),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_fileBytes != null ||
              (_message != null && _message!.fileName != null))
            Row(
              children: [
                if (_message == null) Text(_attachmentName!),
                if (_message != null) Text(_message!.fileName!),
                const Spacer(),
                if (_message == null)
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _fileBytes = null;
                        _attachmentName = null;
                        selectedAttachment = null;
                      });
                    },
                    icon: const Icon(Icons.delete_forever_sharp),
                  ),
              ],
            ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  maxLines: null,
                  maxLength: 10000,
                  keyboardType: TextInputType.multiline,
                  textAlign: TextAlign.start,
                  cursorColor: const Color.fromRGBO(242, 196, 206, 0.5),
                  controller: _messageController,
                  decoration: const InputDecoration(
                    isDense: true,
                    contentPadding:
                        EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    hintText: 'Написать сообщение...',
                    hintStyle: TextStyle(color: Colors.grey),
                    floatingLabelBehavior: FloatingLabelBehavior.never,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    counterText: '',
                  ),
                ),
              ),
              if (_message != null)
                IconButton(
                  onPressed: _onCancelEdit,
                  icon: const Icon(Icons.cancel_outlined),
                  color: const Color.fromRGBO(242, 196, 206, 1),
                ),
              if (_message == null)
                PopupMenuButton<AttachmentType>(
                  initialValue: selectedAttachment,
                  color: const Color.fromRGBO(44, 43, 48, 1),
                  icon: const Icon(
                    Icons.attach_file,
                    color: Color.fromRGBO(242, 196, 206, 1),
                  ),
                  onSelected: (AttachmentType type) {
                    setState(() {
                      selectedAttachment = type;
                    });
                    switch (type) {
                      case AttachmentType.file:
                        _pickFile();
                        break;
                      default:
                        break;
                    }
                  },
                  enabled: selectedAttachment == null,
                  itemBuilder: (BuildContext context) =>
                      <PopupMenuEntry<AttachmentType>>[
                    for (var type in AttachmentType.values)
                      PopupMenuItem<AttachmentType>(
                        value: type,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Icon(
                              type.toIcon(),
                              color: const Color.fromRGBO(214, 214, 214, 1),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              type.string(),
                              style: const TextStyle(
                                color: Color.fromRGBO(214, 214, 214, 1),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: _messageController.text.trim().isNotEmpty ||
                        _fileBytes != null
                    ? _onSendMessage
                    : null,
                icon: const Icon(Icons.send),
                color: const Color.fromRGBO(242, 196, 206, 1),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

enum AttachmentType {
  file,
  poll,
  task,
}

extension AttachmentTypeExtension on AttachmentType {
  String string() => switch (this) {
        AttachmentType.file => 'Файл',
        AttachmentType.poll => 'Голосование',
        AttachmentType.task => 'Задача',
      };

  IconData toIcon() => switch (this) {
        AttachmentType.file => Icons.file_upload,
        AttachmentType.poll => Icons.poll,
        AttachmentType.task => Icons.task_alt,
      };
}
