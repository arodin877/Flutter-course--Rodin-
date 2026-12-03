import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/books_bloc.dart';
import '../../bloc/books_event.dart';
import '../../bloc/books_state.dart';
import '../../domain/entities/book.dart';
import '../widgets/add_book_sheet.dart';
import '../widgets/book_card.dart';
import 'book_details_screen.dart';

class CatalogScreen extends StatefulWidget {
  final String uid;

  const CatalogScreen({super.key, required this.uid});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openAddSheet(BuildContext context) {
    final bloc = context.read<BooksBloc>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: const AddBookSheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BooksBloc, BooksState>(
      builder: (context, state) {
        final success = state is BooksLoadSuccess ? state : null;
        final visibleBooks = success?.visibleBooks ?? const <Book>[];
        final totalCount = success?.allBooks.length ?? 0;
        final likedCount = success?.likedIds.length ?? 0;
        final showOnlyFavorites = success?.showOnlyFavorites ?? false;
        final selectedCategory = success?.selectedCategory;
        final sortOption = success?.sortOption ?? BookSortOption.newest;

        return Scaffold(
          backgroundColor: const Color(0xFFF5F5F5),
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
                  color: Colors.white,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Каталог книг',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A1A1A),
                            ),
                          ),
                          Row(
                            children: [
                              IconButton(
                                onPressed: () => _openAddSheet(context),
                                icon: const Icon(Icons.add),
                                tooltip: 'Добавить книгу',
                              ),
                              IconButton(
                                onPressed: () async {
                                  await FirebaseAuth.instance.signOut();
                                },
                                icon: const Icon(Icons.logout),
                                tooltip: 'Выйти',
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$totalCount книг · В избранном: $likedCount',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _searchController,
                        onChanged: (value) {
                          context
                              .read<BooksBloc>()
                              .add(BooksSearchQueryChanged(value));
                        },
                        decoration: InputDecoration(
                          hintText: 'Поиск по названию...',
                          prefixIcon: const Icon(Icons.search, size: 20),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear, size: 18),
                                  onPressed: () {
                                    _searchController.clear();
                                    context
                                        .read<BooksBloc>()
                                        .add(BooksSearchQueryChanged(''));
                                  },
                                )
                              : null,
                          isDense: true,
                          filled: true,
                          fillColor: const Color(0xFFF5F5F5),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          FilterChip(
                            label: const Text('Только избранные'),
                            avatar: Icon(
                              Icons.favorite,
                              size: 16,
                              color: showOnlyFavorites
                                  ? const Color(0xFFE53935)
                                  : Colors.grey,
                            ),
                            selected: showOnlyFavorites,
                            selectedColor: const Color(0xFFE8F4F0),
                            onSelected: (_) {
                              context
                                  .read<BooksBloc>()
                                  .add(BooksFavoritesFilterToggled());
                            },
                          ),
                          const Spacer(),
                          DropdownButton<BookSortOption>(
                            value: sortOption,
                            underline: const SizedBox.shrink(),
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF1A1A1A),
                            ),
                            items: BookSortOption.values.map((option) {
                              return DropdownMenuItem(
                                value: option,
                                child: Text(option.label),
                              );
                            }).toList(),
                            onChanged: (value) {
                              if (value != null) {
                                context
                                    .read<BooksBloc>()
                                    .add(BooksSortChanged(value));
                              }
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: ChoiceChip(
                                label: const Text('Все'),
                                selected: selectedCategory == null,
                                selectedColor: const Color(0xFFE8F4F0),
                                onSelected: (_) {
                                  context
                                      .read<BooksBloc>()
                                      .add(BooksCategoryFilterChanged(null));
                                },
                              ),
                            ),
                            ...BookCategory.values.map((category) {
                              return Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: ChoiceChip(
                                  label: Text(category.label),
                                  selected: selectedCategory == category,
                                  selectedColor: const Color(0xFFE8F4F0),
                                  onSelected: (_) {
                                    context.read<BooksBloc>().add(
                                          BooksCategoryFilterChanged(category),
                                        );
                                  },
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: switch (state) {
                    BooksLoadInProgress() =>
                      const Center(child: CircularProgressIndicator()),
                    BooksLoadFailure(:final message) => Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                message,
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.red),
                              ),
                              const SizedBox(height: 12),
                              ElevatedButton(
                                onPressed: () {
                                  context
                                      .read<BooksBloc>()
                                      .add(BooksStarted(widget.uid));
                                },
                                child: const Text('Обновить'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    BooksLoadSuccess() => visibleBooks.isEmpty
                        ? Center(
                            child: Text(
                              showOnlyFavorites
                                  ? 'В избранном пока пусто'
                                  : 'Ничего не нашлось',
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: visibleBooks.length,
                            itemBuilder: (context, index) {
                              final book = visibleBooks[index];
                              final isLiked =
                                  success!.likedIds.contains(book.id);
                              return BookCard(
                                book: book,
                                isLiked: isLiked,
                                onLikeTap: () {
                                  context
                                      .read<BooksBloc>()
                                      .add(BooksFavoriteToggled(book.id));
                                },
                                onTap: () {
                                  final bloc = context.read<BooksBloc>();
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => BlocProvider.value(
                                        value: bloc,
                                        child: BookDetailsScreen(book: book),
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}