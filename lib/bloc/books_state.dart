import '../domain/entities/book.dart';
import 'books_event.dart';

sealed class BooksState {}

class BooksLoadInProgress extends BooksState {}

class BooksLoadFailure extends BooksState {
  final String message;
  BooksLoadFailure(this.message);
}

class BooksLoadSuccess extends BooksState {
  final List<Book> allBooks;
  final Set<String> likedIds;
  final bool showOnlyFavorites;
  final String searchQuery;
  final BookCategory? selectedCategory;
  final BookSortOption sortOption;

  BooksLoadSuccess({
    required this.allBooks,
    required this.likedIds,
    this.showOnlyFavorites = false,
    this.searchQuery = '',
    this.selectedCategory,
    this.sortOption = BookSortOption.newest,
  });

  List<Book> get visibleBooks {
    final query = searchQuery.trim().toLowerCase();

    final filtered = allBooks.where((book) {
      if (showOnlyFavorites && !likedIds.contains(book.id)) {
        return false;
      }
      if (selectedCategory != null &&
          !book.categories.contains(selectedCategory)) {
        return false;
      }
      if (query.isNotEmpty && !book.title.toLowerCase().contains(query)) {
        return false;
      }
      return true;
    }).toList();

    switch (sortOption) {
      case BookSortOption.newest:
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case BookSortOption.titleAsc:
        filtered.sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
    }

    return filtered;
  }

  BooksLoadSuccess copyWith({
    List<Book>? allBooks,
    Set<String>? likedIds,
    bool? showOnlyFavorites,
    String? searchQuery,
    BookCategory? selectedCategory,
    bool clearCategory = false,
    BookSortOption? sortOption,
  }) {
    return BooksLoadSuccess(
      allBooks: allBooks ?? this.allBooks,
      likedIds: likedIds ?? this.likedIds,
      showOnlyFavorites: showOnlyFavorites ?? this.showOnlyFavorites,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategory:
          clearCategory ? null : (selectedCategory ?? this.selectedCategory),
      sortOption: sortOption ?? this.sortOption,
    );
  }
}