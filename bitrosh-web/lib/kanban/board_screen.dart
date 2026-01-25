import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../utils/localstorage_manager.dart';
import 'board_provider.dart';
import 'model.dart';

class BoardScreen extends StatefulWidget {
  const BoardScreen({super.key});

  @override
  State<BoardScreen> createState() => _BoardScreenState();
}

class _BoardScreenState extends State<BoardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<BoardProvider>(context, listen: false);
      provider.loadColumns();
      provider.loadAllCards();
      // context.read<BoardProvider>().loadColumns();
      // context.read<BoardProvider>().loadAllCards();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
          backgroundColor: Color.fromRGBO(44, 43, 48, 1),
          appBar: AppBar(
            title: Consumer<BoardProvider>(
              builder: (context, provider, _) =>
                  Text(provider.currentWorkspace?.title ?? 'Доска'),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: () => _showColumnDialog(context),
              ),
            ],
          ),
          body: _buildBody(),
        );
  }

  Widget _buildBody() {
    return Consumer<BoardProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.error != null) {
          return Center(child: Text(provider.error!));
        }

        return _buildBoard(provider);
      },
    );
  }

  Widget _buildBoard(BoardProvider provider) {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      itemCount: provider.columns.length + 1,
      itemBuilder: (context, index) {
        if (index >= provider.columns.length) {
          return _buildAddColumnButton();
        }
        final column = provider.columns[index];
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 20),
          child: _buildColumn(column, provider),
        );
      },
    );
  }

  Widget _buildColumn(BoardColumn column, BoardProvider provider) {
    final cards = provider.cards
        .where((card) => card.boardColumn.id == column.id)
        .toList();

    return DragTarget<BoardCard>(
      onAccept: (card) {
        provider.updateCard(card.copyWith(
          boardColumn: column,
        ));
      },
      builder: (context, _, __) {
        return SizedBox(
          width: 350,
          child: Card(
            color: Colors.black.withOpacity(0.05),
            margin: const EdgeInsets.all(8),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildColumnHeader(column, provider),
                  Expanded(
                    child: ListView.builder(
                      itemCount: cards.length,
                      itemBuilder: (context, index) =>
                          _buildCardItem(cards[index], provider),
                    ),
                  ),
                  _buildAddCardButton(column),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildColumnHeader(BoardColumn column, BoardProvider provider) {
    return Container(
      padding: const EdgeInsets.only(bottom: 12),
      color: Colors.black.withOpacity(0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              column.title,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit, size: 20),
            onPressed: () => _showColumnDialog(context, column),
          ),
          IconButton(
            icon: const Icon(Icons.delete, size: 20),
            onPressed: () => provider.deleteColumn(column.id),
          ),
        ],
      ),
    );
  }

  Widget _buildCardItem(BoardCard card, BoardProvider provider) {
    return Draggable<BoardCard>(
      data: card,
      feedback: Material(
        child: _CardContent(card: card, onWatchComment: (_) {}),
      ),
      childWhenDragging: Opacity(
        opacity: 0.5,
        child: _CardContent(
          card: card,
          onWatchComment: (_) {},
        ),
      ),
      child: InkWell(
        onTap: () => _showCardDialog(context, card),
        child: _CardContent(
          card: card,
          onWatchComment: (card) => _showCommentDialog(context, card),
        ),
      ),
    );
  }

  Widget _buildAddColumnButton() {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: InkWell(
        onTap: () => _showColumnDialog(context),
        child: Container(
          width: 200,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey),
          ),
          child: const Center(
            child: Icon(Icons.add,
                size: 50, color: Color.fromRGBO(214, 214, 214, 1)),
          ),
        ),
      ),
    );
  }

  void _showColumnDialog(BuildContext context, [BoardColumn? column]) {
    final isEdit = column != null;
    final formKey = GlobalKey<FormState>();
    String title = column?.title ?? '';
    String color = column?.color ?? '#ffffff';
    final provider =
        Provider.of<BoardProvider>(context, listen: false); // Добавлено

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(isEdit ? 'Редактировать колонку' : 'Новая колонку'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: title,
                decoration: const InputDecoration(labelText: 'Название'),
                maxLength: 256,
                validator: (v) => v!.isEmpty ? 'Обязательное поле' : null,
                onSaved: (v) => title = v!,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                formKey.currentState!.save();
                final data = {
                  'workspaceName': provider.currentWorkspace!.name,
                  'title': title,
                  'color': color,
                };
                isEdit
                    ? provider.updateColumn(column.copyWith(title: title))
                    : provider.addColumn(data);
                Navigator.pop(dialogContext); // Используем dialogContext
              }
            },
            child: Text(isEdit ? 'Сохранить' : 'Создать'),
          ),
        ],
      ),
    );
  }

  void _showCardDialog(BuildContext context,
      [BoardCard? card, BoardColumn? column]) {
    final isEdit = card != null;
    final formKey = GlobalKey<FormState>();
    String title = card?.title ?? '';
    String content = card?.content ?? '';
    // Получаем провайдер из текущего контекста (до отображения диалога)
    final provider = Provider.of<BoardProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(isEdit ? 'Редактировать карточку' : 'Новая карточка'),
        content: Container(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  initialValue: title,
                  decoration: const InputDecoration(labelText: 'Заголовок'),
                  maxLength: 500,
                  validator: (v) => v!.isEmpty ? 'Обязательное поле' : null,
                  onSaved: (v) => title = v!,
                ),
                const SizedBox(height: 20),
                TextFormField(
                  initialValue: content,
                  decoration: const InputDecoration(labelText: 'Описание'),
                  maxLines: 3,
                  maxLength: 5000,
                  onSaved: (v) => content = v!,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                formKey.currentState!.save();
                final data = {
                  'title': title,
                  'content': content,
                  'boardColumnId': column?.id ?? card?.boardColumn.id,
                };

                if (isEdit) {
                  provider.updateCard(
                      card!.copyWith(title: title, content: content));
                } else {
                  provider.addCard(data);
                }
                Navigator.pop(dialogContext);
              }
            },
            child: Text(isEdit ? 'Сохранить' : 'Создать'),
          ),
        ],
      ),
    );
  }

  void _showCommentDialog(BuildContext context, BoardCard card) {
    final provider = context.read<BoardProvider>();
    showDialog(
      context: context,
      builder: (context) => ChangeNotifierProvider.value(
        value: provider,
        child: CommentDialog(card: card),
      ),
    );
  }

  Widget _buildAddCardButton(BoardColumn column) {
    return InkWell(
      onTap: () => _showCardDialog(context, null, column),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: const Color.fromRGBO(242, 196, 206, 1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add, size: 18, color: Color.fromRGBO(44, 43, 48, 1)),
            SizedBox(width: 8),
            Text(
              'Добавить карточку',
              style: TextStyle(color: Color.fromRGBO(44, 43, 48, 1)),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardContent extends StatelessWidget {
  final BoardCard card;
  final void Function(BoardCard card) onWatchComment;

  const _CardContent({
    required this.card,
    required this.onWatchComment,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color.fromRGBO(79, 79, 81, 1),
      margin: const EdgeInsets.only(bottom: 8),
      child: Container(
        width: 300,
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(card.title,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(card.content),
            const SizedBox(height: 8),
            if (card.executor != null)
              Row(
                children: [
                  const Icon(Icons.person, size: 16),
                  const SizedBox(width: 4),
                  Text(card.executor!.username),
                ],
              ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.timer, size: 16),
                const SizedBox(width: 4),
                Text(DateFormat('dd.MM.yyyy').format(card.deadline)),
              ],
            ),
            InkWell(
              onTap: () => onWatchComment(card),
              child: const Row(
                children: [
                  Icon(Icons.comment, size: 16),
                  SizedBox(width: 4),
                  Text('Комментарии'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CommentDialog extends StatefulWidget {
  final BoardCard card;

  const CommentDialog({
    super.key,
    required this.card,
  });

  @override
  State<CommentDialog> createState() => _CommentDialogState();
}

class _CommentDialogState extends State<CommentDialog> {
  final TextEditingController _controller = TextEditingController();
  int? _replyToId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<BoardProvider>();
      provider.loadComments(widget.card.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Комментарии: ${widget.card.title}'),
      content: SizedBox(
        width: 600,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Expanded(
              child: Consumer<BoardProvider>(
                builder: (context, provider, _) {
                  if (provider.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  return ListView.builder(
                    itemCount: provider.comments.length,
                    itemBuilder: (context, index) => _buildComment(
                      provider.comments[index],
                      provider,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: _replyToId != null
                          ? 'Ответ на комментарий...'
                          : 'Новый комментарий...',
                      border: OutlineInputBorder(),
                      counterText: '',
                    ),
                    maxLines: 3,
                    maxLength: 2000,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: () => _sendComment(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComment(Comment comment, BoardProvider provider) {
    final currentUser = getUser();
    final isAuthor = comment.user.id == currentUser.id;

    return Padding(
      padding:
          EdgeInsets.only(left: comment.replyToCommentId != null ? 20.0 : 0),
      child: Card(
        child: ListTile(
          title: Text(comment.content),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${comment.user.username}, '
                '${DateFormat('dd.MM.yyyy HH:mm').format(comment.createdAt)}',
              ),
              if (comment.replyToCommentId != null)
                Text(
                  'Ответ на комментарий #${comment.replyToCommentId}',
                  style: TextStyle(color: Colors.grey),
                ),
            ],
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.reply, size: 20),
                onPressed: () => setState(() => _replyToId = comment.id),
              ),
              if (isAuthor)
                IconButton(
                  icon: const Icon(Icons.delete, size: 20),
                  onPressed: () => provider.deleteComment(comment.id),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _sendComment() {
    if (_controller.text.isEmpty) return;
    final provider = context.read<BoardProvider>();
    provider.addComment(
      _controller.text,
      widget.card.id,
      _replyToId,
    );
    _controller.clear();
    setState(() => _replyToId = null);
  }
}
