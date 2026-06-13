class StoreProfile {
  final String id;
  final String email;
  final String storeName;
  final String? storeLogo;
  final String? createdAt;

  StoreProfile({
    required this.id,
    required this.email,
    required this.storeName,
    this.storeLogo,
    this.createdAt,
  });

  factory StoreProfile.fromJson(Map<String, dynamic> json) => StoreProfile(
        id: json['id'] as String,
        email: json['email'] as String,
        storeName: json['store_name'] as String? ?? '',
        storeLogo: json['store_logo'] as String?,
        createdAt: json['created_at'] as String?,
      );

  StoreProfile copyWith({
    String? storeName,
    String? storeLogo,
  }) =>
      StoreProfile(
        id: id,
        email: email,
        storeName: storeName ?? this.storeName,
        storeLogo: storeLogo ?? this.storeLogo,
        createdAt: createdAt,
      );
}
