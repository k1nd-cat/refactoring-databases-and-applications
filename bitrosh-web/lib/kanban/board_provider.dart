import 'package:flutter/foundation.dart';
import '../model/user_info.dart' as info;
import '../utils/localstorage_manager.dart';
import 'api_service.dart';
import 'model.dart';

class BoardProvider with ChangeNotifier {
  List<BoardColumn> _columns = [];
  List<BoardCard> _cards = [];
  bool _isLoading = false;
  String? _error;
  info.Workspace? _currentWorkspace;
  List<Comment> _comments = [];
  List<Comment> get comments => _comments;

  List<BoardColumn> get columns => _columns;
  List<BoardCard> get cards => _cards;
  bool get isLoading => _isLoading;
  String? get error => _error;
  info.Workspace? get currentWorkspace => _currentWorkspace;

  BoardProvider() {
    _initialize();
  }

  Future<void> _initialize() async {
    await _loadCurrentWorkspace();
    if (_currentWorkspace != null) {
      await loadColumns();
      await loadAllCards();
    }
  }

  Future<void> _loadCurrentWorkspace() async {
    try {
      final user = getUser();
      _currentWorkspace = user.currentWorkspace;
    } catch (e) {
      _handleError('Failed to load workspace: ${e.toString()}');
    }
  }

  Future<void> loadColumns() async {
    if (_currentWorkspace == null) return;

    _startLoading();
    try {
      _columns = await ApiService.getColumnsByWorkspace(_currentWorkspace!.name);
      _clearError();
    } catch (e) {
      _handleError('Failed to load columns: ${e.toString()}');
    } finally {
      _stopLoading();
    }
  }

  Future<void> loadAllCards() async {
    if (_currentWorkspace == null) return;

    _startLoading();
    try {
      _cards = await ApiService.getCardsByWorkspace(_currentWorkspace!.name);
      _clearError();
    } catch (e, stackTrace) {
      _handleError('Failed to load cards: ${e.toString()}');
      print(stackTrace);
    } finally {
      _stopLoading();
    }
  }

  Future<void> loadCardsForColumn(int columnId) async {
    _startLoading();
    try {
      final newCards = await ApiService.getCardsByColumn(columnId);
      _cards = _cards.where((c) => c.boardColumn.id != columnId).toList();
      _cards.addAll(newCards);
      _clearError();
    } catch (e) {
      _handleError('Failed to load cards: ${e.toString()}');
    } finally {
      _stopLoading();
    }
  }

  Future<void> addColumn(Map<String, dynamic> columnData) async {
    _startLoading();
    try {
      final newColumn = await ApiService.createColumn(columnData);
      _columns.add(newColumn);
      _clearError();
      notifyListeners();
    } catch (e) {
      _handleError('Failed to create column: ${e.toString()}');
    } finally {
      _stopLoading();
    }
  }

  Future<void> updateColumn(BoardColumn column) async {
    _startLoading();
    try {
      final updatedColumn = await ApiService.updateColumn(column.id, column);
      final index = _columns.indexWhere((c) => c.id == column.id);
      if (index != -1) {
        _columns[index] = updatedColumn;
        _clearError();
        notifyListeners();
      }
    } catch (e) {
      _handleError('Failed to update column: ${e.toString()}');
    } finally {
      _stopLoading();
    }
  }

  Future<void> deleteColumn(int columnId) async {
    _startLoading();
    try {
      await ApiService.deleteColumn(columnId);
      _columns.removeWhere((c) => c.id == columnId);
      _cards.removeWhere((c) => c.boardColumn.id == columnId);
      _clearError();
      notifyListeners();
    } catch (e, stackTrace) {
      _handleError('Failed to delete column: ${e.toString()}');
      print(stackTrace);
    } finally {
      _stopLoading();
    }
  }

