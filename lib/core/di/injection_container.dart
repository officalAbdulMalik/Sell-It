import 'package:get_it/get_it.dart';
import '../../data/network/base_api_services.dart';
import '../../data/network/network_api_services.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/data/repositories/login_repository.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/bloc/login_bloc.dart';
import '../../features/auth/presentation/bloc/signup_bloc.dart';
import '../../features/profile/data/repository/profile_repository.dart';
import '../../features/profile/presentation/bloc/profile_bloc.dart';
import '../../features/profile/presentation/bloc/public_profile_bloc/public_profile_bloc.dart';
import '../../features/favorites/data/repository/favorite_repository.dart';
import '../../features/favorites/presentation/bloc/favorite_bloc.dart';
import '../../features/profile/data/repository/address_repository.dart';
import '../../features/profile/presentation/bloc/address/address_bloc.dart';
import '../../features/app_reviews/data/repository/app_review_repository.dart';
import '../../features/app_reviews/presentation/bloc/app_review_bloc.dart';
final sl = GetIt.instance;

Future<void> init() async {
  // ==================== Features - Auth ====================
  // BLoLs / Blocs
  sl.registerFactory(() => AuthBloc(authRepository: sl()));
  sl.registerFactory(() => LoginBloc(loginRepository: sl()));
  sl.registerFactory(() => SignupBloc(loginRepository: sl()));

  // Repository
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<LoginRepository>(
    () => LoginRepository(apiService: sl()),
  );

  // Data sources
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(),
  );

  // ==================== Features - Chat ====================
  // TODO: Add Chat DI

  // ==================== Features - Sell MyAds ====================
  // TODO: Add Sell MyAds DI

  // ==================== Features - Profile Account ====================
  sl.registerFactory(() => ProfileBloc(sl()));
  sl.registerFactory(() => PublicProfileBloc(sl()));
  sl.registerFactory(() => AddressBloc(addressRepository: sl()));
  sl.registerLazySingleton<ProfileRepository>(() => ProfileRepository());
  sl.registerLazySingleton<AddressRepository>(() => AddressRepository());

  // ==================== Features - Favorites ====================
  sl.registerFactory(() => FavoriteBloc(favoriteRepository: sl()));
  sl.registerLazySingleton<FavoriteRepository>(() => FavoriteRepository());

  // ==================== Features - App Reviews ====================
  sl.registerFactory(() => AppReviewBloc(sl()));
  sl.registerLazySingleton<AppReviewRepository>(() => AppReviewRepository());

  // ==================== Core / Network ====================
  sl.registerLazySingleton<BaseApiService>(() => NetworkApiServices());
}
