import 'package:flutter/foundation.dart';

class ExpenseCategoryProvider extends ChangeNotifier {
  final List<String> _categories = [
    'Utilities',
    'Maintenance',
    'Stationery',
    'Staff Expenses',
    'Transport',
    'Other',
  ];

  List<String> get categories => List.unmodifiable(_categories);

  bool addCategory(String name) {
    final value = name.trim();

    if (value.isEmpty || _containsCategory(value)) {
      return false;
    }

    _categories.add(value);
    notifyListeners();
    return true;
  }

  bool updateCategory(int index, String name) {
    final value = name.trim();

    if (index < 0 || index >= _categories.length || value.isEmpty) {
      return false;
    }

    if (_categories[index] == 'Other') return false;

    if (_categories.asMap().entries.any(
      (entry) =>
          entry.key != index &&
          entry.value.toLowerCase() == value.toLowerCase(),
    )) {
      return false;
    }

    _categories[index] = value;
    notifyListeners();
    return true;
  }

  bool deleteCategory(int index) {
    if (index < 0 || index >= _categories.length) return false;

    // Other is required by the special reason field.
    if (_categories[index] == 'Other') return false;

    _categories.removeAt(index);
    notifyListeners();
    return true;
  }

  bool _containsCategory(String name) {
    return _categories.any(
      (category) => category.toLowerCase() == name.toLowerCase(),
    );
  }
}
