import 'package:bitrosh/auth/widgets/auth_form.dart';
import 'package:bitrosh/auth/widgets/sign_up_form.dart';
import 'package:bitrosh/auth/widgets/workspace_form.dart';
import 'package:bitrosh/providers/auth_provider.dart';
import 'package:bitrosh/widgets/styled_loading.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isSignUpMode = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthProvider>().checkAuth();
    });
  }

  void _switchMode() {
    setState(() {
      _isSignUpMode = !_isSignUpMode;
    });
    // Очищаем ошибку при переключении режима
    context.read<AuthProvider>().clearError();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: Consumer<AuthProvider>(
          builder: (context, authProvider, child) {
            if (authProvider.status == AuthStatus.loading) {
              return const StyledLoading();
            } else if (authProvider.status == AuthStatus.workspaceSelection) {
              return WorkSpaceForm(
                onPressed: (String value) {
                  authProvider.selectWorkspace(value);
                },
              );
            } else if (authProvider.status == AuthStatus.unauthenticated ||
                authProvider.status == AuthStatus.error) {
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_isSignUpMode)
                    SignUpForm(
                      onPressed: (String username, String password) {
                        authProvider.signUp(username, password);
                      },
                      errorMessage: authProvider.errorMessage,
                    )
                  else
                    AuthForm(
                      onPressed: (String username, String password) {
                        authProvider.login(username, password);
                      },
                      errorMessage: authProvider.errorMessage,
                    ),
                  const SizedBox(height: 20),
                  TextButton(
                    onPressed: _switchMode,
                    child: Text(
                      _isSignUpMode
                          ? 'Уже есть аккаунт? Войти'
                          : 'Нет аккаунта? Зарегистрироваться',
                    ),
                  ),
                ],
              );
            } else if (authProvider.status == AuthStatus.authenticated) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                Navigator.pushReplacementNamed(context, '/main');
              });
            }
            return Container();
          },
        ),
      ),
    );
  }
}
