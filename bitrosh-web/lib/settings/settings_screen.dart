import 'package:bitrosh/model/participant.dart';
import 'package:bitrosh/model/roles.dart';
import 'package:bitrosh/settings/providers/settings_provider.dart';
import 'package:bitrosh/utils/localstorage_manager.dart';
import 'package:bitrosh/widgets/auth_text_field.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = getUser();
      if (user?.currentWorkspace != null) {
        context.read<SettingsProvider>().loadWorkspaceUsers(user!.currentWorkspace!.name);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = getUser();
    final isWorkspaceAdmin = user?.currentWorkspace?.role == Permissions.ADMIN;

    return Consumer<SettingsProvider>(
      builder: (context, settingsProvider, child) {
        // Listen for logout completion
        if (settingsProvider.shouldNavigateToLogin) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              Navigator.popAndPushNamed(context, '/');
            }
          });
        }

        return AlertDialog(
          scrollable: true,
          content: SizedBox(
            width: 500,
            height: 800,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Настройки',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: settingsProvider.isLoggingOut
                      ? null
                      : () async {
                          await settingsProvider.logout();
                        },
                  child: settingsProvider.isLoggingOut
                      ? const Text('Выход...')
                      : const Text('Выйти из аккаунта'),
                ),
                if (user?.currentWorkspace != null && isWorkspaceAdmin) ...[
                  const SizedBox(height: 30),
                  const Divider(),
                  const SizedBox(height: 20),
                  const Text(
                    'Управление пользователями рабочего пространства',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  if (settingsProvider.errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(
                        settingsProvider.errorMessage!,
                        style: const TextStyle(color: Color.fromRGBO(220, 100, 100, 1)),
                      ),
                    ),
                  if (settingsProvider.isLoadingUsers)
                    const Center(child: CircularProgressIndicator())
                  else
                    Expanded(
                      child: ListView.builder(
                        itemCount: settingsProvider.workspaceUsers.length,
                        itemBuilder: (context, index) {
                          final participant = settingsProvider.workspaceUsers[index];
                          final isCurrentUser = participant.username == user?.username;
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 5),
                            child: ListTile(
                              title: Text(participant.username),
                              subtitle: Text(
                                'Роль в workspace: ${participant.workspaceRole?.string() ?? 'Не определена'}',
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (!isCurrentUser)
                                    PopupMenuButton<String>(
                                      onSelected: (value) async {
                                        final success = await settingsProvider.updateUserRole(
                                          user!.currentWorkspace!.name,
                                          participant.username,
                                          value,
                                        );
                                        if (!success && mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: Text(settingsProvider.errorMessage ?? 'Ошибка обновления роли'),
                                            ),
                                          );
                                        }
                                      },
                                      itemBuilder: (context) => [
                                        const PopupMenuItem(
                                          value: 'ADMIN',
                                          child: Text('Полный доступ'),
                                        ),
                                        const PopupMenuItem(
                                          value: 'USER_RW',
                                          child: Text('Чтение и запись'),
                                        ),
                                        const PopupMenuItem(
                                          value: 'USER_RO',
                                          child: Text('Только для чтения'),
                                        ),
                                      ],
                                      child: const Icon(Icons.edit),
                                    ),
                                  if (!isCurrentUser)
                                    IconButton(
                                      icon: const Icon(Icons.delete),
                                      onPressed: () async {
                                        final confirmed = await showDialog<bool>(
                                          context: context,
                                          builder: (context) => AlertDialog(
                                            title: const Text('Подтверждение'),
                                            content: Text('Вы уверены, что хотите удалить пользователя ${participant.username} из рабочего пространства?'),
                                            actions: [
                                              TextButton(
                                                onPressed: () => Navigator.pop(context, false),
                                                child: const Text('Отмена'),
                                              ),
                                              ElevatedButton(
                                                onPressed: () => Navigator.pop(context, true),
                                                child: const Text('Удалить'),
                                              ),
                                            ],
                                          ),
                                        );
                                        if (confirmed == true && mounted) {
                                          final success = await settingsProvider.removeUser(
                                            user!.currentWorkspace!.name,
                                            participant.username,
                                          );
                                          if (!success && mounted) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(
                                                content: Text(settingsProvider.errorMessage ?? 'Ошибка удаления пользователя'),
                                              ),
                                            );
                                          }
                                        }
                                      },
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: 10),
                  OutlinedButton(
                    onPressed: () => _showAddUserDialog(context, settingsProvider, user!.currentWorkspace!.name),
                    child: const Text('Добавить пользователя'),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showAddUserDialog(
    BuildContext context,
    SettingsProvider settingsProvider,
    String workspaceName,
  ) async {
    final usernameController = TextEditingController();
    String? selectedRole = 'USER_RW';
    String? usernameError;

    await showDialog(
      context: context,
      builder: (BuildContext dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('Добавить пользователя'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 300,
                  child: AuthTextField(
                    controller: usernameController,
                    labelText: 'Имя пользователя',
                    errorText: usernameError,
                  ),
                ),
                const SizedBox(height: 20),
                DropdownButtonFormField<String>(
                  value: selectedRole,
                  decoration: const InputDecoration(
                    labelText: 'Роль',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'ADMIN', child: Text('Полный доступ')),
                    DropdownMenuItem(value: 'USER_RW', child: Text('Чтение и запись')),
                    DropdownMenuItem(value: 'USER_RO', child: Text('Только для чтения')),
                  ],
                  onChanged: (value) {
                    setDialogState(() {
                      selectedRole = value;
                    });
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Отмена'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (usernameController.text.trim().isEmpty) {
                    setDialogState(() {
                      usernameError = 'Имя пользователя не может быть пустым';
                    });
                    return;
                  }

                  final success = await settingsProvider.inviteUser(
                    workspaceName,
                    usernameController.text.trim(),
                    selectedRole!,
                  );

                  if (success && mounted) {
                    Navigator.pop(dialogContext);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Пользователь успешно добавлен')),
                    );
                  } else if (mounted) {
                    setDialogState(() {
                      usernameError = settingsProvider.errorMessage ?? 'Ошибка добавления пользователя';
                    });
                  }
                },
                child: const Text('Добавить'),
              ),
            ],
          );
        },
      ),
    );
  }
}
