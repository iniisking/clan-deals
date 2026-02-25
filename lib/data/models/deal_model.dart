import '../../domain/entities/deal.dart';

class DealModel extends Deal {
  const DealModel({
    required super.id,
    required super.name,
    super.imageUrl,
    required super.price,
    super.description,
    super.source,
    super.link,
    super.oldPrice,
    super.category,
    super.gender,
  });

  factory DealModel.fromJson(Map<String, dynamic> json) {
    final id = json['id']?.toString() ?? '';
    final name = json['name']?.toString() ?? '';
    final imageUrl = json['image']?.toString();
    final price = _parsePrice(json['price']?.toString() ?? '0');
    final description = json['description']?.toString();
    final source = json['source']?.toString();
    final link = json['link']?.toString();
    final oldPrice = json['old_price']?.toString();
    final category = json['category'] is int
        ? json['category'] as int
        : (json['category'] is num ? (json['category'] as num).toInt() : null);
    final gender = json['gender'] is int
        ? json['gender'] as int
        : (json['gender'] is num ? (json['gender'] as num).toInt() : null);

    return DealModel(
      id: id,
      name: name,
      imageUrl: imageUrl,
      price: price,
      description: description,
      source: source,
      link: link,
      oldPrice: oldPrice,
      category: category,
      gender: gender,
    );
  }

  static double _parsePrice(String value) {
    final digits = value.replaceAll(RegExp(r'[^\d.]'), '');
    return double.tryParse(digits) ?? 0.0;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'image': imageUrl,
        'price': price,
        'description': description,
        'source': source,
        'link': link,
        'old_price': oldPrice,
        'category': category,
        'gender': gender,
      };

  Deal toEntity() => Deal(
        id: id,
        name: name,
        imageUrl: imageUrl,
        price: price,
        description: description,
        source: source,
        link: link,
        oldPrice: oldPrice,
        category: category,
        gender: gender,
      );
}
