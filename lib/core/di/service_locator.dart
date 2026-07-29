import '../../data/mock/mock_data.dart';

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
  locator.register<MockData>(MockData());
}