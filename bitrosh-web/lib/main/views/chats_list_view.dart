import 'package:bitrosh/kanban/board_provider.dart';
import 'package:bitrosh/kanban/board_screen.dart';
import 'package:bitrosh/main/model/chat_preview.dart';
import 'package:bitrosh/main/views/create_chat_view.dart';
import 'package:bitrosh/model/user_info.dart';
import 'package:bitrosh/widgets/icon_text_button.dart';
import 'package:bitrosh/widgets/styled_search_bar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ChatsListView extends StatefulWidget {
  final List<ChatPreview> chats;
  final String? selectedChatTitle;
  final void Function(ChatPreview chatPreview) onSelectingChat;
  final VoidCallback onCreateChat;
  final VoidCallback onOpenBurgerMenu;

  const ChatsListView({
    required this.onSelectingChat,
    required this.selectedChatTitle,
    required this.onCreateChat,
    required this.chats,
    required this.onOpenBurgerMenu,
    super.key,
  });

  @override
  State<ChatsListView> createState() => _ChatsListViewState();
}

class _ChatsListViewState extends State<ChatsListView> {
  late List<ChatPreview> chats;
  late List<Folder> folders;
  bool _isTitleSearch = false;
  int _selectedFolderIndex = 0;

  // String? _selectedChatTitle;

  @override
  void initState() {
    chats = widget.chats;
    folders = _createFoldersFromChats();
    super.initState();
  }

  @override
  void didUpdateWidget(covariant ChatsListView oldWidget) {
    super.didUpdateWidget(oldWidget);
    setState(() {
      chats = oldWidget.chats;
    });
  }

  List<Folder> _createFoldersFromChats() {
    Set<Folder> uniqueFolders = {};

    for (var chat in widget.chats) {
      for (var folder in chat.folders) {
        uniqueFolders.add(folder);
      }
    }

    List<Folder> folders = [
      Folder(id: null, name: 'Все чаты'),
      ...uniqueFolders,
    ];

    if (chats.any((chat) => chat.folders.isEmpty)) {
      folders.add(Folder(id: null, name: 'Без папки'));
    }

    return folders;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Container(
          constraints: const BoxConstraints(maxWidth: 70),
          alignment: Alignment.topCenter,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 11),
                child: IconButton(
                  onPressed: widget.onOpenBurgerMenu,
                  icon: const Icon(
                    Icons.menu,
                    size: 35,
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: folders.length,
                  itemBuilder: (BuildContext context, int index) {
                    return IconTextButton(
                      onPressed: () {
                        if (_isTitleSearch) return;
                        setState(() {
                          _selectedFolderIndex = index;
                          if (index == 0) {
                            chats = widget.chats..sort();
                          } else if (index == folders.length - 1) {
                            chats = widget.chats
                                .where((chat) => chat.folders.isEmpty)
                                .toList()
                              ..sort();
                          } else {
                            chats = widget.chats
                                .where((chat) => chat.folders
                                    .contains(folders[_selectedFolderIndex]))
                                .toList()
                              ..sort();
                          }
                        });
                      },
                      backgroundColor: index == _selectedFolderIndex
                          ? const Color.fromRGBO(0, 0, 0, 0.2)
                          : const Color.fromRGBO(0, 0, 0, 0),
                      icon: const Icon(
                        Icons.folder,
                        size: 34,
                        color: Color.fromRGBO(73, 69, 79, 1),
                      ),
                      text: Text(
                        folders[index].name,
                        style: const TextStyle(
                          fontSize: 10,
                          color: Color.fromRGBO(73, 69, 79, 1),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                // decoration: const BoxDecoration(
                //   color: Color.fromRGBO(79, 79, 81, 1),
                // ),
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: StyledSearchBar(
                        // decoration: const InputDecoration(hintText: 'Поиск'),
                        onChanged: (String value) {
                          if (value == '') {
                            setState(() {
                              _isTitleSearch = false;
                              chats = widget.chats..sort();
                            });
                          } else {
                            setState(() {
                              _isTitleSearch = true;
                              _selectedFolderIndex = 0;
                              chats = widget.chats
                                  .where((chat) => chat.title
                                      .toLowerCase()
                                      .startsWith(value.trim().toLowerCase()))
                                  .toList()
                                ..sort();
                            });
                          }
                        },
                        onClear: () {
                          setState(() {
                            chats = widget.chats..sort();
                            _isTitleSearch = false;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 3),
                    IconButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ChangeNotifierProvider(
                              create: (context) => BoardProvider(),
                              child: const BoardScreen(),
                            ),
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.view_column_rounded,
                        size: 35,
                      ),
                    ),
                    const SizedBox(width: 5),
                  ],
                ),
              ),
              // const SizedBox(height: 10),
              Expanded(
                child: ListView.builder(
                  key: ObjectKey(chats),
                  itemCount: chats.length,
                  itemBuilder: (BuildContext context, int index) {
                    return ListTile(
                      key: ObjectKey(chats[index]),
                      tileColor: chats[index].title == widget.selectedChatTitle
                          ? const Color.fromRGBO(0, 0, 0, 0.1)
                          : null,
                      title: Text(
                        chats[index].title,
                        style: const TextStyle(
                          color: Color.fromRGBO(190, 190, 190, 1),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      subtitle: chats[index].lastMessageText != null
                          ? Text(
                              // '${chats[index].lastMessage!.sentBy}: ${chats[index].lastMessage!.message}',
                              chats[index].lastMessageText!,
                              style: const TextStyle(
                                color: Color.fromRGBO(190, 190, 190, 0.8),
                                overflow: TextOverflow.ellipsis,
                              ),
                            )
                          : null,
                      onTap: () {
                        // setState(() {
                        //   widget.selectedChatTitle = chats[index].title;
                        // });
                        widget.onSelectingChat(chats[index]);
                      },
                    );
                  },
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 5, horizontal: 11),
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: widget.onCreateChat,
                  // style: ElevatedButton.styleFrom(
                  //   backgroundColor: Theme.of(context)
                  //       .elevatedButtonTheme
                  //       .style!
                  //       .backgroundColor!
                  //       .resolve({WidgetState.selected})!.withOpacity(0.6),
                  // ),
                  child: const Text('Создать новый чат'),
                ),
              ),
              const SizedBox(height: 6),
            ],
          ),
        ),
      ],
    );
  }
}
