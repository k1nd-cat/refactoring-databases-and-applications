import 'package:bitrosh/create_chat/bloc/create_chat_event.dart';
import 'package:bitrosh/main/bloc/main_event.dart';
import 'package:bitrosh/widgets/styled_loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../main/model/chat_preview.dart';
import '../model/participant.dart';
import 'bloc/create_chat_bloc.dart';
import 'bloc/create_chat_state.dart';

class CreateChatScreen extends StatefulWidget {
  const CreateChatScreen({super.key});

  @override
  State<CreateChatScreen> createState() => _CreateChatScreenState();
}

class _CreateChatScreenState extends State<CreateChatScreen> {
  var _stage = CreateChatStage.typeSelection;
  late ChatType _chatType;
  var _hasData = true;
  final List<Participant> _participants = [];
  late final TextEditingController _titleController;

  @override
  void initState() {
    super.initState();
    _chatType = ChatType.values.first;
    _titleController = TextEditingController();
    _titleController.addListener(_isNextStepValid);
    context.read<CreateChatBloc>().add(InitialEvent());
  }

  @override
  void dispose() {
    _titleController.removeListener(_isNextStepValid);
    _titleController.dispose();
    super.dispose();
  }

  void _setChatType(ChatType type) => setState(() {
        _chatType = type;
      });

  void _isNextStepValid() {
    if (_participants.isEmpty ||
        (_chatType == ChatType.GROUP && _titleController.text.trim().isEmpty)) {
      setState(() {
        _hasData = false;
      });
      return;
    } else {
      setState(() {
        _hasData = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CreateChatBloc, CreateChatState>(
      listener: (context, state) {
        if (state is CreateChatExit) {
          Navigator.pop(context, state.status);
        }
      },
      child: AlertDialog(
        title: const Text('Создание чата'),
        content: BlocBuilder<CreateChatBloc, CreateChatState>(builder: (context, state) {
          if (state is CreateChatLoading) {
            return const StyledLoading();
          } else if (state is SelectingChatState) {
            return               Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ...ChatType.values.map((value) {
                  return ListTile(
                    title: Text(
                      value.string(),
                      style: const TextStyle(
                        color: Color.fromRGBO(214, 214, 214, 1),
                      ),
                    ),
                    leading: Radio(
                      activeColor: const Color.fromRGBO(242, 196, 206, 1),
                      value: value,
                      groupValue: _chatType,
                      onChanged: (type) => _setChatType(type!),
                    ),
                  );
                })
              ],
            );
        } else {
            return Container();
          }
        }
        ),
        actions: [
          TextButton(
            onPressed: () {
              context.read<CreateChatBloc>().add(CancelCreateChatEvent());
            },
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: _hasData
                ? () {
                    switch (_stage) {
                      case CreateChatStage.typeSelection:
                        setState(() {
                          _hasData = false;
                          _stage = CreateChatStage.settings;
                        });
                        break;
                      case CreateChatStage.settings:
                        if (_chatType == ChatType.GROUP) {
                          context.read<CreateChatBloc>().add(
                              GroupChatSettingsSetEvent(
                                  _titleController.text, _participants));
                        } else {
                          context.read<CreateChatBloc>().add(
                              PrivateChatSettingsSetEvent(_participants.first));
                        }
                        break;
                    }
                  }
                : null,
            child: const Text('Далее'),
          ),
        ],
      ),
    );
  }
}

enum CreateChatStage {
  typeSelection,
  settings,
}

class SelectChatType extends StatefulWidget {
  final ChatType selectedValue;
  final void Function(ChatType chatType) onChanged;

  const SelectChatType({
    required this.selectedValue,
    required this.onChanged,
    super.key,
  });

  @override
  State<SelectChatType> createState() => _SelectChatTypeState();
}

class _SelectChatTypeState extends State<SelectChatType> {
  late ChatType _selectedValue;

  @override
  void initState() {
    super.initState();
    _selectedValue = widget.selectedValue;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ...ChatType.values.map((value) {
          return ListTile(
            title: Text(value.string()),
            leading: Radio(
              value: value,
              groupValue: _selectedValue,
              onChanged: (newValue) {
                setState(() {
                  _selectedValue = newValue!;
                });
                widget.onChanged(_selectedValue);
              },
            ),
          );
        })
      ],
    );
  }
}
