import 'package:bta3_physia/core/connection/cubit/network_status_cubit.dart';
import 'package:bta3_physia/core/connection/network/internet_connection_network_info.dart';
import 'package:bta3_physia/core/connection/network/network_info.dart';
import 'package:bta3_physia/core/launcher/launcher.dart';
import 'package:bta3_physia/core/launcher/whatsapp.dart';
import 'package:get_it/get_it.dart';

void registerCoreDependencies(GetIt getIt) {
  _registerNetworkDependencies(getIt);
  _registerLauncherDependencies(getIt);
  _registerCoreCubits(getIt);
}

void _registerNetworkDependencies(GetIt getIt) {
  getIt.registerLazySingleton<NetworkInfo>(
    () => InternetConnectionNetworkInfo(),
  );
}

void _registerLauncherDependencies(GetIt getIt) {
  getIt.registerLazySingleton<Launcher>(() => const WhatsApp());
}

void _registerCoreCubits(GetIt getIt) {
  getIt.registerLazySingleton<NetworkStatusCubit>(
    () => NetworkStatusCubit(networkInfo: getIt<NetworkInfo>()),
  );
}
