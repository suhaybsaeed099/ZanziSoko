enum ZanzibarIsland { unguja, pemba }

enum ListingCategory {
  properties,
  electronics,
  vehicles,
  furniture,
  fashion,
  other,
}

enum ItemCondition { brandNew, used }

enum Currency { tzs, usd }

class Listing {
  const Listing({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.currency,
    required this.category,
    required this.condition,
    required this.island,
    required this.district,
    required this.sellerId,
    required this.sellerName,
    required this.sellerPhone,
    required this.imageUrls,
    required this.createdAt,
    this.isSold = false,
    this.latitude,
    this.longitude,
  });

  final String id;
  final String title;
  final String description;
  final double price;
  final Currency currency;
  final ListingCategory category;
  final ItemCondition condition;
  final ZanzibarIsland island;
  final String district;
  final String sellerId;
  final String sellerName;
  final String sellerPhone;
  final List<String> imageUrls;
  final DateTime createdAt;
  final bool isSold;
  final double? latitude;
  final double? longitude;

  String get formattedPrice {
    final int rounded = price.round();
    final String withCommas = rounded.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
    return currency == Currency.tzs ? 'TZS $withCommas' : 'USD \$$withCommas';
  }

  Listing copyWith({
    String? title,
    String? description,
    double? price,
    Currency? currency,
    ListingCategory? category,
    ItemCondition? condition,
    ZanzibarIsland? island,
    String? district,
    List<String>? imageUrls,
    bool? isSold,
    double? latitude,
    double? longitude,
  }) {
    return Listing(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      price: price ?? this.price,
      currency: currency ?? this.currency,
      category: category ?? this.category,
      condition: condition ?? this.condition,
      island: island ?? this.island,
      district: district ?? this.district,
      sellerId: sellerId,
      sellerName: sellerName,
      sellerPhone: sellerPhone,
      imageUrls: imageUrls ?? this.imageUrls,
      createdAt: createdAt,
      isSold: isSold ?? this.isSold,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }
}
