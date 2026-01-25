import 'package:bitrosh/widgets/auth_text_field.dart';
import 'package:flutter/material.dart';

class SignUpForm extends StatefulWidget {
  final void Function(String username, String password) onPressed;
  final String? errorMessage;

  const SignUpForm({
    required this.onPressed,
    required this.errorMessage,
    super.key,
  });

  @override
  State<SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<SignUpForm> {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final isButtonEnabled = ValueNotifier<bool>(false);
  String? _usernameError;
  String? _passwordError;
  String? _confirmPasswordError;
  bool _hasAttemptedSignUp = false;

  @override
  void initState() {
    super.initState();
    usernameController.addListener(_updateButtonState);
    passwordController.addListener(_updateButtonState);
    confirmPasswordController.addListener(_updateButtonState);
  }

  @override
  void didUpdateWidget(SignUpForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Если пришла ошибка от сервера, показываем валидацию
    if (widget.errorMessage != null && widget.errorMessage != oldWidget.errorMessage) {
      _hasAttemptedSignUp = true;
      _validateFields();
    }
  }

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    isButtonEnabled.dispose();
    super.dispose();
  }

  void _updateButtonState() {
    if (_hasAttemptedSignUp) {
      _validateFields();
    }
    isButtonEnabled.value = usernameController.text.isNotEmpty &&
        passwordController.text.isNotEmpty &&
        confirmPasswordController.text.isNotEmpty &&
        (_hasAttemptedSignUp
            ? (_usernameError == null &&
                _passwordError == null &&
                _confirmPasswordError == null)
            : true);
  }

  void _validateFields() {
    if (!_hasAttemptedSignUp) return;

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

      // Password validation: 8-255 characters
      if (passwordController.text.isEmpty) {
        _passwordError = 'Пароль не может быть пустым';
      } else if (passwordController.text.length < 8) {
        _passwordError = 'Длина пароля должна быть от 8 до 255 символов';
      } else if (passwordController.text.length > 255) {
        _passwordError = 'Длина пароля должна быть от 8 до 255 символов';
      } else {
        _passwordError = null;
      }

      // Confirm Password validation: must match password
      if (confirmPasswordController.text.isEmpty) {
        _confirmPasswordError = 'Подтвердите пароль';
      } else if (confirmPasswordController.text != passwordController.text) {
        _confirmPasswordError = 'Пароли не совпадают';
      } else {
        _confirmPasswordError = null;
      }
    });
  }

  void _handleSignUpAttempt() {
    _hasAttemptedSignUp = true;
    _validateFields();

    if (_usernameError == null &&
        _passwordError == null &&
        _confirmPasswordError == null) {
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
    // Проверяем, есть ли ошибка о дублировании username
    String? usernameServerError;
    if (widget.errorMessage != null &&
        widget.errorMessage!.contains('уже существует')) {
      usernameServerError = widget.errorMessage;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (widget.errorMessage != null && usernameServerError == null)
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
            errorText: _usernameError ?? usernameServerError,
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
        SizedBox(
          width: 300,
          child: AuthTextField(
            controller: confirmPasswordController,
            labelText: 'Confirm Password',
            obscureText: true,
            maxLength: 255,
            errorText: _confirmPasswordError,
          ),
        ),
        const SizedBox(height: 20),
        ValueListenableBuilder<bool>(
          valueListenable: isButtonEnabled,
          builder: (context, isEnabled, child) {
            return ElevatedButton(
              onPressed: isEnabled ? _handleSignUpAttempt : null,
              child: const Text('Зарегистрироваться'),
            );
          },
        ),
      ],
    );
  }
}
