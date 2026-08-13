class CollectionModel {
  final int id;
  final String name;
  final String description;
  final int itemCount;
  final bool isPrivate;

  CollectionModel({
    required this.id,
    required this.name,
    required this.description,
    this.itemCount = 0,
    this.isPrivate = true,
  });

  factory CollectionModel.fromJson(Map<String, dynamic> json) {
    return CollectionModel(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      itemCount: json['item_count'] as int? ?? 0,
      isPrivate: json['is_private'] == true || json['is_private'] == 1,
    );
  }
}
