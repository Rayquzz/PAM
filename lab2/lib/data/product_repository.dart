import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/product.dart';

class ProductRepository {
  Future<CatalogData> loadCatalog() async {
    final contents = await rootBundle.loadString('assets/data/catalog.json');
    final root = jsonDecode(contents) as Map<String, dynamic>;
    final home = root['homePage'] as Map<String, dynamic>;
    final categories = (home['categories'] as List<dynamic>? ?? const [])
        .map((item) => (item as Map<String, dynamic>)['name'] as String? ?? '')
        .where((name) => name.isNotEmpty)
        .toList();
    final detailProduct =
        (root['productPage'] as Map<String, dynamic>?)?['product']
            as Map<String, dynamic>? ??
        const <String, dynamic>{};
    final detailId = detailProduct['id'] as String?;
    final source = <Map<String, dynamic>>[
      ..._maps(home['featureProducts']),
      ..._maps(home['categoryProducts']),
    ];
    final seen = <String>{};
    final products = <Product>[];
    for (final item in source) {
      final id = item['id'] as String? ?? '';
      if (id.isEmpty || !seen.add(id)) continue;
      final image = item['imageAsset'] as String? ?? _imageFor(id);
      products.add(
        Product.fromJson(
          item,
          imageAsset: image,
          category: item['category'] as String? ?? 'Women',
          detail: id == detailId ? detailProduct : null,
          galleryAssets: id == detailId
              ? const ['assets/images/11.png']
              : [image],
        ),
      );
    }
    return CatalogData(products: products, categories: ['All', ...categories]);
  }

  static List<Map<String, dynamic>> _maps(dynamic value) => value is List
      ? value.whereType<Map<String, dynamic>>().toList()
      : const [];

  static String _imageFor(String id) =>
      const {
        'p001': 'assets/images/1.png',
        'p002': 'assets/images/2.png',
        'p003': 'assets/images/3.png',
      }[id] ??
      'assets/images/1.png';
}

class CatalogData {
  const CatalogData({required this.products, required this.categories});
  final List<Product> products;
  final List<String> categories;
}
