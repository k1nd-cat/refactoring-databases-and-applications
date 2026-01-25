import 'package:bitrosh/widgets/auth_text_field.dart';
import 'package:flutter/material.dart';

class AuthForm extends StatefulWidget {
  final void Function(String username, String password) onPressed;
  final String? errorMessage;

  const AuthForm({
    required this.onPressed,
    required this.errorMessage,
    super.key,
  });

  @override
  State<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<AuthForm> {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  final isButtonEnabled = ValueNotifier<bool>(false);
  String? _usernameError;
  String? _passwordError;
  bool _hasAttemptedLogin = false;

  @override
  void initState() {
    super.initState();
    usernameController.addListener(_updateButtonState);
    passwordController.addListener(_updateButtonState);
  }

  @override
  void didUpdateWidget(AuthForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Если пришла ошибка от сервера, показываем валидацию
    if (widget.errorMessage != null && widget.errorMessage != oldWidget.errorMessage) {
      _hasAttemptedLogin = true;
      _validateFields();
    }
  }

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    isButtonEnabled.dispose();
    super.dispose();
  }

  void _updateButtonState() {
    if (_hasAttemptedLogin) {
      _validateFields();
    }
    isButtonEnabled.value = usernameController.text.isNotEmpty &&
        passwordController.text.isNotEmpty &&
        (_hasAttemptedLogin ? (_usernameError == null && _passwordError == null) : true);
  }

  void _validateFields() {
    if (!_hasAttemptedLogin) return;
    
    setState(() {
      // Username validation: 4-64 characters
      if (usernameController.text.isEmpty) {
        _usernameError = 'Имя пользователя не может быть пустым';
      } else if (usernameController.text.length < 4) {
        _usernameError = 'Имя пользователя должно содержать от 4 до 64 символов';
      } else if (usernameController.text.length > 64) {
        _usernameError = 'Имя пользователя должно содержать от 4 до 64 символов';
      } else {
        _usernameError = null;
      }

      // Password validation: max 255 characters (for sign in)
      if (passwordController.text.isEmpty) {
        _passwordError = 'Пароль не может быть пустым';
      } else if (passwordController.text.length > 255) {
        _passwordError = 'Длина пароля должна быть не более 255 символов';
      } else {
        _passwordError = null;
      }
    });
  }

  void _handleLoginAttempt() {
    _hasAttemptedLogin = true;
    _validateFields();
    
    if (_usernameError == null && _passwordError == null) {
      widget.onPressed(
        usernameController.text,
        passwordController.text,
      );
    } else {
      _updateButtonState();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (widget.errorMessage != null)
          Text(
            widget.errorMessage!,
            style: const TextStyle(color: Colors.deepOrange),
          ),
        const SizedBox(height: 20),
        SizedBox(
          width: 300,
          child: AuthTextField(
            controller: usernameController,
            labelText: 'Username',
            maxLength: 64,
            errorText: _usernameError,
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: 300,
          child: AuthTextField(
            controller: passwordController,
            labelText: 'Password',
            obscureText: true,
            maxLength: 255,
            errorText: _passwordError,
          ),
        ),
        const SizedBox(height: 20),
        ValueListenableBuilder<bool>(
          valueListenable: isButtonEnabled,
          builder: (context, isEnabled, child) {
            return ElevatedButton(
              onPressed: isEnabled ? _handleLoginAttempt : null,
              child: const Text('Войти'),
            );
          },
        ),
      ],
    );
  }
}
