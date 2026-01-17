import 'package:flutter/material.dart';
import '../utils/constants.dart';

class CategoryFilter extends StatelessWidget {
  final String? selectedCategory;
  final Function(String?) onCategorySelected;

  const CategoryFilter({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FilterChip(
            label: const Text('All'),
            selected: selectedCategory == null,
            onSelected: (_) => onCategorySelected(null),
          ),
          const SizedBox(width: 10),
          FilterChip(
            label: const Text('Gift'),
            selected: selectedCategory == AppConstants.categoryGift,
            onSelected: (_) => onCategorySelected(AppConstants.categoryGift),
          ),
          const SizedBox(width: 10),
          FilterChip(
            label: const Text('Swap'),
            selected: selectedCategory == AppConstants.categorySwap,
            onSelected: (_) => onCategorySelected(AppConstants.categorySwap),
          ),
        ],
      ),
    );
  }
}