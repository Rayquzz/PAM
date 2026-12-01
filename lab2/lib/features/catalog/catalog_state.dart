import '../../models/product.dart';
import '../../domain/entities/catalog_data.dart';

enum CatalogStatus { loading, success, empty, error }

enum ProductSort { recommended, priceLowToHigh, priceHighToLow, name }

class CatalogState {
  const CatalogState({
    this.status = CatalogStatus.loading,
    this.products = const [],
    this.categories = const ['All'],
    this.query = '',
    this.selectedCategory = 'All',
    this.sort = ProductSort.recommended,
    this.favoritesOnly = false,
    this.favoriteIds = const {},
    this.catalogData,
    this.errorMessage,
  });
  final CatalogStatus status;
  final List<Product> products;
  final List<String> categories;
  final String query, selectedCategory;
  final ProductSort sort;
  final bool favoritesOnly;
  final Set<String> favoriteIds;
  final String? errorMessage;
  final CatalogData? catalogData;

  List<Product> get visibleProducts {
    final q = query.trim().toLowerCase();
    final result = products
        .where(
          (product) =>
              (q.isEmpty || product.name.toLowerCase().contains(q)) &&
              (selectedCategory == 'All' ||
                  product.category.toLowerCase() ==
                      selectedCategory.toLowerCase()) &&
              (!favoritesOnly || favoriteIds.contains(product.id)),
        )
        .toList();
    switch (sort) {
      case ProductSort.priceLowToHigh:
        result.sort((a, b) => a.price.compareTo(b.price));
        break;
      case ProductSort.priceHighToLow:
        result.sort((a, b) => b.price.compareTo(a.price));
        break;
      case ProductSort.name:
        result.sort((a, b) => a.name.compareTo(b.name));
        break;
      case ProductSort.recommended:
        break;
    }
    return result;
  }

  CatalogState copyWith({
    CatalogStatus? status,
    List<Product>? products,
    List<String>? categories,
    String? query,
    String? selectedCategory,
    ProductSort? sort,
    bool? favoritesOnly,
    Set<String>? favoriteIds,
    CatalogData? catalogData,
    String? errorMessage,
  }) => CatalogState(
    status: status ?? this.status,
    products: products ?? this.products,
    categories: categories ?? this.categories,
    query: query ?? this.query,
    selectedCategory: selectedCategory ?? this.selectedCategory,
    sort: sort ?? this.sort,
    favoritesOnly: favoritesOnly ?? this.favoritesOnly,
    favoriteIds: favoriteIds ?? this.favoriteIds,
    catalogData: catalogData ?? this.catalogData,
    errorMessage: errorMessage,
  );
}
