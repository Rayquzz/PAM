import 'package:flutter/material.dart';

class ProductColor {
  const ProductColor({
    required this.id,
    required this.name,
    required this.value,
  });
  final String id;
  final String name;
  final String value;
  Color get color =>
      Color(int.parse('FF' + value.replaceFirst('#', ''), radix: 16));

  factory ProductColor.fromJson(Map<String, dynamic> json) => ProductColor(
    id: json['id'] as String? ?? '',
    name: json['name'] as String? ?? '',
    value: json['value'] as String? ?? '#CCCCCC',
  );
}

class ProductReview {
  const ProductReview({
    required this.author,
    required this.text,
    required this.rating,
    required this.createdAtLabel,
    required this.avatarUrl,
  });
  final String author;
  final String text;
  final double rating;
  final String createdAtLabel;
  final String avatarUrl;

  factory ProductReview.fromJson(Map<String, dynamic> json) => ProductReview(
    author: json['author'] as String? ?? 'Client',
    text: json['text'] as String? ?? '',
    rating: (json['rating'] as num?)?.toDouble() ?? 0,
    createdAtLabel: json['createdAtLabel'] as String? ?? '',
    avatarUrl: json['avatarUrl'] as String? ?? '',
  );
}

class RatingBreakdown {
  const RatingBreakdown({required this.stars, required this.percentage});
  final int stars;
  final int percentage;

  factory RatingBreakdown.fromJson(Map<String, dynamic> json) =>
      RatingBreakdown(
        stars: (json['stars'] as num?)?.toInt() ?? 0,
        percentage: (json['percentage'] as num?)?.toInt() ?? 0,
      );
}

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.currency,
    required this.imageAsset,
    required this.category,
    this.description = '',
    this.rating = 0,
    this.ratingCount = 0,
    this.reviewCount = 0,
    this.colors = const [],
    this.sizes = const ['S', 'M', 'L'],
    this.unavailableSizes = const {},
    this.selectedColorId,
    this.selectedSize = 'L',
    this.isFavorite = false,
    this.reviews = const [],
    this.ratingBreakdown = const [],
    this.similarProducts = const [],
    this.galleryAssets = const [],
  });

  final String id, name, currency, imageAsset, category, description;
  final double price, rating;
  final int ratingCount, reviewCount;
  final List<ProductColor> colors;
  final List<String> sizes;
  final Set<String> unavailableSizes;
  final String? selectedColorId;
  final String selectedSize;
  final bool isFavorite;
  final List<ProductReview> reviews;
  final List<RatingBreakdown> ratingBreakdown;
  final List<Product> similarProducts;
  final List<String> galleryAssets;

  factory Product.fromJson(
    Map<String, dynamic> json, {
    required String imageAsset,
    required String category,
    Map<String, dynamic>? detail,
    List<String> galleryAssets = const [],
  }) {
    final data = {...json, if (detail != null) ...detail};
    final colorJson = data['availableColors'] as List<dynamic>? ?? const [];
    final sizeJson =
        data['availableSizes'] as List<dynamic>? ?? const ['S', 'M', 'L'];
    final availability =
        data['sizeAvailability'] as Map<String, dynamic>? ?? {};
    final reviewJson = data['reviews'] as List<dynamic>? ?? const [];
    final actions = data['actions'] as Map<String, dynamic>? ?? const {};
    final breakdownJson = data['ratingBreakdown'] as List<dynamic>? ?? const [];
    final similarJson = data['similarProducts'] as List<dynamic>? ?? const [];
    return Product(
      id: data['id'] as String? ?? '',
      name: data['name'] as String? ?? 'Product',
      price: (data['price'] as num?)?.toDouble() ?? 0,
      currency: data['currency'] as String? ?? 'USD',
      imageAsset: imageAsset,
      category: data['category'] as String? ?? category,
      description: data['description'] as String? ?? '',
      rating: (data['rating'] as num?)?.toDouble() ?? 0,
      ratingCount: (data['ratingCount'] as num?)?.toInt() ?? 0,
      reviewCount: (data['reviewCount'] as num?)?.toInt() ?? 0,
      colors: colorJson
          .map((item) => ProductColor.fromJson(item as Map<String, dynamic>))
          .toList(),
      sizes: sizeJson.map((item) => item.toString()).toList(),
      unavailableSizes: availability.entries
          .where((entry) => entry.value == false)
          .map((entry) => entry.key)
          .toSet(),
      selectedColorId: data['selectedColor'] as String?,
      selectedSize: data['selectedSize'] as String? ?? 'L',
      isFavorite:
          actions['isFavorite'] as bool? ??
          data['isFavorite'] as bool? ??
          false,
      reviews: reviewJson
          .map((item) => ProductReview.fromJson(item as Map<String, dynamic>))
          .toList(),
      ratingBreakdown: breakdownJson
          .map((item) => RatingBreakdown.fromJson(item as Map<String, dynamic>))
          .toList(),
      similarProducts: similarJson.map((item) {
        final similar = item as Map<String, dynamic>;
        return Product.fromJson(
          similar,
          imageAsset: similar['imageUrl'] as String? ?? imageAsset,
          category: category,
        );
      }).toList(),
      galleryAssets: galleryAssets,
    );
  }

  String get formattedPrice {
    final symbol = currency == 'USD' ? r'$' : currency;
    return symbol + ' ' + price.toStringAsFixed(2);
  }
}
