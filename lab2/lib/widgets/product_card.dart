import 'package:flutter/material.dart';

import '../models/product.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({
    required this.product,
    required this.isFavorite,
    required this.onTap,
    required this.onFavoriteTap,
    super.key,
  });
  final Product product;
  final bool isFavorite;
  final VoidCallback onTap, onFavoriteTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: ColoredBox(
                    color: const Color(0xFFF6F4F3),
                    child: product.imageAsset.startsWith('http')
                        ? Image.network(product.imageAsset, fit: BoxFit.cover)
                        : Image.asset(product.imageAsset, fit: BoxFit.cover),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Material(
                    color: Colors.white.withValues(alpha: .94),
                    shape: const CircleBorder(),
                    child: IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: onFavoriteTap,
                      tooltip: isFavorite
                          ? 'Elimină din favorite'
                          : 'Adaugă la favorite',
                      icon: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: isFavorite
                            ? const Color(0xFFEF6265)
                            : const Color(0xFF202124),
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            product.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'ProductSans',
              fontWeight: FontWeight.w600,
              fontSize: 15,
              color: Color(0xFF202124),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            product.formattedPrice,
            style: const TextStyle(
              fontFamily: 'ProductSans',
              fontWeight: FontWeight.bold,
              fontSize: 17,
              color: Color(0xFF202124),
            ),
          ),
        ],
      ),
    ),
  );
}
