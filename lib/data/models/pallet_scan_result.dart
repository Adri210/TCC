import 'dart:convert';
import 'dart:typed_data';

class PalletScanResult {
  const PalletScanResult({
    required this.palletCount,
    required this.damageCount,
    required this.damageAnalysisAvailable,
    required this.palletTypeAnalysisAvailable,
    required this.pbrCount,
    required this.disposableCount,
    required this.unclassifiedTypeCount,
    required this.typeReviewRequiredCount,
    required this.palletDetectionFallbackUsed,
    required this.annotatedImage,
    required this.modelName,
    required this.inferenceMilliseconds,
  });

  final int palletCount;
  final int? damageCount;
  final bool damageAnalysisAvailable;
  final bool palletTypeAnalysisAvailable;
  final int? pbrCount;
  final int? disposableCount;
  final int? unclassifiedTypeCount;
  final int? typeReviewRequiredCount;
  final bool palletDetectionFallbackUsed;
  final Uint8List annotatedImage;
  final String modelName;
  final int inferenceMilliseconds;

  factory PalletScanResult.fromJson(Map<String, dynamic> json) {
    return PalletScanResult(
      palletCount: (json['pallet_count'] as num?)?.toInt() ?? 0,
      damageCount: (json['damage_count'] as num?)?.toInt(),
      damageAnalysisAvailable:
          json['damage_analysis_available'] as bool? ??
          json['damage_count'] != null,
      palletTypeAnalysisAvailable:
          json['pallet_type_analysis_available'] as bool? ?? false,
      pbrCount: (json['pbr_count'] as num?)?.toInt(),
      disposableCount: (json['disposable_count'] as num?)?.toInt(),
      unclassifiedTypeCount: (json['unclassified_type_count'] as num?)?.toInt(),
      typeReviewRequiredCount: (json['type_review_required_count'] as num?)
          ?.toInt(),
      palletDetectionFallbackUsed:
          json['pallet_detection_fallback_used'] as bool? ?? false,
      annotatedImage: base64Decode(json['annotated_image_base64'] as String),
      modelName: json['model'] as String? ?? 'detector de paletes',
      inferenceMilliseconds: (json['inference_ms'] as num?)?.round() ?? 0,
    );
  }
}
