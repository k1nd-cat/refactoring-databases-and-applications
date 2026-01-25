import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:bitrosh/create_chat/providers/create_chat_provider.dart';
import 'package:bitrosh/main/model/chat_preview.dart';
import 'package:bitrosh/model/participant.dart';
import 'package:bitrosh/widgets/styled_loading.dart';

class CreateChatScreen extends StatefulWidget {
  const CreateChatScreen({super.key});

  @override
  State<CreateChatScreen> createState() => _CreateChatScreenState();
}

class _CreateChatScreenState extends State<CreateChatScreen> {
  var _stage = CreateChatStage.typeSelection;
  late ChatType _chatType;
  var _hasData = false;
  final List<Participant> _selectedParticipants = [];
  late final TextEditingController _titleController;

  @override
  void initState() {
    super.initState();
    _chatType = ChatType.values.first;
    _titleController = TextEditingController();
    _titleController.addListener(_isNextStepValid);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CreateChatProvider>().initialize();
      // Initialize button state for type selection stage
      _isNextStepValid();
    });
  }

  @override
  void dispose() {
    _titleController.removeListener(_isNextStepValid);
    _titleController.dispose();
    super.dispose();
  }

  void _setChatType(ChatType type) => setState(() {
        _chatType = type;
        _isNextStepValid();
      });

  void _isNextStepValid() {
    if (_stage == CreateChatStage.typeSelection) {
      // On type selection stage, button should be enabled if type is selected
      // Type is always selected (initialized to first value), so enable button
      setState(() {
        _hasData = true;
      });
    } else if (_stage == CreateChatStage.settings) {
      // On settings stage, check participants and title for GROUP
      if (_selectedParticipants.isEmpty ||
          (_chatType == ChatType.GROUP && _titleController.text.trim().isEmpty)) {
        setState(() {
          _hasData = false;
        });
      } else {
        setState(() {
          _hasData = true;
        });
      }
    }
  }

  void _toggleParticipant(Participant participant) {
    setState(() {
      if (_selectedParticipants.contains(participant)) {
        _selectedParticipants.remove(participant);
      } else {
        _selectedParticipants.add(participant);
      }
      _isNextStepValid();
    });
  }

  void _selectParticipant(Participant participant) {
    setState(() {
      // For private chat, only one participant can be selected
      _selectedParticipants.clear();
      _selectedParticipants.add(participant);
      _isNextStepValid();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CreateChatProvider>(
      builder: (context, provider, child) {
        // Listen for result and close dialog
        if (provider.result != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              Navigator.pop(context, provider.result);
            }
          });
        }

        return AlertDialog(
          title: const Text('Создание чата'),
          content: SizedBox(
            width: 400,
            child: _buildContent(provider),
          ),
          actions: _buildActions(provider),
        );
      },
    );
  }

  Widget _buildContent(CreateChatProvider provider) {
    if (provider.state == CreateChatViewState.loading) {
      return const StyledLoading();
    } else if (provider.state == CreateChatViewState.selectingChatType) {
      return Column(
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
    } else if (provider.state == CreateChatViewState.privateChatSettings) {
      if (provider.participants.isEmpty) {
        return const Padding(
          padding: EdgeInsets.all(20.0),
          child: Text(
            'Нет доступных участников для создания приватного чата',
            textAlign: TextAlign.center,
          ),
        );
      }
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Выберите участника:'),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: provider.participants.length,
              itemBuilder: (context, index) {
                final participant = provider.participants[index];
                return RadioListTile<Participant>(
                  title: Text(
                    participant.username,
                    style: const TextStyle(
                      color: Color.fromRGBO(214, 214, 214, 1),
                    ),
                  ),
                  value: participant,
                  groupValue: _selectedParticipants.isNotEmpty ? _selectedParticipants.first : null,
                  onChanged: (Participant? value) {
                    if (value != null) {
                      _selectParticipant(value);
                    }
                  },
                );
              },
            ),
          ),
        ],
      );
    } else if (provider.state == CreateChatViewState.groupChatSettings) {
      if (provider.participants.isEmpty) {
        return const Padding(
          padding: EdgeInsets.all(20.0),
          child: Text(
            'Нет доступных участников для создания группового чата',
            textAlign: TextAlign.center,
          ),
        );
      }
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: 'Название чата',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Выберите участников:'),
          const SizedBox(height: 8),
          SizedBox(
            height: 200,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: provider.participants.length,
              itemBuilder: (context, index) {
                final participant = provider.participants[index];
                return CheckboxListTile(
                  title: Text(
                    participant.username,
                    style: const TextStyle(
                      color: Color.fromRGBO(214, 214, 214, 1),
                    ),
                  ),
                  value: _selectedParticipants.contains(participant),
                  onChanged: (_) => _toggleParticipant(participant),
                );
              },
            ),
          ),
        ],
      );
    } else {
      return Container();
    }
  }

  List<Widget> _buildActions(CreateChatProvider provider) {
    return [
      TextButton(
        onPressed: () {
          provider.cancel();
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
                    provider.selectChatType(_chatType);
                    break;
                  case CreateChatStage.settings:
                    if (_chatType == ChatType.GROUP) {
                      provider.finishGroupChat(
                          _titleController.text, _selectedParticipants);
                    } else {
                      provider.finishPrivateChat(_selectedParticipants.first);
                    }
                    break;
                }
              }
            : null,
        child: const Text('Далее'),
      ),
    ];
  }
}

enum CreateChatStage {
  typeSelection,
  settings,
}
