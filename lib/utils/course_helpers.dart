import 'package:flutter/material.dart';

/// Shared course categories, icons, and accent colors.
class CourseHelpers {
  static const List<String> categories = [
    'All',
    'Programming',
    'Mathematics',
    'Engineering',
    'Languages',
  ];

  static const List<String> courseOptions = [
    'Programming',
    'Mathematics',
    'Engineering',
    'Languages',
  ];

  static IconData iconFor(String course) {
    switch (course) {
      case 'Programming':
        return Icons.code_rounded;
      case 'Mathematics':
        return Icons.calculate_rounded;
      case 'Engineering':
        return Icons.engineering_rounded;
      case 'Languages':
        return Icons.translate_rounded;
      default:
        return Icons.menu_book_rounded;
    }
  }

  static Color colorFor(String course) {
    switch (course) {
      case 'Programming':
        return const Color(0xFF6257D9);
      case 'Mathematics':
        return const Color(0xFF0E8A7D);
      case 'Engineering':
        return const Color(0xFFD97724);
      case 'Languages':
        return const Color(0xFFC74A7E);
      default:
        return const Color(0xFF6257D9);
    }
  }
}
