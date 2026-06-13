import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/networks/api_constants.dart';
import '../models/ad.dart';

class AdsRepo {
  final Dio _dio;
  AdsRepo(this._dio);

  Future<List<Ad>> getMyAds() async {
    final res = await _dio.get(ApiConstants.myAds);
    return (res.data as List)
        .map((e) => Ad.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Ad> createAd({String? caption, String? link, List<XFile> files = const []}) async {
    final formData = FormData();
    if (caption != null && caption.isNotEmpty) {
      formData.fields.add(MapEntry('caption', caption));
    }
    if (link != null && link.isNotEmpty) {
      formData.fields.add(MapEntry('link', link));
    }
    for (final file in files) {
      final bytes = await file.readAsBytes();
      formData.files.add(MapEntry(
        'files',
        MultipartFile.fromBytes(bytes, filename: file.name),
      ));
    }
    final res = await _dio.post(ApiConstants.createAd, data: formData);
    return Ad.fromJson(res.data as Map<String, dynamic>);
  }
}
