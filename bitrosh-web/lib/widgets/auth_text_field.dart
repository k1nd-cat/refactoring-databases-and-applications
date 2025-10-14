import 'package:flutter/material.dart';

class AuthTextField extends StatefulWidget {
  final TextEditingController controller;
  final String? labelText;
  final bool obscureText;

  const AuthTextField({
    required this.controller,
    this.labelText,
    this.obscureText = false,
    super.key,
  });

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  final _color = const Color.fromRGBO(242, 196, 206, 1);
  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  late final bool _showSetObscureTextButton;
  late bool _obscureText;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _focusNode.addListener(_onFocusChange);
    _controller = widget.controller;
    _obscureText = widget.obscureText;
    _showSetObscureTextButton = widget.obscureText;
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    setState(() {});
  }

  Widget? _suffixIcon() {
    if (!_showSetObscureTextButton) return null;
    return Padding(
      padding: const EdgeInsets.only(right: 3),
      child: IconButton(
        onPressed: () => setState(() {
          _obscureText = !_obscureText;
        }),
        icon: Icon(
          _obscureText ? Icons.visibility : Icons.visibility_off,
          size: 20,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      focusNode: _focusNode,
      obscureText: _obscureText,
      cursorColor: _color.withOpacity(0.5),
      decoration: InputDecoration(
        labelText: widget.labelText,
        labelStyle: TextStyle(
          fontFamily: 'Roboto',
          color: _color.withOpacity(_focusNode.hasFocus ? 0.8 : 0.2),
          fontWeight: FontWeight.w100,
        ),
        suffixIcon: _suffixIcon(),
      ),
    );
  }
}
