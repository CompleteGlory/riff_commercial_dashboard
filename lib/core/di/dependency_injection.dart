import 'package:get_it/get_it.dart';
import '../networks/dio_factory.dart';
import '../../features/auth/data/repos/auth_repo.dart';
import '../../features/auth/logic/cubit/auth_cubit.dart';
import '../../features/ads/data/repos/ads_repo.dart';
import '../../features/ads/logic/cubit/ads_cubit.dart';
import '../../features/profile/data/repos/profile_repo.dart';
import '../../features/profile/logic/cubit/profile_cubit.dart';

final getIt = GetIt.instance;

Future<void> setupGetIt() async {
  final dio = await DioFactory.getDio();
  getIt.registerLazySingleton(() => AuthRepo(dio));
  getIt.registerFactory(() => AuthCubit(getIt()));
  getIt.registerLazySingleton(() => AdsRepo(dio));
  getIt.registerFactory(() => AdsCubit(getIt()));
  getIt.registerLazySingleton(() => ProfileRepo(dio));
  getIt.registerFactory(() => ProfileCubit(getIt()));
}
