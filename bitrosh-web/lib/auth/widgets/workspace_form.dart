import 'package:bitrosh/model/user_info.dart';
import 'package:flutter/material.dart';

class WorkSpaceForm extends StatefulWidget {
  final List<Workspace> workspaces;
  final void Function(String value) onPressed;

  const WorkSpaceForm({
    required this.onPressed,
    required this.workspaces,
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

  List<DropdownMenuItem<String>> _initDropdown() {
    return widget.workspaces
        .map(
          (workspace) => DropdownMenuItem<String>(
            // alignment: AlignmentDirectional.topStart,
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

  @override
  Widget build(BuildContext context) {
    return Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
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
    );
  }
}
