class IptvItem {
  final int id;
  final String name;
  final String? logo;
  final String? categoryId;
  final String? streamUrl;
  final String type;

  const IptvItem({required this.id, required this.name, this.logo, this.categoryId, this.streamUrl, required this.type});

  factory IptvItem.fromJson(Map<String, dynamic> json, String type) {
    final rawId = json['stream_id'] ?? json['series_id'] ?? json['vod_id'] ?? json['id'] ?? 0;
    return IptvItem(
      id: int.tryParse(rawId.toString()) ?? 0,
      name: (json['name'] ?? json['title'] ?? 'Sem título').toString(),
      logo: (json['stream_icon'] ?? json['cover'] ?? json['movie_image'])?.toString(),
      categoryId: json['category_id']?.toString(),
      streamUrl: json['direct_source']?.toString(),
      type: type,
    );
  }
}

class IptvCategory {
  final String id;
  final String name;
  const IptvCategory(this.id, this.name);
  factory IptvCategory.fromJson(Map<String, dynamic> json) => IptvCategory(
    (json['category_id'] ?? json['id'] ?? '').toString(),
    (json['category_name'] ?? json['name'] ?? 'Outros').toString(),
  );
}
