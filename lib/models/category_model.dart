// Data model representing category entity.
class CategoryModel {
  final String id;
  final String name;
  final String imageUrl;
  final String slug;

  CategoryModel({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.slug,
  });

  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name, 'imageUrl': imageUrl, 'slug': slug};
  }

  factory CategoryModel.fromMap(Map<String, dynamic> map, String docId) {
    return CategoryModel(
      id: docId,
      name: map['name'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      slug: map['slug'] ?? '',
    );
  }
}
