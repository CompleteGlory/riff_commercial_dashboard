class StoreManager {
  final String id;
  final String email;
  final String storeName;
  final String? storeLogo;

  StoreManager({
    required this.id,
    required this.email,
    required this.storeName,
    this.storeLogo,
  });

  factory StoreManager.fromJson(Map<String, dynamic> json) => StoreManager(
        id: json['id'] as String,
        email: json['email'] as String,
        storeName: json['store_name'] as String? ?? '',
        storeLogo: json['store_logo'] as String?,
      );
}
