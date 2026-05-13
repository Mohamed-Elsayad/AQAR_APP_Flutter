import 'package:flutter/material.dart';

enum ListingCategory { forRent, forSale }

class ListingCategorySelector extends StatelessWidget {
  final ListingCategory selectedCategory;
  final ValueChanged<ListingCategory> onCategoryChanged;

  const ListingCategorySelector({
    super.key,
    required this.selectedCategory,
    required this.onCategoryChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Listing Category',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _CategoryCard(
                title: 'For Rent',
                icon: Icons.vpn_key_rounded,
                isSelected: selectedCategory == ListingCategory.forRent,
                onTap: () => onCategoryChanged(ListingCategory.forRent),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _CategoryCard(
                title: 'For Sale',
                icon: Icons.local_offer_rounded, // Similar to the tag icon
                isSelected: selectedCategory == ListingCategory.forSale,
                onTap: () => onCategoryChanged(ListingCategory.forSale),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.title,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? primaryColor : Colors.grey.shade200,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            if (isSelected)
              BoxShadow(
                color: primaryColor.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? primaryColor : Colors.blueGrey.shade400,
              size: 28,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                color: isSelected ? Colors.black87 : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
