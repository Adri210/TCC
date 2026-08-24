import '../../data/models/auth_session.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/pallet_repository.dart';
import '../../data/repositories/profile_repository.dart';
import '../../data/repositories/scanner_repository.dart';

class ServiceLocator {
  ServiceLocator._internal();

  static final ServiceLocator instance = ServiceLocator._internal();

  final Map<Type, dynamic> _services = {};

  void register<T>(T service) {
    _services[T] = service;
  }

  T get<T>() {
    final service = _services[T];
    if (service == null) {
      throw StateError('Service of type $T not registered');
    }
    return service as T;
  }
}

void setupServiceLocator() {
  final locator = ServiceLocator.instance;
  final sessionStore = AuthSessionStore();
  final authRepository = AuthRepository(sessionStore: sessionStore);

  locator.register<AuthSessionStore>(sessionStore);
  locator.register<AuthRepository>(authRepository);
  locator.register<ProfileRepository>(
    ApiProfileRepository(sessionStore: sessionStore),
  );
  locator.register<PalletRepository>(
    ApiPalletRepository(sessionStore: sessionStore),
  );
  locator.register<ScannerRepository>(
    ApiScannerRepository(sessionStore: sessionStore),
  );
}
