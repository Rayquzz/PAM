import '../entities/catalog_data.dart';
import '../repositories/catalog_repository.dart';

class LoadCatalog {
  const LoadCatalog(this.repository);
  final CatalogRepository repository;
  Future<CatalogData> call() => repository.loadCatalog();
}
