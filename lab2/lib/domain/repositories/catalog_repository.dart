import '../entities/catalog_data.dart';

abstract class CatalogRepository {
  Future<CatalogData> loadCatalog();
}
