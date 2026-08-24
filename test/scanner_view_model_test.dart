import 'package:flutter_test/flutter_test.dart';
import 'package:palletsort/data/models/pallet_scan_result.dart';

void main() {
  group('PalletScanResult', () {
    test('preserva contagem de paletes e avarias detectadas', () {
      final result = PalletScanResult.fromJson({
        'pallet_count': 2,
        'damage_count': 1,
        'damage_analysis_available': true,
        'pallet_type_analysis_available': true,
        'pbr_count': 1,
        'disposable_count': 1,
        'unclassified_type_count': 0,
        'type_review_required_count': 1,
        'pallet_detection_fallback_used': false,
        'annotated_image_base64': 'AQID',
        'model': 'pallet-detector',
        'inference_ms': 123.4,
      });

      expect(result.palletCount, 2);
      expect(result.damageCount, 1);
      expect(result.damageAnalysisAvailable, isTrue);
      expect(result.palletTypeAnalysisAvailable, isTrue);
      expect(result.pbrCount, 1);
      expect(result.disposableCount, 1);
      expect(result.unclassifiedTypeCount, 0);
      expect(result.typeReviewRequiredCount, 1);
      expect(result.palletDetectionFallbackUsed, isFalse);
      expect(result.annotatedImage, [1, 2, 3]);
      expect(result.modelName, 'pallet-detector');
      expect(result.inferenceMilliseconds, 123);
    });

    test('nao apresenta zero avarias quando o modelo nao esta disponivel', () {
      final result = PalletScanResult.fromJson({
        'pallet_count': 1,
        'damage_count': null,
        'damage_analysis_available': false,
        'annotated_image_base64': 'AQ==',
      });

      expect(result.palletCount, 1);
      expect(result.damageCount, isNull);
      expect(result.damageAnalysisAvailable, isFalse);
    });
  });
}
