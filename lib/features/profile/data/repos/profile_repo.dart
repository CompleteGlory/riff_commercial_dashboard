import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/networks/api_constants.dart';
import '../models/store_profile.dart';

class ProfileRepo {
  final Dio _dio;
  ProfileRepo(this._dio);

  Future<StoreProfile> getProfile() async {
    final res = await _dio.get(ApiConstants.storeProfile);
    return StoreProfile.fromJson(res.data as Map<String, dynamic>);
  }

  Future<StoreProfile> updateProfile({
    String? storeName,
    XFile? logoFile,
  }) async {
    final formData = FormData();
    if (storeName != null && storeName.isNotEmpty) {
      formData.fields.add(MapEntry('store_name', storeName));
    }
    if (logoFile != null) {
      final bytes = await logoFile.readAsBytes();
      formData.files.add(MapEntry(
        'logo',
        MultipartFile.fromBytes(bytes, filename: logoFile.name),
      ));
    }
    final res = await _dio.patch(ApiConstants.storeProfile, data: formData);
    return StoreProfile.fromJson(res.data as Map<String, dynamic>);
  }
}