  Future<void> addCard(Map<String, dynamic> cardData) async {
    _startLoading();
    try {
      final newCard = await ApiService.createCard(cardData);
      _cards.add(newCard);
      _updateColumnCardCount(newCard.boardColumn.id, 1);
      _clearError();
      notifyListeners();
    } catch (e) {
      _handleError('Failed to create card: ${e.toString()}');
    } finally {
      _stopLoading();
    }
  }

  Future<void> updateCard(BoardCard card) async {
    _startLoading();
    try {
      final updatedCard = await ApiService.updateCard(card.id, card.toUpdateJson());
      final index = _cards.indexWhere((c) => c.id == card.id);
      if (index != -1) {
        // Handle column change
        if (_cards[index].boardColumn.id != updatedCard.boardColumn.id) {
          _updateColumnCardCount(_cards[index].boardColumn.id, -1);
          _updateColumnCardCount(updatedCard.boardColumn.id, 1);
        }
        _cards[index] = updatedCard;
        _clearError();
        notifyListeners();
      }
    } catch (e, stackTrace) {
      _handleError('Failed to update card: ${e.toString()}');
      print(stackTrace);
    } finally {
      _stopLoading();
    }
  }

  Future<void> deleteCard(int cardId) async {
    _startLoading();
    try {
      final card = _cards.firstWhere((c) => c.id == cardId);
      await ApiService.deleteCard(cardId);
      _cards.removeWhere((c) => c.id == cardId);
      _updateColumnCardCount(card.boardColumn.id, -1);
      _clearError();
      notifyListeners();
    } catch (e) {
      _handleError('Failed to delete card: ${e.toString()}');
    } finally {
      _stopLoading();
    }
  }

  void _updateColumnCardCount(int columnId, int delta) {
    final index = _columns.indexWhere((c) => c.id == columnId);
    if (index != -1) {
      _columns[index] = _columns[index].copyWith(
          cardCount: _columns[index].cardCount + delta
      );
    }
  }

  Future<void> loadComments(int cardId) async {
    _startLoading();
    try {
      _comments = await ApiService.getCommentsListForCard(cardId);
      _clearError();
      notifyListeners();
    } catch (e) {
      _handleError('Ошибка загрузки комментариев: ${e.toString()}');
    } finally {
      _stopLoading();
    }
  }

  Future<void> addComment(String content, int cardId, [int? replyToCommentId]) async {
    // Validation according to backend CardCommentReqDto
    if (content.isEmpty) {
      _handleError('Текст комментария не может быть пустым');
      return;
    }
    if (cardId <= 0) {
      _handleError('Id карточки не может быть пустым');
      return;
    }

    _startLoading();
    try {
      final newComment = await ApiService.createCommentToCard(
        cardId,
        content,
        replyToCommentId,
      );
      _comments.add(newComment);
      _clearError();
      notifyListeners();
    } catch (e) {
      _handleError('Ошибка добавления комментария: ${e.toString()}');
    } finally {
      _stopLoading();
    }
  }

  Future<void> deleteComment(int commentId) async {
    _startLoading();
    try {
      await ApiService.deleteCommentToCard(commentId);
      _comments.removeWhere((c) => c.id == commentId);
      _clearError();
      notifyListeners();
    } catch (e) {
      _handleError('Ошибка удаления комментария: ${e.toString()}');
    } finally {
      _stopLoading();
    }
  }

  void _startLoading() {
    _isLoading = true;
    notifyListeners();
  }

  void _stopLoading() {
    _isLoading = false;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
  }

  void _handleError(String message) {
    _error = message;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}

// Добавьте метод copyWith в модель BoardColumn
extension BoardColumnExtensions on BoardColumn {
  BoardColumn copyWith({
    int? id,
    info.Workspace? workspace,
    String? title,
    int? level,
    String? color,
    int? cardCount,
  }) {
    return BoardColumn(
      id: id ?? this.id,
      workspace: workspace ?? this.workspace,
      title: title ?? this.title,
      level: level ?? this.level,
      color: color ?? this.color,
      cardCount: cardCount ?? this.cardCount,
    );
  }
}