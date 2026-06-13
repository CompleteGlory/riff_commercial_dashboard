import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../../data/models/ad.dart';
import '../../data/repos/ads_repo.dart';
import 'ads_state.dart';

class AdsCubit extends Cubit<AdsState> {
  final AdsRepo _repo;
  AdsCubit(this._repo) : super(const AdsInitial());

  Future<void> loadAds() async {
    emit(const AdsLoading());
    try {
      final ads = await _repo.getMyAds();
      emit(AdsSuccess(ads));
    } catch (e) { emit(AdsFailure(e.toString())); }
  }

  Future<bool> createAd({String? caption, String? link, List<XFile> files = const []}) async {
    final prev = state;
    emit(const AdsCreating());
    try {
      final ad = await _repo.createAd(caption: caption, link: link, files: files);
      final existing = prev is AdsSuccess ? [...prev.ads, ad] : [ad];
      emit(AdsSuccess(existing));
      return true;
    } catch (e) {
      emit(AdsFailure(e.toString()));
      return false;
    }
  }
}
