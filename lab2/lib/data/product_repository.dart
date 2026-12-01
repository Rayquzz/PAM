import 'datasources/catalog_api.dart';
import '../domain/entities/catalog_data.dart';
import '../domain/repositories/catalog_repository.dart';
import '../models/product.dart';

class ProductRepository implements CatalogRepository {
  ProductRepository({CatalogApi? api}) : _api = api ?? CatalogApi();
  final CatalogApi _api;

  @override
  Future<CatalogData> loadCatalog() async {
    final feed = await _api.getFeed();
    final details = await _api.getDetails();
    final categories = (feed['categories'] as List<dynamic>? ?? const [])
        .map((item) => (item as Map<String, dynamic>)['name'] as String? ?? '')
        .where((name) => name.isNotEmpty)
        .toList();
    final detailProduct = details['product'] as Map<String, dynamic>? ?? {};
    final detailId = detailProduct['id'] as String?;
    final source = <Map<String, dynamic>>[
      ..._maps(feed['featureProducts']),
      ..._maps(feed['recommended']),
    ];
    final seen = <String>{};
    final products = <Product>[];
    for (final item in source) {
      final id = item['id'] as String? ?? '';
      if (id.isEmpty || !seen.add(id)) continue;
      final image = item['imageUrl'] as String? ?? _imageFor(id);
      products.add(
        Product.fromJson(
          item,
          imageAsset: image,
          category: item['category'] as String? ?? 'Women',
          detail: id == detailId ? detailProduct : null,
          galleryAssets: id == detailId
              ? _stringList(detailProduct['galleryImageUrls'], fallback: image)
              : [image],
        ),
      );
    }
    return CatalogData(
      products: products,
      categories: ['All', ...categories],
      storeName: feed['storeName'] as String? ?? 'GemStore',
      heroBanner: CatalogPromo.fromJson(
        (feed['heroBanner'] as Map<String, dynamic>?) ?? const {},
      ),
      newCollection: CatalogPromo.fromJson(
        (feed['newCollection'] as Map<String, dynamic>?) ?? const {},
      ),
      topCollections: _promos(feed['topCollections']),
      categoryPromos: _promos(feed['categoryPromos']),
    );
  }

  static List<Map<String, dynamic>> _maps(dynamic value) => value is List
      ? value.whereType<Map<String, dynamic>>().toList()
      : const [];

  static List<CatalogPromo> _promos(dynamic value) =>
      _maps(value)
          .map(CatalogPromo.fromJson)
          .where((promo) => promo.imageUrl.isNotEmpty)
          .toList();

  static List<String> _stringList(dynamic value, {required String fallback}) {
    final values = value is List
        ? value.whereType<String>().toList()
        : <String>[];
    return values.isEmpty ? [fallback] : values;
  }

  static String _imageFor(String id) =>
      const {
        'p001': 'assets/images/1.png',
        'p002': 'assets/images/2.png',
        'p003': 'assets/images/3.png',
      }[id] ??
      'assets/images/1.png';
}
