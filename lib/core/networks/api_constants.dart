class ApiConstants {
  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'http://192.168.1.165:3000',
  );

  static const String signUp        = "/api/commercial/auth/sign-up";
  static const String logIn         = "/api/commercial/auth/log-in";
  static const String myAds         = "/api/commercial/ads/my";
  static const String createAd      = "/api/commercial/ads";
  static const String feedAds       = "/api/commercial/ads/feed";
  static const String storeProfile  = "/api/commercial/profile";
}
