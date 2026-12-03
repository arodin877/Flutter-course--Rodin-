import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/books_repository.dart';
import '../domain/entities/book.dart';
import 'books_event.dart';
import 'books_state.dart';

class BooksBloc extends Bloc<BooksEvent, BooksState> {
  final BooksRepository _repository;
  StreamSubscription<List<Book>>? _booksSub;
  StreamSubscription<Set<String>>? _favoritesSub;
  String? _currentUid;

  BooksBloc({required BooksRepository repository})
      : _repository = repository,
        super(BooksLoadInProgress()) {
    on<BooksStarted>(_onStarted);
    on<BooksUpdated>(_onBooksUpdated);
    on<FavoritesUpdated>(_onFavoritesUpdated);
    on<BooksFailed>(_onBooksFailed);
    on<BooksFavoriteToggled>(_onFavoriteToggled);
    on<BooksFavoritesFilterToggled>(_onFavoritesFilterToggled);
    on<BooksSearchQueryChanged>(_onSearchQueryChanged);
    on<BooksCategoryFilterChanged>(_onCategoryFilterChanged);
    on<BooksSortChanged>(_onSortChanged);
    on<BookAdded>(_onBookAdded);
  }

  Future<void> _onStarted(
    BooksStarted event,
    Emitter<BooksState> emit,
  ) async {
    _currentUid = event.uid;
    emit(BooksLoadInProgress());

    await _booksSub?.cancel();
    await _favoritesSub?.cancel();

    _booksSub = _repository.watchBooks().listen(
      (books) => add(BooksUpdated(books)),
      onError: (error) =>
          add(BooksFailed('Не удалось загрузить каталог: $error')),
    );

    _favoritesSub = _repository.watchUserFavorites(event.uid).listen(
      (favorites) => add(FavoritesUpdated(favorites)),
      onError: (_) {},
    );
  }

  void _onBooksUpdated(BooksUpdated event, Emitter<BooksState> emit) {
    final current = state;
    if (current is BooksLoadSuccess) {
      emit(current.copyWith(allBooks: event.books));
    } else {
      emit(BooksLoadSuccess(allBooks: event.books, likedIds: const {}));
    }
  }

  void _onFavoritesUpdated(FavoritesUpdated event, Emitter<BooksState> emit) {
    final current = state;
    if (current is BooksLoadSuccess) {
      emit(current.copyWith(likedIds: event.favorites));
    }
  }

  void _onBooksFailed(BooksFailed event, Emitter<BooksState> emit) {
    emit(BooksLoadFailure(event.message));
  }

  Future<void> _onFavoriteToggled(
    BooksFavoriteToggled event,
    Emitter<BooksState> emit,
  ) async {
    final current = state;
    final uid = _currentUid;
    if (current is! BooksLoadSuccess || uid == null) return;

    final isLiked = current.likedIds.contains(event.bookId);
    final updatedLikes = Set<String>.from(current.likedIds);
    if (isLiked) {
      updatedLikes.remove(event.bookId);
    } else {
      updatedLikes.add(event.bookId);
    }
    emit(current.copyWith(likedIds: updatedLikes));

    await _repository.toggleFavorite(
      uid: uid,
      bookId: event.bookId,
      isCurrentlyLiked: isLiked,
    );
  }

  void _onFavoritesFilterToggled(
    BooksFavoritesFilterToggled event,
    Emitter<BooksState> emit,
  ) {
    final current = state;
    if (current is BooksLoadSuccess) {
      emit(current.copyWith(showOnlyFavorites: !current.showOnlyFavorites));
    }
  }

  void _onSearchQueryChanged(
    BooksSearchQueryChanged event,
    Emitter<BooksState> emit,
  ) {
    final current = state;
    if (current is BooksLoadSuccess) {
      emit(current.copyWith(searchQuery: event.query));
    }
  }

  void _onCategoryFilterChanged(
    BooksCategoryFilterChanged event,
    Emitter<BooksState> emit,
  ) {
    final current = state;
    if (current is BooksLoadSuccess) {
      emit(
        current.copyWith(
          selectedCategory: event.category,
          clearCategory: event.category == null,
        ),
      );
    }
  }

  void _onSortChanged(
    BooksSortChanged event,
    Emitter<BooksState> emit,
  ) {
    final current = state;
    if (current is BooksLoadSuccess) {
      emit(current.copyWith(sortOption: event.sortOption));
    }
  }

  Future<void> _onBookAdded(
    BookAdded event,
    Emitter<BooksState> emit,
  ) async {
    await _repository.addBook(event.book);
  }

  @override
  Future<void> close() async {
    await _booksSub?.cancel();
    await _favoritesSub?.cancel();
    return super.close();
  }
}