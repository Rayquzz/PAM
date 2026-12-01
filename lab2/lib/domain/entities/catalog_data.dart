import '../../models/product.dart';

class CatalogData {
  const CatalogData({
    required this.products,
    required this.categories,
    required this.storeName,
    required this.heroBanner,
    required this.newCollection,
    required this.topCollections,
    required this.categoryPromos,
  });
  final List<Product> products;
  final List<String> categories;
  final String storeName;
  final CatalogPromo heroBanner;
  final CatalogPromo newCollection;
  final List<CatalogPromo> topCollections;
  final List<CatalogPromo> categoryPromos;
}

class CatalogPromo {
  const CatalogPromo({
    required this.title,
    required this.imageUrl,
    this.label = '',
    this.action = '',
  });

  final String title;
  final String imageUrl;
  final String label;
  final String action;

  factory CatalogPromo.fromJson(Map<String, dynamic> json) => CatalogPromo(
    title: json['title'] as String? ?? '',
    imageUrl: json['imageUrl'] as String? ?? '',
    label: json['label'] as String? ?? '',
    action: json['action'] as String? ?? '',
  );
}
