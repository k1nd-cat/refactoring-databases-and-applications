import 'package:bitrosh/main/providers/main_provider.dart';
import 'package:bitrosh/model/user_info.dart';
import 'package:bitrosh/repository/user_info_repository.dart';
import 'package:bitrosh/widgets/auth_text_field.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class WorkspaceSelectorDialog extends StatefulWidget {
  final List<Workspace> workspaces;
  final String? currentWorkspaceName;
  final UserInfoRepository userInfoRepository;

  const WorkspaceSelectorDialog({
    required this.workspaces,
    required this.userInfoRepository,
    this.currentWorkspaceName,
    super.key,
  });

  @override
  State<WorkspaceSelectorDialog> createState() => _WorkspaceSelectorDialogState();
}

class _WorkspaceSelectorDialogState extends State<WorkspaceSelectorDialog> {
  String? _selectedValue;
  List<Workspace> _workspaces = [];

  @override
  void initState() {
    super.initState();
    _selectedValue = widget.currentWorkspaceName;
    _workspaces = widget.workspaces;
  }

  List<DropdownMenuItem<String>> _initDropdown() {
    return _workspaces
        .map(
          (workspace) => DropdownMenuItem<String>(
            value: workspace.name,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(workspace.title),
                const SizedBox(width: 20),
                Text(
                  workspace.name,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        )
        .toList();
  }

  Future<void> _showCreateWorkspaceDialog(BuildContext context) async {
    final nameController = TextEditingController();
    final titleController = TextEditingController();
    String? nameError;
    String? titleError;
    bool isLoading = false;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('Создать новое рабочее пространство'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 300,
                  child: AuthTextField(
                    controller: nameController,
                    labelText: 'Имя (name)',
                    errorText: nameError,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: 300,
                  child: AuthTextField(
                    controller: titleController,
                    labelText: 'Название (title)',
                    errorText: titleError,
                  ),
                ),
                if (isLoading)
                  const Padding(
                    padding: EdgeInsets.only(top: 20),
                    child: CircularProgressIndicator(),
                  ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: isLoading ? null : () => Navigator.pop(dialogContext),
                child: const Text('Отмена'),
              ),
              ElevatedButton(
                onPressed: isLoading ? null : () async {
                  setDialogState(() {
                    nameError = null;
                    titleError = null;
                  });

                  if (nameController.text.trim().isEmpty) {
                    setDialogState(() {
                      nameError = 'Имя не может быть пустым';
                    });
                    return;
                  }

                  if (titleController.text.trim().isEmpty) {
                    setDialogState(() {
                      titleError = 'Название не может быть пустым';
                    });
                    return;
                  }

                  setDialogState(() {
                    isLoading = true;
                  });

                  try {
                    final mainProvider = context.read<MainProvider>();
                    final workspace = await mainProvider.createWorkspace(
                      nameController.text.trim(),
                      titleController.text.trim(),
                    );

                    if (workspace != null) {
                      if (mounted) {
                        Navigator.pop(dialogContext);
                        // Обновляем список workspace
                        try {
                          final (_, workspaces) = await widget.userInfoRepository.getUserWorkspaces();
                          if (mounted) {
                            setState(() {
                              _workspaces = workspaces;
                              _selectedValue = workspace.name;
                            });
                            // Переключаемся на созданный workspace
                            try {
                              await mainProvider.switchWorkspace(workspace.name);
                              if (mounted) {
                                Navigator.pop(context);
                              }
                            } catch (e) {
                              // Если переключение не удалось, показываем ошибку
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      mainProvider.errorMessage ?? 
                                      'Рабочее пространство создано, но не удалось переключиться. Попробуйте выбрать его вручную.',
                                    ),
                                    backgroundColor: const Color.fromRGBO(220, 100, 100, 1),
                                  ),
                                );
                                Navigator.pop(context);
                              }
                            }
                          }
                        } catch (e) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Ошибка обновления списка рабочих пространств: ${e.toString()}'),
                                backgroundColor: const Color.fromRGBO(220, 100, 100, 1),
                              ),
                            );
                            Navigator.pop(context);
                          }
                        }
                      }
                    } else {
                      setDialogState(() {
                        isLoading = false;
                        nameError = mainProvider.errorMessage ?? 'Ошибка создания';
                      });
                    }
                  } catch (e) {
                    setDialogState(() {
                      isLoading = false;
                      nameError = 'Ошибка создания: ${e.toString()}';
                    });
                  }
                },
                child: const Text('Создать'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: const Text('Выбрать рабочее пространство'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: DropdownButtonFormField<String>(
              hint: const Text('Выбрать рабочее пространство'),
              value: _selectedValue,
              items: _initDropdown(),
              onChanged: (String? value) {
                setState(() {
                  _selectedValue = value;
                });
              },
              decoration: const InputDecoration(
                labelText: 'Workspace',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton(
            onPressed: () => _showCreateWorkspaceDialog(context),
            child: const Text('Создать новое рабочее пространство'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Отмена'),
        ),
        ElevatedButton(
          onPressed: _selectedValue != null && _selectedValue != widget.currentWorkspaceName
              ? () async {
                  final mainProvider = context.read<MainProvider>();
                  try {
                    await mainProvider.switchWorkspace(_selectedValue!);
                    if (mounted) {
                      Navigator.pop(context);
                    }
                  } catch (e) {
                    // Если переключение не удалось, показываем ошибку
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            mainProvider.errorMessage ?? 
                            'Ошибка переключения рабочего пространства',
                          ),
                          backgroundColor: const Color.fromRGBO(220, 100, 100, 1),
                        ),
                      );
                    }
                  }
                }
              : null,
          child: const Text('Выбрать'),
        ),
      ],
    );
  }
}
