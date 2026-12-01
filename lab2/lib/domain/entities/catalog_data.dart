import '../../models/product.dart';

class CatalogData {
  const CatalogData({required this.products, required this.categories});
  final List<Product> products;
  final List<String> categories;
}
