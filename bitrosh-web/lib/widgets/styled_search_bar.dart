import 'package:flutter/material.dart';

class StyledSearchBar extends StatefulWidget {
  final Function(String) onChanged;
  final VoidCallback onClear;

  const StyledSearchBar({
    required this.onChanged,
    required this.onClear,
    super.key,
  });

  @override
  State<StyledSearchBar> createState() => _StyledSearchBarState();
}

class _StyledSearchBarState extends State<StyledSearchBar> {
  final _controller = TextEditingController();
  bool _showClearButton = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.2),
        borderRadius: BorderRadius.circular(30.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, 3), // changes position of shadow
          ),
        ],
      ),
      child: TextField(
        controller: _controller,
        cursorColor: const Color.fromRGBO(214, 214, 214, 0.4),
        cursorHeight: 22,
        decoration: InputDecoration(
          enabledBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: Colors.transparent),
            borderRadius: BorderRadius.circular(30.0),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: Colors.transparent),
            borderRadius: BorderRadius.circular(30.0),
          ),
          errorBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: Colors.transparent),
            borderRadius: BorderRadius.circular(30.0),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: Colors.transparent),
            borderRadius: BorderRadius.circular(30.0),
          ),
          hintText: 'Поиск...',
          border: InputBorder.none,
          icon: const Icon(Icons.search),
          suffixIcon: _showClearButton
              ? IconButton(
            icon: const Icon(Icons.clear),
            onPressed: () {
              setState(() {
                _controller.text = '';
                _showClearButton = false;
              });
              widget.onClear();
            },
          )
              : null,
        ),
        onChanged: (value) {
          setState(() {
            _showClearButton = !(value == '');
          });
          widget.onChanged(value);
        },
      ),
    );
  }
}
