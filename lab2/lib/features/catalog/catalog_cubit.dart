import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/product_repository.dart';
import '../../domain/usecases/load_catalog.dart';
import 'catalog_state.dart';

class CatalogCubit extends Cubit<CatalogState> {
  CatalogCubit(ProductRepository repository)
    : _loadCatalog = LoadCatalog(repository),
      super(const CatalogState());
  final LoadCatalog _loadCatalog;

  Future<void> load() async {
    emit(state.copyWith(status: CatalogStatus.loading));
    try {
      final data = await _loadCatalog();
      final favorites = data.products
          .where((p) => p.isFavorite)
          .map((p) => p.id)
          .toSet();
      final next = state.copyWith(
        status: CatalogStatus.success,
        products: data.products,
        categories: data.categories,
        favoriteIds: favorites,
        catalogData: data,
      );
      emit(
        next.copyWith(
          status: next.visibleProducts.isEmpty
              ? CatalogStatus.empty
              : CatalogStatus.success,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: CatalogStatus.error,
          errorMessage:
              'Nu am putut încărca produsele din serviciul Web. Verifică internetul și încearcă din nou. ($error)',
        ),
      );
    }
  }

  void search(String value) => _update(state.copyWith(query: value));
  void selectCategory(String value) =>
      _update(state.copyWith(selectedCategory: value));
  void selectSort(ProductSort value) => _update(state.copyWith(sort: value));
  void toggleFavoritesOnly() =>
      _update(state.copyWith(favoritesOnly: !state.favoritesOnly));

  void toggleFavorite(String id) {
    final ids = Set<String>.from(state.favoriteIds);
    if (!ids.add(id)) ids.remove(id);
    _update(state.copyWith(favoriteIds: ids));
  }

  void _update(CatalogState next) => emit(
    next.copyWith(
      status: next.visibleProducts.isEmpty
          ? CatalogStatus.empty
          : CatalogStatus.success,
    ),
  );
}
