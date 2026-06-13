import '../../data/models/ad.dart';

abstract class AdsState { const AdsState(); }

class AdsInitial  extends AdsState { const AdsInitial(); }
class AdsLoading  extends AdsState { const AdsLoading(); }
class AdsCreating extends AdsState { const AdsCreating(); }
class AdsSuccess  extends AdsState {
  final List<Ad> ads;
  const AdsSuccess(this.ads);
}
class AdsFailure  extends AdsState {
  final String message;
  const AdsFailure(this.message);
}
