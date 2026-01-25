import 'package:bitrosh/model/user_info.dart';
import 'package:bitrosh/providers/auth_provider.dart';
import 'package:bitrosh/widgets/auth_text_field.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class WorkSpaceForm extends StatefulWidget {
  final void Function(String value) onPressed;

  const WorkSpaceForm({
    required this.onPressed,
    super.key,
  });

  @override
  State<WorkSpaceForm> createState() => _WorkSpaceFormState();
}

class _WorkSpaceFormState extends State<WorkSpaceForm> {
  String? _selectedValue;

  @override
  void initState() {
    super.initState();
  }

  List<DropdownMenuItem<String>> _initDropdown(List<Workspace> workspaces) {
    return workspaces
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
    // Получаем AuthProvider до открытия диалога
    final authProvider = context.read<AuthProvider>();
    final nameController = TextEditingController();
    final titleController = TextEditingController();
    String? nameError;
    String? titleError;
    bool isLoading = false;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) => StatefulBuilder(
        builder: (builderContext, setDialogState) {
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
                if (isLoading) const Padding(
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

                  final workspace = await authProvider.createWorkspace(
                    nameController.text.trim(),
                    titleController.text.trim(),
                  );

                  if (workspace != null) {
                    // Очищаем ошибку перед выбором workspace
                    authProvider.clearError();
                    try {
                      // Автоматически выбираем созданный workspace
                      await authProvider.selectWorkspace(workspace.name);
                      // Если успешно, закрываем диалог
                      if (mounted) {
                        Navigator.pop(dialogContext);
                      }
                    } catch (e) {
                      // Если выбор workspace не удался, показываем ошибку в диалоге
                      setDialogState(() {
                        isLoading = false;
                        final errorMsg = authProvider.errorMessage ?? e.toString();
                        // Показываем ошибку в общем виде, так как это ошибка выбора, а не создания
                        nameError = errorMsg.contains('не найдено') 
                            ? 'Рабочее пространство создано, но не удалось его выбрать. Попробуйте выбрать его вручную.'
                            : 'Рабочее пространство создано, но произошла ошибка: $errorMsg';
                      });
                    }
                  } else {
                    setDialogState(() {
                      isLoading = false;
                      final errorMsg = authProvider.errorMessage;
                      if (errorMsg != null && errorMsg.contains('уже существует')) {
                        nameError = errorMsg;
                      } else {
                        nameError = errorMsg ?? 'Ошибка создания';
                      }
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
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        final workspaces = authProvider.workspaces ?? [];
        
        return Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (authProvider.errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Text(
                  authProvider.errorMessage!,
                  style: const TextStyle(color: Color.fromRGBO(220, 100, 100, 1)),
                  textAlign: TextAlign.center,
                ),
              ),
            Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 300),
                  child: DropdownButtonFormField<String>(
                    hint: const Text('Выбрать рабочее пространство'),
                    value: _selectedValue,
                    items: _initDropdown(workspaces),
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
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _selectedValue != null
                      ? () => widget.onPressed(_selectedValue!)
                      : null,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(30, 57.0),
                  ),
                  child: const Icon(Icons.arrow_forward_ios),
                ),
              ],
            ),
            const SizedBox(height: 20),
            OutlinedButton(
              onPressed: () => _showCreateWorkspaceDialog(context),
              child: const Text('Создать новое рабочее пространство'),
            ),
          ],
        );
      },
    );
  }
}
