import 'package:get_it/get_it.dart';

import 'core/network/api_client.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';

final GetIt getIt = GetIt.instance;

Future<void> setupLocator() async {
  getIt.registerLazySingleton<ApiClient>(() => ApiClient());
  getIt.registerFactory<AuthBloc>(() => AuthBloc());
}
