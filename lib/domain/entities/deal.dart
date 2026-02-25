class Deal {
  final String id;
  final String name;
  final String? imageUrl;
  final double price;
  final String? description;
  final String? source;
  final String? link;
  final String? oldPrice;
  final int? category;
  final int? gender;

  const Deal({
    required this.id,
    required this.name,
    this.imageUrl,
    required this.price,
    this.description,
    this.source,
    this.link,
    this.oldPrice,
    this.category,
    this.gender,
  });
}
