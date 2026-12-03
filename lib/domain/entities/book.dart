import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

enum BookCategory {
  novel('Роман', Icons.auto_stories),
  mystic('Мистика', Icons.auto_awesome),
  classic('Классика', Icons.account_balance),
  drama('Драма', Icons.theater_comedy),
  poem('Поэма', Icons.history_edu),
  epic('Роман-эпопея', Icons.public);

  final String label;
  final IconData icon;
  const BookCategory(this.label, this.icon);
}

class Book {
  final String id;
  final String title;
  final String author;
  final int year;
  final List<BookCategory> categories;
  final String? description;
  final Color coverColor;
  final DateTime createdAt;

  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.year,
    required this.categories,
    this.description,
    required this.coverColor,
    required this.createdAt,
  });

  factory Book.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};
    final hexColor = (data['coverColor'] ?? '2E7D6F')
        .toString()
        .replaceAll('#', '');

    final rawList = (data['categories'] as List?) ?? [];
    final parsedCategories = rawList
        .map(
          (item) => BookCategory.values.firstWhere(
            (e) => e.name == item.toString(),
            orElse: () => BookCategory.novel,
          ),
        )
        .toList();

    final rawDate = data['createdAt'];
    DateTime parsedDate = DateTime.fromMillisecondsSinceEpoch(0);
    if (rawDate is Timestamp) {
      parsedDate = rawDate.toDate();
    } else if (rawDate is String) {
      parsedDate = DateTime.tryParse(rawDate) ?? parsedDate;
    }

    return Book(
      id: doc.id,
      title: (data['title'] ?? '').toString(),
      author: (data['author'] ?? 'Неизвестный автор').toString(),
      year: int.tryParse((data['year'] ?? 2026).toString()) ?? 2026,
      categories: parsedCategories.isEmpty
          ? [BookCategory.novel]
          : parsedCategories,
      description: data['description']?.toString(),
      coverColor: Color(int.tryParse('FF$hexColor', radix: 16) ?? 0xFF2E7D6F),
      createdAt: parsedDate,
    );
  }

  Map<String, dynamic> toJson() {
    final hexColor = coverColor
        .toARGB32()
        .toRadixString(16)
        .padLeft(8, '0')
        .substring(2)
        .toUpperCase();

    return {
      'title': title,
      'author': author,
      'year': year,
      'categories': categories.map((e) => e.name).toList(),
      'description': description ?? '',
      'coverColor': hexColor,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}