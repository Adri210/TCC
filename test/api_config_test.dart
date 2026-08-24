import 'package:flutter_test/flutter_test.dart';
import 'package:palletsort/core/config/api_config.dart';

void main() {
  test('monta endpoints da API sem duplicar barras', () {
    expect(ApiConfig.endpoint('api/health').path, '/api/health');
    expect(ApiConfig.endpoint('/api/scan').path, '/api/scan');
  });
}
