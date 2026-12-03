import '../domain/entities/book.dart';

enum BookSortOption {
  newest('Сначала новые'),
  titleAsc('По названию (А–Я)');

  final String label;
  const BookSortOption(this.label);
}

sealed class BooksEvent {}

class BooksStarted extends BooksEvent {
  final String uid;
  BooksStarted(this.uid);
}

class BooksFavoriteToggled extends BooksEvent {
  final String bookId;
  BooksFavoriteToggled(this.bookId);
}

class BooksFavoritesFilterToggled extends BooksEvent {}

class BooksSearchQueryChanged extends BooksEvent {
  final String query;
  BooksSearchQueryChanged(this.query);
}

class BooksCategoryFilterChanged extends BooksEvent {
  final BookCategory? category;
  BooksCategoryFilterChanged(this.category);
}

class BooksSortChanged extends BooksEvent {
  final BookSortOption sortOption;
  BooksSortChanged(this.sortOption);
}

class BookAdded extends BooksEvent {
  final Book book;
  BookAdded(this.book);
}

class BooksUpdated extends BooksEvent {
  final List<Book> books;
  BooksUpdated(this.books);
}

class FavoritesUpdated extends BooksEvent {
  final Set<String> favorites;
  FavoritesUpdated(this.favorites);
}

class BooksFailed extends BooksEvent {
  final String message;
  BooksFailed(this.message);
}