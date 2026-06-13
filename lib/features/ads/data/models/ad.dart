class Ad {
  final int id;
  final String? caption;
  final String? link;
  final List<String>? media;
  final int viewCount;
  final String createdAt;

  Ad({
    required this.id,
    required this.viewCount,
    required this.createdAt,
    this.caption,
    this.link,
    this.media,
  });

  factory Ad.fromJson(Map<String, dynamic> json) => Ad(
        id: (json['id'] as num).toInt(),
        caption: json['caption'] as String?,
        link: json['link'] as String?,
        media: (json['media'] as List<dynamic>?)?.cast<String>(),
        viewCount: (json['view_count'] as num?)?.toInt() ?? 0,
        createdAt: json['created_at'] as String? ?? '',
      );
}
